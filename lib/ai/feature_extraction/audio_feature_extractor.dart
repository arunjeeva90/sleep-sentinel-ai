import 'dart:math' as math;

import 'audio_features.dart';

/// Configuration for frequency band energy calculation.
class FrequencyBandConfig {
  final String label;
  final double lowFreqHz;
  final double highFreqHz;

  const FrequencyBandConfig({
    required this.label,
    required this.lowFreqHz,
    required this.highFreqHz,
  });
}

/// Extracts audio features from PCM audio windows.
///
/// Computes features from 1-second windows with 0.5-second hop:
/// - RMS energy
/// - Peak amplitude
/// - Zero crossing rate (ZCR)
/// - Spectral centroid
/// - Spectral rolloff
/// - Band energy (configurable frequency bands)
/// - Mel spectrogram (placeholder)
/// - MFCC (placeholder)
///
/// Audio format: 16kHz mono PCM
class AudioFeatureExtractor {
  /// Sample rate in Hz.
  static const int sampleRate = 16000;

  /// Default window size in milliseconds.
  static const int defaultWindowSizeMs = 1000;

  /// Default hop size in milliseconds.
  static const int defaultHopSizeMs = 500;

  /// Spectral rolloff percentage (85%).
  static const double rolloffPercentage = 0.85;

  /// Default frequency bands for band energy analysis.
  static const List<FrequencyBandConfig> defaultBands = [
    FrequencyBandConfig(label: 'sub_bass', lowFreqHz: 20, highFreqHz: 60),
    FrequencyBandConfig(label: 'bass', lowFreqHz: 60, highFreqHz: 250),
    FrequencyBandConfig(label: 'low_mid', lowFreqHz: 250, highFreqHz: 500),
    FrequencyBandConfig(label: 'mid', lowFreqHz: 500, highFreqHz: 2000),
    FrequencyBandConfig(label: 'high_mid', lowFreqHz: 2000, highFreqHz: 4000),
    FrequencyBandConfig(label: 'high', lowFreqHz: 4000, highFreqHz: 8000),
  ];

  /// Frequency bands to use for band energy calculation.
  final List<FrequencyBandConfig> frequencyBands;

  AudioFeatureExtractor({
    this.frequencyBands = defaultBands,
  });

  /// Extracts features from a single audio window.
  ///
  /// [samples] - Audio samples for the window (expected: 16000 samples for 1s)
  /// [timestamp] - Timestamp of the window start
  AudioFeatures extractFeatures(List<double> samples, {DateTime? timestamp}) {
    if (samples.isEmpty) {
      return AudioFeatures.empty(timestamp: timestamp);
    }

    final ts = timestamp ?? DateTime.now();
    final rms = _computeRmsEnergy(samples);
    final peak = _computePeakAmplitude(samples);
    final zcr = _computeZeroCrossingRate(samples);
    final spectrum = _computeSpectrum(samples);
    final centroid = _computeSpectralCentroid(spectrum);
    final rolloff = _computeSpectralRolloff(spectrum);
    final bands = _computeBandEnergy(spectrum);

    return AudioFeatures(
      rmsEnergy: rms,
      peakAmplitude: peak,
      zeroCrossingRate: zcr,
      spectralCentroid: centroid,
      spectralRolloff: rolloff,
      bandEnergy: bands,
      melSpectrogram: const [], // Placeholder - not yet implemented
      mfcc: const [], // Placeholder - not yet implemented
      timestamp: ts,
    );
  }

  /// Extracts features from multiple windows with the specified hop.
  ///
  /// [audioData] - Full audio data to analyze
  /// [windowSizeMs] - Window size in milliseconds (default: 1000)
  /// [hopSizeMs] - Hop size in milliseconds (default: 500)
  List<AudioFeatures> extractMultipleWindows(
    List<double> audioData, {
    int windowSizeMs = defaultWindowSizeMs,
    int hopSizeMs = defaultHopSizeMs,
    DateTime? startTimestamp,
  }) {
    final windowSamples = (windowSizeMs * sampleRate) ~/ 1000;
    final hopSamples = (hopSizeMs * sampleRate) ~/ 1000;
    final start = startTimestamp ?? DateTime.now();
    final features = <AudioFeatures>[];

    int position = 0;
    int windowIndex = 0;

    while (position + windowSamples <= audioData.length) {
      final window = audioData.sublist(position, position + windowSamples);
      final windowTimestamp = start.add(
        Duration(milliseconds: windowIndex * hopSizeMs),
      );

      features.add(extractFeatures(window, timestamp: windowTimestamp));
      position += hopSamples;
      windowIndex++;
    }

    return features;
  }

  /// Computes RMS (Root Mean Square) energy.
  double _computeRmsEnergy(List<double> samples) {
    if (samples.isEmpty) return 0.0;
    double sumSquares = 0.0;
    for (final sample in samples) {
      sumSquares += sample * sample;
    }
    return math.sqrt(sumSquares / samples.length);
  }

  /// Computes peak amplitude (maximum absolute value).
  double _computePeakAmplitude(List<double> samples) {
    if (samples.isEmpty) return 0.0;
    double peak = 0.0;
    for (final sample in samples) {
      final abs = sample.abs();
      if (abs > peak) peak = abs;
    }
    return peak;
  }

  /// Computes Zero Crossing Rate.
  double _computeZeroCrossingRate(List<double> samples) {
    if (samples.length < 2) return 0.0;
    int crossings = 0;
    for (int i = 1; i < samples.length; i++) {
      if ((samples[i] >= 0 && samples[i - 1] < 0) ||
          (samples[i] < 0 && samples[i - 1] >= 0)) {
        crossings++;
      }
    }
    return crossings / (samples.length - 1);
  }

  /// Computes a simplified power spectrum using DFT magnitude estimation.
  ///
  /// This is a simplified implementation suitable for real-time use.
  /// For production, consider using an FFT library for better performance.
  List<double> _computeSpectrum(List<double> samples) {
    // Use a simplified approach: compute power in frequency bins
    // by correlating with sinusoids at target frequencies.
    const int numBins = 256;
    final spectrum = List<double>.filled(numBins, 0.0);

    for (int k = 0; k < numBins; k++) {
      double real = 0.0;
      double imag = 0.0;
      final freq = 2.0 * math.pi * k / numBins;

      // Subsample for performance in real-time processing
      final step = math.max(1, samples.length ~/ 512);
      int count = 0;

      for (int n = 0; n < samples.length; n += step) {
        real += samples[n] * math.cos(freq * n);
        imag -= samples[n] * math.sin(freq * n);
        count++;
      }

      if (count > 0) {
        spectrum[k] = math.sqrt(real * real + imag * imag) / count;
      }
    }

    return spectrum;
  }

  /// Computes spectral centroid from the spectrum.
  double _computeSpectralCentroid(List<double> spectrum) {
    if (spectrum.isEmpty) return 0.0;

    double weightedSum = 0.0;
    double totalEnergy = 0.0;

    for (int i = 0; i < spectrum.length; i++) {
      final frequency = (i * sampleRate) / (2 * spectrum.length);
      weightedSum += frequency * spectrum[i];
      totalEnergy += spectrum[i];
    }

    if (totalEnergy == 0.0) return 0.0;
    return weightedSum / totalEnergy;
  }

  /// Computes spectral rolloff from the spectrum.
  double _computeSpectralRolloff(List<double> spectrum) {
    if (spectrum.isEmpty) return 0.0;

    double totalEnergy = 0.0;
    for (final bin in spectrum) {
      totalEnergy += bin;
    }

    if (totalEnergy == 0.0) return 0.0;

    final threshold = totalEnergy * rolloffPercentage;
    double cumulativeEnergy = 0.0;

    for (int i = 0; i < spectrum.length; i++) {
      cumulativeEnergy += spectrum[i];
      if (cumulativeEnergy >= threshold) {
        return (i * sampleRate) / (2 * spectrum.length);
      }
    }

    return (sampleRate / 2).toDouble();
  }

  /// Computes energy in configured frequency bands.
  Map<String, double> _computeBandEnergy(List<double> spectrum) {
    if (spectrum.isEmpty) return {};

    final result = <String, double>{};
    final binWidth = (sampleRate / 2) / spectrum.length;

    for (final band in frequencyBands) {
      final lowBin = (band.lowFreqHz / binWidth).floor();
      final highBin = (band.highFreqHz / binWidth).ceil();
      double energy = 0.0;

      final start = lowBin.clamp(0, spectrum.length - 1);
      final end = highBin.clamp(0, spectrum.length);

      for (int i = start; i < end; i++) {
        energy += spectrum[i] * spectrum[i];
      }

      result[band.label] = math.sqrt(energy / math.max(1, end - start));
    }

    return result;
  }
}
