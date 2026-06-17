/// Application-wide constants.
class AppConstants {
  AppConstants._();

  /// App name and branding
  static const String appName = 'Sleep Sentinel AI';
  static const String appVersion = '1.0.0';

  /// Audio pipeline constants
  static const int sampleRate = 16000; // 16kHz mono PCM
  static const int windowSizeMs = 1000; // 1 second windows
  static const int hopSizeMs = 500; // 0.5 second hop
  static const int maxRollingBufferSeconds = 30; // Max 30s rolling buffer
  static const int maxSnippetDurationSeconds = 15; // Max snippet duration

  /// Privacy constraints
  static const bool defaultSnippetsEnabled = false;
  static const String defaultSensitivity = 'medium';

  /// Confidence thresholds
  static const double snoreConfidenceThreshold = 0.7;
  static const double breathingDisturbanceThreshold = 0.75;
  static const double wakeEventThreshold = 0.8;

  /// Risk scoring
  static const double lowRiskUpperBound = 0.3;
  static const double moderateRiskUpperBound = 0.6;

  /// Medical disclaimer
  static const String medicalDisclaimer =
      'Sleep Sentinel AI is a screening tool only and does not provide medical '
      'diagnoses. Results should be discussed with a qualified healthcare '
      'professional. This app is not a medical device.';
}
