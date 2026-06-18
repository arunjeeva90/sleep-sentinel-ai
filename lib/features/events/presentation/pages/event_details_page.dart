import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/demo_mode/presentation/pages/demo_data_provider.dart';
import '../../../../widgets/confidence_indicator.dart';
import '../../../../widgets/event_marker.dart';

/// Individual event details view with timestamp, type, duration, confidence.
class EventDetailsPage extends StatefulWidget {
  const EventDetailsPage({super.key});

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  bool _markedAsFalsePositive = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final event = DemoDataProvider.sampleSnoreEvents.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.sleepReport),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Event type header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const EventMarker(
                      eventType: 'snore',
                      size: 48,
                      showLabel: true,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Snoring Event',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Detected at 11:00 PM',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withOpacity(0.6),
                      ),
                    ),
                    if (_markedAsFalsePositive) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Marked as False Positive',
                          style: TextStyle(
                            color: AppColors.amber,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Event properties
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Details',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      label: 'Timestamp',
                      value: '11:00:30 PM',
                      icon: Icons.access_time,
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Duration',
                      value: '${event.duration.inSeconds}s',
                      icon: Icons.timer,
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Type',
                      value: 'Snoring',
                      icon: Icons.category,
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Intensity',
                      value: event.intensityLabel ?? 'mild',
                      icon: Icons.volume_up,
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Frequency',
                      value: '${event.frequencyHz?.toStringAsFixed(0)} Hz',
                      icon: Icons.graphic_eq,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Confidence
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Confidence',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ConfidenceIndicator(
                      confidence: event.confidence,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Waveform placeholder
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Audio Waveform',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 80,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: CustomPaint(
                        size: const Size(double.infinity, 80),
                        painter: _WaveformPainter(
                          color: AppColors.violet,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Audio snippet not available (snippets disabled for privacy)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withOpacity(0.5),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Actions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Actions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      value: _markedAsFalsePositive,
                      onChanged: (v) =>
                          setState(() => _markedAsFalsePositive = v),
                      title: const Text('Mark as False Positive'),
                      subtitle: const Text(
                        'Help improve detection accuracy',
                      ),
                      activeColor: AppColors.violet,
                      contentPadding: EdgeInsets.zero,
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

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.cyan),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: theme.textTheme.bodyMedium),
        ),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final Color color;

  _WaveformPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final random = Random(123);
    final midY = size.height / 2;
    final barCount = 60;
    final barWidth = size.width / barCount;

    for (int i = 0; i < barCount; i++) {
      final x = i * barWidth;
      final amplitude = random.nextDouble() * size.height * 0.4;
      path.moveTo(x, midY - amplitude);
      path.lineTo(x, midY + amplitude);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
