import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/ai/event_detection/snore_event_detector.dart';
import 'package:sleep_sentinel_ai/ai/event_detection/confidence_config.dart';
import 'package:sleep_sentinel_ai/ai/feature_extraction/audio_features.dart';

void main() {
  group('SnoreEventDetector', () {
    late SnoreEventDetector detector;

    setUp(() {
      detector = SnoreEventDetector();
    });

    test('requires minimum windows for detection', () {
      // Fewer than minWindowsForDetection
      final features = [
        _createFeature(rmsEnergy: 0.3),
        _createFeature(rmsEnergy: 0.3),
      ];

      final result = detector.process(features);

      expect(result.detected, isFalse);
      expect(result.confidence, equals(0.0));
    });

    test('detects snoring with periodic low-frequency energy', () {
      // Simulate periodic snoring pattern: alternating energy levels
      final features = List<AudioFeatures>.generate(
        10,
        (i) => _createFeature(
          rmsEnergy: i.isEven ? 0.4 : 0.1,
          spectralCentroid: 300.0,
          bandEnergy: {'bass': i.isEven ? 0.6 : 0.1, 'low_mid': i.isEven ? 0.4 : 0.05},
        ),
      );

      final result = detector.process(features);

      // Should have non-zero confidence due to periodic pattern
      expect(result.confidence, greaterThan(0.0));
      expect(result.eventType, equals('snore'));
    });

    test('returns low confidence for silent audio', () {
      final features = List<AudioFeatures>.generate(
        8,
        (i) => _createFeature(
          rmsEnergy: 0.001,
          spectralCentroid: 50.0,
          bandEnergy: {'bass': 0.001, 'low_mid': 0.001},
        ),
      );

      final result = detector.process(features);
      expect(result.confidence, lessThan(0.5));
    });

    test('confidence threshold is configurable', () {
      final config = ConfidenceConfig(snoreThreshold: 0.9);
      final strictDetector = SnoreEventDetector(config: config);

      expect(strictDetector.confidenceThreshold, equals(0.9));

      // Very weak signal should not pass strict threshold
      final features = List<AudioFeatures>.generate(
        8,
        (i) => _createFeature(
          rmsEnergy: 0.04, // below minSnoreRms
          spectralCentroid: 50.0, // below snore range
          bandEnergy: {'bass': 0.01, 'low_mid': 0.01},
        ),
      );

      final result = strictDetector.process(features);
      expect(result.detected, isFalse);
    });

    test('recordFalsePositive increases threshold', () {
      final initialThreshold = detector.confidenceThreshold;
      detector.recordFalsePositive();
      expect(detector.confidenceThreshold, greaterThan(initialThreshold));
    });

    test('recordTruePositive decreases threshold', () {
      final initialThreshold = detector.confidenceThreshold;
      detector.recordTruePositive();
      expect(detector.confidenceThreshold, lessThan(initialThreshold));
    });

    test('threshold stays within bounds', () {
      // Push threshold to maximum
      for (int i = 0; i < 50; i++) {
        detector.recordFalsePositive();
      }
      expect(detector.confidenceThreshold, lessThanOrEqualTo(0.95));

      // Push threshold to minimum
      for (int i = 0; i < 100; i++) {
        detector.recordTruePositive();
      }
      expect(detector.confidenceThreshold, greaterThanOrEqualTo(0.3));
    });

    test('reset clears internal state', () {
      detector.recordFalsePositive();
      detector.recordTruePositive();
      detector.reset();

      expect(detector.falsePositiveCount, equals(0));
      expect(detector.truePositiveCount, equals(0));
    });
  });
}

AudioFeatures _createFeature({
  double rmsEnergy = 0.0,
  double peakAmplitude = 0.0,
  double zeroCrossingRate = 0.0,
  double spectralCentroid = 0.0,
  double spectralRolloff = 0.0,
  Map<String, double> bandEnergy = const {},
}) {
  return AudioFeatures(
    rmsEnergy: rmsEnergy,
    peakAmplitude: peakAmplitude,
    zeroCrossingRate: zeroCrossingRate,
    spectralCentroid: spectralCentroid,
    spectralRolloff: spectralRolloff,
    bandEnergy: bandEnergy,
    timestamp: DateTime(2024, 1, 15, 23, 0),
  );
}
