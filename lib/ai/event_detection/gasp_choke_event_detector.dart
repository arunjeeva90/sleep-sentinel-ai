import '../feature_extraction/audio_features.dart';
import 'event_detector.dart';
import 'confidence_config.dart';

/// Result of gasp/choke event detection.
class GaspChokeDetectionResult implements DetectionResult {
  @override
  final bool detected;

  @override
  final double confidence;

  @override
  String get eventType => 'gasp_choke';

  /// Whether a sudden energy spike was detected.
  final bool suddenEnergySpike;

  /// The spectral signature match score.
  final double spectralMatchScore;

  /// Whether this was preceded by a silence period.
  final bool precededBySilence;

  const GaspChokeDetectionResult({
    required this.detected,
    required this.confidence,
    this.suddenEnergySpike = false,
    this.spectralMatchScore = 0.0,
    this.precededBySilence = false,
  });
}

/// Detects gasp and choke events that may indicate breathing disturbances.
///
/// Gasp/choke characteristics:
/// - Sudden high-energy burst following a period of silence or low energy
/// - Broad spectral content (high spectral centroid)
/// - Short duration (< 2 seconds)
/// - Often follows a breathing pause
///
/// Outputs a SuspectedBreathingDisturbance event with confidence 0.0-1.0.
class GaspChokeEventDetector implements EventDetector {
  @override
  String get name => 'Gasp/Choke Event Detector';

  @override
  String get eventType => 'gasp_choke';

  double _confidenceThreshold;
  final ConfidenceConfig _config;
  int _falsePositiveCount = 0;
  int _truePositiveCount = 0;

  /// Minimum number of windows needed for detection.
  static const int minWindowsForDetection = 3;

  /// Energy ratio threshold for detecting a sudden spike.
  static const double energySpikeRatio = 3.0;

  /// RMS threshold for "silence" before a gasp.
  static const double silenceRmsThreshold = 0.02;

  GaspChokeEventDetector({ConfidenceConfig? config})
      : _config = config ?? ConfidenceConfig(),
        _confidenceThreshold =
            (config ?? ConfidenceConfig()).gaspChokeThreshold;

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
  GaspChokeDetectionResult process(List<AudioFeatures> featureWindows) {
    if (featureWindows.length < minWindowsForDetection) {
      return const GaspChokeDetectionResult(detected: false, confidence: 0.0);
    }

    // Look for sudden energy spike pattern
    final spikeScore = _detectEnergySpikePattern(featureWindows);
    final spectralScore = _computeSpectralSignature(featureWindows);
    final silencePrecedence = _detectPrecedingSilence(featureWindows);

    // Weight scores
    double confidence = (spikeScore * 0.4 +
            spectralScore * 0.3 +
            (silencePrecedence ? 0.3 : 0.0))
        .clamp(0.0, 1.0);

    final detected = confidence >= _confidenceThreshold;

    return GaspChokeDetectionResult(
      detected: detected,
      confidence: confidence,
      suddenEnergySpike: spikeScore > 0.5,
      spectralMatchScore: spectralScore,
      precededBySilence: silencePrecedence,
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

  /// Detects sudden energy spike patterns in the feature windows.
  double _detectEnergySpikePattern(List<AudioFeatures> windows) {
    double maxRatio = 0.0;

    for (int i = 1; i < windows.length; i++) {
      final prevEnergy = windows[i - 1].rmsEnergy;
      final currEnergy = windows[i].rmsEnergy;

      if (prevEnergy > 0) {
        final ratio = currEnergy / prevEnergy;
        if (ratio > maxRatio) maxRatio = ratio;
      } else if (currEnergy > 0.1) {
        // Transition from near-silence to sound
        maxRatio = energySpikeRatio;
      }
    }

    // Normalize: ratio of 3x or more = score of 1.0
    return (maxRatio / energySpikeRatio).clamp(0.0, 1.0);
  }

  /// Computes spectral signature match for gasp/choke events.
  double _computeSpectralSignature(List<AudioFeatures> windows) {
    // Gasps typically have broad spectral content (high centroid)
    // and high zero crossing rate
    final lastWindow = windows.last;
    double score = 0.0;

    // High spectral centroid indicates broad-band noise (gasp-like)
    if (lastWindow.spectralCentroid > 1000) {
      score += 0.5;
    }

    // High ZCR also indicates noisy, gasp-like sounds
    if (lastWindow.zeroCrossingRate > 0.3) {
      score += 0.5;
    }

    return score.clamp(0.0, 1.0);
  }

  /// Checks if the current window is preceded by silence.
  bool _detectPrecedingSilence(List<AudioFeatures> windows) {
    // Look at the windows before the last one for silence
    if (windows.length < 2) return false;

    final precedingWindows =
        windows.sublist(0, windows.length - 1);
    int silentCount = 0;

    for (final w in precedingWindows) {
      if (w.rmsEnergy < silenceRmsThreshold) {
        silentCount++;
      }
    }

    // If more than half of preceding windows are silent
    return silentCount > precedingWindows.length / 2;
  }
}
