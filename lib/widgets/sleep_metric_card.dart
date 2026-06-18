import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Displays a metric with icon, value, label, and optional trend indicator.
class SleepMetricCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final double? trendValue;
  final Color? iconColor;
  final Color? valueColor;

  const SleepMetricCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.trendValue,
    this.iconColor,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: iconColor ?? AppColors.cyan,
                  size: 24,
                ),
                if (trendValue != null) ...[
                  const Spacer(),
                  _buildTrendIndicator(),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: valueColor ?? theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendIndicator() {
    if (trendValue == null) return const SizedBox.shrink();

    final isPositive = trendValue! > 0;
    final isNeutral = trendValue == 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isNeutral
              ? Icons.remove
              : (isPositive ? Icons.trending_up : Icons.trending_down),
          size: 16,
          color: isNeutral
              ? AppColors.amber
              : (isPositive ? AppColors.success : AppColors.red),
        ),
        const SizedBox(width: 2),
        Text(
          '${isPositive ? '+' : ''}${(trendValue! * 100).toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 11,
            color: isNeutral
                ? AppColors.amber
                : (isPositive ? AppColors.success : AppColors.red),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
