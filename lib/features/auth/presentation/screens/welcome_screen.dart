import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/brand_logo.dart';
import 'package:itqan/core/design_system/widgets/maghribi_text.dart';
import 'package:itqan/l10n/app_localizations.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: BrandTessellationDecoration(
        patternColor: isDark ? colorScheme.primary : AppColors.headerEmerald,
        opacity: isDark ? 0.04 : 0.03,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),

                    // App Logo & Branding
                    Center(
                      child: BrandLogo(
                        size: 80,
                        color: colorScheme.primary,
                        accentColor: AppColors.gold,
                        showOuterGlow: true,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // School Name in Maghrebi Mabsut font (الخط المغربي المبسوط)
                    // Rendered with subtle stroke for authentic calligraphy nib weight
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MaghribiText(
                        text: l10n.welcomeSchoolName,
                        fontSize: 32,
                        strokeWidth: 0.9,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Honorific (رحمه الله تعالى) in Maghrebi Mabsut font
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MaghribiText(
                        text: l10n.welcomeSchoolHonorific,
                        fontSize: 20,
                        strokeWidth: 0.65,
                        color: isDark
                            ? const Color(0xFFFFD54F)
                            : AppColors.goldDark,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Quranic Education Subtitle
                    Text(
                      l10n.welcomeSchoolSubtitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.titleMedium.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Role Selection Cards
                    // 1. Director / Admin
                    _RoleCard(
                      icon: Icons.admin_panel_settings_rounded,
                      iconColor: isDark
                          ? const Color(0xFFFFD54F)
                          : AppColors.gold,
                      title: l10n.loginAsAdmin,
                      subtitle: l10n.loginAsAdminSubtitle,
                      badgeLabel: l10n.roleAdmin,
                      onTap: () {
                        context.push('${AppRoutes.login}?role=admin');
                      },
                    ),

                    const SizedBox(height: 16),

                    // 2. Teacher
                    _RoleCard(
                      icon: Icons.school_rounded,
                      iconColor: isDark
                          ? const Color(0xFF81C784)
                          : colorScheme.primary,
                      title: l10n.loginAsTeacher,
                      subtitle: l10n.loginAsTeacherSubtitle,
                      badgeLabel: l10n.roleTeacher,
                      onTap: () {
                        context.push('${AppRoutes.login}?role=teacher');
                      },
                    ),

                    const SizedBox(height: 48),

                    // App Version Footer
                    Center(
                      child: Text(
                        l10n.appVersionLabel('1.0.0'),
                        style: AppTypography.bodySmall.copyWith(
                          color: colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      borderRadius: AppRadii.xl,
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: iconColor.withValues(alpha: isDark ? 0.2 : 0.12),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: AppTypography.titleLarge.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badgeLabel,
                        style: AppTypography.labelSmall.copyWith(
                          color: iconColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_left_rounded,
            color: colorScheme.onSurfaceVariant,
            size: 26,
          ),
        ],
      ),
    );
  }
}
