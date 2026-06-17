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

  /// Mel spectrogram representation.
  ///
  /// Currently returns an empty list as a placeholder. This field is reserved
  /// for future TFLite model integration, where a mel-scale filterbank will be
  /// applied to the FFT output to produce mel-frequency band energies. The
  /// planned implementation will compute 40 mel bands per frame using the
  /// on-device TFLite inference pipeline (see lib/ai/tflite/).
  final List<List<double>> melSpectrogram;

  /// MFCC (Mel-Frequency Cepstral Coefficients).
  ///
  /// Currently returns an empty list as a placeholder. This field is reserved
  /// for future TFLite model integration, where 13 MFCCs will be derived from
  /// the mel spectrogram via DCT (Discrete Cosine Transform). MFCCs provide a
  /// compact representation of the spectral envelope and are expected to improve
  /// snore/gasp classification accuracy when the TFLite model is integrated
  /// (see lib/ai/tflite/ for the inference infrastructure).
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
