import 'dart:typed_data';

/// A circular buffer for audio data that NEVER exceeds 30 seconds.
///
/// PRIVACY GUARANTEE: This buffer automatically discards audio data older
/// than the configured maximum duration. Full-night audio is NEVER saved
/// to disk or retained in memory beyond this window.
///
/// Audio format: 16kHz mono PCM (16-bit signed integers)
class RollingAudioBuffer {
  /// Maximum buffer duration in seconds. Hard-capped at 30 seconds.
  static const int maxBufferDurationSeconds = 30;

  /// Sample rate in Hz.
  static const int sampleRate = 16000;

  /// Maximum number of samples the buffer can hold (30s * 16000 samples/s).
  static const int maxSamples = maxBufferDurationSeconds * sampleRate;

  /// Internal circular buffer storage.
  final Float64List _buffer = Float64List(maxSamples);

  /// Current write position in the circular buffer.
  int _writePosition = 0;

  /// Total number of valid samples currently in the buffer.
  int _sampleCount = 0;

  /// Timestamp of the most recent sample added.
  DateTime? _lastSampleTimestamp;

  /// Returns the current number of valid samples in the buffer.
  int get sampleCount => _sampleCount;

  /// Returns the current buffer duration.
  Duration get currentDuration =>
      Duration(milliseconds: (_sampleCount * 1000) ~/ sampleRate);

  /// Returns true if the buffer contains any audio data.
  bool get hasData => _sampleCount > 0;

  /// Returns the timestamp of the last sample added.
  DateTime? get lastSampleTimestamp => _lastSampleTimestamp;

  /// Adds audio samples to the rolling buffer.
  ///
  /// If adding these samples would exceed the 30-second limit,
  /// oldest samples are automatically overwritten (circular behavior).
  /// Full-night audio is NEVER retained.
  void addSamples(List<double> samples, {DateTime? timestamp}) {
    _lastSampleTimestamp = timestamp ?? DateTime.now();

    for (final sample in samples) {
      _buffer[_writePosition] = sample;
      _writePosition = (_writePosition + 1) % maxSamples;
      if (_sampleCount < maxSamples) {
        _sampleCount++;
      }
    }
  }

  /// Retrieves a copy of the most recent [durationSeconds] of audio.
  ///
  /// Returns at most [durationSeconds] seconds of audio data.
  /// If less data is available, returns all available data.
  /// The duration parameter is capped at [maxBufferDurationSeconds].
  List<double> getRecentAudio({int durationSeconds = maxBufferDurationSeconds}) {
    final requestedDuration =
        durationSeconds.clamp(0, maxBufferDurationSeconds);
    final requestedSamples = requestedDuration * sampleRate;
    final availableSamples =
        _sampleCount < requestedSamples ? _sampleCount : requestedSamples;

    if (availableSamples == 0) return [];

    final result = Float64List(availableSamples);
    final startPosition =
        (_writePosition - availableSamples + maxSamples) % maxSamples;

    for (int i = 0; i < availableSamples; i++) {
      result[i] = _buffer[(startPosition + i) % maxSamples];
    }

    return result.toList();
  }

  /// Retrieves a window of audio data for feature extraction.
  ///
  /// [windowSizeMs] - Window size in milliseconds (default: 1000ms)
  /// [hopSizeMs] - Hop size in milliseconds (default: 500ms)
  /// [windowIndex] - Which window to retrieve (0 = most recent)
  List<double>? getWindow({
    int windowSizeMs = 1000,
    int hopSizeMs = 500,
    int windowIndex = 0,
  }) {
    final windowSamples = (windowSizeMs * sampleRate) ~/ 1000;
    final hopSamples = (hopSizeMs * sampleRate) ~/ 1000;
    final offsetSamples = windowIndex * hopSamples;

    final endOffset = offsetSamples + windowSamples;
    if (endOffset > _sampleCount) return null;

    final endPosition =
        (_writePosition - offsetSamples + maxSamples) % maxSamples;
    final startPosition =
        (endPosition - windowSamples + maxSamples) % maxSamples;

    final result = Float64List(windowSamples);
    for (int i = 0; i < windowSamples; i++) {
      result[i] = _buffer[(startPosition + i) % maxSamples];
    }

    return result.toList();
  }

  /// Clears all audio data from the buffer.
  void clear() {
    _buffer.fillRange(0, maxSamples, 0.0);
    _writePosition = 0;
    _sampleCount = 0;
    _lastSampleTimestamp = null;
  }

  /// Returns the buffer duration in seconds (never exceeds 30).
  double get durationSeconds => _sampleCount / sampleRate;
}
