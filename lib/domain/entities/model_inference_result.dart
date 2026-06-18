import 'package:equatable/equatable.dart';

/// Result of a model inference operation.
class ModelInferenceResult extends Equatable {
  final String modelId;
  final String modelVersion;
  final DateTime timestamp;
  final String eventType; // snore, breathing_disturbance, wake, movement, noise
  final double confidence;
  final bool exceedsThreshold;
  final Duration inferenceTime;
  final Map<String, double>? classScores;

  const ModelInferenceResult({
    required this.modelId,
    required this.modelVersion,
    required this.timestamp,
    required this.eventType,
    required this.confidence,
    required this.exceedsThreshold,
    required this.inferenceTime,
    this.classScores,
  });

  @override
  List<Object?> get props => [
        modelId,
        modelVersion,
        timestamp,
        eventType,
        confidence,
        exceedsThreshold,
        inferenceTime,
        classScores,
      ];
}
