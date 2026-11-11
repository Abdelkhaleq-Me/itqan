import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';

/// Unified AppTopBar adhering to the «إِتْقَان» design system.
/// Features a primary title, optional subtitle, an explicit leading slot
/// reserved for user avatar/profile, and a trailing slot reserved for
/// a notification bell with an unread badge.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? titleWidget;
  final String? title;
  final Widget? subtitleWidget;
  final String? subtitle;
  final Widget? leading;
  final Widget? leadingProfileSlot;
  final Widget? trailingNotificationSlot;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final bool centerTitle;
  final Color? backgroundColor;
  final double elevation;
  final PreferredSizeWidget? bottom;

  const AppTopBar({
    super.key,
    this.titleWidget,
    this.title,
    this.subtitleWidget,
    this.subtitle,
    this.leading,
    this.leadingProfileSlot,
    this.trailingNotificationSlot,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.centerTitle = false,
    this.backgroundColor,
    this.elevation = 0,
    this.bottom,
  }) : assert(
         title != null || titleWidget != null,
         'Either title or titleWidget must be provided',
       );

  @override
  Size get preferredSize => Size.fromHeight(
    kToolbarHeight +
        (subtitle != null || subtitleWidget != null ? 14.0 : 0.0) +
        (bottom?.preferredSize.height ?? 0.0),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canPop = Navigator.of(context).canPop();

    // Determine leading widget:
    // 1. Explicit leading widget passed
    // 2. Back button if navigator can pop
    // 3. Leading profile slot (reserved for avatar)
    Widget? effectiveLeading = leading;
    if (effectiveLeading == null) {
      if (canPop && automaticallyImplyLeading) {
        effectiveLeading = IconButton(
          icon: const Icon(Icons.arrow_forward_rounded), // RTL back arrow
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
        );
      } else if (leadingProfileSlot != null) {
        effectiveLeading = Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
          child: Center(child: leadingProfileSlot),
        );
      }
    }

    // Title & Subtitle column
    Widget effectiveTitle =
        titleWidget ??
        Text(
          title!,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );

    if (subtitle != null || subtitleWidget != null) {
      effectiveTitle = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: centerTitle
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          effectiveTitle,
          const SizedBox(height: 2),
          subtitleWidget ??
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        ],
      );
    }

    // Combine trailingNotificationSlot with any additional actions
    List<Widget>? effectiveActions;
    if (trailingNotificationSlot != null ||
        (actions != null && actions!.isNotEmpty)) {
      effectiveActions = [
        ...?actions,
        if (trailingNotificationSlot != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
            child: Center(child: trailingNotificationSlot),
          ),
      ];
    }

    return AppBar(
      title: effectiveTitle,
      centerTitle: centerTitle,
      leading: effectiveLeading,
      automaticallyImplyLeading: false,
      actions: effectiveActions,
      backgroundColor: backgroundColor ?? Colors.transparent,
      elevation: elevation,
      scrolledUnderElevation: 1.0,
      bottom: bottom,
    );
  }
}
