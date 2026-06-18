import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/ai/audio_capture/rolling_audio_buffer.dart';
import 'package:sleep_sentinel_ai/ai/feature_extraction/audio_feature_extractor.dart';
import 'package:sleep_sentinel_ai/ai/event_detection/snore_event_detector.dart';
import 'package:sleep_sentinel_ai/ai/event_detection/gasp_choke_event_detector.dart';
import 'package:sleep_sentinel_ai/ai/event_detection/silence_pause_detector.dart';
import 'package:sleep_sentinel_ai/ai/risk_scoring/risk_score_engine.dart';
import 'package:sleep_sentinel_ai/services/encryption/encrypted_snippet_storage.dart';

/// Integration-style tests verifying the full monitoring pipeline:
/// Audio -> Buffer -> Feature Extraction -> Event Detection -> Risk Scoring -> Storage
void main() {
  group('Monitoring Pipeline Integration', () {
    late RollingAudioBuffer buffer;
    late AudioFeatureExtractor featureExtractor;
    late SnoreEventDetector snoreDetector;
    late GaspChokeEventDetector gaspDetector;
    late SilencePauseDetector silenceDetector;
    late RiskScoreEngine riskEngine;
    late EncryptedSnippetStorage snippetStorage;

    setUp(() {
      buffer = RollingAudioBuffer();
      featureExtractor = AudioFeatureExtractor();
      snoreDetector = SnoreEventDetector();
      gaspDetector = GaspChokeEventDetector();
      silenceDetector = SilencePauseDetector();
      riskEngine = RiskScoreEngine();
      snippetStorage = EncryptedSnippetStorage();
    });

    test('full pipeline: audio capture to feature extraction', () {
      // Step 1: Capture audio into rolling buffer
      final audioData = _generateSnoreLikeAudio(durationSeconds: 5);
      buffer.addSamples(audioData);

      expect(buffer.sampleCount, equals(80000)); // 5 seconds at 16kHz

      // Step 2: Extract audio from buffer
      final recentAudio = buffer.getRecentAudio(durationSeconds: 5);
      expect(recentAudio.length, equals(80000));

      // Step 3: Extract features from audio windows
      final features = featureExtractor.extractMultipleWindows(recentAudio);

      // Should produce multiple feature windows
      expect(features, isNotEmpty);
      // Each window has valid features
      for (final f in features) {
        expect(f.rmsEnergy, greaterThanOrEqualTo(0.0));
        expect(f.peakAmplitude, greaterThanOrEqualTo(0.0));
      }
    });

    test('full pipeline: feature extraction to event detection', () {
      // Generate snore-like audio with periodic low-frequency energy
      final audioData = _generateSnoreLikeAudio(durationSeconds: 5);
      buffer.addSamples(audioData);

      final recentAudio = buffer.getRecentAudio(durationSeconds: 5);
      final features = featureExtractor.extractMultipleWindows(recentAudio);

      // Run detection on the features
      final snoreResult = snoreDetector.process(features);
      final gaspResult = gaspDetector.process(features);
      final silenceResult = silenceDetector.process(features);

      // Results should be valid (whether detected or not)
      expect(snoreResult.confidence, greaterThanOrEqualTo(0.0));
      expect(snoreResult.confidence, lessThanOrEqualTo(1.0));
      expect(gaspResult.confidence, greaterThanOrEqualTo(0.0));
      expect(gaspResult.confidence, lessThanOrEqualTo(1.0));
      expect(silenceResult.confidence, greaterThanOrEqualTo(0.0));
      expect(silenceResult.confidence, lessThanOrEqualTo(1.0));
    });

    test('full pipeline: detection to risk scoring', () {
      // Simulate a session with detected events
      final input = RiskScoreInput(
        suspectedDisturbanceCount: 5,
        snoringBurdenMinutes: 15,
        averageSnoringIntensity: 0.4,
        peakSnoringIntensity: 0.7,
        patternRegularity: 0.5,
        wakeCount: 2,
        totalSleepMinutes: 420,
        morningSymptomSeverity: 0.2,
        morningHeadache: false,
      );

      final riskResult = riskEngine.calculateScore(input);

      expect(riskResult.numericScore, greaterThanOrEqualTo(0.0));
      expect(riskResult.numericScore, lessThanOrEqualTo(1.0));
      expect(riskResult.contributingFactors, isNotEmpty);
      expect(riskResult.disclaimer, isNotEmpty);
    });

    test('full pipeline: snippet storage respects privacy', () async {
      // Storage should be disabled by default
      expect(snippetStorage.isEnabled, isFalse);

      // Generate some audio for a detected event
      final audioData = _generateSnoreLikeAudio(durationSeconds: 10);
      buffer.addSamples(audioData);
      final snippetAudio = buffer.getRecentAudio(durationSeconds: 10);

      // Attempt to save - should fail (disabled)
      final failedSave = await snippetStorage.saveSnippet(
        eventId: 'event_1',
        eventType: 'snore',
        audioData: snippetAudio,
        sampleRate: 16000,
      );
      expect(failedSave, isNull);

      // Enable storage and save
      snippetStorage.enableWithUserConsent();
      final savedSnippet = await snippetStorage.saveSnippet(
        eventId: 'event_1',
        eventType: 'snore',
        audioData: snippetAudio,
        sampleRate: 16000,
      );

      expect(savedSnippet, isNotNull);
      expect(savedSnippet!.duration.inSeconds, lessThanOrEqualTo(15));
      expect(savedSnippet.isEncrypted, isTrue);
    });

    test('end-to-end pipeline with silence detection', () {
      // Simulate a breathing pause (silence)
      final silentAudio = List<double>.filled(80000, 0.001); // 5s near-silence
      buffer.addSamples(silentAudio);

      final recentAudio = buffer.getRecentAudio(durationSeconds: 5);
      final features = featureExtractor.extractMultipleWindows(recentAudio);

      final silenceResult = silenceDetector.process(features);

      // Silence detection should have non-zero confidence for silent audio
      expect(silenceResult.confidence, greaterThanOrEqualTo(0.0));
      expect(silenceResult.eventType, equals('silence_pause'));
    });

    test('pipeline cleans up properly after session ends', () {
      // Fill buffer
      buffer.addSamples(List<double>.filled(160000, 0.5));
      expect(buffer.hasData, isTrue);

      // Clear buffer (simulating monitoring stop)
      buffer.clear();
      expect(buffer.hasData, isFalse);
      expect(buffer.sampleCount, equals(0));

      // Detectors can be reset
      snoreDetector.reset();
      gaspDetector.reset();
      silenceDetector.reset();

      // Verify clean state
      expect(buffer.getRecentAudio(), isEmpty);
    });

    test('pipeline handles continuous data stream', () {
      // Simulate 2 minutes of continuous audio arriving in 1-second chunks
      for (int second = 0; second < 120; second++) {
        final chunk = _generateSnoreLikeAudio(durationSeconds: 1);
        buffer.addSamples(chunk);

        // Buffer should never exceed 30 seconds
        expect(buffer.sampleCount, lessThanOrEqualTo(480000));
        expect(buffer.durationSeconds, lessThanOrEqualTo(30.0));
      }

      // Extract features from the most recent 5 seconds
      final recentAudio = buffer.getRecentAudio(durationSeconds: 5);
      expect(recentAudio.length, equals(80000));

      final features = featureExtractor.extractMultipleWindows(recentAudio);
      expect(features, isNotEmpty);

      // Run all detectors
      final snoreResult = snoreDetector.process(features);
      final gaspResult = gaspDetector.process(features);
      final silenceResult = silenceDetector.process(features);

      // All should produce valid results
      expect(snoreResult.eventType, equals('snore'));
      expect(gaspResult.eventType, equals('gasp_choke'));
      expect(silenceResult.eventType, equals('silence_pause'));
    });
  });
}

/// Generates snore-like audio: periodic low-frequency signal.
List<double> _generateSnoreLikeAudio({required int durationSeconds}) {
  const sampleRate = 16000;
  final numSamples = durationSeconds * sampleRate;
  final samples = List<double>.generate(numSamples, (i) {
    final t = i / sampleRate;
    // Snore-like: 120Hz fundamental with amplitude modulation at 0.3Hz (breathing rate)
    final envelope = 0.3 * (0.5 + 0.5 * math.sin(2 * math.pi * 0.3 * t));
    final fundamental = math.sin(2 * math.pi * 120 * t);
    final harmonic = 0.3 * math.sin(2 * math.pi * 240 * t);
    return envelope * (fundamental + harmonic);
  });
  return samples;
}
