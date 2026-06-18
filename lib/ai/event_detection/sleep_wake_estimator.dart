import '../feature_extraction/audio_features.dart';
import 'event_detector.dart';

/// Estimated sleep/wake state.
enum SleepWakeState {
  /// User appears to be asleep (low activity).
  asleep,

  /// User appears to be awake (sustained activity).
  awake,

  /// Transitioning between states (uncertain).
  transitioning,

  /// Not enough data to determine state.
  unknown,
}

/// Result of sleep/wake state estimation.
class SleepWakeEstimationResult implements DetectionResult {
  @override
  final bool detected;

  @override
  final double confidence;

  @override
  String get eventType => 'sleep_wake';

  /// Estimated current state.
  final SleepWakeState state;

  /// How long the user has been in the current state.
  final Duration stateDuration;

  const SleepWakeEstimationResult({
    required this.detected,
    required this.confidence,
    required this.state,
    this.stateDuration = Duration.zero,
  });
}

/// Estimates sleep/wake state from audio activity patterns.
///
/// Uses audio energy levels and activity patterns to determine
/// whether the user is likely asleep or awake. This is not a
/// polysomnography replacement but provides useful context for
/// other detectors and session management.
///
/// Indicators of wakefulness:
/// - Sustained moderate-to-high audio energy
/// - Irregular patterns (talking, moving)
/// - High zero crossing rate (rustling)
///
/// Indicators of sleep:
/// - Low, consistent energy levels
/// - Periodic patterns (breathing)
/// - Minimal movement artifacts
class SleepWakeEstimator implements EventDetector {
  @override
  String get name => 'Sleep/Wake Estimator';

  @override
  String get eventType => 'sleep_wake';

  double _confidenceThreshold = 0.6;

  /// Current estimated state.
  SleepWakeState _currentState = SleepWakeState.unknown;

  /// Timestamp when current state was entered.
  DateTime? _stateEnteredAt;

  /// History of activity levels for trend analysis.
  final List<double> _activityHistory = [];

  /// Maximum activity history entries to keep.
  static const int maxHistoryLength = 120; // 60 seconds at 0.5s hop

  /// Activity threshold below which user is considered sleeping.
  static const double sleepActivityThreshold = 0.03;

  /// Activity threshold above which user is considered awake.
  static const double wakeActivityThreshold = 0.15;

  /// Minimum consecutive samples needed to confirm state change.
  static const int stateChangeConfirmation = 10;

  @override
  double get confidenceThreshold => _confidenceThreshold;

  @override
  set confidenceThreshold(double value) {
    _confidenceThreshold = value.clamp(0.3, 0.95);
  }

  /// Returns the current estimated state.
  SleepWakeState get currentState => _currentState;

  @override
  SleepWakeEstimationResult process(List<AudioFeatures> featureWindows) {
    if (featureWindows.isEmpty) {
      return const SleepWakeEstimationResult(
        detected: false,
        confidence: 0.0,
        state: SleepWakeState.unknown,
      );
    }

    // Update activity history
    for (final w in featureWindows) {
      _activityHistory.add(w.rmsEnergy);
      if (_activityHistory.length > maxHistoryLength) {
        _activityHistory.removeAt(0);
      }
    }

    // Compute current activity level
    final recentActivity = _computeRecentActivity();
    final previousState = _currentState;

    // Determine state
    if (_activityHistory.length < stateChangeConfirmation) {
      _currentState = SleepWakeState.unknown;
    } else if (recentActivity < sleepActivityThreshold) {
      if (_currentState != SleepWakeState.asleep) {
        if (_isStateChangeConfirmed(sleepActivityThreshold, below: true)) {
          _currentState = SleepWakeState.asleep;
          _stateEnteredAt = featureWindows.last.timestamp;
        } else {
          _currentState = SleepWakeState.transitioning;
        }
      }
    } else if (recentActivity > wakeActivityThreshold) {
      if (_currentState != SleepWakeState.awake) {
        if (_isStateChangeConfirmed(wakeActivityThreshold, below: false)) {
          _currentState = SleepWakeState.awake;
          _stateEnteredAt = featureWindows.last.timestamp;
        } else {
          _currentState = SleepWakeState.transitioning;
        }
      }
    } else {
      // Between thresholds - maintain current or transition
      if (_currentState == SleepWakeState.unknown) {
        _currentState = SleepWakeState.transitioning;
      }
    }

    // Compute confidence
    double confidence;
    if (_currentState == SleepWakeState.asleep) {
      confidence = (1.0 - recentActivity / sleepActivityThreshold)
          .clamp(0.5, 1.0);
    } else if (_currentState == SleepWakeState.awake) {
      confidence = (recentActivity / wakeActivityThreshold)
          .clamp(0.5, 1.0);
    } else {
      confidence = 0.4;
    }

    // Detect state transitions (these are the "events" for this detector)
    final stateChanged = previousState != _currentState &&
        _currentState != SleepWakeState.transitioning &&
        _currentState != SleepWakeState.unknown;

    final stateDuration = _stateEnteredAt != null
        ? featureWindows.last.timestamp.difference(_stateEnteredAt!)
        : Duration.zero;

    return SleepWakeEstimationResult(
      detected: stateChanged,
      confidence: confidence,
      state: _currentState,
      stateDuration: stateDuration,
    );
  }

  @override
  void reset() {
    _currentState = SleepWakeState.unknown;
    _stateEnteredAt = null;
    _activityHistory.clear();
  }

  @override
  void recordFalsePositive() {
    // Sleep/wake estimation doesn't use threshold adjustment
    // as it's a continuous state estimator
  }

  @override
  void recordTruePositive() {
    // Sleep/wake estimation doesn't use threshold adjustment
  }

  /// Computes recent average activity level.
  double _computeRecentActivity() {
    if (_activityHistory.isEmpty) return 0.0;
    final recent = _activityHistory.length > stateChangeConfirmation
        ? _activityHistory.sublist(
            _activityHistory.length - stateChangeConfirmation)
        : _activityHistory;
    return recent.reduce((a, b) => a + b) / recent.length;
  }

  /// Checks if enough consecutive samples confirm a state change.
  bool _isStateChangeConfirmed(double threshold, {required bool below}) {
    if (_activityHistory.length < stateChangeConfirmation) return false;
    final recent = _activityHistory.sublist(
        _activityHistory.length - stateChangeConfirmation);
    if (below) {
      return recent.every((a) => a < threshold);
    } else {
      return recent.every((a) => a > threshold);
    }
  }
}
