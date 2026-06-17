import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/domain/entities/entities.dart';

void main() {
  group('Domain Entities', () {
    group('AppSettings', () {
      test('defaults have snippets disabled', () {
        const settings = AppSettings();
        expect(settings.snippetsEnabled, isFalse);
      });

      test('default max snippet duration is 15 seconds', () {
        const settings = AppSettings();
        expect(settings.maxSnippetDurationSeconds, equals(15));
      });

      test('defaults have correct monitoring sensitivity', () {
        const settings = AppSettings();
        expect(settings.monitoringSensitivity, equals('medium'));
      });

      test('copyWith preserves unchanged values', () {
        const original = AppSettings(isDarkMode: true, demoMode: true);
        final modified = original.copyWith(isDarkMode: false);

        expect(modified.isDarkMode, isFalse);
        expect(modified.demoMode, isTrue); // unchanged
      });

      test('static defaults match constructor defaults', () {
        expect(AppSettings.defaults.snippetsEnabled, isFalse);
        expect(AppSettings.defaults.maxSnippetDurationSeconds, equals(15));
        expect(AppSettings.defaults.monitoringSensitivity, equals('medium'));
      });
    });

    group('SleepSession', () {
      test('creates with required fields', () {
        final session = SleepSession(
          id: 'test_1',
          startTime: DateTime(2024, 1, 15, 22, 30),
          createdAt: DateTime(2024, 1, 15, 22, 30),
        );

        expect(session.id, equals('test_1'));
        expect(session.snoreEventCount, equals(0));
        expect(session.isActive, isFalse);
      });

      test('equatable works correctly', () {
        final session1 = SleepSession(
          id: 'test_1',
          startTime: DateTime(2024, 1, 15, 22, 30),
          createdAt: DateTime(2024, 1, 15, 22, 30),
        );
        final session2 = SleepSession(
          id: 'test_1',
          startTime: DateTime(2024, 1, 15, 22, 30),
          createdAt: DateTime(2024, 1, 15, 22, 30),
        );

        expect(session1, equals(session2));
      });
    });

    group('SnoreEvent', () {
      test('creates with required fields', () {
        final event = SnoreEvent(
          id: 'snore_1',
          sessionId: 'session_1',
          timestamp: DateTime(2024, 1, 15, 23, 30),
          duration: const Duration(seconds: 10),
          confidence: 0.85,
          intensity: 0.6,
        );

        expect(event.confidence, equals(0.85));
        expect(event.intensity, equals(0.6));
        expect(event.intensityLabel, isNull);
      });

      test('supports optional fields', () {
        final event = SnoreEvent(
          id: 'snore_1',
          sessionId: 'session_1',
          timestamp: DateTime(2024, 1, 15, 23, 30),
          duration: const Duration(seconds: 10),
          confidence: 0.85,
          intensity: 0.6,
          intensityLabel: 'moderate',
          frequencyHz: 150.0,
        );

        expect(event.intensityLabel, equals('moderate'));
        expect(event.frequencyHz, equals(150.0));
      });
    });

    group('EventSnippetMetadata', () {
      test('creates with correct fields', () {
        final meta = EventSnippetMetadata(
          id: 'snippet_1',
          eventId: 'event_1',
          eventType: 'snore',
          filePath: 'snippets/snippet_1.enc',
          duration: const Duration(seconds: 10),
          createdAt: DateTime(2024, 1, 15, 23, 30),
          fileSizeBytes: 32000,
        );

        expect(meta.isEncrypted, isTrue);
        expect(meta.sampleRate, equals(16000));
        expect(meta.duration.inSeconds, equals(10));
      });
    });

    group('NightlySleepReport', () {
      test('creates with all fields', () {
        final report = NightlySleepReport(
          id: 'report_1',
          sessionId: 'session_1',
          generatedAt: DateTime(2024, 1, 16, 6, 0),
          totalSleepTime: const Duration(hours: 7),
          timeInBed: const Duration(hours: 8),
          sleepEfficiency: 0.875,
          totalSnoreEvents: 15,
          totalSnoreDuration: const Duration(minutes: 20),
          totalBreathingDisturbances: 3,
          totalWakeEvents: 2,
          totalMovementEvents: 5,
          overallQualityScore: 0.7,
          riskScore: 0.4,
          riskLevel: 'moderate',
          recommendations: const ['See a doctor'],
        );

        expect(report.sleepEfficiency, equals(0.875));
        expect(report.riskLevel, equals('moderate'));
        expect(report.recommendations, hasLength(1));
      });
    });
  });
}
