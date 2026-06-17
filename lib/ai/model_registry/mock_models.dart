import 'dart:math' as math;

import '../../domain/entities/model_metadata.dart';
import '../tflite/model_input.dart';
import '../tflite/model_output.dart';

/// Provides mock models that return plausible results for testing
/// without requiring real trained TFLite models.
class MockModels {
  /// Creates mock model metadata for all supported model types.
  static List<ModelMetadata> allMockMetadata() {
    return [
      _snoreDetectionMetadata(),
      _breathingDisturbanceMetadata(),
      _sleepStageMetadata(),
    ];
  }

  /// Gets the mock inference function for a given model type.
  static ModelOutput Function(ModelInput)? getMockForType(String modelType) {
    switch (modelType) {
      case 'snore_detection':
        return _mockSnoreInference;
      case 'breathing_disturbance':
        return _mockBreathingDisturbanceInference;
      case 'sleep_stage':
        return _mockSleepStageInference;
      default:
        return null;
    }
  }

  /// Gets the class labels for a given model type.
  static List<String> getLabelsForType(String modelType) {
    switch (modelType) {
      case 'snore_detection':
        return ['no_snore', 'mild_snore', 'moderate_snore', 'heavy_snore'];
      case 'breathing_disturbance':
        return ['normal', 'pause', 'gasp', 'choke'];
      case 'sleep_stage':
        return ['awake', 'light_sleep', 'deep_sleep', 'rem'];
      default:
        return [];
    }
  }

  static ModelMetadata _snoreDetectionMetadata() {
    return ModelMetadata(
      id: 'mock_snore_v1',
      name: 'Snore Detection Model',
      version: '1.0.0',
      modelType: 'snore_detection',
      filePath: 'assets/models/snore_detection_v1.tflite',
      fileSizeBytes: 2048000,
      confidenceThreshold: 0.6,
      createdAt: DateTime(2024, 1, 1),
      description: 'Mock snore detection model for testing.',
      performanceMetrics: {
        'accuracy': 0.89,
        'precision': 0.85,
        'recall': 0.91,
        'f1_score': 0.88,
      },
    );
  }

  static ModelMetadata _breathingDisturbanceMetadata() {
    return ModelMetadata(
      id: 'mock_breathing_v1',
      name: 'Breathing Disturbance Model',
      version: '1.0.0',
      modelType: 'breathing_disturbance',
      filePath: 'assets/models/breathing_disturbance_v1.tflite',
      fileSizeBytes: 3072000,
      confidenceThreshold: 0.7,
      createdAt: DateTime(2024, 1, 1),
      description: 'Mock breathing disturbance model for testing.',
      performanceMetrics: {
        'accuracy': 0.92,
        'precision': 0.88,
        'recall': 0.87,
        'f1_score': 0.87,
      },
    );
  }

  static ModelMetadata _sleepStageMetadata() {
    return ModelMetadata(
      id: 'mock_sleep_stage_v1',
      name: 'Sleep Stage Classification Model',
      version: '1.0.0',
      modelType: 'sleep_stage',
      filePath: 'assets/models/sleep_stage_v1.tflite',
      fileSizeBytes: 4096000,
      confidenceThreshold: 0.5,
      createdAt: DateTime(2024, 1, 1),
      description: 'Mock sleep stage classification model for testing.',
      performanceMetrics: {
        'accuracy': 0.78,
        'precision': 0.75,
        'recall': 0.76,
        'f1_score': 0.75,
      },
    );
  }

  /// Mock snore detection: generates plausible snore detection results.
  static ModelOutput _mockSnoreInference(ModelInput input) {
    final random = math.Random(input.data.hashCode);

    // Generate scores based on input characteristics
    final flatInput = input.flat;
    final inputEnergy = flatInput.isNotEmpty
        ? flatInput.reduce((a, b) => a + b) / flatInput.length
        : 0.0;

    // Higher energy input = more likely to be snoring
    final snoreProb = (inputEnergy * 0.8 + random.nextDouble() * 0.2)
        .clamp(0.0, 1.0);
    final scores = [
      1.0 - snoreProb, // no_snore
      snoreProb * 0.3, // mild
      snoreProb * 0.4, // moderate
      snoreProb * 0.3, // heavy
    ];

    // Normalize
    final sum = scores.reduce((a, b) => a + b);
    final normalized = scores.map((s) => s / sum).toList();

    int maxIdx = 0;
    for (int i = 1; i < normalized.length; i++) {
      if (normalized[i] > normalized[maxIdx]) maxIdx = i;
    }

    return ModelOutput(
      scores: normalized,
      labels: getLabelsForType('snore_detection'),
      predictedClassIndex: maxIdx,
      confidence: normalized[maxIdx],
      inferenceTime: const Duration(milliseconds: 15),
    );
  }

  /// Mock breathing disturbance detection.
  static ModelOutput _mockBreathingDisturbanceInference(ModelInput input) {
    final random = math.Random(input.data.hashCode);

    final scores = [
      0.6 + random.nextDouble() * 0.2, // normal (most likely)
      random.nextDouble() * 0.15, // pause
      random.nextDouble() * 0.1, // gasp
      random.nextDouble() * 0.05, // choke
    ];

    final sum = scores.reduce((a, b) => a + b);
    final normalized = scores.map((s) => s / sum).toList();

    int maxIdx = 0;
    for (int i = 1; i < normalized.length; i++) {
      if (normalized[i] > normalized[maxIdx]) maxIdx = i;
    }

    return ModelOutput(
      scores: normalized,
      labels: getLabelsForType('breathing_disturbance'),
      predictedClassIndex: maxIdx,
      confidence: normalized[maxIdx],
      inferenceTime: const Duration(milliseconds: 20),
    );
  }

  /// Mock sleep stage classification.
  static ModelOutput _mockSleepStageInference(ModelInput input) {
    final random = math.Random(input.data.hashCode);

    final scores = [
      random.nextDouble() * 0.2, // awake
      random.nextDouble() * 0.4, // light_sleep
      random.nextDouble() * 0.3, // deep_sleep
      random.nextDouble() * 0.2, // rem
    ];

    final sum = scores.reduce((a, b) => a + b);
    final normalized = scores.map((s) => s / sum).toList();

    int maxIdx = 0;
    for (int i = 1; i < normalized.length; i++) {
      if (normalized[i] > normalized[maxIdx]) maxIdx = i;
    }

    return ModelOutput(
      scores: normalized,
      labels: getLabelsForType('sleep_stage'),
      predictedClassIndex: maxIdx,
      confidence: normalized[maxIdx],
      inferenceTime: const Duration(milliseconds: 25),
    );
  }
}
