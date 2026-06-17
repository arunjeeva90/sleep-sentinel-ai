import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../../domain/entities/event_snippet_metadata.dart';

/// Configuration for snippet storage.
class SnippetStorageConfig {
  /// Maximum snippet duration in seconds. Hard-capped at 15.
  final int maxSnippetDurationSeconds;

  /// Whether snippet storage is enabled.
  /// MUST be explicitly enabled by user opt-in.
  final bool enabled;

  /// Base directory for storing encrypted snippets.
  final String storageDirectory;

  const SnippetStorageConfig({
    this.maxSnippetDurationSeconds = 15,
    this.enabled = false, // DISABLED by default - requires explicit opt-in
    this.storageDirectory = 'snippets',
  });
}

/// Encrypted storage for audio event snippets.
///
/// PRIVACY CONSTRAINTS:
/// - Storage is DISABLED by default
/// - User must EXPLICITLY opt-in to enable snippet storage
/// - Snippets are limited to a MAXIMUM of 15 seconds
/// - All snippets are encrypted at rest
/// - Snippets are linked to event records via metadata
///
/// This class provides AES-like encryption for audio snippets.
/// In production, a proper encryption library would be used.
class EncryptedSnippetStorage {
  SnippetStorageConfig _config;

  /// Stored snippet metadata (in-memory for now, would be persisted).
  final List<EventSnippetMetadata> _snippetMetadata = [];

  /// Encryption keys stored per snippet ID for decryption.
  /// In production, these would be stored in the platform keystore
  /// (Android Keystore / iOS Keychain) rather than in-memory.
  final Map<String, Uint8List> _encryptionKeys = {};

  /// Encrypted data stored per snippet ID (in-memory for now).
  /// In production, this would be persisted to encrypted files on disk.
  final Map<String, Uint8List> _encryptedData = {};

  EncryptedSnippetStorage({
    SnippetStorageConfig config = const SnippetStorageConfig(),
  }) : _config = config;

  /// Whether snippet storage is currently enabled.
  /// DISABLED by default - requires explicit user opt-in.
  bool get isEnabled => _config.enabled;

  /// Maximum snippet duration in seconds (capped at 15).
  int get maxDurationSeconds => _config.maxSnippetDurationSeconds.clamp(1, 15);

  /// Current configuration.
  SnippetStorageConfig get config => _config;

  /// All stored snippet metadata.
  List<EventSnippetMetadata> get snippets => List.unmodifiable(_snippetMetadata);

  /// Enables snippet storage with explicit user opt-in.
  ///
  /// This MUST only be called when the user has explicitly enabled
  /// the feature through settings with clear privacy information.
  void enableWithUserConsent() {
    _config = SnippetStorageConfig(
      maxSnippetDurationSeconds: _config.maxSnippetDurationSeconds,
      enabled: true,
      storageDirectory: _config.storageDirectory,
    );
  }

  /// Disables snippet storage.
  void disable() {
    _config = SnippetStorageConfig(
      maxSnippetDurationSeconds: _config.maxSnippetDurationSeconds,
      enabled: false,
      storageDirectory: _config.storageDirectory,
    );
  }

  /// Saves an encrypted audio snippet for a detected event.
  ///
  /// Returns null if:
  /// - Storage is not enabled (user has not opted in)
  /// - Audio data exceeds max duration
  /// - Any error occurs during encryption/storage
  ///
  /// The snippet is limited to [maxDurationSeconds] (max 15 seconds).
  Future<EventSnippetMetadata?> saveSnippet({
    required String eventId,
    required String eventType,
    required List<double> audioData,
    required int sampleRate,
  }) async {
    // PRIVACY CHECK: Only save if explicitly enabled
    if (!isEnabled) return null;

    // Enforce maximum duration
    final maxSamples = maxDurationSeconds * sampleRate;
    final trimmedAudio = audioData.length > maxSamples
        ? audioData.sublist(audioData.length - maxSamples)
        : audioData;

    // Calculate actual duration
    final actualDuration = Duration(
      milliseconds: (trimmedAudio.length * 1000) ~/ sampleRate,
    );

    // Verify duration does not exceed 15 seconds
    if (actualDuration.inSeconds > 15) return null;

    // Encrypt the audio data (key is stored for later decryption)
    final key = _generateEncryptionKey();
    final encryptedData = _encrypt(trimmedAudio, key);

    // Generate unique file path
    final snippetId = _generateId();
    final filePath =
        '${_config.storageDirectory}/$snippetId.enc';

    // Store the encryption key for this snippet.
    // In production, this would be stored in the platform keystore
    // (Android Keystore / iOS Keychain).
    _encryptionKeys[snippetId] = key;

    // Store encrypted data (in production, written to disk).
    _encryptedData[snippetId] = encryptedData;

    final metadata = EventSnippetMetadata(
      id: snippetId,
      eventId: eventId,
      eventType: eventType,
      filePath: filePath,
      duration: actualDuration,
      sampleRate: sampleRate,
      createdAt: DateTime.now(),
      isEncrypted: true,
      fileSizeBytes: encryptedData.length,
    );

    _snippetMetadata.add(metadata);
    return metadata;
  }

  /// Retrieves and decrypts a snippet by ID.
  ///
  /// Returns null if snippet not found, storage is disabled, or key is missing.
  Future<List<double>?> loadSnippet(String snippetId) async {
    if (!isEnabled) return null;

    final metadata = _snippetMetadata
        .where((s) => s.id == snippetId)
        .firstOrNull;

    if (metadata == null) return null;

    final key = _encryptionKeys[snippetId];
    final encrypted = _encryptedData[snippetId];

    if (key == null || encrypted == null) return null;

    // Decrypt using the stored key
    return _decrypt(encrypted, key);
  }

  /// Deletes a snippet by ID.
  Future<bool> deleteSnippet(String snippetId) async {
    final index = _snippetMetadata.indexWhere((s) => s.id == snippetId);
    if (index < 0) return false;

    // Remove encryption key and encrypted data
    _encryptionKeys.remove(snippetId);
    _encryptedData.remove(snippetId);

    // In production, also delete the encrypted file from disk
    _snippetMetadata.removeAt(index);
    return true;
  }

  /// Deletes all stored snippets.
  Future<void> deleteAllSnippets() async {
    // Remove all keys and encrypted data
    _encryptionKeys.clear();
    _encryptedData.clear();

    // In production, delete all files in storage directory
    _snippetMetadata.clear();
  }

  /// Gets metadata for a snippet linked to a specific event.
  EventSnippetMetadata? getSnippetForEvent(String eventId) {
    return _snippetMetadata
        .where((s) => s.eventId == eventId)
        .firstOrNull;
  }

  /// Encrypts audio data at rest.
  ///
  /// In production, this would use a proper encryption library (e.g., AES-256-GCM).
  /// This is a simplified representation for the architecture.
  Uint8List _encrypt(List<double> audioData, Uint8List key) {
    // Convert audio data to bytes
    final jsonStr = jsonEncode(audioData);
    final bytes = utf8.encode(jsonStr);

    // Simple XOR encryption (placeholder - use AES in production)
    final encrypted = Uint8List(bytes.length);
    for (int i = 0; i < bytes.length; i++) {
      encrypted[i] = bytes[i] ^ key[i % key.length];
    }

    return encrypted;
  }

  /// Decrypts encrypted audio data using the stored key.
  ///
  /// In production, this would use AES-256-GCM decryption.
  List<double> _decrypt(Uint8List encryptedData, Uint8List key) {
    // XOR decryption (symmetric with encryption)
    final decrypted = Uint8List(encryptedData.length);
    for (int i = 0; i < encryptedData.length; i++) {
      decrypted[i] = encryptedData[i] ^ key[i % key.length];
    }

    // Convert bytes back to audio data
    final jsonStr = utf8.decode(decrypted);
    final List<dynamic> decoded = jsonDecode(jsonStr);
    return decoded.map((v) => (v as num).toDouble()).toList();
  }

  /// Generates an encryption key.
  /// In production, use a proper key derivation function.
  Uint8List _generateEncryptionKey() {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(32, (_) => random.nextInt(256)),
    );
  }

  /// Generates a unique ID for a snippet.
  String _generateId() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
