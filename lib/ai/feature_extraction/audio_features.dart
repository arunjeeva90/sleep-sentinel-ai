import 'package:equatable/equatable.dart';

/// Data class holding extracted audio features from a single analysis window.
///
/// Features are computed from 1-second windows with 0.5-second hop size.
/// Audio format: 16kHz mono PCM.
class AudioFeatures extends Equatable {
  /// RMS (Root Mean Square) energy of the window.
  /// Represents the overall loudness/energy level.
  final double rmsEnergy;

  /// Peak amplitude in the window (0.0 to 1.0).
  final double peakAmplitude;

  /// Zero Crossing Rate - rate at which the signal changes sign.
  /// Higher values indicate more high-frequency content or noise.
  final double zeroCrossingRate;

  /// Spectral centroid - the "center of mass" of the spectrum.
  /// Indicates where the majority of spectral energy is concentrated.
  final double spectralCentroid;

  /// Spectral rolloff - frequency below which a specified percentage
  /// (typically 85%) of the total spectral energy lies.
  final double spectralRolloff;

  /// Band energies for configurable frequency bands.
  /// Keys are band labels (e.g., "low", "mid", "high"), values are energy.
  final Map<String, double> bandEnergy;

  /// Mel spectrogram representation (placeholder - returns empty for now).
  /// Will contain mel-frequency band energies when implemented.
  final List<List<double>> melSpectrogram;

  /// MFCC (Mel-Frequency Cepstral Coefficients) placeholder.
  /// Will contain MFCC values when implemented.
  final List<double> mfcc;

  /// Timestamp of the window start.
  final DateTime timestamp;

  /// Duration of the analysis window.
  final Duration windowDuration;

  const AudioFeatures({
    required this.rmsEnergy,
    required this.peakAmplitude,
    required this.zeroCrossingRate,
    required this.spectralCentroid,
    required this.spectralRolloff,
    required this.bandEnergy,
    this.melSpectrogram = const [],
    this.mfcc = const [],
    required this.timestamp,
    this.windowDuration = const Duration(seconds: 1),
  });

  /// Returns true if the window is essentially silent.
  bool get isSilent => rmsEnergy < 0.01;

  /// Returns true if the window contains high energy.
  bool get isHighEnergy => rmsEnergy > 0.5;

  /// Creates an empty/zero features instance.
  factory AudioFeatures.empty({DateTime? timestamp}) => AudioFeatures(
        rmsEnergy: 0.0,
        peakAmplitude: 0.0,
        zeroCrossingRate: 0.0,
        spectralCentroid: 0.0,
        spectralRolloff: 0.0,
        bandEnergy: const {},
        timestamp: timestamp ?? DateTime.now(),
      );

  @override
  List<Object?> get props => [
        rmsEnergy,
        peakAmplitude,
        zeroCrossingRate,
        spectralCentroid,
        spectralRolloff,
        bandEnergy,
        melSpectrogram,
        mfcc,
        timestamp,
        windowDuration,
      ];
}
