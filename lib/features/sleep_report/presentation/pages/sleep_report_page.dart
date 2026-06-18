import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/demo_mode/presentation/pages/demo_data_provider.dart';
import '../../../../widgets/risk_level_badge.dart';
import '../../../../widgets/sleep_metric_card.dart';
import '../../../../widgets/sleep_timeline_chart.dart';

/// Nightly sleep report with timeline, events, risk assessment.
class SleepReportPage extends StatelessWidget {
  const SleepReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final report = DemoDataProvider.sampleReport;
    final snoreEvents = DemoDataProvider.sampleSnoreEvents;
    final breathingDisturbances = DemoDataProvider.sampleBreathingDisturbances;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Report'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.homeDashboard),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date header
            Text(
              'January 15, 2024',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 16),

            // Sleep Timeline
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sleep Timeline',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '10:30 PM - 6:00 AM',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SleepTimelineChart(
                      segments: [
                        const TimelineSegment(
                            startHour: 0, endHour: 0.5, type: 'light_sleep'),
                        const TimelineSegment(
                            startHour: 0.5, endHour: 1.5, type: 'deep_sleep'),
                        const TimelineSegment(
                            startHour: 1.5, endHour: 2, type: 'rem'),
                        const TimelineSegment(
                            startHour: 2, endHour: 2.5, type: 'light_sleep'),
                        const TimelineSegment(
                            startHour: 2.5, endHour: 3, type: 'wake'),
                        const TimelineSegment(
                            startHour: 3, endHour: 4, type: 'deep_sleep'),
                        const TimelineSegment(
                            startHour: 4, endHour: 5, type: 'rem'),
                        const TimelineSegment(
                            startHour: 5, endHour: 6, type: 'light_sleep'),
                        const TimelineSegment(
                            startHour: 6, endHour: 7, type: 'deep_sleep'),
                        const TimelineSegment(
                            startHour: 7, endHour: 7.5, type: 'light_sleep'),
                      ],
                      height: 180,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Event Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Event Summary',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _EventSummaryRow(
                      icon: Icons.volume_up,
                      color: AppColors.violet,
                      label: 'Snoring Episodes',
                      value: '${snoreEvents.length}',
                      subtitle:
                          'Total duration: ${report.totalSnoreDuration.inMinutes} min',
                    ),
                    const Divider(height: 24),
                    _EventSummaryRow(
                      icon: Icons.air,
                      color: AppColors.red,
                      label: 'Breathing Disturbances',
                      value: '${breathingDisturbances.length}',
                      subtitle: 'Suspected events detected',
                    ),
                    const Divider(height: 24),
                    _EventSummaryRow(
                      icon: Icons.visibility,
                      color: AppColors.amber,
                      label: 'Wake Events',
                      value: '${report.totalWakeEvents}',
                      subtitle: 'Brief awakenings during the night',
                    ),
                    const Divider(height: 24),
                    _EventSummaryRow(
                      icon: Icons.swap_horiz,
                      color: AppColors.cyan,
                      label: 'Movements',
                      value: '${report.totalMovementEvents}',
                      subtitle: 'Position changes and restlessness',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Risk Assessment
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Risk Assessment',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        RiskLevelBadge(riskLevel: report.riskLevel),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      report.summary ?? '',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),

                    // Medical disclaimer
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.amber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.amber.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline,
                              color: AppColors.amber, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'This is a screening tool, not a medical diagnosis. '
                              'Please consult a healthcare professional for proper evaluation.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.amber,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Metrics grid
            Row(
              children: [
                Expanded(
                  child: SleepMetricCard(
                    icon: Icons.access_time,
                    value: '${report.totalSleepTime.inHours}h ${report.totalSleepTime.inMinutes % 60}m',
                    label: 'Total Sleep',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SleepMetricCard(
                    icon: Icons.hotel,
                    value: '${(report.sleepEfficiency * 100).toInt()}%',
                    label: 'Efficiency',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SleepMetricCard(
                    icon: Icons.bed,
                    value: '${report.timeInBed.inHours}h ${report.timeInBed.inMinutes % 60}m',
                    label: 'Time in Bed',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SleepMetricCard(
                    icon: Icons.star,
                    value: '${(report.overallQualityScore * 100).toInt()}%',
                    label: 'Quality Score',
                    iconColor: AppColors.amber,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Recommendations
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommendations',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...report.recommendations.map(
                      (rec) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb_outline,
                                color: AppColors.amber, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                rec,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // View event details
            OutlinedButton.icon(
              onPressed: () => context.go(AppRoutes.eventDetails),
              icon: const Icon(Icons.list),
              label: const Text('View Individual Events'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventSummaryRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String subtitle;

  const _EventSummaryRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
