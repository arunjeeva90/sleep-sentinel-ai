/// Base exception for the Sleep Sentinel AI application.
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic cause;

  const AppException({
    required this.message,
    this.code,
    this.cause,
  });

  @override
  String toString() => 'AppException($code): $message';
}

/// Exception for database-related errors.
class DatabaseException extends AppException {
  const DatabaseException({
    required super.message,
    super.code = 'DB_ERROR',
    super.cause,
  });
}

/// Exception for audio capture errors.
class AudioCaptureException extends AppException {
  const AudioCaptureException({
    required super.message,
    super.code = 'AUDIO_ERROR',
    super.cause,
  });
}

/// Exception for AI model inference errors.
class ModelInferenceException extends AppException {
  const ModelInferenceException({
    required super.message,
    super.code = 'MODEL_ERROR',
    super.cause,
  });
}

/// Exception for permission-related errors.
class PermissionException extends AppException {
  const PermissionException({
    required super.message,
    super.code = 'PERMISSION_ERROR',
    super.cause,
  });
}

/// Exception for encryption/decryption errors.
class EncryptionException extends AppException {
  const EncryptionException({
    required super.message,
    super.code = 'ENCRYPTION_ERROR',
    super.cause,
  });
}
