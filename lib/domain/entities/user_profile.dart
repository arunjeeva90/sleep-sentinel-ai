import 'package:equatable/equatable.dart';

/// Represents a user's health profile for sleep monitoring context.
class UserProfile extends Equatable {
  final String id;
  final String? name;
  final int? age;
  final double? weightKg;
  final double? heightCm;
  final String? gender;
  final bool hasBeenDiagnosedWithSleepApnea;
  final bool snoresRegularly;
  final bool hasHighBloodPressure;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    this.name,
    this.age,
    this.weightKg,
    this.heightCm,
    this.gender,
    this.hasBeenDiagnosedWithSleepApnea = false,
    this.snoresRegularly = false,
    this.hasHighBloodPressure = false,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        age,
        weightKg,
        heightCm,
        gender,
        hasBeenDiagnosedWithSleepApnea,
        snoresRegularly,
        hasHighBloodPressure,
        createdAt,
        updatedAt,
      ];
}
