import 'package:equatable/equatable.dart';

/// Comprehensive report generated for a single night's sleep session.
class NightlySleepReport extends Equatable {
  final String id;
  final String sessionId;
  final DateTime generatedAt;
  final Duration totalSleepTime;
  final Duration timeInBed;
  final double sleepEfficiency;
  final int totalSnoreEvents;
  final Duration totalSnoreDuration;
  final int totalBreathingDisturbances;
  final int totalWakeEvents;
  final int totalMovementEvents;
  final double overallQualityScore;
  final double riskScore;
  final String riskLevel; // low, moderate, high
  final String? summary; // human-readable summary
  final List<String> recommendations;

  const NightlySleepReport({
    required this.id,
    required this.sessionId,
    required this.generatedAt,
    required this.totalSleepTime,
    required this.timeInBed,
    required this.sleepEfficiency,
    this.totalSnoreEvents = 0,
    this.totalSnoreDuration = Duration.zero,
    this.totalBreathingDisturbances = 0,
    this.totalWakeEvents = 0,
    this.totalMovementEvents = 0,
    required this.overallQualityScore,
    required this.riskScore,
    required this.riskLevel,
    this.summary,
    this.recommendations = const [],
  });

  @override
  List<Object?> get props => [
        id,
        sessionId,
        generatedAt,
        totalSleepTime,
        timeInBed,
        sleepEfficiency,
        totalSnoreEvents,
        totalSnoreDuration,
        totalBreathingDisturbances,
        totalWakeEvents,
        totalMovementEvents,
        overallQualityScore,
        riskScore,
        riskLevel,
        summary,
        recommendations,
      ];
}
