import 'package:equatable/equatable.dart';

/// Represents a detected wake event during a sleep session.
class WakeEvent extends Equatable {
  final String id;
  final String sessionId;
  final DateTime timestamp;
  final Duration duration;
  final double confidence;
  final String? possibleCause; // noise, movement, breathing_event, unknown

  const WakeEvent({
    required this.id,
    required this.sessionId,
    required this.timestamp,
    required this.duration,
    required this.confidence,
    this.possibleCause,
  });

  @override
  List<Object?> get props => [
        id,
        sessionId,
        timestamp,
        duration,
        confidence,
        possibleCause,
      ];
}
