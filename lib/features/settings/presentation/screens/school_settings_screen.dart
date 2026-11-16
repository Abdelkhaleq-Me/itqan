import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/core/widgets/app_error_view.dart';
import 'package:itqan/features/settings/domain/models/school_settings_model.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class SchoolSettingsScreen extends ConsumerStatefulWidget {
  const SchoolSettingsScreen({super.key});

  @override
  ConsumerState<SchoolSettingsScreen> createState() =>
      _SchoolSettingsScreenState();
}

class _SchoolSettingsScreenState extends ConsumerState<SchoolSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;

  List<int> _schoolDays = [6, 0, 1, 2, 3];
  int _weekStart = 6;
  int _editWindowDays = 3;
  int _absenceAlertStreak = 3;
  int _noRecitationAlertDays = 7;
  bool _excusedCountsAsAbsent = false;
  bool _isInitialized = false;
  bool _isSaving = false;

  final List<({int id, String name})> _allDays = const [
    (id: 0, name: 'الأحد'),
    (id: 1, name: 'الإثنين'),
    (id: 2, name: 'الثلاثاء'),
    (id: 3, name: 'الأربعاء'),
    (id: 4, name: 'الخميس'),
    (id: 5, name: 'الجمعة'),
    (id: 6, name: 'السبت'),
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _populateFromModel(SchoolSettingsModel model) {
    if (!_isInitialized) {
      _nameController.text = model.schoolName;
      _schoolDays = List<int>.from(model.schoolDays);
      _weekStart = model.weekStart;
      _editWindowDays = model.editWindowDays;
      _absenceAlertStreak = model.absenceAlertStreak;
      _noRecitationAlertDays = model.noRecitationAlertDays;
      _excusedCountsAsAbsent = model.excusedCountsAsAbsent;
      _isInitialized = true;
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_schoolDays.isEmpty) {
      AppSnackBar.showTopError(
        context,
        message: 'يجب اختيار يوم واحد على الأقل للدوام الأسبوعي',
      );
      return;
    }

    setState(() => _isSaving = true);
    final l10n = AppLocalizations.of(context)!;

    final updated = SchoolSettingsModel(
      schoolName: _nameController.text.trim(),
      schoolDays: _schoolDays,
      weekStart: _weekStart,
      editWindowDays: _editWindowDays,
      absenceAlertStreak: _absenceAlertStreak,
      noRecitationAlertDays: _noRecitationAlertDays,
      excusedCountsAsAbsent: _excusedCountsAsAbsent,
    );

    try {
      await ref.read(schoolSettingsProvider.notifier).updateSettings(updated);
      if (!mounted) return;
      AppSnackBar.showSuccess(context, message: l10n.settingsSavedSuccess);
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showTopError(
        context,
        message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsAsync = ref.watch(schoolSettingsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.schoolSettingsTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              _isInitialized = false;
              ref.read(schoolSettingsProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => AppErrorView(
          error: err,
          onRetry: () {
            _isInitialized = false;
            ref.read(schoolSettingsProvider.notifier).refresh();
          },
        ),
        data: (settings) {
          _populateFromModel(settings);

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Quick Navigation Hub
                _buildQuickNavSection(context, l10n, isDark, colorScheme),
                const SizedBox(height: 24),

                // Section 1: School Identity
                _buildSectionHeader(
                  context: context,
                  title: 'الهوية الأساسية',
                  icon: Icons.school_rounded,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.schoolNameLabel,
                    hintText: l10n.schoolNameHint,
                    prefixIcon: const Icon(Icons.storefront_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'يرجى إدخال اسم المدرسة';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Section 2: School Days & Schedule
                _buildSectionHeader(
                  context: context,
                  title: l10n.schoolDaysLabel,
                  icon: Icons.calendar_month_rounded,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: _allDays.map((d) {
                    final isSelected = _schoolDays.contains(d.id);
                    return SizedBox(
                      height: 48,
                      child: FilterChip(
                        label: Text(
                          d.name,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? (isDark
                                      ? colorScheme.onPrimaryContainer
                                      : Colors.white)
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: isDark
                            ? colorScheme.primaryContainer
                            : AppTheme.primaryGreen,
                        backgroundColor: isDark
                            ? colorScheme.surfaceContainerHigh
                            : null,
                        side: BorderSide(
                          color: isSelected
                              ? (isDark
                                    ? colorScheme.primary
                                    : Colors.transparent)
                              : colorScheme.outlineVariant,
                        ),
                        checkmarkColor: isDark
                            ? colorScheme.onPrimaryContainer
                            : Colors.white,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _schoolDays.add(d.id);
                              _schoolDays.sort();
                            } else {
                              _schoolDays.remove(d.id);
                            }
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Week start dropdown
                DropdownButtonFormField<int>(
                  initialValue: _weekStart,
                  dropdownColor: isDark
                      ? colorScheme.surfaceContainerHigh
                      : Colors.white,
                  decoration: InputDecoration(
                    labelText: l10n.weekStartLabel,
                    prefixIcon: const Icon(Icons.first_page_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 6,
                      child: Text('السبت (الافتراضي)'),
                    ),
                    DropdownMenuItem(value: 0, child: Text('الأحد')),
                    DropdownMenuItem(value: 1, child: Text('الإثنين')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _weekStart = val);
                  },
                ),
                const SizedBox(height: 24),

                // Section 3: Rules & Limits
                _buildSectionHeader(
                  context: context,
                  title: 'قواعد التعديل والتنبيهات',
                  icon: Icons.tune_rounded,
                ),
                const SizedBox(height: 12),

                _buildStepperCard(
                  context: context,
                  title: l10n.editWindowDaysLabel,
                  subtitle: 'يُسمح للمعلم بتعديل وحذف سجلاته خلال هذه المدة فقط، بعدها يصبح التعديل للمدير حصراً.',
                  value: _editWindowDays,
                  min: 1,
                  max: 14,
                  onChanged: (v) => setState(() => _editWindowDays = v),
                ),
                const SizedBox(height: 12),

                _buildStepperCard(
                  context: context,
                  title: l10n.absenceAlertStreakLabel,
                  subtitle: 'يظهر تنبيه في لوحة المدير عند غياب الطالب لعدد متتابع من الأيام.',
                  value: _absenceAlertStreak,
                  min: 1,
                  max: 30,
                  onChanged: (v) => setState(() => _absenceAlertStreak = v),
                ),
                const SizedBox(height: 12),

                _buildStepperCard(
                  context: context,
                  title: l10n.noRecitationAlertDaysLabel,
                  subtitle: 'يظهر تنبيه في لوحة المدير عند مرور هذا العدد من الأيام دون تسميع جديد.',
                  value: _noRecitationAlertDays,
                  min: 1,
                  max: 60,
                  onChanged: (v) => setState(() => _noRecitationAlertDays = v),
                ),
                const SizedBox(height: 12),

                Card(
                  elevation: 0,
                  color: isDark ? colorScheme.surfaceContainerHigh : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isDark
                        ? BorderSide(color: colorScheme.outlineVariant)
                        : BorderSide.none,
                  ),
                  child: SwitchListTile(
                    title: Text(
                      l10n.excusedCountsAsAbsentLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      'عند التفعيل، تُحسب جلسة «بعذر» ضمن نسب الغياب بدلاً من استثنائها',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    value: _excusedCountsAsAbsent,
                    activeTrackColor: isDark
                        ? colorScheme.primaryContainer
                        : AppTheme.primaryGreen,
                    activeThumbColor: isDark
                        ? colorScheme.primary
                        : Colors.white,
                    onChanged: (v) =>
                        setState(() => _excusedCountsAsAbsent = v),
                  ),
                ),
                const SizedBox(height: 32),

                // Save Button
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _handleSave,
                    style: FilledButton.styleFrom(
                      backgroundColor: isDark
                          ? colorScheme.primary
                          : AppTheme.primaryGreen,
                      foregroundColor: isDark
                          ? colorScheme.onPrimary
                          : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: _isSaving
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: isDark
                                  ? colorScheme.onPrimary
                                  : Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_rounded),
                    label: Text(
                      _isSaving ? l10n.savingSettings : l10n.saveSettings,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader({
    required BuildContext context,
    required String title,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = isDark
        ? theme.colorScheme.primary
        : AppTheme.primaryGreenDark;
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickNavSection(
    BuildContext context,
    AppLocalizations l10n,
    bool isDark,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildNavTile(
          context: context,
          icon: Icons.beach_access_rounded,
          title: l10n.holidaysTitle,
          subtitle: l10n.holidaysSubtitle,
          accentColor: isDark ? const Color(0xFF4DD0E1) : Colors.teal.shade700,
          onTap: () => context.push(AppRoutes.adminSettingsHolidays),
        ),
        const SizedBox(height: 10),
        _buildNavTile(
          context: context,
          icon: Icons.stars_rounded,
          title: l10n.gradeScaleTitle,
          subtitle: l10n.gradeScaleSubtitle,
          accentColor: isDark ? const Color(0xFFFFB74D) : Colors.amber.shade900,
          onTap: () => context.push(AppRoutes.adminSettingsGrades),
        ),
        const SizedBox(height: 10),
        _buildNavTile(
          context: context,
          icon: Icons.history_edu_rounded,
          title: l10n.auditLogTitle,
          subtitle: l10n.auditLogSubtitle,
          accentColor: isDark
              ? const Color(0xFF9FA8DA)
              : Colors.indigo.shade700,
          onTap: () => context.push(AppRoutes.adminAuditLog),
        ),
      ],
    );
  }

  Widget _buildNavTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: isDark
          ? colorScheme.surfaceContainerHigh
          : accentColor.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark
              ? accentColor.withValues(alpha: 0.3)
              : accentColor.withValues(alpha: 0.2),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: isDark
              ? accentColor.withValues(alpha: 0.18)
              : accentColor,
          radius: 20,
          child: Icon(
            icon,
            color: isDark ? accentColor : Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: accentColor,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? colorScheme.onSurfaceVariant : Colors.grey.shade700,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: colorScheme.onSurfaceVariant,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildStepperCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: isDark ? colorScheme.surfaceContainerHigh : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isDark
            ? BorderSide(color: colorScheme.outlineVariant)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: isDark ? colorScheme.surfaceContainer : null,
                border: Border.all(
                  color: isDark
                      ? colorScheme.outlineVariant
                      : Colors.grey.shade300,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    color: colorScheme.onSurface,
                    onPressed: value > min ? () => onChanged(value - 1) : null,
                  ),
                  Text(
                    value.toString(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDark
                          ? colorScheme.primary
                          : AppTheme.primaryGreenDark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    color: colorScheme.onSurface,
                    onPressed: value < max ? () => onChanged(value + 1) : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
