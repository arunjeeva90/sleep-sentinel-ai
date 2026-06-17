import 'package:equatable/equatable.dart';

/// Aggregated trend data over a period of time.
class TrendSummary extends Equatable {
  final String id;
  final DateTime periodStart;
  final DateTime periodEnd;
  final int totalNights;
  final double averageSleepQuality;
  final double averageRiskScore;
  final double averageSnoreEventsPerNight;
  final double averageBreathingDisturbancesPerNight;
  final Duration averageSleepDuration;
  final double sleepEfficiencyTrend; // positive = improving, negative = declining
  final String overallTrend; // improving, stable, declining

  const TrendSummary({
    required this.id,
    required this.periodStart,
    required this.periodEnd,
    required this.totalNights,
    required this.averageSleepQuality,
    required this.averageRiskScore,
    required this.averageSnoreEventsPerNight,
    required this.averageBreathingDisturbancesPerNight,
    required this.averageSleepDuration,
    required this.sleepEfficiencyTrend,
    required this.overallTrend,
  });

  @override
  List<Object?> get props => [
        id,
        periodStart,
        periodEnd,
        totalNights,
        averageSleepQuality,
        averageRiskScore,
        averageSnoreEventsPerNight,
        averageBreathingDisturbancesPerNight,
        averageSleepDuration,
        sleepEfficiencyTrend,
        overallTrend,
      ];
}
