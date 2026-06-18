import 'package:equatable/equatable.dart';

import 'risk_level.dart';

/// A single factor contributing to the risk score.
class ContributingFactor extends Equatable {
  /// Name of the factor (e.g., "Snoring Burden").
  final String name;

  /// The factor's individual score (0.0 to 1.0).
  final double score;

  /// Weight applied to this factor.
  final double weight;

  /// Human-readable description.
  final String description;

  const ContributingFactor({
    required this.name,
    required this.score,
    required this.weight,
    required this.description,
  });

  @override
  List<Object?> get props => [name, score, weight, description];
}

/// Result from the risk scoring engine.
class RiskScoreResult extends Equatable {
  /// Overall numeric risk score (0.0 to 1.0).
  final double numericScore;

  /// Classified risk level.
  final RiskLevel riskLevel;

  /// List of factors that contributed to the score.
  final List<ContributingFactor> contributingFactors;

  /// Generated disclaimer text.
  final String disclaimer;

  /// Timestamp of when this score was calculated.
  final DateTime calculatedAt;

  const RiskScoreResult({
    required this.numericScore,
    required this.riskLevel,
    required this.contributingFactors,
    required this.disclaimer,
    required this.calculatedAt,
  });

  @override
  List<Object?> get props => [
        numericScore,
        riskLevel,
        contributingFactors,
        disclaimer,
        calculatedAt,
      ];
}
