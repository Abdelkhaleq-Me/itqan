import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';

/// Semantic status chip conveying meaning through both an icon and text label.
class StatusChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool isDense;

  const StatusChip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    this.backgroundColor,
    this.onTap,
    this.isDense = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bg =
        backgroundColor ??
        (isDark
            ? color.withValues(alpha: 0.18)
            : color.withValues(alpha: 0.12));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.sm,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isDense ? AppSpacing.sm : AppSpacing.md,
            vertical: isDense ? AppSpacing.xs : AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadii.sm,
            border: Border.all(
              color: color.withValues(alpha: 0.35),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: isDense ? 14 : 16, color: color),
              const SizedBox(width: AppSpacing.xs + 2),
              Text(
                label,
                style:
                    (isDense
                            ? theme.textTheme.labelMedium
                            : theme.textTheme.titleMedium)
                        ?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
