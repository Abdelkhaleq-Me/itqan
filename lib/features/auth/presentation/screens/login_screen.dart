import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/theme_provider.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_button.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/app_text_field.dart';
import 'package:itqan/core/design_system/widgets/brand_logo.dart';
import 'package:itqan/core/design_system/widgets/maghribi_text.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String? initialRole;

  const LoginScreen({super.key, this.initialRole});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  late String _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole ?? 'teacher';
    _checkSavedRole();
  }

  Future<void> _checkSavedRole() async {
    if (widget.initialRole == null) {
      final saved = await RolePreferenceService.getLastRole();
      if (saved != null && mounted) {
        setState(() => _selectedRole = saved);
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    final expectedRole = UserRole.fromString(_selectedRole);
    final success = await ref
        .read(authNotifierProvider.notifier)
        .signIn(username, password, expectedRole: expectedRole);

    if (success) {
      await RolePreferenceService.saveLastRole(_selectedRole);
    } else if (mounted) {
      final errorMessage =
          ref.read(authNotifierProvider).errorMessage ??
          l10n.errorInvalidCredentials;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);

    final isAdmin = _selectedRole == 'admin';
    final roleColor = isAdmin
        ? (isDark ? const Color(0xFFFFD54F) : AppColors.gold)
        : (isDark ? const Color(0xFF81C784) : colorScheme.primary);
    final roleTitle = isAdmin ? l10n.loginAsAdmin : l10n.loginAsTeacher;
    final roleSubtitle = isAdmin
        ? l10n.loginAsAdminSubtitle
        : l10n.loginAsTeacherSubtitle;
    final roleBadge = isAdmin ? l10n.roleAdmin : l10n.roleTeacher;
    final roleIcon = isAdmin
        ? Icons.admin_panel_settings_rounded
        : Icons.school_rounded;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.backTooltip,
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.welcome);
            }
          },
        ),
      ),
      extendBodyBehindAppBar: true,
      body: BrandTessellationDecoration(
        patternColor: isDark ? colorScheme.primary : AppColors.headerEmerald,
        opacity: isDark ? 0.04 : 0.02,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header with School Branding
                      Center(
                        child: BrandLogo(
                          size: 56,
                          color: colorScheme.primary,
                          accentColor: AppColors.gold,
                          showOuterGlow: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: MaghribiText(
                          text: l10n.welcomeSchoolName,
                          fontSize: 28,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: MaghribiText(
                          text: l10n.welcomeSchoolHonorific,
                          fontSize: 17,
                          strokeWidth: 0.6,
                          color: isDark
                              ? const Color(0xFFFFD54F)
                              : AppColors.goldDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.welcomeSchoolSubtitle,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Card container for form
                      AppCard(
                        padding: const EdgeInsets.all(24),
                        borderRadius: AppRadii.xl,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Role Header inside card
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: roleColor.withValues(
                                    alpha: isDark ? 0.2 : 0.12,
                                  ),
                                  child: Icon(
                                    roleIcon,
                                    color: roleColor,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        roleTitle,
                                        style: AppTypography.titleMedium
                                            .copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: colorScheme.onSurface,
                                            ),
                                      ),
                                      Text(
                                        roleSubtitle,
                                        style: AppTypography.bodySmall.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: roleColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    roleBadge,
                                    style: AppTypography.labelSmall.copyWith(
                                      color: roleColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Switch Role Link
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xs,
                                  ),
                                  minimumSize: const Size(
                                    AppTouchTargets.minTarget,
                                    AppTouchTargets.minTarget,
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _selectedRole = _selectedRole == 'admin'
                                        ? 'teacher'
                                        : 'admin';
                                  });
                                  ref
                                      .read(authNotifierProvider.notifier)
                                      .clearError();
                                  ScaffoldMessenger.of(context)
                                      .hideCurrentSnackBar();
                                },
                                icon: const Icon(
                                  Icons.swap_horiz_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  l10n.changeRole,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Divider(
                              height: 1,
                              color: colorScheme.outlineVariant,
                            ),
                            const SizedBox(height: 20),

                            // Error box if state has error
                            if (authState.errorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.absentDarkContainer
                                      : AppColors.absentLight,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0xFFEF5350)
                                              .withValues(alpha: 0.4)
                                        : const Color(0xFFFFCDD2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline_rounded,
                                      color: isDark
                                          ? const Color(0xFFFF8A80)
                                          : AppColors.absent,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        authState.errorMessage!,
                                        style: AppTypography.bodySmall.copyWith(
                                          color: isDark
                                              ? const Color(0xFFFF8A80)
                                              : AppColors.absent,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Username Field
                            AppTextField(
                              controller: _usernameController,
                              labelText: l10n.usernameLabel,
                              hintText: l10n.usernameHint,
                              prefixIcon: const Icon(Icons.person_outline),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return l10n.errorRequiredField;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Password Field
                            AppTextField(
                              controller: _passwordController,
                              labelText: l10n.passwordLabel,
                              hintText: l10n.passwordHint,
                              isPassword: true,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return l10n.errorRequiredField;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            // Submit Button (56dp height)
                            AppButton.filled(
                              onPressed: authState.isLoading ? null : _submit,
                              isLoading: authState.isLoading,
                              isPrimaryLarge: true,
                              label: l10n.loginButton,
                            ),

                            const SizedBox(height: 18),

                            // Forgot Password Help Note
                            Text(
                              l10n.forgotPasswordContactAdmin,
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySmall.copyWith(
                                color: colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.8,
                                ),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
