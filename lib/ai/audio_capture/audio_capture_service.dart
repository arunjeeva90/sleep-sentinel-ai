import 'dart:async';

import 'rolling_audio_buffer.dart';

/// Audio capture configuration.
class AudioCaptureConfig {
  /// Sample rate in Hz (fixed at 16kHz per spec).
  final int sampleRate;

  /// Number of channels (fixed at 1 for mono).
  final int channels;

  /// Bit depth (16-bit PCM).
  final int bitDepth;

  const AudioCaptureConfig({
    this.sampleRate = 16000,
    this.channels = 1,
    this.bitDepth = 16,
  });
}

/// Status of the audio capture service.
enum AudioCaptureStatus {
  idle,
  starting,
  capturing,
  paused,
  stopping,
  error,
}

/// Service responsible for capturing 16kHz mono PCM audio from the device
/// microphone and feeding it into the RollingAudioBuffer.
///
/// PRIVACY GUARANTEE:
/// - Audio is ONLY held in the RollingAudioBuffer (max 30 seconds)
/// - Full-night audio is NEVER saved to disk
/// - Audio data is immediately discarded as it ages out of the buffer
///
/// Audio specification:
/// - Sample rate: 16kHz
/// - Channels: Mono (1)
/// - Format: PCM 16-bit signed
/// - Window size: 1 second
/// - Hop size: 0.5 seconds
class AudioCaptureService {
  final AudioCaptureConfig config;
  final RollingAudioBuffer _buffer = RollingAudioBuffer();

  AudioCaptureStatus _status = AudioCaptureStatus.idle;
  StreamController<List<double>>? _audioStreamController;
  Timer? _simulationTimer;

  AudioCaptureService({this.config = const AudioCaptureConfig()});

  /// Current capture status.
  AudioCaptureStatus get status => _status;

  /// The rolling audio buffer (max 30 seconds, never persisted).
  RollingAudioBuffer get buffer => _buffer;

  /// Stream of audio chunks as they are captured.
  Stream<List<double>>? get audioStream => _audioStreamController?.stream;

  /// Starts audio capture from the device microphone.
  ///
  /// Audio is fed into the RollingAudioBuffer which enforces the
  /// 30-second maximum. No audio is saved to persistent storage.
  Future<void> startCapture() async {
    if (_status == AudioCaptureStatus.capturing) return;

    _status = AudioCaptureStatus.starting;
    _audioStreamController = StreamController<List<double>>.broadcast();

    // In production, this would connect to the platform audio recorder.
    // For now, we set up the pipeline structure.
    _status = AudioCaptureStatus.capturing;
  }

  /// Stops audio capture and clears the buffer.
  Future<void> stopCapture() async {
    if (_status == AudioCaptureStatus.idle) return;

    _status = AudioCaptureStatus.stopping;
    _simulationTimer?.cancel();
    _simulationTimer = null;

    await _audioStreamController?.close();
    _audioStreamController = null;

    _buffer.clear();
    _status = AudioCaptureStatus.idle;
  }

  /// Pauses audio capture without clearing the buffer.
  void pauseCapture() {
    if (_status == AudioCaptureStatus.capturing) {
      _status = AudioCaptureStatus.paused;
      _simulationTimer?.cancel();
    }
  }

  /// Resumes audio capture after pause.
  void resumeCapture() {
    if (_status == AudioCaptureStatus.paused) {
      _status = AudioCaptureStatus.capturing;
    }
  }

  /// Processes incoming audio data from the platform.
  ///
  /// This method is called by the platform audio recorder callback.
  /// Audio is added to the rolling buffer and emitted on the stream.
  void onAudioData(List<double> samples) {
    if (_status != AudioCaptureStatus.capturing) return;

    // Add to rolling buffer (automatically enforces 30s max)
    _buffer.addSamples(samples, timestamp: DateTime.now());

    // Emit to listeners for real-time processing
    _audioStreamController?.add(samples);
  }

  /// Returns true if currently capturing audio.
  bool get isCapturing => _status == AudioCaptureStatus.capturing;

  /// Disposes resources. Must be called when service is no longer needed.
  Future<void> dispose() async {
    await stopCapture();
  }
}
