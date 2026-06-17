import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Displays a risk level badge (Low/Moderate/High) with appropriate colors.
class RiskLevelBadge extends StatelessWidget {
  final String riskLevel;
  final bool showIcon;
  final double? fontSize;

  const RiskLevelBadge({
    super.key,
    required this.riskLevel,
    this.showIcon = true,
    this.fontSize,
  });

  Color get _color {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return AppColors.riskLow;
      case 'moderate':
        return AppColors.riskModerate;
      case 'high':
        return AppColors.riskHigh;
      default:
        return AppColors.riskLow;
    }
  }

  IconData get _icon {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return Icons.check_circle_outline;
      case 'moderate':
        return Icons.warning_amber_rounded;
      case 'high':
        return Icons.error_outline;
      default:
        return Icons.help_outline;
    }
  }

  String get _label {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return 'Low Risk';
      case 'moderate':
        return 'Moderate Risk';
      case 'high':
        return 'High Risk';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _color.withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(_icon, color: _color, size: fontSize ?? 16),
            const SizedBox(width: 6),
          ],
          Text(
            _label,
            style: TextStyle(
              color: _color,
              fontSize: fontSize ?? 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
