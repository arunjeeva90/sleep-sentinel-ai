/// Privacy configuration and enforcement.
///
/// Core privacy rules:
/// - No full-night audio recording
/// - Rolling buffer max 30 seconds
/// - Event snippets max 15 seconds, opt-in, disabled by default
/// - Raw audio discarded after processing
/// - On-device processing only - no cloud upload of audio
class PrivacyConfig {
  PrivacyConfig._();

  /// Maximum rolling buffer duration in seconds.
  static const int maxRollingBufferSeconds = 30;

  /// Maximum snippet duration in seconds.
  static const int maxSnippetDurationSeconds = 15;

  /// Whether snippets are enabled by default (must be false).
  static const bool defaultSnippetsEnabled = false;

  /// Whether audio can be uploaded to cloud (must be false).
  static const bool allowCloudAudioUpload = false;

  /// Whether full-night recording is allowed (must be false).
  static const bool allowFullNightRecording = false;

  /// Maximum retention period for snippets in days.
  static const int snippetRetentionDays = 30;

  /// Validates that a snippet duration does not exceed the maximum.
  static bool isValidSnippetDuration(Duration duration) {
    return duration.inSeconds <= maxSnippetDurationSeconds;
  }

  /// Validates that a rolling buffer size does not exceed the maximum.
  static bool isValidBufferSize(Duration bufferDuration) {
    return bufferDuration.inSeconds <= maxRollingBufferSeconds;
  }
}
