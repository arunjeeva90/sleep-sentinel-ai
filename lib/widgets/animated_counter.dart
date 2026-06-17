import 'package:flutter/material.dart';

/// Animated number display for metrics.
class AnimatedCounter extends StatelessWidget {
  final double value;
  final String? suffix;
  final String? prefix;
  final TextStyle? style;
  final int decimalPlaces;
  final Duration duration;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.suffix,
    this.prefix,
    this.style,
    this.decimalPlaces = 0,
    this.duration = const Duration(milliseconds: 800),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = style ?? theme.textTheme.headlineLarge;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        final displayValue = decimalPlaces > 0
            ? animatedValue.toStringAsFixed(decimalPlaces)
            : animatedValue.toInt().toString();

        return Text(
          '${prefix ?? ''}$displayValue${suffix ?? ''}',
          style: textStyle,
        );
      },
    );
  }
}
