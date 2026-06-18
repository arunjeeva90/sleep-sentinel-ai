import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/ai/feature_extraction/audio_feature_extractor.dart';

void main() {
  group('AudioFeatureExtractor', () {
    late AudioFeatureExtractor extractor;

    setUp(() {
      extractor = AudioFeatureExtractor();
    });

    test('extractFeatures returns valid features for a sine wave', () {
      // Generate a 1-second 440Hz sine wave at 16kHz
      const sampleRate = 16000;
      const frequency = 440.0;
      final samples = List<double>.generate(
        sampleRate,
        (i) => 0.5 * math.sin(2 * math.pi * frequency * i / sampleRate),
      );

      final features = extractor.extractFeatures(samples);

      // RMS should be ~0.354 for a sine wave with amplitude 0.5
      expect(features.rmsEnergy, closeTo(0.354, 0.05));
      // Peak should be 0.5
      expect(features.peakAmplitude, closeTo(0.5, 0.01));
      // ZCR for a 440Hz signal at 16kHz should be approximately 2*440/16000
      expect(features.zeroCrossingRate, greaterThan(0.0));
      // Spectral centroid should be positive
      expect(features.spectralCentroid, greaterThan(0.0));
      // Spectral rolloff should be positive
      expect(features.spectralRolloff, greaterThan(0.0));
    });

    test('extractFeatures returns zero features for silence', () {
      final silence = List<double>.filled(16000, 0.0);
      final features = extractor.extractFeatures(silence);

      expect(features.rmsEnergy, equals(0.0));
      expect(features.peakAmplitude, equals(0.0));
      expect(features.spectralCentroid, equals(0.0));
    });

    test('extractFeatures returns empty features for empty input', () {
      final features = extractor.extractFeatures([]);

      expect(features.rmsEnergy, equals(0.0));
      expect(features.peakAmplitude, equals(0.0));
      expect(features.zeroCrossingRate, equals(0.0));
    });

    test('extractFeatures computes band energy', () {
      // Generate noise-like signal
      final random = math.Random(42);
      final samples = List<double>.generate(
        16000,
        (i) => random.nextDouble() * 2 - 1,
      );

      final features = extractor.extractFeatures(samples);

      expect(features.bandEnergy, isNotEmpty);
      expect(features.bandEnergy.containsKey('bass'), isTrue);
      expect(features.bandEnergy.containsKey('mid'), isTrue);
      expect(features.bandEnergy.containsKey('high'), isTrue);
    });

    test('extractMultipleWindows produces correct number of windows', () {
      // 3 seconds of audio
      final audioData = List<double>.filled(48000, 0.1);

      // With 1000ms window and 500ms hop:
      // Positions: 0, 8000, 16000, 24000, 32000 = 5 windows
      final features = extractor.extractMultipleWindows(audioData);

      // (48000 - 16000) / 8000 + 1 = 5 windows
      expect(features.length, equals(5));
    });

    test('extractFeatures preserves timestamp', () {
      final ts = DateTime(2024, 1, 15, 22, 30);
      final features = extractor.extractFeatures(
        List<double>.filled(16000, 0.1),
        timestamp: ts,
      );

      expect(features.timestamp, equals(ts));
    });

    test('high-frequency signal has higher ZCR than low-frequency', () {
      const sampleRate = 16000;

      // Low frequency (100Hz)
      final lowFreq = List<double>.generate(
        sampleRate,
        (i) => math.sin(2 * math.pi * 100 * i / sampleRate),
      );

      // High frequency (2000Hz)
      final highFreq = List<double>.generate(
        sampleRate,
        (i) => math.sin(2 * math.pi * 2000 * i / sampleRate),
      );

      final lowFeatures = extractor.extractFeatures(lowFreq);
      final highFeatures = extractor.extractFeatures(highFreq);

      expect(highFeatures.zeroCrossingRate,
          greaterThan(lowFeatures.zeroCrossingRate));
    });
  });
}
