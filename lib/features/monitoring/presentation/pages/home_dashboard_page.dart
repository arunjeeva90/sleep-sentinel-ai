import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/demo_mode/presentation/pages/demo_data_provider.dart';
import '../../../../widgets/gradient_card.dart';
import '../../../../widgets/risk_level_badge.dart';
import '../../../../widgets/sleep_metric_card.dart';

/// Main home dashboard showing sleep summary and quick actions.
class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final report = DemoDataProvider.sampleReport;
    final sessions = DemoDataProvider.sampleSessions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Sentinel AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go(AppRoutes.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Quick start card
            GradientCard(
              colors: [
                AppColors.violet.withOpacity(0.9),
                AppColors.cyan.withOpacity(0.7),
              ],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.nightlight_round,
                          color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Ready for tonight?',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Start monitoring to track your sleep quality and detect any disturbances.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => context.go(AppRoutes.monitoring),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Monitoring'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.violet,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Last Night Summary
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Last Night',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.sleepReport),
                  child: const Text('View Report'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Risk level
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Risk Assessment',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          RiskLevelBadge(riskLevel: report.riskLevel),
                          const SizedBox(height: 8),
                          Text(
                            'Sleep Quality: ${(report.overallQualityScore * 100).toInt()}%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.violet.withOpacity(0.1),
                      ),
                      child: Center(
                        child: Text(
                          '${(report.overallQualityScore * 100).toInt()}',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: AppColors.violet,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Metric cards grid
            Row(
              children: [
                Expanded(
                  child: SleepMetricCard(
                    icon: Icons.access_time,
                    value: '7h 30m',
                    label: 'Sleep Duration',
                    trendValue: 0.05,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SleepMetricCard(
                    icon: Icons.volume_up,
                    value: '${report.totalSnoreEvents}',
                    label: 'Snore Events',
                    iconColor: AppColors.violet,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SleepMetricCard(
                    icon: Icons.air,
                    value: '${report.totalBreathingDisturbances}',
                    label: 'Disturbances',
                    iconColor: AppColors.amber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SleepMetricCard(
                    icon: Icons.hotel,
                    value: '${(report.sleepEfficiency * 100).toInt()}%',
                    label: 'Efficiency',
                    trendValue: 0.02,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Trends mini chart
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weekly Trend',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.trends),
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 120,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            getTitlesWidget: (value, meta) {
                              const days = [
                                'Mon', 'Tue', 'Wed', 'Thu',
                                'Fri', 'Sat', 'Sun'
                              ];
                              if (value.toInt() < days.length) {
                                return Text(
                                  days[value.toInt()],
                                  style: theme.textTheme.labelSmall,
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minY: 0,
                      maxY: 1,
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            sessions.length,
                            (i) => FlSpot(
                              i.toDouble(),
                              sessions[sessions.length - 1 - i]
                                      .overallSleepQualityScore ??
                                  0.5,
                            ),
                          ),
                          isCurved: true,
                          color: AppColors.cyan,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.cyan.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Quick actions
            Text(
              'Quick Actions',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.tune,
                    label: 'Calibrate Room',
                    onTap: () => context.go(AppRoutes.roomCalibration),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.wb_sunny_outlined,
                    label: 'Morning Check-in',
                    onTap: () => context.go(AppRoutes.morningCheckin),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.description_outlined,
                    label: 'Doctor Report',
                    onTap: () => context.go(AppRoutes.doctorReportExport),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Tip
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline,
                        color: AppColors.amber, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sleep Tip',
                              style: theme.textTheme.titleSmall),
                          const SizedBox(height: 4),
                          Text(
                            'Maintaining a consistent sleep schedule helps improve overall sleep quality.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: AppColors.cyan, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.labelSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
