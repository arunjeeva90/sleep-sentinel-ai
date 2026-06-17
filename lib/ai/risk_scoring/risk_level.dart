/// Risk level classification for sleep health screening.
///
/// This is a SCREENING indicator only, not a medical diagnosis.
enum RiskLevel {
  /// Low risk - no significant indicators detected.
  low,

  /// Moderate risk - some indicators present, consider monitoring.
  moderate,

  /// High risk - multiple significant indicators, recommend consultation.
  high,
}

/// Extension methods for RiskLevel.
extension RiskLevelExtension on RiskLevel {
  /// Human-readable label.
  String get label {
    switch (this) {
      case RiskLevel.low:
        return 'Low';
      case RiskLevel.moderate:
        return 'Moderate';
      case RiskLevel.high:
        return 'High';
    }
  }

  /// Description for the user.
  String get description {
    switch (this) {
      case RiskLevel.low:
        return 'No significant sleep breathing indicators detected.';
      case RiskLevel.moderate:
        return 'Some indicators present. Consider continued monitoring.';
      case RiskLevel.high:
        return 'Multiple indicators detected. Consider consulting a healthcare provider.';
    }
  }
}
