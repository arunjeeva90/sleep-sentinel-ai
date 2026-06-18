/// Audio capture module for Sleep Sentinel AI.
///
/// Provides real-time audio capture with privacy-first design:
/// - Rolling buffer limited to 30 seconds maximum
/// - Full-night audio is NEVER saved to disk
/// - 16kHz mono PCM format
library;

export 'audio_capture_service.dart';
export 'rolling_audio_buffer.dart';
