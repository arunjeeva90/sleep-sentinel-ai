import 'package:equatable/equatable.dart';

/// Represents the user's subjective morning check-in responses.
class MorningCheckIn extends Equatable {
  final String id;
  final String sessionId;
  final DateTime timestamp;
  final int sleepQualityRating; // 1-5
  final bool wokeUpRefreshed;
  final bool noticedSnoring;
  final bool partnerReportedSnoring;
  final bool feltChokingOrGasping;
  final bool hadDryMouth;
  final bool hadHeadache;
  final String? notes;

  const MorningCheckIn({
    required this.id,
    required this.sessionId,
    required this.timestamp,
    required this.sleepQualityRating,
    this.wokeUpRefreshed = false,
    this.noticedSnoring = false,
    this.partnerReportedSnoring = false,
    this.feltChokingOrGasping = false,
    this.hadDryMouth = false,
    this.hadHeadache = false,
    this.notes,
  });

  @override
  List<Object?> get props => [
        id,
        sessionId,
        timestamp,
        sleepQualityRating,
        wokeUpRefreshed,
        noticedSnoring,
        partnerReportedSnoring,
        feltChokingOrGasping,
        hadDryMouth,
        hadHeadache,
        notes,
      ];
}
