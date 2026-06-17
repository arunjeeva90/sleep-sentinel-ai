/// Risk scoring module for sleep health assessment.
///
/// Combines multiple indicators into a risk level assessment:
/// - Suspected disturbance count
/// - Snoring burden and intensity
/// - Pattern analysis
/// - Wake count
/// - Morning symptom correlation
library;

export 'risk_score_engine.dart';
export 'risk_level.dart';
export 'risk_score_result.dart';
