import 'package:equatable/equatable.dart';

/// Metadata for an encrypted audio snippet stored on-device.
///
/// Snippets are opt-in, max 15 seconds, and stored encrypted locally.
class EventSnippetMetadata extends Equatable {
  final String id;
  final String eventId;
  final String eventType;
  final String filePath;
  final Duration duration;
  final int sampleRate;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isEncrypted;
  final int fileSizeBytes;

  const EventSnippetMetadata({
    required this.id,
    required this.eventId,
    required this.eventType,
    required this.filePath,
    required this.duration,
    this.sampleRate = 16000,
    required this.createdAt,
    this.expiresAt,
    this.isEncrypted = true,
    required this.fileSizeBytes,
  });

  @override
  List<Object?> get props => [
        id,
        eventId,
        eventType,
        filePath,
        duration,
        sampleRate,
        createdAt,
        expiresAt,
        isEncrypted,
        fileSizeBytes,
      ];
}
