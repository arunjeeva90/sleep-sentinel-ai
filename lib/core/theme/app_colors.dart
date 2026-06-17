import 'package:flutter/material.dart';

/// Sleep Sentinel AI color palette.
///
/// Dark mode: deep navy backgrounds with violet/cyan accents.
/// Light mode: clean whites with the same accent palette.
class AppColors {
  AppColors._();

  // Primary palette
  static const Color deepNavy = Color(0xFF0A1128);
  static const Color softBlue = Color(0xFF1B2838);
  static const Color violet = Color(0xFF6C63FF);
  static const Color cyan = Color(0xFF00BCD4);
  static const Color amber = Color(0xFFFFC107);
  static const Color red = Color(0xFFFF5252);

  // Dark mode surfaces
  static const Color darkBackground = deepNavy;
  static const Color darkSurface = softBlue;
  static const Color darkCard = Color(0xFF1E3048);
  static const Color darkDivider = Color(0xFF2A3F5F);

  // Light mode surfaces
  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightSurface = Colors.white;
  static const Color lightCard = Colors.white;
  static const Color lightDivider = Color(0xFFE0E6ED);

  // Text colors - dark mode
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB0BEC5);
  static const Color darkTextTertiary = Color(0xFF78909C);

  // Text colors - light mode
  static const Color lightTextPrimary = Color(0xFF1A1A2E);
  static const Color lightTextSecondary = Color(0xFF546E7A);
  static const Color lightTextTertiary = Color(0xFF90A4AE);

  // Risk colors
  static const Color riskLow = Color(0xFF4CAF50);
  static const Color riskModerate = amber;
  static const Color riskHigh = red;

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = amber;
  static const Color error = red;
  static const Color info = cyan;
}
