import 'dart:math' as math;

import 'model_input.dart';
import 'model_output.dart';

/// Wrapper for loading and running TFLite models on-device.
///
/// In production, this would use the tflite_flutter package to load
/// actual .tflite model files. For now, it provides the interface
/// and supports mock models for testing.
class TFLiteModelWrapper {
  /// Path to the model file.
  final String modelPath;

  /// Model version string.
  final String version;

  /// Class labels the model can predict.
  final List<String> labels;

  /// Whether the model is currently loaded.
  bool _isLoaded = false;

  /// Mock model function for testing without real .tflite files.
  final ModelOutput Function(ModelInput)? _mockInference;

  TFLiteModelWrapper({
    required this.modelPath,
    required this.version,
    this.labels = const [],
    ModelOutput Function(ModelInput)? mockInference,
  }) : _mockInference = mockInference;

  /// Whether the model is loaded and ready for inference.
  bool get isLoaded => _isLoaded;

  /// Loads the model into memory.
  ///
  /// In production, this loads the .tflite file using the interpreter.
  /// For testing with mock models, this just marks the model as ready.
  Future<bool> loadModel() async {
    try {
      // In production: load the TFLite interpreter
      // For now, mark as loaded (works with mock models)
      _isLoaded = true;
      return true;
    } catch (e) {
      _isLoaded = false;
      return false;
    }
  }

  /// Runs inference on the provided input.
  ///
  /// Returns a ModelOutput with predictions and confidence scores.
  /// Each output includes a confidence value between 0.0 and 1.0.
  Future<ModelOutput> runInference(ModelInput input) async {
    if (!_isLoaded) {
      return ModelOutput.error('Model not loaded. Call loadModel() first.');
    }

    final stopwatch = Stopwatch()..start();

    try {
      // Use mock inference if provided (for testing)
      if (_mockInference != null) {
        final result = _mockInference(input);
        stopwatch.stop();
        return ModelOutput(
          scores: result.scores,
          labels: labels.isNotEmpty ? labels : result.labels,
          predictedClassIndex: result.predictedClassIndex,
          confidence: result.confidence,
          inferenceTime: stopwatch.elapsed,
          success: true,
        );
      }

      // Default mock behavior: generate plausible random results
      stopwatch.stop();
      return _generateMockOutput(stopwatch.elapsed);
    } catch (e) {
      stopwatch.stop();
      return ModelOutput.error('Inference failed: $e');
    }
  }

  /// Unloads the model from memory.
  Future<void> unloadModel() async {
    _isLoaded = false;
  }

  /// Generates mock output for testing purposes.
  ModelOutput _generateMockOutput(Duration inferenceTime) {
    final random = math.Random();
    final numClasses = labels.isNotEmpty ? labels.length : 3;
    final scores = List.generate(numClasses, (_) => random.nextDouble());

    // Normalize to sum to 1 (softmax-like)
    final sum = scores.reduce((a, b) => a + b);
    final normalized = scores.map((s) => s / sum).toList();

    int maxIndex = 0;
    for (int i = 1; i < normalized.length; i++) {
      if (normalized[i] > normalized[maxIndex]) maxIndex = i;
    }

    return ModelOutput(
      scores: normalized,
      labels: labels,
      predictedClassIndex: maxIndex,
      confidence: normalized[maxIndex],
      inferenceTime: inferenceTime,
      success: true,
    );
  }

  /// Disposes of resources.
  Future<void> dispose() async {
    await unloadModel();
  }
}
