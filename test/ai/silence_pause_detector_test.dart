import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/ai/event_detection/silence_pause_detector.dart';
import 'package:sleep_sentinel_ai/ai/feature_extraction/audio_features.dart';

void main() {
  group('SilencePauseDetector', () {
    late SilencePauseDetector detector;

    setUp(() {
      detector = SilencePauseDetector();
    });

    test('returns no detection for empty input', () {
      final result = detector.process([]);
      expect(result.detected, isFalse);
      expect(result.confidence, equals(0.0));
    });

    test('detects extended silence period', () {
      // 12 consecutive silent windows (6 seconds at 500ms hop)
      final features = List<AudioFeatures>.generate(
        12,
        (i) => _createFeature(rmsEnergy: 0.005),
      );

      final result = detector.process(features);

      expect(result.confidence, greaterThan(0.0));
      expect(result.silenceDuration.inMilliseconds, equals(6000));
      expect(result.isAbnormalLength, isTrue);
    });

    test('does not flag normal breathing sounds', () {
      // Normal breathing produces moderate RMS
      final features = List<AudioFeatures>.generate(
        8,
        (i) => _createFeature(rmsEnergy: 0.05),
      );

      final result = detector.process(features);
      expect(result.detected, isFalse);
      expect(result.confidence, equals(0.0));
    });

    test('brief silence does not trigger detection', () {
      // Only 3 silent windows (1.5 seconds) - below threshold
      final features = List<AudioFeatures>.generate(
        3,
        (i) => _createFeature(rmsEnergy: 0.005),
      );

      final result = detector.process(features);
      expect(result.confidence, lessThan(0.3));
    });

    test('confidence increases with silence duration', () {
      final shortSilence = List<AudioFeatures>.generate(
        8,
        (i) => _createFeature(rmsEnergy: 0.005),
      );

      final longSilence = List<AudioFeatures>.generate(
        15,
        (i) => _createFeature(rmsEnergy: 0.005),
      );

      final shortResult = detector.process(shortSilence);
      final longResult = detector.process(longSilence);

      expect(longResult.confidence, greaterThanOrEqualTo(shortResult.confidence));
    });
  });
}

AudioFeatures _createFeature({
  double rmsEnergy = 0.0,
  double spectralCentroid = 0.0,
  double zeroCrossingRate = 0.0,
}) {
  return AudioFeatures(
    rmsEnergy: rmsEnergy,
    peakAmplitude: rmsEnergy * 1.5,
    zeroCrossingRate: zeroCrossingRate,
    spectralCentroid: spectralCentroid,
    spectralRolloff: 0.0,
    bandEnergy: const {},
    timestamp: DateTime(2024, 1, 15, 23, 0),
  );
}
