import '../feature_extraction/audio_features.dart';
import 'model_input.dart';

/// Preprocessing pipeline for converting audio features to model input format.
///
/// Takes extracted AudioFeatures and transforms them into the tensor format
/// expected by TFLite models. Handles normalization, feature selection,
/// and batching.
class PreprocessingPipeline {
  /// Features to include in the model input (in order).
  final List<String> featureNames;

  /// Whether to normalize inputs to [0, 1] range.
  final bool normalize;

  /// Normalization parameters (min/max per feature).
  final Map<String, _NormalizationParams> _normParams;

  PreprocessingPipeline({
    List<String>? featureNames,
    this.normalize = true,
  })  : featureNames = featureNames ??
            const [
              'rms_energy',
              'peak_amplitude',
              'zero_crossing_rate',
              'spectral_centroid',
              'spectral_rolloff',
            ],
        _normParams = _defaultNormParams();

  /// Converts a single AudioFeatures instance to a feature vector.
  List<double> featuresToVector(AudioFeatures features) {
    final vector = <double>[];

    for (final name in featureNames) {
      final value = _getFeatureValue(features, name);
      if (normalize) {
        vector.add(_normalizeValue(name, value));
      } else {
        vector.add(value);
      }
    }

    return vector;
  }

  /// Converts a list of AudioFeatures to a ModelInput.
  ModelInput featuresToModelInput(
    List<AudioFeatures> featureWindows, {
    String inputName = 'input',
  }) {
    final vectors = featureWindows
        .map((f) => featuresToVector(f))
        .toList();

    return ModelInput.fromFeatureWindows(
      vectors,
      name: inputName,
      sourceTimestamp:
          featureWindows.isNotEmpty ? featureWindows.last.timestamp : null,
    );
  }

  /// Converts a single AudioFeatures to a ModelInput (batch size 1).
  ModelInput singleFeatureToModelInput(
    AudioFeatures features, {
    String inputName = 'input',
  }) {
    final vector = featuresToVector(features);
    return ModelInput.fromFeatureVector(
      vector,
      name: inputName,
      sourceTimestamp: features.timestamp,
    );
  }

  double _getFeatureValue(AudioFeatures features, String name) {
    switch (name) {
      case 'rms_energy':
        return features.rmsEnergy;
      case 'peak_amplitude':
        return features.peakAmplitude;
      case 'zero_crossing_rate':
        return features.zeroCrossingRate;
      case 'spectral_centroid':
        return features.spectralCentroid;
      case 'spectral_rolloff':
        return features.spectralRolloff;
      default:
        // Check band energies
        if (features.bandEnergy.containsKey(name)) {
          return features.bandEnergy[name]!;
        }
        return 0.0;
    }
  }

  double _normalizeValue(String name, double value) {
    final params = _normParams[name];
    if (params == null) return value.clamp(0.0, 1.0);
    if (params.max == params.min) return 0.0;
    return ((value - params.min) / (params.max - params.min)).clamp(0.0, 1.0);
  }

  static Map<String, _NormalizationParams> _defaultNormParams() {
    return {
      'rms_energy': const _NormalizationParams(min: 0.0, max: 1.0),
      'peak_amplitude': const _NormalizationParams(min: 0.0, max: 1.0),
      'zero_crossing_rate': const _NormalizationParams(min: 0.0, max: 1.0),
      'spectral_centroid': const _NormalizationParams(min: 0.0, max: 8000.0),
      'spectral_rolloff': const _NormalizationParams(min: 0.0, max: 8000.0),
      'sub_bass': const _NormalizationParams(min: 0.0, max: 1.0),
      'bass': const _NormalizationParams(min: 0.0, max: 1.0),
      'low_mid': const _NormalizationParams(min: 0.0, max: 1.0),
      'mid': const _NormalizationParams(min: 0.0, max: 1.0),
      'high_mid': const _NormalizationParams(min: 0.0, max: 1.0),
      'high': const _NormalizationParams(min: 0.0, max: 1.0),
    };
  }
}

class _NormalizationParams {
  final double min;
  final double max;

  const _NormalizationParams({required this.min, required this.max});
}
