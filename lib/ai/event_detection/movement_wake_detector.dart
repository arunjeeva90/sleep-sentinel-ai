import '../feature_extraction/audio_features.dart';
import 'event_detector.dart';
import 'confidence_config.dart';

/// Result of movement/wake detection.
class MovementWakeDetectionResult implements DetectionResult {
  @override
  final bool detected;

  @override
  final double confidence;

  @override
  String get eventType => 'movement_wake';

  /// Whether significant movement artifacts were detected.
  final bool movementDetected;

  /// Whether the user appears to be awake.
  final bool wakeIndicator;

  /// Possible cause of the wake event.
  final String? possibleCause;

  const MovementWakeDetectionResult({
    required this.detected,
    required this.confidence,
    this.movementDetected = false,
    this.wakeIndicator = false,
    this.possibleCause,
  });
}

/// Detects movement and wake events from audio artifacts.
///
/// Movement indicators in audio:
/// - Sudden broadband noise (rustling sounds)
/// - High zero crossing rate with moderate energy
/// - Irregular energy patterns (not periodic like snoring)
/// - Microphone handling artifacts
///
/// Outputs WakeEvent with confidence 0.0-1.0.
class MovementWakeDetector implements EventDetector {
  @override
  String get name => 'Movement/Wake Detector';

  @override
  String get eventType => 'movement_wake';

  double _confidenceThreshold;
  final ConfidenceConfig _config;
  int _falsePositiveCount = 0;
  int _truePositiveCount = 0;

  /// High ZCR threshold indicative of rustling/movement.
  static const double movementZcrThreshold = 0.4;

  /// Energy threshold for movement artifacts.
  static const double movementEnergyThreshold = 0.15;

  /// Minimum windows of activity to indicate wakefulness.
  static const int minWakeActivityWindows = 6;

  MovementWakeDetector({ConfidenceConfig? config})
      : _config = config ?? ConfidenceConfig(),
        _confidenceThreshold =
            (config ?? ConfidenceConfig()).movementWakeThreshold;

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
  MovementWakeDetectionResult process(List<AudioFeatures> featureWindows) {
    if (featureWindows.isEmpty) {
      return const MovementWakeDetectionResult(
          detected: false, confidence: 0.0);
    }

    final movementScore = _detectMovementArtifacts(featureWindows);
    final wakeScore = _detectWakePatterns(featureWindows);
    final irregularityScore = _computeIrregularity(featureWindows);

    // Combine scores
    final confidence = (movementScore * 0.4 +
            wakeScore * 0.3 +
            irregularityScore * 0.3)
        .clamp(0.0, 1.0);

    final detected = confidence >= _confidenceThreshold;
    final isMovement = movementScore > 0.5;
    final isWake = wakeScore > 0.5;

    String? cause;
    if (isMovement && isWake) {
      cause = 'movement';
    } else if (isWake) {
      cause = 'noise';
    } else if (isMovement) {
      cause = 'movement';
    }

    return MovementWakeDetectionResult(
      detected: detected,
      confidence: confidence,
      movementDetected: isMovement,
      wakeIndicator: isWake,
      possibleCause: cause,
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

  /// Detects movement artifacts based on ZCR and energy patterns.
  double _detectMovementArtifacts(List<AudioFeatures> windows) {
    int movementWindows = 0;

    for (final w in windows) {
      // Movement typically has high ZCR and moderate-high energy
      if (w.zeroCrossingRate > movementZcrThreshold &&
          w.rmsEnergy > movementEnergyThreshold) {
        movementWindows++;
      }
    }

    return (movementWindows / windows.length).clamp(0.0, 1.0);
  }

  /// Detects wake patterns from sustained activity.
  double _detectWakePatterns(List<AudioFeatures> windows) {
    if (windows.length < minWakeActivityWindows) return 0.0;

    // If most recent windows show sustained activity, likely awake
    final recentWindows = windows.length >= minWakeActivityWindows
        ? windows.sublist(windows.length - minWakeActivityWindows)
        : windows;

    int recentActive = 0;
    for (final w in recentWindows) {
      if (w.rmsEnergy > 0.05) recentActive++;
    }

    return (recentActive / recentWindows.length).clamp(0.0, 1.0);
  }

  /// Computes irregularity score (non-periodic = more likely movement).
  double _computeIrregularity(List<AudioFeatures> windows) {
    if (windows.length < 3) return 0.0;

    // Compute variance in RMS energy - high variance = irregular
    final energies = windows.map((w) => w.rmsEnergy).toList();
    final mean = energies.reduce((a, b) => a + b) / energies.length;

    double variance = 0.0;
    for (final e in energies) {
      variance += (e - mean) * (e - mean);
    }
    variance /= energies.length;

    // Normalize: variance > 0.1 is considered highly irregular
    return (variance / 0.1).clamp(0.0, 1.0);
  }
}
