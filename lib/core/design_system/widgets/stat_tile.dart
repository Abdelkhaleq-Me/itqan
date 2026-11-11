import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';

/// KPI and statistics tile with large bold digits, clear descriptive labels,
/// and optional accent icons or progress rings.
class StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Widget? trailingWidget;
  final Widget? leadingIcon;
  final Color? accentColor;
  final VoidCallback? onTap;
  final String? subtitle;

  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.trailingWidget,
    this.leadingIcon,
    this.accentColor,
    this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveAccent = accentColor ?? theme.colorScheme.primary;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (leadingIcon != null) ...[
                const SizedBox(width: AppSpacing.xs),
                leadingIcon!,
              ] else if (trailingWidget != null) ...[
                const SizedBox(width: AppSpacing.xs),
                trailingWidget!,
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: AppTypography.statNumberLarge.copyWith(
              color: effectiveAccent,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
