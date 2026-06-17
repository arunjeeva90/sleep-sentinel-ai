import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/ai/risk_scoring/risk_score_engine.dart';
import 'package:sleep_sentinel_ai/ai/risk_scoring/risk_level.dart';

void main() {
  group('RiskScoreEngine', () {
    late RiskScoreEngine engine;

    setUp(() {
      engine = RiskScoreEngine();
    });

    test('returns low risk for minimal input', () {
      const input = RiskScoreInput(
        suspectedDisturbanceCount: 0,
        snoringBurdenMinutes: 0,
        averageSnoringIntensity: 0,
        peakSnoringIntensity: 0,
        patternRegularity: 0,
        wakeCount: 0,
        totalSleepMinutes: 420,
        morningSymptomSeverity: 0,
        morningHeadache: false,
      );

      final result = engine.calculateScore(input);

      expect(result.riskLevel, equals(RiskLevel.low));
      expect(result.numericScore, lessThan(0.35));
    });

    test('returns high risk for severe input', () {
      const input = RiskScoreInput(
        suspectedDisturbanceCount: 60, // 60 events in 7 hours = ~8.5/hr
        snoringBurdenMinutes: 200, // snoring > 50% of sleep
        averageSnoringIntensity: 0.8,
        peakSnoringIntensity: 0.95,
        patternRegularity: 0.9,
        wakeCount: 20,
        totalSleepMinutes: 420,
        morningSymptomSeverity: 0.9,
        morningHeadache: true,
        refreshednessRating: 1,
      );

      final result = engine.calculateScore(input);

      expect(result.riskLevel, equals(RiskLevel.high));
      expect(result.numericScore, greaterThanOrEqualTo(0.65));
    });

    test('returns moderate risk for moderate input', () {
      const input = RiskScoreInput(
        suspectedDisturbanceCount: 25,
        snoringBurdenMinutes: 80,
        averageSnoringIntensity: 0.4,
        peakSnoringIntensity: 0.6,
        patternRegularity: 0.5,
        wakeCount: 5,
        totalSleepMinutes: 420,
        morningSymptomSeverity: 0.4,
        morningHeadache: false,
      );

      final result = engine.calculateScore(input);

      expect(result.riskLevel, equals(RiskLevel.moderate));
      expect(result.numericScore, greaterThanOrEqualTo(0.35));
      expect(result.numericScore, lessThan(0.65));
    });

    test('all risk levels are reachable', () {
      // Low
      final lowResult = engine.calculateScore(const RiskScoreInput(
        totalSleepMinutes: 420,
      ));
      expect(lowResult.riskLevel, equals(RiskLevel.low));

      // High
      final highResult = engine.calculateScore(const RiskScoreInput(
        suspectedDisturbanceCount: 100,
        snoringBurdenMinutes: 300,
        averageSnoringIntensity: 1.0,
        peakSnoringIntensity: 1.0,
        patternRegularity: 1.0,
        wakeCount: 30,
        totalSleepMinutes: 420,
        morningSymptomSeverity: 1.0,
        morningHeadache: true,
        refreshednessRating: 1,
      ));
      expect(highResult.riskLevel, equals(RiskLevel.high));

      // Moderate (between thresholds)
      final modResult = engine.calculateScore(const RiskScoreInput(
        suspectedDisturbanceCount: 40,
        snoringBurdenMinutes: 100,
        averageSnoringIntensity: 0.5,
        peakSnoringIntensity: 0.7,
        patternRegularity: 0.5,
        wakeCount: 8,
        totalSleepMinutes: 420,
        morningSymptomSeverity: 0.4,
        morningHeadache: false,
      ));
      expect(modResult.riskLevel, equals(RiskLevel.moderate));
    });

    test('numeric score is clamped between 0.0 and 1.0', () {
      // Max input
      final result = engine.calculateScore(const RiskScoreInput(
        suspectedDisturbanceCount: 200,
        snoringBurdenMinutes: 500,
        averageSnoringIntensity: 1.0,
        peakSnoringIntensity: 1.0,
        patternRegularity: 1.0,
        wakeCount: 100,
        totalSleepMinutes: 420,
        morningSymptomSeverity: 1.0,
        morningHeadache: true,
        refreshednessRating: 1,
      ));

      expect(result.numericScore, lessThanOrEqualTo(1.0));
      expect(result.numericScore, greaterThanOrEqualTo(0.0));
    });

    test('result contains contributing factors', () {
      const input = RiskScoreInput(
        suspectedDisturbanceCount: 10,
        snoringBurdenMinutes: 30,
        totalSleepMinutes: 420,
      );

      final result = engine.calculateScore(input);

      expect(result.contributingFactors, isNotEmpty);
      expect(result.contributingFactors.length, equals(6));

      // Check that all factor names are present
      final names = result.contributingFactors.map((f) => f.name).toList();
      expect(names, contains('Suspected Disturbances'));
      expect(names, contains('Snoring Burden'));
      expect(names, contains('Snoring Intensity'));
      expect(names, contains('Pattern Regularity'));
      expect(names, contains('Wake Events'));
      expect(names, contains('Morning Symptoms'));
    });

    test('result contains disclaimer', () {
      final result = engine.calculateScore(const RiskScoreInput(
        totalSleepMinutes: 420,
      ));

      expect(result.disclaimer, isNotEmpty);
      expect(result.disclaimer, contains('NOT a medical diagnosis'));
    });

    test('custom thresholds work correctly', () {
      final customEngine = RiskScoreEngine(
        moderateThreshold: 0.1,
        highThreshold: 0.5,
      );

      // Should be moderate with the lower threshold
      final result = customEngine.calculateScore(const RiskScoreInput(
        suspectedDisturbanceCount: 10,
        snoringBurdenMinutes: 40,
        totalSleepMinutes: 420,
        morningSymptomSeverity: 0.3,
      ));

      // With a moderate threshold of 0.1, this should at least be moderate
      expect(result.numericScore, greaterThanOrEqualTo(0.1));
      expect(result.riskLevel, isNot(equals(RiskLevel.low)));
    });

    test('handles zero sleep duration gracefully', () {
      const input = RiskScoreInput(
        suspectedDisturbanceCount: 5,
        totalSleepMinutes: 0,
      );

      final result = engine.calculateScore(input);
      expect(result.numericScore, greaterThanOrEqualTo(0.0));
      expect(result.numericScore, lessThanOrEqualTo(1.0));
    });
  });
}
