import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/ai/event_detection/gasp_choke_event_detector.dart';
import 'package:sleep_sentinel_ai/ai/event_detection/confidence_config.dart';
import 'package:sleep_sentinel_ai/ai/feature_extraction/audio_features.dart';

void main() {
  group('GaspChokeEventDetector', () {
    late GaspChokeEventDetector detector;

    setUp(() {
      detector = GaspChokeEventDetector();
    });

    test('requires minimum windows for detection', () {
      final features = [
        _createFeature(rmsEnergy: 0.5),
      ];

      final result = detector.process(features);
      expect(result.detected, isFalse);
      expect(result.confidence, equals(0.0));
    });

    test('detects sudden energy spike after silence', () {
      // Simulate silence followed by a gasp
      final features = [
        _createFeature(rmsEnergy: 0.005), // silence
        _createFeature(rmsEnergy: 0.005), // silence
        _createFeature(rmsEnergy: 0.005), // silence
        _createFeature(
          rmsEnergy: 0.8,
          spectralCentroid: 2000.0,
          zeroCrossingRate: 0.5,
        ), // gasp
      ];

      final result = detector.process(features);

      expect(result.confidence, greaterThan(0.0));
      expect(result.precededBySilence, isTrue);
      expect(result.eventType, equals('gasp_choke'));
    });

    test('returns low confidence without energy spike', () {
      // Steady moderate energy (no spike)
      final features = List<AudioFeatures>.generate(
        5,
        (i) => _createFeature(
          rmsEnergy: 0.3,
          spectralCentroid: 500.0,
          zeroCrossingRate: 0.1,
        ),
      );

      final result = detector.process(features);
      expect(result.confidence, lessThan(0.7));
      expect(result.suddenEnergySpike, isFalse);
    });

    test('confidence threshold default is from config', () {
      final config = ConfidenceConfig(gaspChokeThreshold: 0.8);
      final strictDetector = GaspChokeEventDetector(config: config);

      expect(strictDetector.confidenceThreshold, equals(0.8));
    });

    test('recordFalsePositive adjusts threshold', () {
      final initial = detector.confidenceThreshold;
      detector.recordFalsePositive();
      expect(detector.confidenceThreshold, greaterThan(initial));
    });

    test('reset clears counters', () {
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
