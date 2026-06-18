import 'package:equatable/equatable.dart';

/// Represents a detected movement event during a sleep session.
class MovementEvent extends Equatable {
  final String id;
  final String sessionId;
  final DateTime timestamp;
  final Duration duration;
  final double intensity; // 0.0 to 1.0
  final String? movementType; // toss_and_turn, position_change, brief

  const MovementEvent({
    required this.id,
    required this.sessionId,
    required this.timestamp,
    required this.duration,
    required this.intensity,
    this.movementType,
  });

  @override
  List<Object?> get props => [
        id,
        sessionId,
        timestamp,
        duration,
        intensity,
        movementType,
      ];
}
