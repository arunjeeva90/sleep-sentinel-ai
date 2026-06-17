/// Configuration for confidence thresholds across all detectors.
///
/// Each detector outputs a confidence value between 0.0 and 1.0.
/// Events are only triggered when confidence exceeds the configured threshold.
/// Thresholds can be adjusted based on user feedback (false positive marking).
class ConfidenceConfig {
  /// Default confidence threshold for snore detection.
  double snoreThreshold;

  /// Default confidence threshold for gasp/choke detection.
  double gaspChokeThreshold;

  /// Default confidence threshold for silence/pause detection.
  double silencePauseThreshold;

  /// Default confidence threshold for movement/wake detection.
  double movementWakeThreshold;

  /// Default confidence threshold for breathing pattern detection.
  double breathingPatternThreshold;

  /// Amount to adjust threshold after a false positive report.
  final double falsePositiveAdjustment;

  /// Amount to adjust threshold after a true positive confirmation.
  final double truePositiveAdjustment;

  /// Minimum allowed threshold value.
  final double minimumThreshold;

  /// Maximum allowed threshold value.
  final double maximumThreshold;

  ConfidenceConfig({
    this.snoreThreshold = 0.6,
    this.gaspChokeThreshold = 0.7,
    this.silencePauseThreshold = 0.65,
    this.movementWakeThreshold = 0.5,
    this.breathingPatternThreshold = 0.7,
    this.falsePositiveAdjustment = 0.05,
    this.truePositiveAdjustment = -0.02,
    this.minimumThreshold = 0.3,
    this.maximumThreshold = 0.95,
  });

  /// Adjusts a threshold value after feedback, keeping it within bounds.
  double adjustThreshold(double current, {required bool isFalsePositive}) {
    final adjustment =
        isFalsePositive ? falsePositiveAdjustment : truePositiveAdjustment;
    return (current + adjustment).clamp(minimumThreshold, maximumThreshold);
  }
}
