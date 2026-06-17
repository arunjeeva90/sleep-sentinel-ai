import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/ai/audio_capture/rolling_audio_buffer.dart';

void main() {
  group('RollingAudioBuffer', () {
    late RollingAudioBuffer buffer;

    setUp(() {
      buffer = RollingAudioBuffer();
    });

    test('starts empty', () {
      expect(buffer.sampleCount, equals(0));
      expect(buffer.hasData, isFalse);
      expect(buffer.durationSeconds, equals(0.0));
    });

    test('adds samples correctly', () {
      final samples = List<double>.filled(16000, 0.5); // 1 second
      buffer.addSamples(samples);

      expect(buffer.sampleCount, equals(16000));
      expect(buffer.hasData, isTrue);
      expect(buffer.durationSeconds, closeTo(1.0, 0.001));
    });

    test('never exceeds 30 seconds (480000 samples at 16kHz)', () {
      // Add 35 seconds of data
      final oneSecond = List<double>.filled(16000, 0.1);
      for (int i = 0; i < 35; i++) {
        buffer.addSamples(oneSecond);
      }

      // Should never exceed 30 seconds
      expect(buffer.sampleCount, equals(RollingAudioBuffer.maxSamples));
      expect(buffer.sampleCount, equals(480000));
      expect(buffer.durationSeconds, lessThanOrEqualTo(30.0));
    });

    test('properly discards old data when buffer is full', () {
      // Add 30 seconds of zeros
      final zeros = List<double>.filled(16000, 0.0);
      for (int i = 0; i < 30; i++) {
        buffer.addSamples(zeros);
      }

      // Now add 5 seconds of ones (should overwrite oldest data)
      final ones = List<double>.filled(16000, 1.0);
      for (int i = 0; i < 5; i++) {
        buffer.addSamples(ones);
      }

      // Buffer should still be 30 seconds
      expect(buffer.sampleCount, equals(480000));
      expect(buffer.durationSeconds, equals(30.0));

      // Most recent data should be the ones we just added
      final recent = buffer.getRecentAudio(durationSeconds: 5);
      expect(recent.length, equals(80000)); // 5 seconds * 16000
      expect(recent.every((s) => s == 1.0), isTrue);
    });

    test('getRecentAudio returns correct data', () {
      final samples = List<double>.generate(32000, (i) => i.toDouble());
      buffer.addSamples(samples);

      final recent = buffer.getRecentAudio(durationSeconds: 1);
      expect(recent.length, equals(16000)); // 1 second
      // Should be the most recent 16000 samples
      expect(recent.first, equals(16000.0));
      expect(recent.last, equals(31999.0));
    });

    test('getRecentAudio caps at maxBufferDurationSeconds', () {
      final samples = List<double>.filled(480000, 0.5);
      buffer.addSamples(samples);

      // Request more than 30 seconds
      final recent = buffer.getRecentAudio(durationSeconds: 60);
      expect(recent.length, equals(480000));
    });

    test('clear removes all data', () {
      buffer.addSamples(List<double>.filled(16000, 0.5));
      expect(buffer.hasData, isTrue);

      buffer.clear();

      expect(buffer.sampleCount, equals(0));
      expect(buffer.hasData, isFalse);
      expect(buffer.durationSeconds, equals(0.0));
      expect(buffer.lastSampleTimestamp, isNull);
    });

    test('currentDuration returns correct Duration', () {
      final samples = List<double>.filled(8000, 0.5); // 0.5 seconds
      buffer.addSamples(samples);

      expect(buffer.currentDuration, equals(const Duration(milliseconds: 500)));
    });

    test('timestamp is updated on addSamples', () {
      final ts = DateTime(2024, 1, 15, 22, 30);
      buffer.addSamples([0.1, 0.2, 0.3], timestamp: ts);

      expect(buffer.lastSampleTimestamp, equals(ts));
    });

    test('getWindow returns correct window data', () {
      // Add 5 seconds of data
      final samples = List<double>.generate(80000, (i) => i / 80000.0);
      buffer.addSamples(samples);

      // Get most recent 1s window
      final window = buffer.getWindow(windowSizeMs: 1000, windowIndex: 0);
      expect(window, isNotNull);
      expect(window!.length, equals(16000));
    });

    test('getWindow returns null if insufficient data', () {
      buffer.addSamples([0.1, 0.2, 0.3]); // only 3 samples

      final window = buffer.getWindow(windowSizeMs: 1000, windowIndex: 0);
      expect(window, isNull);
    });

    test('maxSamples equals 30 seconds at 16kHz', () {
      expect(RollingAudioBuffer.maxSamples, equals(480000));
      expect(RollingAudioBuffer.maxBufferDurationSeconds, equals(30));
      expect(RollingAudioBuffer.sampleRate, equals(16000));
    });
  });
}
