import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Represents a segment on the sleep timeline.
class TimelineSegment {
  final double startHour;
  final double endHour;
  final String type; // sleep, light_sleep, deep_sleep, rem, wake, event
  final String? label;

  const TimelineSegment({
    required this.startHour,
    required this.endHour,
    required this.type,
    this.label,
  });
}

/// Horizontal timeline showing sleep stages, events, and wake periods.
class SleepTimelineChart extends StatelessWidget {
  final List<TimelineSegment> segments;
  final double height;
  final double startHour;
  final double endHour;

  const SleepTimelineChart({
    super.key,
    required this.segments,
    this.height = 180,
    this.startHour = 22,
    this.endHour = 7,
  });

  double _typeToY(String type) {
    switch (type) {
      case 'wake':
        return 4;
      case 'rem':
        return 3;
      case 'light_sleep':
        return 2;
      case 'deep_sleep':
        return 1;
      case 'event':
        return 0.5;
      default:
        return 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Create data points from segments
    final spots = <FlSpot>[];
    for (final segment in segments) {
      spots.add(FlSpot(segment.startHour, _typeToY(segment.type)));
      spots.add(FlSpot(segment.endHour, _typeToY(segment.type)));
    }

    if (spots.isEmpty) {
      spots.add(const FlSpot(0, 2));
      spots.add(const FlSpot(8, 2));
    }

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: 1,
            verticalInterval: 1,
            getDrawingHorizontalLine: (value) => FlLine(
              color: theme.dividerColor.withOpacity(0.2),
              strokeWidth: 1,
            ),
            getDrawingVerticalLine: (value) => FlLine(
              color: theme.dividerColor.withOpacity(0.1),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final hour = (startHour + value) % 24;
                  final hourInt = hour.toInt();
                  final period = hourInt >= 12 ? 'AM' : 'AM';
                  final displayHour =
                      hourInt > 12 ? hourInt - 12 : (hourInt == 0 ? 12 : hourInt);
                  if (value % 2 == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '$displayHour$period',
                        style: theme.textTheme.labelSmall,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  String label;
                  switch (value.toInt()) {
                    case 1:
                      label = 'Deep';
                      break;
                    case 2:
                      label = 'Light';
                      break;
                    case 3:
                      label = 'REM';
                      break;
                    case 4:
                      label = 'Awake';
                      break;
                    default:
                      return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(label, style: theme.textTheme.labelSmall),
                  );
                },
              ),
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
          maxY: 5,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.2,
              color: AppColors.cyan,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.cyan.withOpacity(0.3),
                    AppColors.violet.withOpacity(0.1),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
