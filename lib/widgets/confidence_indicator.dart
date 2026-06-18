import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Shows AI confidence level as a visual indicator.
class ConfidenceIndicator extends StatelessWidget {
  final double confidence;
  final bool showLabel;
  final double height;
  final double? width;

  const ConfidenceIndicator({
    super.key,
    required this.confidence,
    this.showLabel = true,
    this.height = 6,
    this.width,
  });

  Color get _color {
    if (confidence >= 0.8) return AppColors.success;
    if (confidence >= 0.6) return AppColors.cyan;
    if (confidence >= 0.4) return AppColors.amber;
    return AppColors.red;
  }

  String get _label {
    if (confidence >= 0.8) return 'High confidence';
    if (confidence >= 0.6) return 'Good confidence';
    if (confidence >= 0.4) return 'Moderate confidence';
    return 'Low confidence';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _color,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(confidence * 100).toInt()}%',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: SizedBox(
            width: width,
            height: height,
            child: LinearProgressIndicator(
              value: confidence,
              backgroundColor:
                  theme.colorScheme.onSurface.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(_color),
            ),
          ),
        ),
      ],
    );
  }
}
