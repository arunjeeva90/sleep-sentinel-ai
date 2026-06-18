import '../feature_extraction/audio_features.dart';
import 'event_detector.dart';
import 'confidence_config.dart';

/// Result of silence/pause detection.
class SilencePauseDetectionResult implements DetectionResult {
  @override
  final bool detected;

  @override
  final double confidence;

  @override
  String get eventType => 'silence_pause';

  /// Duration of the detected silence period.
  final Duration silenceDuration;

  /// Whether the silence duration is abnormally long.
  final bool isAbnormalLength;

  const SilencePauseDetectionResult({
    required this.detected,
    required this.confidence,
    this.silenceDuration = Duration.zero,
    this.isAbnormalLength = false,
  });
}

/// Detects abnormal silence gaps that may indicate breathing pauses.
///
/// Normal breathing produces low-level sound; extended silence may indicate:
/// - Breathing pause (apnea-like event)
/// - Airway obstruction
///
/// Outputs a SuspectedBreathingDisturbance event with confidence 0.0-1.0.
///
/// Note: This is a screening indicator only, not a medical diagnosis.
class SilencePauseDetector implements EventDetector {
  @override
  String get name => 'Silence/Pause Detector';

  @override
  String get eventType => 'silence_pause';

  double _confidenceThreshold;
  final ConfidenceConfig _config;
  int _falsePositiveCount = 0;
  int _truePositiveCount = 0;

  /// RMS threshold below which audio is considered "silent".
  static const double silenceRmsThreshold = 0.01;

  /// Minimum consecutive silent windows to flag (approximately 5 seconds).
  static const int minSilentWindowsForFlag = 10;

  /// Normal breathing pause window count (about 2-3 seconds).
  static const int normalPauseWindows = 6;

  SilencePauseDetector({ConfidenceConfig? config})
      : _config = config ?? ConfidenceConfig(),
        _confidenceThreshold =
            (config ?? ConfidenceConfig()).silencePauseThreshold;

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
  SilencePauseDetectionResult process(List<AudioFeatures> featureWindows) {
    if (featureWindows.isEmpty) {
      return const SilencePauseDetectionResult(
          detected: false, confidence: 0.0);
    }

    // Count consecutive silent windows at the end of the sequence
    int consecutiveSilent = 0;
    for (int i = featureWindows.length - 1; i >= 0; i--) {
      if (featureWindows[i].rmsEnergy < silenceRmsThreshold) {
        consecutiveSilent++;
      } else {
        break;
      }
    }

    // Count total silent windows for pattern analysis (used for context)
    final totalSilentRatio = featureWindows.isEmpty
        ? 0.0
        : featureWindows
                .where((w) => w.rmsEnergy < silenceRmsThreshold)
                .length /
            featureWindows.length;

    // Calculate confidence based on silence duration
    double confidence = 0.0;
    bool isAbnormal = false;

    if (consecutiveSilent >= minSilentWindowsForFlag) {
      // Long silence - high confidence it's abnormal
      confidence = (consecutiveSilent / (minSilentWindowsForFlag * 2))
          .clamp(0.5, 1.0);
      isAbnormal = true;
    } else if (consecutiveSilent >= normalPauseWindows) {
      // Moderate silence - could be a pause
      confidence =
          (consecutiveSilent / minSilentWindowsForFlag).clamp(0.3, 0.7);
      isAbnormal = consecutiveSilent > normalPauseWindows + 2;
    }

    // Boost confidence if overall silence ratio is high
    if (totalSilentRatio > 0.7 && confidence > 0) {
      confidence = (confidence + 0.1).clamp(0.0, 1.0);
    }

    final detected = confidence >= _confidenceThreshold;
    // Each window is 500ms (hop size)
    final silenceDuration = Duration(milliseconds: consecutiveSilent * 500);

    return SilencePauseDetectionResult(
      detected: detected,
      confidence: confidence,
      silenceDuration: silenceDuration,
      isAbnormalLength: isAbnormal,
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
}
