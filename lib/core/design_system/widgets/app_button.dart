import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';

enum AppButtonVariant { filled, tonal, outlined, text }

/// Unified button component strictly respecting touch targets >= 48dp
/// (56dp for primary buttons) and providing integrated loading states.
class AppButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget? child;
  final String? label;
  final Widget? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isFullWidth;
  final bool isPrimaryLarge;
  final Color? customColor;
  final Color? customTextColor;
  final double? height;

  const AppButton({
    super.key,
    required this.onPressed,
    this.child,
    this.label,
    this.icon,
    this.variant = AppButtonVariant.filled,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isPrimaryLarge = false,
    this.customColor,
    this.customTextColor,
    this.height,
  }) : assert(
         child != null || label != null,
         'Either child or label must be provided',
       );

  const AppButton.filled({
    super.key,
    required this.onPressed,
    this.child,
    this.label,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isPrimaryLarge = false,
    this.customColor,
    this.customTextColor,
    this.height,
  }) : variant = AppButtonVariant.filled;

  const AppButton.tonal({
    super.key,
    required this.onPressed,
    this.child,
    this.label,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isPrimaryLarge = false,
    this.customColor,
    this.customTextColor,
    this.height,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.outlined({
    super.key,
    required this.onPressed,
    this.child,
    this.label,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isPrimaryLarge = false,
    this.customColor,
    this.customTextColor,
    this.height,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.text({
    super.key,
    required this.onPressed,
    this.child,
    this.label,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.isPrimaryLarge = false,
    this.customColor,
    this.customTextColor,
    this.height,
  }) : variant = AppButtonVariant.text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final targetHeight =
        height ??
        (isPrimaryLarge
            ? AppTouchTargets.primaryTarget
            : AppTouchTargets.minTarget);

    final contentWidget =
        child ??
        Text(
          label!,
          style:
              (isPrimaryLarge
                      ? theme.textTheme.titleLarge
                      : theme.textTheme.titleMedium)
                  ?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: customTextColor,
                  ),
        );

    final innerRow = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(
                customTextColor ??
                    (variant == AppButtonVariant.filled
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.primary),
              ),
            ),
          )
        else ...[
          if (icon != null) ...[icon!, const SizedBox(width: AppSpacing.sm)],
          Flexible(child: contentWidget),
        ],
      ],
    );

    final effectiveOnPressed = isLoading ? null : onPressed;

    Widget button;
    switch (variant) {
      case AppButtonVariant.filled:
        button = FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            backgroundColor: customColor ?? theme.colorScheme.primary,
            foregroundColor: customTextColor ?? theme.colorScheme.onPrimary,
            minimumSize: Size(isFullWidth ? double.infinity : 64, targetHeight),
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.md),
          ),
          child: innerRow,
        );
      case AppButtonVariant.tonal:
        button = FilledButton.tonal(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            backgroundColor: customColor ?? theme.colorScheme.primaryContainer,
            foregroundColor:
                customTextColor ?? theme.colorScheme.onPrimaryContainer,
            minimumSize: Size(isFullWidth ? double.infinity : 64, targetHeight),
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.md),
          ),
          child: innerRow,
        );
      case AppButtonVariant.outlined:
        button = OutlinedButton(
          onPressed: effectiveOnPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor:
                customTextColor ?? (customColor ?? theme.colorScheme.primary),
            side: BorderSide(
              color: customColor ?? theme.colorScheme.primary,
              width: 1.5,
            ),
            minimumSize: Size(isFullWidth ? double.infinity : 64, targetHeight),
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.md),
          ),
          child: innerRow,
        );
      case AppButtonVariant.text:
        button = TextButton(
          onPressed: effectiveOnPressed,
          style: TextButton.styleFrom(
            foregroundColor:
                customTextColor ?? (customColor ?? theme.colorScheme.primary),
            minimumSize: Size(isFullWidth ? double.infinity : 48, targetHeight),
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.md),
          ),
          child: innerRow,
        );
    }

    return Semantics(
      button: true,
      enabled: effectiveOnPressed != null,
      child: button,
    );
  }
}
