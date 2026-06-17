import 'package:equatable/equatable.dart';

/// Represents a single night's sleep monitoring session.
class SleepSession extends Equatable {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration? totalDuration;
  final int snoreEventCount;
  final int breathingDisturbanceCount;
  final int wakeEventCount;
  final int movementEventCount;
  final double? overallSleepQualityScore;
  final double? riskScore;
  final String? riskLevel; // low, moderate, high
  final bool isActive;
  final DateTime createdAt;

  const SleepSession({
    required this.id,
    required this.startTime,
    this.endTime,
    this.totalDuration,
    this.snoreEventCount = 0,
    this.breathingDisturbanceCount = 0,
    this.wakeEventCount = 0,
    this.movementEventCount = 0,
    this.overallSleepQualityScore,
    this.riskScore,
    this.riskLevel,
    this.isActive = false,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        startTime,
        endTime,
        totalDuration,
        snoreEventCount,
        breathingDisturbanceCount,
        wakeEventCount,
        movementEventCount,
        overallSleepQualityScore,
        riskScore,
        riskLevel,
        isActive,
        createdAt,
      ];
}
