import 'package:equatable/equatable.dart';

/// Represents a suspected breathing disturbance detected during sleep.
///
/// Note: This is a screening indicator only, not a medical diagnosis.
/// Uses "suspected" language per medical safety guidelines.
class SuspectedBreathingDisturbance extends Equatable {
  final String id;
  final String sessionId;
  final DateTime timestamp;
  final Duration duration;
  final double confidence;
  final Duration? silenceDuration; // duration of detected silence/reduced breathing
  final double? preEventIntensity;
  final double? postEventIntensity;
  final String? severityEstimate; // mild, moderate, significant
  final String? snippetPath;

  const SuspectedBreathingDisturbance({
    required this.id,
    required this.sessionId,
    required this.timestamp,
    required this.duration,
    required this.confidence,
    this.silenceDuration,
    this.preEventIntensity,
    this.postEventIntensity,
    this.severityEstimate,
    this.snippetPath,
  });

  @override
  List<Object?> get props => [
        id,
        sessionId,
        timestamp,
        duration,
        confidence,
        silenceDuration,
        preEventIntensity,
        postEventIntensity,
        severityEstimate,
        snippetPath,
      ];
}
