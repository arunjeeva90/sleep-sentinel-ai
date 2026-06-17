/// Feature extraction module for audio analysis.
///
/// Computes acoustic features from 1-second windows with 0.5-second hop:
/// - RMS energy
/// - Peak amplitude
/// - Zero crossing rate (ZCR)
/// - Spectral centroid
/// - Spectral rolloff
/// - Band energy (configurable frequency bands)
/// - Mel spectrogram (placeholder)
/// - MFCC (placeholder)
library;

export 'audio_features.dart';
export 'audio_feature_extractor.dart';
