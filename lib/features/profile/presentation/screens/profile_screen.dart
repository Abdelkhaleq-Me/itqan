import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/theme_provider.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_bottom_nav_bar.dart';
import 'package:itqan/core/design_system/widgets/app_button.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/app_text_field.dart';
import 'package:itqan/core/design_system/widgets/app_top_bar.dart';
import 'package:itqan/core/design_system/widgets/avatar.dart';
import 'package:itqan/core/design_system/widgets/section_header.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/profile/presentation/providers/profile_notifier.dart';
import 'package:itqan/features/profile/presentation/screens/image_crop_screen.dart';
import 'package:itqan/features/profile/presentation/widgets/change_password_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final ImagePicker? imagePicker;
  final Future<Uint8List?> Function(BuildContext context, Uint8List imageBytes)?
  imageCropper;

  const ProfileScreen({super.key, this.imagePicker, this.imageCropper});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _bioController;

  late final ImagePicker _imagePicker;
  bool _isInit = false;

  @override
  void initState() {
    super.initState();
    _imagePicker = widget.imagePicker ?? ImagePicker();
    _fullNameController = TextEditingController();
    _usernameController = TextEditingController();
    _phoneController = TextEditingController();
    _whatsappController = TextEditingController();
    _bioController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final profile = ref.read(authNotifierProvider).profile;
      if (profile != null) {
        _fullNameController.text = profile.fullName;
        _usernameController.text = profile.username;
        _phoneController.text = profile.phone ?? '';
        _whatsappController.text = profile.whatsapp ?? '';
        _bioController.text = profile.bio ?? '';
      }
      _isInit = true;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadAvatar(ImageSource source) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 95,
      );

      if (pickedFile == null || !mounted) return;

      final rawBytes = await pickedFile.readAsBytes();
      if (!mounted) return;

      final Uint8List? croppedBytes;
      if (widget.imageCropper != null) {
        croppedBytes = await widget.imageCropper!(context, rawBytes);
      } else {
        croppedBytes = await Navigator.of(context).push<Uint8List>(
          MaterialPageRoute(
            builder: (_) => ImageCropScreen(imageBytes: rawBytes),
          ),
        );
      }

      if (croppedBytes == null || !mounted) return;

      final ext =
          _detectImageExtension(croppedBytes) ??
          pickedFile.name.split('.').last;

      final res = await ref
          .read(profileNotifierProvider.notifier)
          .uploadAvatar(bytes: croppedBytes, fileExtension: ext);

      if (mounted) {
        if (res != null) {
          AppSnackBar.showSuccess(context, message: l10n.avatarUpdatedSuccess);
        } else {
          final error = ref.read(profileNotifierProvider).errorMessage;
          AppSnackBar.showTopError(
            context,
            message: error ?? l10n.errorUnknown,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.showTopError(
          context,
          message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
        );
      }
    }
  }

  String? _detectImageExtension(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'webp';
    }
    return null;
  }

  void _showAvatarSourceSheet() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.photo_camera_rounded,
                  color: colorScheme.primary,
                ),
                title: Text(l10n.takePhotoAction),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUploadAvatar(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.photo_library_rounded,
                  color: colorScheme.primary,
                ),
                title: Text(l10n.chooseFromGalleryAction),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUploadAvatar(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final success = await ref
        .read(profileNotifierProvider.notifier)
        .saveProfile(
          fullName: _fullNameController.text,
          phone: _phoneController.text,
          whatsapp: _whatsappController.text,
          bio: _bioController.text,
        );

    if (mounted) {
      if (success) {
        AppSnackBar.showSuccess(context, message: l10n.profileSavedSuccess);
      } else {
        final error = ref.read(profileNotifierProvider).errorMessage;
        AppSnackBar.showTopError(context, message: error ?? l10n.errorUnknown);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);
    final profile = authState.profile;
    final profileState = ref.watch(profileNotifierProvider);
    final classes = ref.watch(teacherAssignedClassesProvider).value ?? [];
    final currentThemeMode = ref.watch(themeModeProvider);

    if (profile == null) {
      return Scaffold(
        appBar: AppTopBar(title: l10n.profileTitle),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isTeacher = profile.role == UserRole.teacher;
    final roleColor = isTeacher
        ? (isDark ? const Color(0xFF81C784) : colorScheme.primary)
        : (isDark ? const Color(0xFFFFD54F) : AppColors.gold);

    return Scaffold(
      appBar: AppTopBar(
        title: l10n.profileTitle,
        actions: [
          IconButton(
            tooltip: l10n.logout,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              ref.read(authNotifierProvider.notifier).signOut();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Avatar & Profile Header Card
                AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Center(
                        child: Stack(
                          children: [
                            Avatar(
                              name: profile.fullName,
                              imageUrl: profile.avatarUrl,
                              radius: 48,
                              onTap: profileState.isUploadingAvatar
                                  ? null
                                  : _showAvatarSourceSheet,
                            ),
                            Positioned(
                              bottom: 0,
                              left: 0,
                              child: InkWell(
                                onTap: profileState.isUploadingAvatar
                                    ? null
                                    : _showAvatarSourceSheet,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colorScheme.surface,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.camera_alt_rounded,
                                    size: 16,
                                    color: colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        profile.fullName,
                        style: AppTypography.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@${profile.username}',
                        style: AppTypography.bodySmall.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: roleColor.withValues(
                            alpha: isDark ? 0.2 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: roleColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          isTeacher ? l10n.roleTeacher : l10n.roleAdmin,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: roleColor,
                          ),
                        ),
                      ),
                      if (isTeacher) ...[
                        const SizedBox(height: 14),
                        Divider(height: 1, color: colorScheme.outlineVariant),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 18,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.assignedClassesTitle,
                              style: AppTypography.titleMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (classes.isEmpty)
                          Text(
                            l10n.noClassesAssigned,
                            style: AppTypography.bodySmall.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: classes.map((c) {
                              return Chip(
                                backgroundColor:
                                    colorScheme.surfaceContainerHighest,
                                label: Text(
                                  c.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Theme Mode Selection Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isDark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            size: 20,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.adminMoreTheme,
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: const Icon(Icons.brightness_auto_rounded),
                            label: Text(l10n.themeModeAutoShort),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: const Icon(Icons.wb_sunny_rounded),
                            label: Text(l10n.themeModeLightShort),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: const Icon(Icons.nights_stay_rounded),
                            label: Text(l10n.themeModeDarkShort),
                          ),
                        ],
                        selected: {currentThemeMode},
                        onSelectionChanged: (val) {
                          ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(val.first);
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Editable Fields
                SectionHeader(title: l10n.personalInfoSection),
                const SizedBox(height: 8),

                AppCard(
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _fullNameController,
                        labelText: l10n.fullName,
                        prefixIcon: const Icon(Icons.badge_outlined),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return l10n.errorRequiredField;
                          }
                          if (val.trim().length < 3) {
                            return l10n.errorNameTooShort;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _usernameController,
                        labelText: l10n.usernameLabel,
                        prefixIcon: const Icon(Icons.alternate_email_rounded),
                        enabled: false,
                        helperText: 'اسم المستخدم هو معرّف تسجيل الدخول ولا يمكن تعديله',
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _phoneController,
                        labelText: l10n.phone,
                        prefixIcon: const Icon(Icons.phone_outlined),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _whatsappController,
                        labelText: l10n.whatsappLabel,
                        prefixIcon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                        ),
                        keyboardType: TextInputType.phone,
                        hintText: '05xxxxxxxx / 06xxxxxxxx',
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _bioController,
                        labelText: l10n.bioLabel,
                        prefixIcon: const Icon(Icons.info_outline_rounded),
                        maxLines: 3,
                        hintText: l10n.bioHint,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Security Section
                SectionHeader(title: l10n.securitySectionTitle),
                const SizedBox(height: 8),

                AppCard(
                  child: AppButton.outlined(
                    label: l10n.changePasswordTitle,
                    icon: const Icon(Icons.lock_reset_rounded),
                    onPressed: () => ChangePasswordDialog.show(context),
                  ),
                ),

                const SizedBox(height: 24),

                // Save button
                AppButton.filled(
                  label: l10n.saveProfileChangesButton,
                  icon: const Icon(Icons.save_rounded),
                  isLoading: profileState.isLoading,
                  onPressed: profileState.isLoading ? null : _saveChanges,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentRoute: AppRoutes.profile,
      ),
    );
  }
}
