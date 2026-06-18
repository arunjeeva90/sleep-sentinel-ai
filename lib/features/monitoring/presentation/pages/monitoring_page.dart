import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';

/// Active monitoring UI with real-time indicators.
class MonitoringPage extends StatefulWidget {
  const MonitoringPage({super.key});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  bool _isMonitoring = false;
  int _eventsDetected = 3;
  final Duration _elapsed = const Duration(hours: 2, minutes: 34, seconds: 12);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  void _toggleMonitoring() {
    setState(() {
      _isMonitoring = !_isMonitoring;
      if (!_isMonitoring) {
        _eventsDetected = 3;
      }
    });
  }

  void _stopMonitoring() {
    setState(() => _isMonitoring = false);
    context.go(AppRoutes.morningCheckin);
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Monitoring'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.homeDashboard),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Privacy indicator
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.success.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shield_outlined,
                      color: AppColors.success, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Audio is not being recorded',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Listening animation
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(200, 200),
                  painter: _PulseRingPainter(
                    progress: _pulseController.value,
                    isActive: _isMonitoring,
                  ),
                  child: SizedBox(
                    width: 200,
                    height: 200,
                    child: Center(
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isMonitoring
                              ? AppColors.violet
                              : AppColors.violet.withOpacity(0.5),
                          boxShadow: _isMonitoring
                              ? [
                                  BoxShadow(
                                    color:
                                        AppColors.violet.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          _isMonitoring ? Icons.mic : Icons.mic_none,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 32),

            // Elapsed time
            Text(
              _isMonitoring ? _formatDuration(_elapsed) : '00:00:00',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w300,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isMonitoring ? 'Monitoring in progress' : 'Tap to start',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),

            const SizedBox(height: 32),

            // Audio level visualization
            if (_isMonitoring) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, child) {
                    return CustomPaint(
                      size: const Size(double.infinity, 60),
                      painter: _AudioWavePainter(
                        progress: _waveController.value,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Stats row
            if (_isMonitoring)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatItem(
                      icon: Icons.volume_up,
                      value: '$_eventsDetected',
                      label: 'Events',
                    ),
                    _StatItem(
                      icon: Icons.graphic_eq,
                      value: '32 dB',
                      label: 'Ambient',
                    ),
                    _StatItem(
                      icon: Icons.battery_charging_full,
                      value: '78%',
                      label: 'Battery',
                    ),
                  ],
                ),
              ),

            const Spacer(),

            // Control buttons
            Padding(
              padding: const EdgeInsets.all(32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isMonitoring)
                    ElevatedButton.icon(
                      onPressed: _stopMonitoring,
                      icon: const Icon(Icons.stop),
                      label: const Text('Stop Monitoring'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                      ),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: _toggleMonitoring,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start Monitoring'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: AppColors.cyan, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}

class _PulseRingPainter extends CustomPainter {
  final double progress;
  final bool isActive;

  _PulseRingPainter({required this.progress, required this.isActive});

  @override
  void paint(Canvas canvas, Size size) {
    if (!isActive) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    for (int i = 0; i < 3; i++) {
      final phaseOffset = i * 0.33;
      final adjustedProgress = (progress + phaseOffset) % 1.0;
      final radius = 50.0 + (maxRadius - 50.0) * adjustedProgress;
      final opacity = (1.0 - adjustedProgress) * 0.3;

      final paint = Paint()
        ..color = AppColors.violet.withOpacity(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_PulseRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _AudioWavePainter extends CustomPainter {
  final double progress;

  _AudioWavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final barCount = 30;
    final barWidth = size.width / barCount;
    final random = Random(42);

    for (int i = 0; i < barCount; i++) {
      final x = i * barWidth + barWidth / 2;
      final baseHeight = random.nextDouble() * 0.5 + 0.1;
      final wave = sin((i / barCount + progress) * 2 * pi) * 0.3;
      final normalizedHeight = (baseHeight + wave).clamp(0.05, 1.0);
      final height = normalizedHeight * size.height;
      final top = (size.height - height) / 2;

      path.moveTo(x, top);
      path.lineTo(x, top + height);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_AudioWavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
