import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/services/encryption/encrypted_snippet_storage.dart';

void main() {
  group('EncryptedSnippetStorage', () {
    late EncryptedSnippetStorage storage;

    setUp(() {
      storage = EncryptedSnippetStorage();
    });

    group('disabled by default', () {
      test('isEnabled is false by default', () {
        expect(storage.isEnabled, isFalse);
      });

      test('saveSnippet returns null when disabled', () async {
        final result = await storage.saveSnippet(
          eventId: 'event_1',
          eventType: 'snore',
          audioData: List<double>.filled(16000, 0.5),
          sampleRate: 16000,
        );

        expect(result, isNull);
      });

      test('loadSnippet returns null when disabled', () async {
        final result = await storage.loadSnippet('any_id');
        expect(result, isNull);
      });
    });

    group('max 15 second enforcement', () {
      setUp(() {
        storage.enableWithUserConsent();
      });

      test('maxDurationSeconds is capped at 15', () {
        expect(storage.maxDurationSeconds, lessThanOrEqualTo(15));
      });

      test('trims audio data exceeding 15 seconds', () async {
        // 20 seconds of audio at 16kHz = 320,000 samples
        final longAudio = List<double>.filled(320000, 0.5);

        final result = await storage.saveSnippet(
          eventId: 'event_1',
          eventType: 'snore',
          audioData: longAudio,
          sampleRate: 16000,
        );

        expect(result, isNotNull);
        // Duration should be at most 15 seconds
        expect(result!.duration.inSeconds, lessThanOrEqualTo(15));
      });

      test('saves audio within 15 second limit correctly', () async {
        // 10 seconds of audio
        final audio = List<double>.filled(160000, 0.5);

        final result = await storage.saveSnippet(
          eventId: 'event_1',
          eventType: 'snore',
          audioData: audio,
          sampleRate: 16000,
        );

        expect(result, isNotNull);
        expect(result!.duration.inSeconds, equals(10));
      });

      test('custom config cannot exceed 15 seconds max', () {
        final customStorage = EncryptedSnippetStorage(
          config: const SnippetStorageConfig(
            maxSnippetDurationSeconds: 30, // attempts 30
            enabled: true,
          ),
        );

        // Should be clamped to 15
        expect(customStorage.maxDurationSeconds, equals(15));
      });
    });

    group('user consent flow', () {
      test('can be enabled with user consent', () {
        expect(storage.isEnabled, isFalse);
        storage.enableWithUserConsent();
        expect(storage.isEnabled, isTrue);
      });

      test('can be disabled after enabling', () {
        storage.enableWithUserConsent();
        expect(storage.isEnabled, isTrue);
        storage.disable();
        expect(storage.isEnabled, isFalse);
      });

      test('saving works after enabling', () async {
        storage.enableWithUserConsent();

        final result = await storage.saveSnippet(
          eventId: 'event_1',
          eventType: 'snore',
          audioData: List<double>.filled(16000, 0.5),
          sampleRate: 16000,
        );

        expect(result, isNotNull);
        expect(result!.isEncrypted, isTrue);
      });
    });

    group('snippet management', () {
      setUp(() {
        storage.enableWithUserConsent();
      });

      test('stores snippet metadata', () async {
        await storage.saveSnippet(
          eventId: 'event_1',
          eventType: 'snore',
          audioData: List<double>.filled(16000, 0.5),
          sampleRate: 16000,
        );

        expect(storage.snippets, hasLength(1));
        expect(storage.snippets.first.eventType, equals('snore'));
      });

      test('getSnippetForEvent finds correct snippet', () async {
        await storage.saveSnippet(
          eventId: 'event_1',
          eventType: 'snore',
          audioData: List<double>.filled(16000, 0.5),
          sampleRate: 16000,
        );

        final found = storage.getSnippetForEvent('event_1');
        expect(found, isNotNull);
        expect(found!.eventId, equals('event_1'));
      });

      test('deleteSnippet removes snippet', () async {
        final result = await storage.saveSnippet(
          eventId: 'event_1',
          eventType: 'snore',
          audioData: List<double>.filled(16000, 0.5),
          sampleRate: 16000,
        );

        final deleted = await storage.deleteSnippet(result!.id);
        expect(deleted, isTrue);
        expect(storage.snippets, isEmpty);
      });

      test('deleteAllSnippets clears everything', () async {
        await storage.saveSnippet(
          eventId: 'event_1',
          eventType: 'snore',
          audioData: List<double>.filled(16000, 0.5),
          sampleRate: 16000,
        );
        await storage.saveSnippet(
          eventId: 'event_2',
          eventType: 'gasp',
          audioData: List<double>.filled(16000, 0.5),
          sampleRate: 16000,
        );

        await storage.deleteAllSnippets();
        expect(storage.snippets, isEmpty);
      });
    });
  });
}
