import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/demo_mode/presentation/pages/demo_data_provider.dart';

/// Doctor report export screen with preview, options, and share.
class DoctorReportExportPage extends StatefulWidget {
  const DoctorReportExportPage({super.key});

  @override
  State<DoctorReportExportPage> createState() =>
      _DoctorReportExportPageState();
}

class _DoctorReportExportPageState extends State<DoctorReportExportPage> {
  DateTime _startDate = DateTime(2024, 1, 9);
  DateTime _endDate = DateTime(2024, 1, 15);
  bool _includeSnoring = true;
  bool _includeBreathing = true;
  bool _includeMovement = true;
  bool _includeCheckIns = true;
  bool _includeTrends = true;
  bool _includeRiskScores = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trendSummary = DemoDataProvider.sampleTrendSummary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Report'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.homeDashboard),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Medical disclaimer at the top
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.amber.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.medical_information,
                          color: AppColors.amber, size: 24),
                      const SizedBox(width: 12),
                      Text(
                        'Medical Disclaimer',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This is a screening tool, not a medical diagnosis. '
                    'This report is intended to support, not replace, '
                    'a consultation with a healthcare professional. '
                    'Results should be interpreted by a qualified clinician.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.amber,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Date range
            Text(
              'Date Range',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectDate(isStart: true),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('From',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.6),
                                )),
                            const SizedBox(height: 4),
                            Text(
                              '${_startDate.month}/${_startDate.day}/${_startDate.year}',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_forward, size: 16),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectDate(isStart: false),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('To',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.6),
                                )),
                            const SizedBox(height: 4),
                            Text(
                              '${_endDate.month}/${_endDate.day}/${_endDate.year}',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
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

            const SizedBox(height: 24),

            // What to include
            Text(
              'Include in Report',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  CheckboxListTile(
                    value: _includeSnoring,
                    onChanged: (v) =>
                        setState(() => _includeSnoring = v ?? true),
                    title: const Text('Snoring Data'),
                    subtitle: const Text('Events, duration, intensity'),
                    activeColor: AppColors.violet,
                  ),
                  CheckboxListTile(
                    value: _includeBreathing,
                    onChanged: (v) =>
                        setState(() => _includeBreathing = v ?? true),
                    title: const Text('Breathing Disturbances'),
                    subtitle: const Text('Suspected apnea events'),
                    activeColor: AppColors.violet,
                  ),
                  CheckboxListTile(
                    value: _includeMovement,
                    onChanged: (v) =>
                        setState(() => _includeMovement = v ?? true),
                    title: const Text('Movement & Wake Events'),
                    subtitle: const Text('Sleep disruptions'),
                    activeColor: AppColors.violet,
                  ),
                  CheckboxListTile(
                    value: _includeCheckIns,
                    onChanged: (v) =>
                        setState(() => _includeCheckIns = v ?? true),
                    title: const Text('Morning Check-ins'),
                    subtitle: const Text('Subjective reports'),
                    activeColor: AppColors.violet,
                  ),
                  CheckboxListTile(
                    value: _includeTrends,
                    onChanged: (v) =>
                        setState(() => _includeTrends = v ?? true),
                    title: const Text('Trend Analysis'),
                    subtitle: const Text('Weekly/monthly patterns'),
                    activeColor: AppColors.violet,
                  ),
                  CheckboxListTile(
                    value: _includeRiskScores,
                    onChanged: (v) =>
                        setState(() => _includeRiskScores = v ?? true),
                    title: const Text('Risk Scores'),
                    subtitle: const Text('AI-generated risk assessments'),
                    activeColor: AppColors.violet,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Report Preview
            Text(
              'Report Preview',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.description,
                            color: AppColors.violet, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Sleep Monitoring Report',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _PreviewRow(
                        label: 'Period',
                        value:
                            '${trendSummary.totalNights} nights monitored'),
                    _PreviewRow(
                        label: 'Avg Sleep Quality',
                        value:
                            '${(trendSummary.averageSleepQuality * 100).toInt()}%'),
                    _PreviewRow(
                        label: 'Avg Snore Events',
                        value:
                            '${trendSummary.averageSnoreEventsPerNight.toStringAsFixed(1)}/night'),
                    _PreviewRow(
                        label: 'Avg Disturbances',
                        value:
                            '${trendSummary.averageBreathingDisturbancesPerNight.toStringAsFixed(1)}/night'),
                    _PreviewRow(
                        label: 'Avg Sleep Duration',
                        value:
                            '${trendSummary.averageSleepDuration.inHours}h ${trendSummary.averageSleepDuration.inMinutes % 60}m'),
                    _PreviewRow(
                        label: 'Overall Trend',
                        value: trendSummary.overallTrend),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Export and Share buttons
            ElevatedButton.icon(
              onPressed: () => _showExportSuccessDialog(),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Export as PDF'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.share),
              label: const Text('Share Report'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _showExportSuccessDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success),
            SizedBox(width: 8),
            Text('Report Generated'),
          ],
        ),
        content: const Text(
          'Your doctor report has been generated as a PDF. '
          'You can now share it with your healthcare provider.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(),
            icon: const Icon(Icons.share),
            label: const Text('Share'),
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;

  const _PreviewRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
