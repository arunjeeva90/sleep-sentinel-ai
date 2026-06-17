import 'package:equatable/equatable.dart';

/// Metadata for a TFLite AI model used for inference.
class ModelMetadata extends Equatable {
  final String id;
  final String name;
  final String version;
  final String modelType; // snore_detection, breathing_disturbance, etc.
  final String filePath;
  final int fileSizeBytes;
  final double? confidenceThreshold;
  final DateTime createdAt;
  final DateTime? lastUsedAt;
  final String? description;
  final Map<String, dynamic>? performanceMetrics;

  const ModelMetadata({
    required this.id,
    required this.name,
    required this.version,
    required this.modelType,
    required this.filePath,
    required this.fileSizeBytes,
    this.confidenceThreshold,
    required this.createdAt,
    this.lastUsedAt,
    this.description,
    this.performanceMetrics,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        version,
        modelType,
        filePath,
        fileSizeBytes,
        confidenceThreshold,
        createdAt,
        lastUsedAt,
        description,
        performanceMetrics,
      ];
}
