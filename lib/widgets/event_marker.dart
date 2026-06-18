import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Visual indicator on timeline for detected events.
class EventMarker extends StatelessWidget {
  final String eventType;
  final double? size;
  final bool showLabel;

  const EventMarker({
    super.key,
    required this.eventType,
    this.size,
    this.showLabel = false,
  });

  Color get _color {
    switch (eventType.toLowerCase()) {
      case 'snore':
      case 'snoring':
        return AppColors.violet;
      case 'breathing':
      case 'breathing_disturbance':
        return AppColors.red;
      case 'wake':
        return AppColors.amber;
      case 'movement':
        return AppColors.cyan;
      default:
        return AppColors.darkTextTertiary;
    }
  }

  IconData get _icon {
    switch (eventType.toLowerCase()) {
      case 'snore':
      case 'snoring':
        return Icons.volume_up;
      case 'breathing':
      case 'breathing_disturbance':
        return Icons.air;
      case 'wake':
        return Icons.visibility;
      case 'movement':
        return Icons.swap_horiz;
      default:
        return Icons.circle;
    }
  }

  String get _label {
    switch (eventType.toLowerCase()) {
      case 'snore':
      case 'snoring':
        return 'Snore';
      case 'breathing':
      case 'breathing_disturbance':
        return 'Breathing';
      case 'wake':
        return 'Wake';
      case 'movement':
        return 'Movement';
      default:
        return 'Event';
    }
  }

  @override
  Widget build(BuildContext context) {
    final markerSize = size ?? 28;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: markerSize,
          height: markerSize,
          decoration: BoxDecoration(
            color: _color.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: _color, width: 2),
          ),
          child: Icon(
            _icon,
            color: _color,
            size: markerSize * 0.5,
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 4),
          Text(
            _label,
            style: TextStyle(
              fontSize: 10,
              color: _color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
