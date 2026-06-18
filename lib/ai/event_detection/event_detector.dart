import '../feature_extraction/audio_features.dart';

/// Base result from an event detector.
abstract class DetectionResult {
  /// Whether an event was detected.
  bool get detected;

  /// Confidence score from 0.0 to 1.0.
  double get confidence;

  /// Type of event detected.
  String get eventType;
}

/// Base interface for all event detectors.
///
/// Each detector processes AudioFeatures and outputs a detection result
/// with a confidence score between 0.0 and 1.0.
abstract class EventDetector {
  /// Human-readable name of this detector.
  String get name;

  /// Type of events this detector produces.
  String get eventType;

  /// Current confidence threshold for triggering an event.
  double get confidenceThreshold;

  /// Updates the confidence threshold.
  set confidenceThreshold(double value);

  /// Processes a sequence of audio feature windows and returns detection results.
  ///
  /// [featureWindows] - Recent audio feature windows to analyze
  /// Returns a detection result with confidence 0.0-1.0
  DetectionResult process(List<AudioFeatures> featureWindows);

  /// Resets the detector's internal state.
  void reset();

  /// Records that a detection was marked as a false positive by the user.
  /// This can be used to adjust thresholds over time.
  void recordFalsePositive();

  /// Records that a detection was confirmed as correct.
  void recordTruePositive();
}
