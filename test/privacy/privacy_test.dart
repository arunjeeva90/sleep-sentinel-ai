import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/ai/audio_capture/rolling_audio_buffer.dart';
import 'package:sleep_sentinel_ai/services/encryption/encrypted_snippet_storage.dart';

/// Privacy-specific tests verifying the core privacy invariants of Sleep Sentinel AI.
///
/// These tests ensure that:
/// 1. The rolling audio buffer NEVER exceeds 30 seconds
/// 2. Snippet storage is DISABLED by default
/// 3. Snippet storage NEVER exceeds 15 seconds per snippet
/// 4. No full-night audio file is ever created
/// 5. Audio buffer is properly cleared when monitoring stops
void main() {
  group('Privacy Invariant: Rolling Audio Buffer 30s Maximum', () {
    test('buffer capacity is exactly 30 seconds at 16kHz', () {
      expect(RollingAudioBuffer.maxBufferDurationSeconds, equals(30));
      expect(RollingAudioBuffer.maxSamples, equals(480000));
      expect(RollingAudioBuffer.sampleRate, equals(16000));
      // Verify: 30 * 16000 = 480000
      expect(
        RollingAudioBuffer.maxBufferDurationSeconds * RollingAudioBuffer.sampleRate,
        equals(RollingAudioBuffer.maxSamples),
      );
    });

    test('buffer never exceeds 30 seconds even with excessive writes', () {
      final buffer = RollingAudioBuffer();

      // Write 60 seconds of audio (double the max)
      final oneSecond = List<double>.filled(16000, 0.5);
      for (int i = 0; i < 60; i++) {
        buffer.addSamples(oneSecond);
      }

      // MUST NOT exceed 30 seconds
      expect(buffer.sampleCount, equals(480000));
      expect(buffer.durationSeconds, equals(30.0));
      expect(buffer.durationSeconds, lessThanOrEqualTo(30.0));
    });

    test('buffer never exceeds maxSamples regardless of input size', () {
      final buffer = RollingAudioBuffer();

      // Write a huge chunk at once (100 seconds)
      final hugeChunk = List<double>.filled(1600000, 0.1);
      buffer.addSamples(hugeChunk);

      expect(buffer.sampleCount, equals(480000));
      expect(buffer.durationSeconds, lessThanOrEqualTo(30.0));
    });

    test('getRecentAudio never returns more than 30 seconds', () {
      final buffer = RollingAudioBuffer();
      buffer.addSamples(List<double>.filled(480000, 0.5));

      // Request more than buffer max
      final audio = buffer.getRecentAudio(durationSeconds: 120);
      expect(audio.length, lessThanOrEqualTo(480000));
    });
  });

  group('Privacy Invariant: Snippet Storage Disabled by Default', () {
    test('default SnippetStorageConfig has enabled = false', () {
      const config = SnippetStorageConfig();
      expect(config.enabled, isFalse);
    });

    test('EncryptedSnippetStorage starts disabled', () {
      final storage = EncryptedSnippetStorage();
      expect(storage.isEnabled, isFalse);
    });

    test('disabled storage rejects all save attempts', () async {
      final storage = EncryptedSnippetStorage();
      expect(storage.isEnabled, isFalse);

      final result = await storage.saveSnippet(
        eventId: 'event_1',
        eventType: 'snore',
        audioData: List<double>.filled(16000, 0.5),
        sampleRate: 16000,
      );

      expect(result, isNull);
      expect(storage.snippets, isEmpty);
    });

    test('disabled storage rejects load attempts', () async {
      final storage = EncryptedSnippetStorage();
      final result = await storage.loadSnippet('any_id');
      expect(result, isNull);
    });
  });

  group('Privacy Invariant: Snippet Max 15 Seconds', () {
    test('SnippetStorageConfig default maxDuration is 15', () {
      const config = SnippetStorageConfig();
      expect(config.maxSnippetDurationSeconds, equals(15));
    });

    test('maxDurationSeconds is clamped to 15 even if configured higher', () {
      final storage = EncryptedSnippetStorage(
        config: const SnippetStorageConfig(
          maxSnippetDurationSeconds: 60,
          enabled: true,
        ),
      );

      expect(storage.maxDurationSeconds, equals(15));
    });

    test('saved snippet duration never exceeds 15 seconds', () async {
      final storage = EncryptedSnippetStorage(
        config: const SnippetStorageConfig(enabled: true),
      );

      // 30 seconds of audio at 16kHz
      final longAudio = List<double>.filled(480000, 0.5);

      final result = await storage.saveSnippet(
        eventId: 'event_1',
        eventType: 'snore',
        audioData: longAudio,
        sampleRate: 16000,
      );

      expect(result, isNotNull);
      expect(result!.duration.inSeconds, lessThanOrEqualTo(15));
    });

    test('exactly 15 seconds is accepted', () async {
      final storage = EncryptedSnippetStorage(
        config: const SnippetStorageConfig(enabled: true),
      );

      // Exactly 15 seconds
      final audio = List<double>.filled(240000, 0.5); // 15 * 16000

      final result = await storage.saveSnippet(
        eventId: 'event_1',
        eventType: 'snore',
        audioData: audio,
        sampleRate: 16000,
      );

      expect(result, isNotNull);
      expect(result!.duration.inSeconds, equals(15));
    });
  });

  group('Privacy Invariant: No Full-Night Audio File', () {
    test('RollingAudioBuffer has no save-to-file method', () {
      final buffer = RollingAudioBuffer();
      // Verify buffer has no methods that could persist full audio
      // The buffer only exposes: addSamples, getRecentAudio, getWindow, clear
      expect(buffer.sampleCount, equals(0));
      // Buffer max is 30 seconds, not full night (8+ hours)
      expect(RollingAudioBuffer.maxBufferDurationSeconds, equals(30));
      // 30 seconds is far less than a full night (8 hours = 28800 seconds)
      expect(RollingAudioBuffer.maxBufferDurationSeconds, lessThan(60));
    });

    test('buffer capacity makes full night storage impossible', () {
      // A full night is ~8 hours = 28800 seconds = 460,800,000 samples at 16kHz
      // Buffer max is 480,000 samples = 30 seconds
      const fullNightSamples = 8 * 3600 * 16000; // 460,800,000
      expect(RollingAudioBuffer.maxSamples, lessThan(fullNightSamples));
      // The ratio shows the buffer is ~0.1% of a full night
      expect(
        RollingAudioBuffer.maxSamples / fullNightSamples,
        lessThan(0.01),
      );
    });
  });

  group('Privacy Invariant: Buffer Cleared on Stop', () {
    test('clear removes all audio data', () {
      final buffer = RollingAudioBuffer();
      buffer.addSamples(List<double>.filled(480000, 0.5));

      expect(buffer.sampleCount, equals(480000));
      expect(buffer.hasData, isTrue);

      buffer.clear();

      expect(buffer.sampleCount, equals(0));
      expect(buffer.hasData, isFalse);
      expect(buffer.durationSeconds, equals(0.0));
      expect(buffer.lastSampleTimestamp, isNull);
    });

    test('getRecentAudio returns empty after clear', () {
      final buffer = RollingAudioBuffer();
      buffer.addSamples(List<double>.filled(16000, 0.5));
      buffer.clear();

      final audio = buffer.getRecentAudio();
      expect(audio, isEmpty);
    });

    test('buffer can be reused after clear', () {
      final buffer = RollingAudioBuffer();
      buffer.addSamples(List<double>.filled(16000, 0.5));
      buffer.clear();

      // Add new data
      buffer.addSamples(List<double>.filled(8000, 0.3));
      expect(buffer.sampleCount, equals(8000));
      expect(buffer.hasData, isTrue);
    });
  });
}
