import 'risk_level.dart';
import 'risk_score_result.dart';

/// Input data for risk score calculation.
class RiskScoreInput {
  /// Number of suspected breathing disturbance events.
  final int suspectedDisturbanceCount;

  /// Total minutes of detected snoring.
  final double snoringBurdenMinutes;

  /// Average snoring intensity (0.0 to 1.0).
  final double averageSnoringIntensity;

  /// Peak snoring intensity (0.0 to 1.0).
  final double peakSnoringIntensity;

  /// Regularity score for event patterns (0.0 to 1.0).
  final double patternRegularity;

  /// Number of wake events during the session.
  final int wakeCount;

  /// Total sleep duration in minutes.
  final double totalSleepMinutes;

  /// Morning symptom severity (0.0 = none, 1.0 = severe).
  final double morningSymptomSeverity;

  /// Whether morning headache was reported.
  final bool morningHeadache;

  /// How refreshed the user feels (1 = very tired, 5 = refreshed).
  final int? refreshednessRating;

  const RiskScoreInput({
    this.suspectedDisturbanceCount = 0,
    this.snoringBurdenMinutes = 0.0,
    this.averageSnoringIntensity = 0.0,
    this.peakSnoringIntensity = 0.0,
    this.patternRegularity = 0.0,
    this.wakeCount = 0,
    this.totalSleepMinutes = 0.0,
    this.morningSymptomSeverity = 0.0,
    this.morningHeadache = false,
    this.refreshednessRating,
  });
}

/// Engine that computes a composite risk score from multiple indicators.
///
/// Combines:
/// - Suspected disturbance count
/// - Snoring burden (total minutes)
/// - Snoring intensity (average and peak)
/// - Pattern analysis (regularity of events)
/// - Wake count
/// - Morning symptom correlation
///
/// Output: RiskLevel (Low/Moderate/High) with numeric score and
/// contributing factors list.
///
/// DISCLAIMER: This is a screening tool only and does NOT provide
/// medical diagnoses. Users should consult healthcare professionals
/// for any health concerns.
class RiskScoreEngine {
  /// Threshold for moderate risk level (score >= this = moderate).
  final double moderateThreshold;

  /// Threshold for high risk level (score >= this = high).
  final double highThreshold;

  /// Weights for each contributing factor.
  final Map<String, double> weights;

  RiskScoreEngine({
    this.moderateThreshold = 0.35,
    this.highThreshold = 0.65,
    Map<String, double>? weights,
  }) : weights = weights ??
            const {
              'disturbance_count': 0.25,
              'snoring_burden': 0.15,
              'snoring_intensity': 0.15,
              'pattern_regularity': 0.15,
              'wake_count': 0.10,
              'morning_symptoms': 0.20,
            };

  /// Calculates the risk score from the input data.
  RiskScoreResult calculateScore(RiskScoreInput input) {
    final factors = <ContributingFactor>[];

    // Factor 1: Suspected disturbance count
    final disturbanceScore = _scoreDisturbanceCount(
      input.suspectedDisturbanceCount,
      input.totalSleepMinutes,
    );
    factors.add(ContributingFactor(
      name: 'Suspected Disturbances',
      score: disturbanceScore,
      weight: weights['disturbance_count'] ?? 0.25,
      description: _describeDisturbances(
        input.suspectedDisturbanceCount,
        input.totalSleepMinutes,
      ),
    ));

    // Factor 2: Snoring burden
    final snoringBurdenScore = _scoreSnoringBurden(
      input.snoringBurdenMinutes,
      input.totalSleepMinutes,
    );
    factors.add(ContributingFactor(
      name: 'Snoring Burden',
      score: snoringBurdenScore,
      weight: weights['snoring_burden'] ?? 0.15,
      description: _describeSnoringBurden(input.snoringBurdenMinutes),
    ));

    // Factor 3: Snoring intensity
    final intensityScore = _scoreSnoringIntensity(
      input.averageSnoringIntensity,
      input.peakSnoringIntensity,
    );
    factors.add(ContributingFactor(
      name: 'Snoring Intensity',
      score: intensityScore,
      weight: weights['snoring_intensity'] ?? 0.15,
      description: _describeSnoringIntensity(
        input.averageSnoringIntensity,
        input.peakSnoringIntensity,
      ),
    ));

    // Factor 4: Pattern regularity
    final patternScore = input.patternRegularity;
    factors.add(ContributingFactor(
      name: 'Pattern Regularity',
      score: patternScore,
      weight: weights['pattern_regularity'] ?? 0.15,
      description: _describePatternRegularity(input.patternRegularity),
    ));

    // Factor 5: Wake count
    final wakeScore = _scoreWakeCount(input.wakeCount, input.totalSleepMinutes);
    factors.add(ContributingFactor(
      name: 'Wake Events',
      score: wakeScore,
      weight: weights['wake_count'] ?? 0.10,
      description: '${input.wakeCount} wake events detected.',
    ));

    // Factor 6: Morning symptoms
    final symptomScore = _scoreMorningSymptoms(
      input.morningSymptomSeverity,
      input.morningHeadache,
      input.refreshednessRating,
    );
    factors.add(ContributingFactor(
      name: 'Morning Symptoms',
      score: symptomScore,
      weight: weights['morning_symptoms'] ?? 0.20,
      description: _describeMorningSymptoms(
        input.morningSymptomSeverity,
        input.morningHeadache,
      ),
    ));

    // Compute weighted score
    double numericScore = 0.0;
    for (final factor in factors) {
      numericScore += factor.score * factor.weight;
    }
    numericScore = numericScore.clamp(0.0, 1.0);

    // Determine risk level
    final riskLevel = _classifyRiskLevel(numericScore);

    return RiskScoreResult(
      numericScore: numericScore,
      riskLevel: riskLevel,
      contributingFactors: factors,
      disclaimer: generateDisclaimer(riskLevel),
      calculatedAt: DateTime.now(),
    );
  }

  /// Classifies the numeric score into a risk level.
  RiskLevel _classifyRiskLevel(double score) {
    if (score >= highThreshold) return RiskLevel.high;
    if (score >= moderateThreshold) return RiskLevel.moderate;
    return RiskLevel.low;
  }

  /// Generates appropriate disclaimer text based on risk level.
  String generateDisclaimer(RiskLevel level) {
    const baseDisclaimer =
        'This assessment is for informational and screening purposes only. '
        'It is NOT a medical diagnosis. Sleep Sentinel AI is not a medical '
        'device and should not be used as a substitute for professional '
        'medical advice, diagnosis, or treatment.';

    switch (level) {
      case RiskLevel.low:
        return '$baseDisclaimer\n\n'
            'Your screening results show no significant indicators at this time.';
      case RiskLevel.moderate:
        return '$baseDisclaimer\n\n'
            'Some indicators were detected during screening. Consider '
            'discussing your sleep patterns with a healthcare provider if '
            'you have ongoing concerns.';
      case RiskLevel.high:
        return '$baseDisclaimer\n\n'
            'Multiple indicators were detected. We recommend consulting '
            'with a healthcare provider or sleep specialist for a proper '
            'clinical evaluation.';
    }
  }

  double _scoreDisturbanceCount(int count, double sleepMinutes) {
    if (sleepMinutes <= 0) return 0.0;
    // AHI-like metric: events per hour
    final eventsPerHour = (count / sleepMinutes) * 60;
    // Scale: 0-5/hr = low, 5-15/hr = moderate, >15/hr = high
    if (eventsPerHour >= 15) return 1.0;
    if (eventsPerHour >= 5) return 0.5 + (eventsPerHour - 5) / 20;
    return eventsPerHour / 10;
  }

  double _scoreSnoringBurden(double snoringMinutes, double sleepMinutes) {
    if (sleepMinutes <= 0) return 0.0;
    final percentage = snoringMinutes / sleepMinutes;
    // >50% of sleep spent snoring = max score
    return (percentage * 2).clamp(0.0, 1.0);
  }

  double _scoreSnoringIntensity(double average, double peak) {
    return ((average * 0.6 + peak * 0.4)).clamp(0.0, 1.0);
  }

  double _scoreWakeCount(int count, double sleepMinutes) {
    if (sleepMinutes <= 0) return 0.0;
    final wakesPerHour = (count / sleepMinutes) * 60;
    // 0-2/hr normal, 2-5/hr moderate, >5/hr high
    return (wakesPerHour / 5).clamp(0.0, 1.0);
  }

  double _scoreMorningSymptoms(
      double severity, bool headache, int? refreshedness) {
    double score = severity;
    if (headache) score += 0.2;
    if (refreshedness != null && refreshedness <= 2) {
      score += 0.2;
    }
    return score.clamp(0.0, 1.0);
  }

  String _describeDisturbances(int count, double sleepMinutes) {
    if (sleepMinutes <= 0) return 'No sleep data available.';
    final perHour = ((count / sleepMinutes) * 60).toStringAsFixed(1);
    return '$count suspected disturbances detected ($perHour per hour).';
  }

  String _describeSnoringBurden(double minutes) {
    return 'Total snoring duration: ${minutes.toStringAsFixed(0)} minutes.';
  }

  String _describeSnoringIntensity(double average, double peak) {
    final avgPct = (average * 100).toStringAsFixed(0);
    final peakPct = (peak * 100).toStringAsFixed(0);
    return 'Average intensity: $avgPct%, Peak: $peakPct%.';
  }

  String _describePatternRegularity(double regularity) {
    if (regularity > 0.7) {
      return 'Highly regular pattern detected (periodic events).';
    } else if (regularity > 0.4) {
      return 'Moderately regular event pattern.';
    }
    return 'Irregular/sporadic events.';
  }

  String _describeMorningSymptoms(double severity, bool headache) {
    final parts = <String>[];
    if (severity > 0.5) parts.add('significant symptoms reported');
    if (headache) parts.add('morning headache');
    if (parts.isEmpty) return 'No significant morning symptoms.';
    return 'Morning: ${parts.join(', ')}.';
  }
}
