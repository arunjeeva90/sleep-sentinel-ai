import 'package:equatable/equatable.dart';

/// Output from a TFLite model inference.
///
/// Contains class probabilities and the inference result.
class ModelOutput extends Equatable {
  /// Raw output probabilities/scores from the model.
  final List<double> scores;

  /// Class labels corresponding to scores (if available).
  final List<String> labels;

  /// Index of the highest-scoring class.
  final int predictedClassIndex;

  /// Confidence of the predicted class (0.0 to 1.0).
  final double confidence;

  /// Time taken for the inference.
  final Duration inferenceTime;

  /// Whether inference was successful.
  final bool success;

  /// Error message if inference failed.
  final String? errorMessage;

  const ModelOutput({
    required this.scores,
    this.labels = const [],
    required this.predictedClassIndex,
    required this.confidence,
    required this.inferenceTime,
    this.success = true,
    this.errorMessage,
  });

  /// Creates an error output.
  factory ModelOutput.error(String message) => ModelOutput(
        scores: const [],
        predictedClassIndex: -1,
        confidence: 0.0,
        inferenceTime: Duration.zero,
        success: false,
        errorMessage: message,
      );

  /// The predicted class label (if labels are available).
  String? get predictedLabel =>
      labels.isNotEmpty && predictedClassIndex >= 0 &&
              predictedClassIndex < labels.length
          ? labels[predictedClassIndex]
          : null;

  /// Map of class labels to their scores.
  Map<String, double> get classScores {
    if (labels.isEmpty) return {};
    final result = <String, double>{};
    for (int i = 0; i < labels.length && i < scores.length; i++) {
      result[labels[i]] = scores[i];
    }
    return result;
  }

  @override
  List<Object?> get props => [
        scores,
        labels,
        predictedClassIndex,
        confidence,
        inferenceTime,
        success,
        errorMessage,
      ];
}
