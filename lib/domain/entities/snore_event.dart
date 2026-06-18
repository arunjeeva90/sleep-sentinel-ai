import 'package:equatable/equatable.dart';

/// Represents a detected snoring event during a sleep session.
class SnoreEvent extends Equatable {
  final String id;
  final String sessionId;
  final DateTime timestamp;
  final Duration duration;
  final double confidence;
  final double intensity; // 0.0 to 1.0
  final String? intensityLabel; // mild, moderate, heavy
  final double? frequencyHz;
  final String? snippetPath; // path to optional audio snippet (if enabled)

  const SnoreEvent({
    required this.id,
    required this.sessionId,
    required this.timestamp,
    required this.duration,
    required this.confidence,
    required this.intensity,
    this.intensityLabel,
    this.frequencyHz,
    this.snippetPath,
  });

  @override
  List<Object?> get props => [
        id,
        sessionId,
        timestamp,
        duration,
        confidence,
        intensity,
        intensityLabel,
        frequencyHz,
        snippetPath,
      ];
}
