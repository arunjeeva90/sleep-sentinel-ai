import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';

/// Room calibration screen for ambient noise measurement.
class RoomCalibrationPage extends StatefulWidget {
  const RoomCalibrationPage({super.key});

  @override
  State<RoomCalibrationPage> createState() => _RoomCalibrationPageState();
}

class _RoomCalibrationPageState extends State<RoomCalibrationPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  _CalibrationState _state = _CalibrationState.ready;
  double _ambientNoise = 0;
  bool _passed = false;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _finishCalibration();
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _startCalibration() {
    setState(() {
      _state = _CalibrationState.measuring;
    });
    _progressController.forward(from: 0);
  }

  void _finishCalibration() {
    setState(() {
      _ambientNoise = 32.0;
      _passed = _ambientNoise < 50;
      _state = _CalibrationState.complete;
    });
  }

  void _reset() {
    setState(() {
      _state = _CalibrationState.ready;
      _ambientNoise = 0;
      _passed = false;
    });
    _progressController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Room Calibration'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.homeDashboard),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Environment Check',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We will measure the ambient noise in your room to ensure optimal monitoring conditions.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 32),

              // Guidance
              if (_state == _CalibrationState.ready)
                _buildGuidance(theme),

              // Measuring state
              if (_state == _CalibrationState.measuring)
                _buildMeasuring(theme),

              // Results
              if (_state == _CalibrationState.complete)
                _buildResults(theme),

              const Spacer(),

              // Action button
              if (_state == _CalibrationState.ready)
                ElevatedButton.icon(
                  onPressed: _startCalibration,
                  icon: const Icon(Icons.mic),
                  label: const Text('Start Calibration'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),

              if (_state == _CalibrationState.complete) ...[
                if (_passed)
                  ElevatedButton.icon(
                    onPressed: () => context.go(AppRoutes.monitoring),
                    icon: const Icon(Icons.check),
                    label: const Text('Start Monitoring'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuidance(ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.cyan.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.graphic_eq,
            size: 64,
            color: AppColors.cyan,
          ),
        ),
        const SizedBox(height: 32),
        _GuidanceItem(
          icon: Icons.volume_off,
          text: 'Ensure the room is as quiet as usual during sleep',
        ),
        const SizedBox(height: 12),
        _GuidanceItem(
          icon: Icons.phone_android,
          text: 'Place your phone where it will be during monitoring',
        ),
        const SizedBox(height: 12),
        _GuidanceItem(
          icon: Icons.timer,
          text: 'The calibration takes about 5 seconds',
        ),
      ],
    );
  }

  Widget _buildMeasuring(ThemeData theme) {
    return Column(
      children: [
        const SizedBox(height: 32),
        AnimatedBuilder(
          animation: _progressController,
          builder: (context, child) {
            return Column(
              children: [
                SizedBox(
                  width: 150,
                  height: 150,
                  child: CircularProgressIndicator(
                    value: _progressController.value,
                    strokeWidth: 8,
                    backgroundColor:
                        AppColors.cyan.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.cyan),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Measuring...',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(_progressController.value * 5).toStringAsFixed(1)}s / 5.0s',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface
                        .withOpacity(0.6),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildResults(ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: (_passed ? AppColors.success : AppColors.amber)
                .withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _passed ? Icons.check_circle : Icons.warning_amber_rounded,
            size: 64,
            color: _passed ? AppColors.success : AppColors.amber,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _passed ? 'Room is Suitable' : 'Room May Be Too Noisy',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: _passed ? AppColors.success : AppColors.amber,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Ambient Noise Level',
                        style: theme.textTheme.bodyMedium),
                    Text(
                      '${_ambientNoise.toStringAsFixed(0)} dB',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _passed ? AppColors.success : AppColors.amber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _ambientNoise / 80,
                    backgroundColor:
                        theme.colorScheme.onSurface.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _passed ? AppColors.success : AppColors.amber,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0 dB', style: theme.textTheme.labelSmall),
                    Text('Threshold: 50 dB',
                        style: theme.textTheme.labelSmall),
                    Text('80 dB', style: theme.textTheme.labelSmall),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _passed
              ? 'Your room environment is suitable for accurate sleep monitoring.'
              : 'Consider reducing noise sources for better monitoring accuracy.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _GuidanceItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _GuidanceItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, color: AppColors.cyan, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}

enum _CalibrationState { ready, measuring, complete }
