import '../feature_extraction/audio_features.dart';
import 'event_detector.dart';
import 'confidence_config.dart';
import 'silence_pause_detector.dart';
import 'gasp_choke_event_detector.dart';

/// Result of breathing disturbance pattern detection.
class BreathingPatternDetectionResult implements DetectionResult {
  @override
  final bool detected;

  @override
  final double confidence;

  @override
  String get eventType => 'breathing_pattern';

  /// Number of silence+gasp sequences detected.
  final int sequenceCount;

  /// Whether a cyclic pattern was identified.
  final bool cyclicPatternDetected;

  /// Elevated confidence from multiple correlated indicators.
  final bool confidenceElevated;

  const BreathingPatternDetectionResult({
    required this.detected,
    required this.confidence,
    this.sequenceCount = 0,
    this.cyclicPatternDetected = false,
    this.confidenceElevated = false,
  });
}

/// Meta-detector that looks for patterns of silence + gasp sequences.
///
/// This detector combines results from SilencePauseDetector and
/// GaspChokeEventDetector to identify repeating patterns that are
/// characteristic of obstructive breathing disturbances.
///
/// When multiple indicators align (silence followed by gasp/choke),
/// confidence is elevated compared to individual detectors.
///
/// Note: This is a screening tool only, not a diagnostic device.
class BreathingDisturbancePatternDetector implements EventDetector {
  @override
  String get name => 'Breathing Disturbance Pattern Detector';

  @override
  String get eventType => 'breathing_pattern';

  double _confidenceThreshold;
  final ConfidenceConfig _config;
  final SilencePauseDetector _silenceDetector;
  final GaspChokeEventDetector _gaspDetector;
  int _falsePositiveCount = 0;
  int _truePositiveCount = 0;

  /// History of recent detection results for pattern analysis.
  final List<_PatternEvent> _recentEvents = [];

  /// Maximum number of events to track for pattern analysis.
  static const int maxEventHistory = 20;

  /// Minimum sequences needed to identify a cyclic pattern.
  static const int minSequencesForPattern = 2;

  BreathingDisturbancePatternDetector({
    ConfidenceConfig? config,
    SilencePauseDetector? silenceDetector,
    GaspChokeEventDetector? gaspDetector,
  })  : _config = config ?? ConfidenceConfig(),
        _silenceDetector =
            silenceDetector ?? SilencePauseDetector(config: config),
        _gaspDetector =
            gaspDetector ?? GaspChokeEventDetector(config: config),
        _confidenceThreshold =
            (config ?? ConfidenceConfig()).breathingPatternThreshold;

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
  BreathingPatternDetectionResult process(List<AudioFeatures> featureWindows) {
    if (featureWindows.isEmpty) {
      return const BreathingPatternDetectionResult(
        detected: false,
        confidence: 0.0,
      );
    }

    // Run sub-detectors
    final silenceResult = _silenceDetector.process(featureWindows);
    final gaspResult = _gaspDetector.process(featureWindows);

    // Record events
    final now = featureWindows.last.timestamp;
    if (silenceResult.detected) {
      _addEvent(_PatternEvent(
        type: _EventType.silence,
        timestamp: now,
        confidence: silenceResult.confidence,
      ));
    }
    if (gaspResult.detected) {
      _addEvent(_PatternEvent(
        type: _EventType.gasp,
        timestamp: now,
        confidence: gaspResult.confidence,
      ));
    }

    // Analyze patterns
    final sequenceCount = _countSilenceGaspSequences();
    final isCyclic = _detectCyclicPattern();
    final patternConfidence = _computePatternConfidence(
      silenceResult,
      gaspResult,
      sequenceCount,
      isCyclic,
    );

    final detected = patternConfidence >= _confidenceThreshold;
    final elevated = sequenceCount >= minSequencesForPattern;

    return BreathingPatternDetectionResult(
      detected: detected,
      confidence: patternConfidence,
      sequenceCount: sequenceCount,
      cyclicPatternDetected: isCyclic,
      confidenceElevated: elevated,
    );
  }

  @override
  void reset() {
    _recentEvents.clear();
    _falsePositiveCount = 0;
    _truePositiveCount = 0;
    _silenceDetector.reset();
    _gaspDetector.reset();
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

  void _addEvent(_PatternEvent event) {
    _recentEvents.add(event);
    if (_recentEvents.length > maxEventHistory) {
      _recentEvents.removeAt(0);
    }
  }

  /// Counts silence -> gasp/choke sequences in recent history.
  int _countSilenceGaspSequences() {
    int sequences = 0;
    for (int i = 0; i < _recentEvents.length - 1; i++) {
      if (_recentEvents[i].type == _EventType.silence &&
          _recentEvents[i + 1].type == _EventType.gasp) {
        sequences++;
      }
    }
    return sequences;
  }

  /// Detects cyclic/regular patterns in event timing.
  bool _detectCyclicPattern() {
    if (_recentEvents.length < 4) return false;

    // Look for regular intervals between silence events
    final silenceEvents = _recentEvents
        .where((e) => e.type == _EventType.silence)
        .toList();

    if (silenceEvents.length < 3) return false;

    // Check if intervals are roughly consistent
    final intervals = <int>[];
    for (int i = 1; i < silenceEvents.length; i++) {
      intervals.add(silenceEvents[i]
          .timestamp
          .difference(silenceEvents[i - 1].timestamp)
          .inSeconds);
    }

    if (intervals.isEmpty) return false;

    final avgInterval =
        intervals.reduce((a, b) => a + b) / intervals.length;
    if (avgInterval == 0) return false;

    // Check coefficient of variation (how regular the intervals are)
    double variance = 0;
    for (final interval in intervals) {
      variance += (interval - avgInterval) * (interval - avgInterval);
    }
    variance /= intervals.length;
    final cv = variance / (avgInterval * avgInterval);

    // CV < 0.5 indicates reasonably regular pattern
    return cv < 0.5;
  }

  /// Computes overall pattern confidence.
  double _computePatternConfidence(
    SilencePauseDetectionResult silenceResult,
    GaspChokeDetectionResult gaspResult,
    int sequenceCount,
    bool isCyclic,
  ) {
    double confidence = 0.0;

    // Base confidence from individual detectors
    if (silenceResult.detected && gaspResult.detected) {
      // Both silence and gasp detected simultaneously - high confidence
      confidence = (silenceResult.confidence + gaspResult.confidence) / 2;
      confidence *= 1.3; // Elevation factor
    } else if (silenceResult.detected || gaspResult.detected) {
      confidence = silenceResult.detected
          ? silenceResult.confidence * 0.5
          : gaspResult.confidence * 0.5;
    }

    // Boost for repeated sequences
    if (sequenceCount >= minSequencesForPattern) {
      confidence += 0.15 * sequenceCount.clamp(0, 3);
    }

    // Boost for cyclic pattern
    if (isCyclic) {
      confidence += 0.1;
    }

    return confidence.clamp(0.0, 1.0);
  }
}

enum _EventType { silence, gasp }

class _PatternEvent {
  final _EventType type;
  final DateTime timestamp;
  final double confidence;

  const _PatternEvent({
    required this.type,
    required this.timestamp,
    required this.confidence,
  });
}
