import 'package:equatable/equatable.dart';

/// Input data for a TFLite model inference.
///
/// Wraps preprocessed feature data in a format ready for model consumption.
class ModelInput extends Equatable {
  /// The preprocessed input tensor data.
  final List<List<double>> data;

  /// Shape of the input tensor [batch, features].
  final List<int> shape;

  /// Name/identifier for this input (for models with multiple inputs).
  final String name;

  /// The timestamp of the audio data this input was derived from.
  final DateTime? sourceTimestamp;

  const ModelInput({
    required this.data,
    required this.shape,
    this.name = 'input',
    this.sourceTimestamp,
  });

  /// Creates a single-sample input from a flat feature vector.
  factory ModelInput.fromFeatureVector(
    List<double> features, {
    String name = 'input',
    DateTime? sourceTimestamp,
  }) {
    return ModelInput(
      data: [features],
      shape: [1, features.length],
      name: name,
      sourceTimestamp: sourceTimestamp,
    );
  }

  /// Creates input from multiple feature windows (batch inference).
  factory ModelInput.fromFeatureWindows(
    List<List<double>> windows, {
    String name = 'input',
    DateTime? sourceTimestamp,
  }) {
    return ModelInput(
      data: windows,
      shape: [windows.length, windows.isNotEmpty ? windows.first.length : 0],
      name: name,
      sourceTimestamp: sourceTimestamp,
    );
  }

  /// Total number of elements in the input.
  int get elementCount => shape.reduce((a, b) => a * b);

  /// Flattened representation of the data.
  List<double> get flat => data.expand((row) => row).toList();

  @override
  List<Object?> get props => [data, shape, name, sourceTimestamp];
}
