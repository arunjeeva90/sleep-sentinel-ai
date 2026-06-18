import '../../domain/entities/model_metadata.dart';
import '../tflite/tflite_model_wrapper.dart';
import '../tflite/model_input.dart';
import '../tflite/model_output.dart';
import 'mock_models.dart';

/// Registry for managing AI models, tracking versions, and providing access.
///
/// Handles:
/// - Model registration and deregistration
/// - Version tracking
/// - Loading/unloading models by type
/// - Providing mock models for testing
class ModelRegistry {
  /// Registered model metadata indexed by model ID.
  final Map<String, ModelMetadata> _models = {};

  /// Loaded model wrappers indexed by model ID.
  final Map<String, TFLiteModelWrapper> _loadedModels = {};

  /// Returns all registered models.
  List<ModelMetadata> get registeredModels => _models.values.toList();

  /// Returns all currently loaded models.
  List<String> get loadedModelIds => _loadedModels.keys.toList();

  /// Registers a new model in the registry.
  void registerModel(ModelMetadata metadata) {
    _models[metadata.id] = metadata;
  }

  /// Removes a model from the registry.
  void deregisterModel(String modelId) {
    _loadedModels[modelId]?.dispose();
    _loadedModels.remove(modelId);
    _models.remove(modelId);
  }

  /// Gets metadata for a specific model.
  ModelMetadata? getModelMetadata(String modelId) => _models[modelId];

  /// Gets models by type (e.g., 'snore_detection').
  List<ModelMetadata> getModelsByType(String modelType) {
    return _models.values
        .where((m) => m.modelType == modelType)
        .toList();
  }

  /// Gets the latest version of a model by type.
  ModelMetadata? getLatestModelByType(String modelType) {
    final models = getModelsByType(modelType);
    if (models.isEmpty) return null;
    models.sort((a, b) => b.version.compareTo(a.version));
    return models.first;
  }

  /// Loads a model by ID, making it ready for inference.
  Future<bool> loadModel(String modelId) async {
    final metadata = _models[modelId];
    if (metadata == null) return false;

    if (_loadedModels.containsKey(modelId)) return true;

    // Create wrapper with mock inference for testing
    final mockFn = MockModels.getMockForType(metadata.modelType);
    final wrapper = TFLiteModelWrapper(
      modelPath: metadata.filePath,
      version: metadata.version,
      labels: MockModels.getLabelsForType(metadata.modelType),
      mockInference: mockFn,
    );

    final loaded = await wrapper.loadModel();
    if (loaded) {
      _loadedModels[modelId] = wrapper;
    }
    return loaded;
  }

  /// Unloads a model by ID.
  Future<void> unloadModel(String modelId) async {
    await _loadedModels[modelId]?.unloadModel();
    _loadedModels.remove(modelId);
  }

  /// Runs inference on a loaded model.
  Future<ModelOutput> runInference(String modelId, ModelInput input) async {
    final wrapper = _loadedModels[modelId];
    if (wrapper == null) {
      return ModelOutput.error('Model $modelId is not loaded.');
    }
    return wrapper.runInference(input);
  }

  /// Checks if a specific model is loaded.
  bool isModelLoaded(String modelId) => _loadedModels.containsKey(modelId);

  /// Registers all default mock models for testing.
  void registerMockModels() {
    for (final metadata in MockModels.allMockMetadata()) {
      registerModel(metadata);
    }
  }

  /// Disposes all loaded models and clears the registry.
  Future<void> dispose() async {
    for (final wrapper in _loadedModels.values) {
      await wrapper.dispose();
    }
    _loadedModels.clear();
    _models.clear();
  }
}
