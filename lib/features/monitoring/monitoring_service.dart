import 'dart:async';

import '../../ai/audio_capture/audio_capture_service.dart';
import '../../ai/audio_capture/rolling_audio_buffer.dart';
import '../../ai/event_detection/event_detection.dart';
import '../../ai/feature_extraction/audio_feature_extractor.dart';
import '../../ai/feature_extraction/audio_features.dart';
import '../../ai/risk_scoring/risk_level.dart';
import '../../services/encryption/encrypted_snippet_storage.dart';
import '../../services/foreground_service/foreground_service_manager.dart';

/// Events emitted by the monitoring service for UI updates.
abstract class MonitoringEvent {
  DateTime get timestamp;
}

/// Emitted when a new audio feature window is processed.
class FeatureExtractedEvent extends MonitoringEvent {
  @override
  final DateTime timestamp;
  final AudioFeatures features;

  FeatureExtractedEvent({required this.timestamp, required this.features});
}

/// Emitted when an event (snore, gasp, etc.) is detected.
class EventDetectedEvent extends MonitoringEvent {
  @override
  final DateTime timestamp;
  final String eventType;
  final double confidence;
  final Map<String, dynamic>? details;

  EventDetectedEvent({
    required this.timestamp,
    required this.eventType,
    required this.confidence,
    this.details,
  });
}

/// Emitted when monitoring status changes.
class MonitoringStatusEvent extends MonitoringEvent {
  @override
  final DateTime timestamp;
  final MonitoringSessionStatus status;

  MonitoringStatusEvent({required this.timestamp, required this.status});
}

/// Status of a monitoring session.
enum MonitoringSessionStatus {
  idle,
  starting,
  active,
  paused,
  stopping,
  completed,
  error,
}

/// Orchestrates the full audio monitoring pipeline.
///
/// Coordinates:
/// 1. Audio capture (via AudioCaptureService)
/// 2. Feature extraction (AudioFeatureExtractor)
/// 3. Event detection (all 6 detectors)
/// 4. Storage of detected events
///
/// PRIVACY GUARANTEES:
/// - Audio buffer never exceeds 30 seconds (enforced by RollingAudioBuffer)
/// - Full-night audio is NEVER saved to disk
/// - Only event snippets (max 15s, opt-in only) may be stored
/// - All audio is discarded when monitoring stops
class MonitoringService {
  final AudioCaptureService _audioCaptureService;
  final AudioFeatureExtractor _featureExtractor;
  final SnoreEventDetector _snoreDetector;
  final GaspChokeEventDetector _gaspDetector;
  final SilencePauseDetector _silenceDetector;
  final MovementWakeDetector _movementDetector;
  final BreathingDisturbancePatternDetector _patternDetector;
  final SleepWakeEstimator _sleepWakeEstimator;
  final EncryptedSnippetStorage _snippetStorage;
  final ForegroundServiceManager _foregroundService;

  MonitoringSessionStatus _status = MonitoringSessionStatus.idle;
  String? _currentSessionId;
  DateTime? _sessionStartTime;
  Timer? _processingTimer;

  /// Stream controller for monitoring events (UI updates).
  final StreamController<MonitoringEvent> _eventController =
      StreamController<MonitoringEvent>.broadcast();

  /// Feature windows accumulated for detection processing.
  final List<AudioFeatures> _featureWindowBuffer = [];

  /// Maximum feature windows to keep for detector input.
  static const int maxFeatureWindows = 20;

  /// Processing interval in milliseconds (aligned with hop size).
  static const int processingIntervalMs = 500;

  /// Counts of detected events for this session.
  int _snoreEventCount = 0;
  int _disturbanceCount = 0;
  int _wakeEventCount = 0;

  MonitoringService({
    AudioCaptureService? audioCaptureService,
    AudioFeatureExtractor? featureExtractor,
    ConfidenceConfig? confidenceConfig,
    EncryptedSnippetStorage? snippetStorage,
    ForegroundServiceManager? foregroundService,
  })  : _audioCaptureService = audioCaptureService ?? AudioCaptureService(),
        _featureExtractor = featureExtractor ?? AudioFeatureExtractor(),
        _snoreDetector = SnoreEventDetector(config: confidenceConfig),
        _gaspDetector = GaspChokeEventDetector(config: confidenceConfig),
        _silenceDetector = SilencePauseDetector(config: confidenceConfig),
        _movementDetector = MovementWakeDetector(config: confidenceConfig),
        _patternDetector =
            BreathingDisturbancePatternDetector(config: confidenceConfig),
        _sleepWakeEstimator = SleepWakeEstimator(),
        _snippetStorage = snippetStorage ?? EncryptedSnippetStorage(),
        _foregroundService = foregroundService ?? ForegroundServiceManager();

  /// Current monitoring status.
  MonitoringSessionStatus get status => _status;

  /// Stream of monitoring events for UI updates.
  Stream<MonitoringEvent> get events => _eventController.stream;

  /// Current session ID (null if not monitoring).
  String? get currentSessionId => _currentSessionId;

  /// Session start time.
  DateTime? get sessionStartTime => _sessionStartTime;

  /// Count of snore events this session.
  int get snoreEventCount => _snoreEventCount;

  /// Count of suspected disturbances this session.
  int get disturbanceCount => _disturbanceCount;

  /// Count of wake events this session.
  int get wakeEventCount => _wakeEventCount;

  /// Whether monitoring is currently active.
  bool get isActive => _status == MonitoringSessionStatus.active;

  /// Access to the audio buffer (for snippet extraction).
  RollingAudioBuffer get audioBuffer => _audioCaptureService.buffer;

  /// Starts a new monitoring session.
  ///
  /// Sets up the audio pipeline:
  /// capture -> feature extraction -> event detection -> storage
  ///
  /// PRIVACY: The rolling buffer never exceeds 30 seconds.
  /// Full-night audio is NEVER saved.
  Future<void> startSession({String? sessionId}) async {
    if (_status == MonitoringSessionStatus.active) return;

    _status = MonitoringSessionStatus.starting;
    _emitStatus();

    _currentSessionId =
        sessionId ?? DateTime.now().millisecondsSinceEpoch.toString();
    _sessionStartTime = DateTime.now();
    _snoreEventCount = 0;
    _disturbanceCount = 0;
    _wakeEventCount = 0;
    _featureWindowBuffer.clear();

    // Start foreground service
    await _foregroundService.startService(
      title: 'Sleep Monitoring Active',
      body: 'Listening for sleep events...',
    );

    // Start audio capture
    await _audioCaptureService.startCapture();

    // Start processing timer
    _processingTimer = Timer.periodic(
      const Duration(milliseconds: processingIntervalMs),
      (_) => _processAudioWindow(),
    );

    _status = MonitoringSessionStatus.active;
    _emitStatus();
  }

  /// Stops the current monitoring session.
  ///
  /// All audio data is cleared from the buffer.
  /// Only event metadata and (if enabled) encrypted snippets are retained.
  Future<void> stopSession() async {
    if (_status == MonitoringSessionStatus.idle) return;

    _status = MonitoringSessionStatus.stopping;
    _emitStatus();

    // Stop processing
    _processingTimer?.cancel();
    _processingTimer = null;

    // Stop audio capture (this clears the buffer)
    await _audioCaptureService.stopCapture();

    // Stop foreground service
    await _foregroundService.stopService();

    // Reset detectors
    _snoreDetector.reset();
    _gaspDetector.reset();
    _silenceDetector.reset();
    _movementDetector.reset();
    _patternDetector.reset();
    _sleepWakeEstimator.reset();
    _featureWindowBuffer.clear();

    _status = MonitoringSessionStatus.completed;
    _emitStatus();

    // Reset to idle
    _status = MonitoringSessionStatus.idle;
    _currentSessionId = null;
  }

  /// Processes the latest audio window through the pipeline.
  void _processAudioWindow() {
    if (_status != MonitoringSessionStatus.active) return;

    // Get the most recent 1-second window from the buffer
    final window = _audioCaptureService.buffer.getWindow(
      windowSizeMs: 1000,
      hopSizeMs: 500,
      windowIndex: 0,
    );

    if (window == null || window.isEmpty) return;

    // Step 1: Extract features
    final features = _featureExtractor.extractFeatures(window);

    // Buffer features for detectors
    _featureWindowBuffer.add(features);
    if (_featureWindowBuffer.length > maxFeatureWindows) {
      _featureWindowBuffer.removeAt(0);
    }

    // Emit feature event
    _eventController.add(FeatureExtractedEvent(
      timestamp: features.timestamp,
      features: features,
    ));

    // Step 2: Run all detectors
    _runDetectors();

    // Update foreground notification periodically
    _updateNotification();
  }

  /// Runs all event detectors on the current feature buffer.
  void _runDetectors() {
    final windows = List<AudioFeatures>.from(_featureWindowBuffer);

    // Snore detection
    final snoreResult = _snoreDetector.process(windows);
    if (snoreResult.detected) {
      _snoreEventCount++;
      _emitDetection('snore', snoreResult.confidence, {
        'intensity': snoreResult.intensity,
        'periodic': snoreResult.periodicPatternDetected,
      });
      _maybeSaveSnippet('snore');
    }

    // Gasp/choke detection
    final gaspResult = _gaspDetector.process(windows);
    if (gaspResult.detected) {
      _disturbanceCount++;
      _emitDetection('gasp_choke', gaspResult.confidence, {
        'preceded_by_silence': gaspResult.precededBySilence,
      });
      _maybeSaveSnippet('gasp_choke');
    }

    // Silence/pause detection
    final silenceResult = _silenceDetector.process(windows);
    if (silenceResult.detected) {
      _disturbanceCount++;
      _emitDetection('silence_pause', silenceResult.confidence, {
        'duration_ms': silenceResult.silenceDuration.inMilliseconds,
        'abnormal': silenceResult.isAbnormalLength,
      });
    }

    // Movement/wake detection
    final movementResult = _movementDetector.process(windows);
    if (movementResult.detected) {
      _wakeEventCount++;
      _emitDetection('movement_wake', movementResult.confidence, {
        'movement': movementResult.movementDetected,
        'wake': movementResult.wakeIndicator,
        'cause': movementResult.possibleCause,
      });
    }

    // Breathing pattern meta-detection
    final patternResult = _patternDetector.process(windows);
    if (patternResult.detected) {
      _emitDetection('breathing_pattern', patternResult.confidence, {
        'sequence_count': patternResult.sequenceCount,
        'cyclic': patternResult.cyclicPatternDetected,
        'elevated': patternResult.confidenceElevated,
      });
    }

    // Sleep/wake estimation (continuous, not event-based)
    _sleepWakeEstimator.process(windows);
  }

  /// Emits a detection event to the stream.
  void _emitDetection(
    String eventType,
    double confidence,
    Map<String, dynamic>? details,
  ) {
    _eventController.add(EventDetectedEvent(
      timestamp: DateTime.now(),
      eventType: eventType,
      confidence: confidence,
      details: details,
    ));
  }

  /// Saves an audio snippet if snippet storage is enabled.
  Future<void> _maybeSaveSnippet(String eventType) async {
    // PRIVACY: Only save if user has explicitly opted in
    if (!_snippetStorage.isEnabled) return;

    final audio = _audioCaptureService.buffer.getRecentAudio(
      durationSeconds: 15, // Max 15 seconds
    );

    if (audio.isEmpty) return;

    await _snippetStorage.saveSnippet(
      eventId: '${_currentSessionId}_${DateTime.now().millisecondsSinceEpoch}',
      eventType: eventType,
      audioData: audio,
      sampleRate: RollingAudioBuffer.sampleRate,
    );
  }

  /// Updates the foreground notification with current stats.
  void _updateNotification() {
    final elapsed = _sessionStartTime != null
        ? DateTime.now().difference(_sessionStartTime!)
        : Duration.zero;

    _foregroundService.updateNotification(
      body: 'Events: $_snoreEventCount snore, '
          '$_disturbanceCount disturbances',
      elapsed: elapsed,
      eventsDetected: _snoreEventCount + _disturbanceCount + _wakeEventCount,
    );
  }

  /// Emits a status change event.
  void _emitStatus() {
    _eventController.add(MonitoringStatusEvent(
      timestamp: DateTime.now(),
      status: _status,
    ));
  }

  /// Records a false positive for a specific detector.
  void recordFalsePositive(String detectorType) {
    switch (detectorType) {
      case 'snore':
        _snoreDetector.recordFalsePositive();
      case 'gasp_choke':
        _gaspDetector.recordFalsePositive();
      case 'silence_pause':
        _silenceDetector.recordFalsePositive();
      case 'movement_wake':
        _movementDetector.recordFalsePositive();
      case 'breathing_pattern':
        _patternDetector.recordFalsePositive();
    }
  }

  /// Current sleep/wake state estimate.
  SleepWakeState get estimatedSleepState => _sleepWakeEstimator.currentState;

  /// Current risk level based on event counts (simplified).
  RiskLevel get currentRiskLevel {
    final totalEvents = _disturbanceCount + _snoreEventCount;
    if (totalEvents > 20) return RiskLevel.high;
    if (totalEvents > 5) return RiskLevel.moderate;
    return RiskLevel.low;
  }

  /// Disposes all resources.
  Future<void> dispose() async {
    await stopSession();
    await _eventController.close();
    await _audioCaptureService.dispose();
    await _foregroundService.dispose();
  }
}
