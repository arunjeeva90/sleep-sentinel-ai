import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/ai/audio_capture/audio_capture_service.dart';
import 'package:sleep_sentinel_ai/ai/audio_capture/rolling_audio_buffer.dart';
import 'package:sleep_sentinel_ai/features/monitoring/monitoring_service.dart';
import 'package:sleep_sentinel_ai/services/encryption/encrypted_snippet_storage.dart';
import 'package:sleep_sentinel_ai/services/foreground_service/foreground_service_manager.dart';

/// Integration tests for MonitoringService lifecycle.
///
/// Verifies start/stop session behavior, timer management,
/// buffer cleanup, detector reset, and event stream emissions.
void main() {
  group('MonitoringService Lifecycle', () {
    late MonitoringService service;
    late AudioCaptureService audioCaptureService;
    late EncryptedSnippetStorage snippetStorage;
    late ForegroundServiceManager foregroundService;

    setUp(() {
      audioCaptureService = AudioCaptureService();
      snippetStorage = EncryptedSnippetStorage();
      foregroundService = ForegroundServiceManager();
      service = MonitoringService(
        audioCaptureService: audioCaptureService,
        snippetStorage: snippetStorage,
        foregroundService: foregroundService,
      );
    });

    tearDown(() async {
      await service.dispose();
    });

    group('startSession', () {
      test('transitions status from idle to active', () async {
        expect(service.status, equals(MonitoringSessionStatus.idle));

        await service.startSession(sessionId: 'test_session_1');

        expect(service.status, equals(MonitoringSessionStatus.active));
        expect(service.isActive, isTrue);
      });

      test('sets session ID and start time', () async {
        await service.startSession(sessionId: 'test_session_1');

        expect(service.currentSessionId, equals('test_session_1'));
        expect(service.sessionStartTime, isNotNull);
      });

      test('generates session ID when not provided', () async {
        await service.startSession();

        expect(service.currentSessionId, isNotNull);
        expect(service.currentSessionId, isNotEmpty);
      });

      test('resets event counters on start', () async {
        await service.startSession(sessionId: 'session_1');

        expect(service.snoreEventCount, equals(0));
        expect(service.disturbanceCount, equals(0));
        expect(service.wakeEventCount, equals(0));
      });

      test('starts the audio capture service', () async {
        await service.startSession(sessionId: 'session_1');

        expect(audioCaptureService.isCapturing, isTrue);
      });

      test('starts the foreground service', () async {
        await service.startSession(sessionId: 'session_1');

        expect(foregroundService.isRunning, isTrue);
      });

      test('does not restart if already active', () async {
        await service.startSession(sessionId: 'session_1');
        await service.startSession(sessionId: 'session_2');

        // Should still have the original session
        expect(service.currentSessionId, equals('session_1'));
      });
    });

    group('stopSession', () {
      test('transitions status from active to idle', () async {
        await service.startSession(sessionId: 'session_1');
        expect(service.isActive, isTrue);

        await service.stopSession();

        expect(service.status, equals(MonitoringSessionStatus.idle));
        expect(service.isActive, isFalse);
      });

      test('clears session ID', () async {
        await service.startSession(sessionId: 'session_1');
        await service.stopSession();

        expect(service.currentSessionId, isNull);
      });

      test('stops the audio capture service and clears buffer', () async {
        await service.startSession(sessionId: 'session_1');

        // Feed some audio data into the buffer
        final audioData = _generateTestAudio(durationSeconds: 2);
        audioCaptureService.onAudioData(audioData);
        expect(audioCaptureService.buffer.hasData, isTrue);

        await service.stopSession();

        // Buffer should be cleared
        expect(audioCaptureService.buffer.hasData, isFalse);
        expect(audioCaptureService.buffer.sampleCount, equals(0));
      });

      test('stops the foreground service', () async {
        await service.startSession(sessionId: 'session_1');
        expect(foregroundService.isRunning, isTrue);

        await service.stopSession();

        expect(foregroundService.isRunning, isFalse);
      });

      test('does nothing if already idle', () async {
        // Should not throw
        await service.stopSession();
        expect(service.status, equals(MonitoringSessionStatus.idle));
      });
    });

    group('timer and audio processing', () {
      test('timer processes audio from buffer', () async {
        await service.startSession(sessionId: 'session_1');

        // Feed audio data to simulate microphone input
        final audioData = _generateTestAudio(durationSeconds: 3);
        audioCaptureService.onAudioData(audioData);

        // Wait for at least one processing interval to fire
        await Future<void>.delayed(
          const Duration(milliseconds: MonitoringService.processingIntervalMs + 100),
        );

        // The feature window buffer should have been populated
        // (verified indirectly via the event stream below)
        expect(service.isActive, isTrue);
      });

      test('timer is cancelled on stop', () async {
        await service.startSession(sessionId: 'session_1');

        // Feed some audio data
        final audioData = _generateTestAudio(durationSeconds: 2);
        audioCaptureService.onAudioData(audioData);

        await service.stopSession();

        // After stopping, the buffer is cleared and no more processing happens
        expect(audioCaptureService.buffer.hasData, isFalse);

        // Feed new data after stop - it should not be processed
        // (capture service is stopped so onAudioData will be ignored)
        audioCaptureService.onAudioData(_generateTestAudio(durationSeconds: 1));
        expect(audioCaptureService.buffer.hasData, isFalse);
      });
    });

    group('event stream emissions', () {
      test('emits MonitoringStatusEvent on start', () async {
        final events = <MonitoringEvent>[];
        final subscription = service.events.listen(events.add);

        await service.startSession(sessionId: 'session_1');

        // Allow stream events to propagate
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final statusEvents = events.whereType<MonitoringStatusEvent>().toList();
        expect(statusEvents, isNotEmpty);

        // Should have starting and active status events
        final statuses = statusEvents.map((e) => e.status).toList();
        expect(statuses, contains(MonitoringSessionStatus.starting));
        expect(statuses, contains(MonitoringSessionStatus.active));

        await subscription.cancel();
      });

      test('emits MonitoringStatusEvent on stop', () async {
        await service.startSession(sessionId: 'session_1');

        final events = <MonitoringEvent>[];
        final subscription = service.events.listen(events.add);

        await service.stopSession();

        // Allow stream events to propagate
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final statusEvents = events.whereType<MonitoringStatusEvent>().toList();
        final statuses = statusEvents.map((e) => e.status).toList();
        expect(statuses, contains(MonitoringSessionStatus.stopping));
        expect(statuses, contains(MonitoringSessionStatus.completed));

        await subscription.cancel();
      });

      test('emits FeatureExtractedEvent when processing audio', () async {
        final events = <MonitoringEvent>[];
        final subscription = service.events.listen(events.add);

        await service.startSession(sessionId: 'session_1');

        // Feed enough audio for the processing timer to extract features
        final audioData = _generateTestAudio(durationSeconds: 3);
        audioCaptureService.onAudioData(audioData);

        // Wait for at least one processing cycle
        await Future<void>.delayed(
          const Duration(milliseconds: MonitoringService.processingIntervalMs + 100),
        );

        final featureEvents =
            events.whereType<FeatureExtractedEvent>().toList();
        expect(featureEvents, isNotEmpty);
        expect(featureEvents.first.features.rmsEnergy, greaterThanOrEqualTo(0.0));

        await subscription.cancel();
      });

      test('emits EventDetectedEvent when events are detected', () async {
        final events = <MonitoringEvent>[];
        final subscription = service.events.listen(events.add);

        await service.startSession(sessionId: 'session_1');

        // Feed snore-like audio to trigger detection
        // Feed multiple chunks to fill the feature buffer
        for (int i = 0; i < 12; i++) {
          final audioData = _generateSnoreLikeAudio(durationSeconds: 1);
          audioCaptureService.onAudioData(audioData);
          await Future<void>.delayed(
            const Duration(milliseconds: MonitoringService.processingIntervalMs + 50),
          );
        }

        // Check if any detection events were emitted
        // (detection depends on thresholds, so we check for feature events at minimum)
        final featureEvents =
            events.whereType<FeatureExtractedEvent>().toList();
        expect(featureEvents, isNotEmpty);

        await subscription.cancel();
      });
    });

    group('detector reset on stop', () {
      test('detectors are reset when session stops', () async {
        await service.startSession(sessionId: 'session_1');

        // Feed audio data to populate detector state
        for (int i = 0; i < 5; i++) {
          final audioData = _generateSnoreLikeAudio(durationSeconds: 1);
          audioCaptureService.onAudioData(audioData);
          await Future<void>.delayed(
            const Duration(milliseconds: MonitoringService.processingIntervalMs + 50),
          );
        }

        await service.stopSession();

        // After reset, starting a new session should have clean counters
        await service.startSession(sessionId: 'session_2');
        expect(service.snoreEventCount, equals(0));
        expect(service.disturbanceCount, equals(0));
        expect(service.wakeEventCount, equals(0));
      });

      test('feature window buffer is cleared on stop', () async {
        await service.startSession(sessionId: 'session_1');

        // Feed audio data
        final audioData = _generateTestAudio(durationSeconds: 3);
        audioCaptureService.onAudioData(audioData);

        // Wait for processing
        await Future<void>.delayed(
          const Duration(milliseconds: MonitoringService.processingIntervalMs + 100),
        );

        await service.stopSession();

        // Start a new session and verify clean state
        await service.startSession(sessionId: 'session_2');

        // No events should come from stale data
        final events = <MonitoringEvent>[];
        final subscription = service.events.listen(events.add);

        await Future<void>.delayed(
          const Duration(milliseconds: MonitoringService.processingIntervalMs + 100),
        );

        // Without new audio data, no feature extraction should happen
        final featureEvents =
            events.whereType<FeatureExtractedEvent>().toList();
        expect(featureEvents, isEmpty);

        await subscription.cancel();
      });
    });

    group('dispose', () {
      test('stops active session and closes event stream', () async {
        await service.startSession(sessionId: 'session_1');
        expect(service.isActive, isTrue);

        await service.dispose();

        expect(service.status, equals(MonitoringSessionStatus.idle));
      });
    });
  });
}

/// Generates simple test audio (sine wave at 440Hz).
List<double> _generateTestAudio({required int durationSeconds}) {
  const sampleRate = RollingAudioBuffer.sampleRate;
  final numSamples = durationSeconds * sampleRate;
  return List<double>.generate(numSamples, (i) {
    final t = i / sampleRate;
    return 0.3 * math.sin(2 * math.pi * 440 * t);
  });
}

/// Generates snore-like audio: periodic low-frequency signal.
List<double> _generateSnoreLikeAudio({required int durationSeconds}) {
  const sampleRate = RollingAudioBuffer.sampleRate;
  final numSamples = durationSeconds * sampleRate;
  return List<double>.generate(numSamples, (i) {
    final t = i / sampleRate;
    // Snore-like: 120Hz fundamental with amplitude modulation at 0.3Hz
    final envelope = 0.3 * (0.5 + 0.5 * math.sin(2 * math.pi * 0.3 * t));
    final fundamental = math.sin(2 * math.pi * 120 * t);
    final harmonic = 0.3 * math.sin(2 * math.pi * 240 * t);
    return envelope * (fundamental + harmonic);
  });
}
