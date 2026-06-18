import '../feature_extraction/audio_features.dart';
import 'event_detector.dart';
import 'confidence_config.dart';

/// Result of snore event detection.
class SnoreDetectionResult implements DetectionResult {
  @override
  final bool detected;

  @override
  final double confidence;

  @override
  String get eventType => 'snore';

  /// Estimated intensity of snoring (0.0 to 1.0).
  final double intensity;

  /// Estimated duration of the snoring episode.
  final Duration estimatedDuration;

  /// Whether a periodic pattern was detected (characteristic of snoring).
  final bool periodicPatternDetected;

  const SnoreDetectionResult({
    required this.detected,
    required this.confidence,
    this.intensity = 0.0,
    this.estimatedDuration = Duration.zero,
    this.periodicPatternDetected = false,
  });
}

/// Detects snoring events based on periodic patterns in band energy
/// and spectral features.
///
/// Snoring characteristics:
/// - Periodic patterns in low-frequency band energy (60-500 Hz)
/// - Quasi-periodic signal with frequency around 0.2-0.5 Hz (breathing rate)
/// - Moderate RMS energy
/// - Specific spectral centroid range
///
/// Outputs confidence 0.0-1.0.
class SnoreEventDetector implements EventDetector {
  @override
  String get name => 'Snore Event Detector';

  @override
  String get eventType => 'snore';

  double _confidenceThreshold;
  final ConfidenceConfig _config;
  int _falsePositiveCount = 0;
  int _truePositiveCount = 0;

  /// Minimum number of windows to analyze for periodicity.
  static const int minWindowsForDetection = 4;

  /// Frequency band labels relevant to snoring.
  static const List<String> snoreBands = ['bass', 'low_mid'];

  /// RMS energy range typical for snoring.
  static const double minSnoreRms = 0.05;
  static const double maxSnoreRms = 0.8;

  SnoreEventDetector({ConfidenceConfig? config})
      : _config = config ?? ConfidenceConfig(),
        _confidenceThreshold = (config ?? ConfidenceConfig()).snoreThreshold;

  @override
  double get confidenceThreshold => _confidenceThreshold;

  @override
  set confidenceThreshold(double value) {
    _confidenceThreshold = value.clamp(
      _config.minimumThreshold,
      _config.maximumThreshold,
    );
  }

  @override
  SnoreDetectionResult process(List<AudioFeatures> featureWindows) {
    if (featureWindows.length < minWindowsForDetection) {
      return const SnoreDetectionResult(detected: false, confidence: 0.0);
    }

    // Analyze energy in snoring-relevant frequency bands
    final bandEnergies = _extractSnoreBandEnergies(featureWindows);
    final periodicityScore = _computePeriodicityScore(bandEnergies);
    final energyScore = _computeEnergyScore(featureWindows);
    final spectralScore = _computeSpectralScore(featureWindows);

    // Combine scores with weighting
    final confidence = (periodicityScore * 0.4 +
            energyScore * 0.3 +
            spectralScore * 0.3)
        .clamp(0.0, 1.0);

    final detected = confidence >= _confidenceThreshold;
    final intensity = energyScore.clamp(0.0, 1.0);

    return SnoreDetectionResult(
      detected: detected,
      confidence: confidence,
      intensity: intensity,
      periodicPatternDetected: periodicityScore > 0.5,
      estimatedDuration: Duration(
        milliseconds: featureWindows.length * 500,
      ),
    );
  }

  @override
  void reset() {
    _falsePositiveCount = 0;
    _truePositiveCount = 0;
  }

  @override
  void recordFalsePositive() {
    _falsePositiveCount++;
    _confidenceThreshold = _config.adjustThreshold(
      _confidenceThreshold,
      isFalsePositive: true,
    );
  }

  @override
  void recordTruePositive() {
    _truePositiveCount++;
    _confidenceThreshold = _config.adjustThreshold(
      _confidenceThreshold,
      isFalsePositive: false,
    );
  }

  /// Number of false positives recorded.
  int get falsePositiveCount => _falsePositiveCount;

  /// Number of true positives recorded.
  int get truePositiveCount => _truePositiveCount;

  /// Extracts energy values from snoring-relevant frequency bands.
  List<double> _extractSnoreBandEnergies(List<AudioFeatures> windows) {
    return windows.map((w) {
      double totalBandEnergy = 0.0;
      for (final band in snoreBands) {
        totalBandEnergy += w.bandEnergy[band] ?? 0.0;
      }
      return totalBandEnergy;
    }).toList();
  }

  /// Computes a periodicity score based on regularity of energy patterns.
  double _computePeriodicityScore(List<double> energies) {
    if (energies.length < minWindowsForDetection) return 0.0;

    // Look for quasi-periodic patterns by computing autocorrelation
    // at lag values corresponding to typical breathing rates
    double maxCorrelation = 0.0;
    final mean = energies.reduce((a, b) => a + b) / energies.length;

    for (int lag = 2; lag < energies.length ~/ 2; lag++) {
      double correlation = 0.0;
      double norm = 0.0;
      int count = 0;

      for (int i = 0; i < energies.length - lag; i++) {
        correlation += (energies[i] - mean) * (energies[i + lag] - mean);
        norm += (energies[i] - mean) * (energies[i] - mean);
        count++;
      }

      if (norm > 0 && count > 0) {
        final normalizedCorr = (correlation / norm).clamp(0.0, 1.0);
        if (normalizedCorr > maxCorrelation) {
          maxCorrelation = normalizedCorr;
        }
      }
    }

    return maxCorrelation;
  }

  /// Computes an energy-based score for snoring likelihood.
  double _computeEnergyScore(List<AudioFeatures> windows) {
    int withinRange = 0;
    for (final w in windows) {
      if (w.rmsEnergy >= minSnoreRms && w.rmsEnergy <= maxSnoreRms) {
        withinRange++;
      }
    }
    return withinRange / windows.length;
  }

  /// Computes a spectral feature score for snoring likelihood.
  double _computeSpectralScore(List<AudioFeatures> windows) {
    // Snoring typically has spectral centroid in 100-1000 Hz range
    int matchingWindows = 0;
    for (final w in windows) {
      if (w.spectralCentroid >= 100 && w.spectralCentroid <= 1000) {
        matchingWindows++;
      }
    }
    return matchingWindows / windows.length;
  }
}
