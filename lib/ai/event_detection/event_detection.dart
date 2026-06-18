/// Event detection module for sleep monitoring.
///
/// Contains all 6 event detectors:
/// - SnoreEventDetector
/// - GaspChokeEventDetector
/// - SilencePauseDetector
/// - MovementWakeDetector
/// - BreathingDisturbancePatternDetector
/// - SleepWakeEstimator
library;

export 'event_detector.dart';
export 'snore_event_detector.dart';
export 'gasp_choke_event_detector.dart';
export 'silence_pause_detector.dart';
export 'movement_wake_detector.dart';
export 'breathing_disturbance_pattern_detector.dart';
export 'sleep_wake_estimator.dart';
export 'confidence_config.dart';
