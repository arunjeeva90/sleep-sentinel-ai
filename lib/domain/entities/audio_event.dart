import 'package:equatable/equatable.dart';

/// Base class for all audio-detected events during a sleep session.
class AudioEvent extends Equatable {
  final String id;
  final String sessionId;
  final DateTime timestamp;
  final Duration duration;
  final double confidence;
  final String eventType;
  final Map<String, dynamic>? metadata;

  const AudioEvent({
    required this.id,
    required this.sessionId,
    required this.timestamp,
    required this.duration,
    required this.confidence,
    required this.eventType,
    this.metadata,
  });

  @override
  List<Object?> get props => [
        id,
        sessionId,
        timestamp,
        duration,
        confidence,
        eventType,
        metadata,
      ];
}
