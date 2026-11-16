import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';

/// Animated circular progress ring with gold/emerald accents and centered value.
class ProgressRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final Widget? centerChild;
  final String? label;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 56.0,
    this.strokeWidth = 6.0,
    this.color,
    this.trackColor,
    this.centerChild,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clampedProgress = progress.clamp(0.0, 1.0);
    final ringColor = color ?? theme.colorScheme.primary;
    final effectiveTrack =
        trackColor ?? theme.colorScheme.surfaceContainerHighest;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final Widget ring = SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background track
          CircularProgressIndicator(
            value: 1.0,
            strokeWidth: strokeWidth,
            strokeCap: StrokeCap.round,
            valueColor: AlwaysStoppedAnimation<Color>(effectiveTrack),
          ),
          // Animated foreground progress
          if (disableAnimations)
            CircularProgressIndicator(
              value: clampedProgress,
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              valueColor: AlwaysStoppedAnimation<Color>(ringColor),
            )
          else
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: clampedProgress),
              duration: AppDurations.slow,
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return CircularProgressIndicator(
                  value: value,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                );
              },
            ),
          if (centerChild != null)
            Center(child: centerChild)
          else if (label != null)
            Center(
              child: Text(
                label!,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: size * 0.22,
                ),
              ),
            ),
        ],
      ),
    );

    return ring;
  }
}
