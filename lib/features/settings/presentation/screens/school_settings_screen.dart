import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/app/router/app_routes.dart';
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

  List<int> _schoolDays = [0, 1, 2, 3, 4];
  int _weekStart = 0;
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
      AppSnackBar.showTopError(context, message: e.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsAsync = ref.watch(schoolSettingsProvider);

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
                _buildQuickNavSection(context, l10n),
                const SizedBox(height: 24),

                // Section 1: School Identity
                _buildSectionHeader(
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
                            color: isSelected ? Colors.white : null,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppTheme.primaryGreen,
                        checkmarkColor: Colors.white,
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
                  decoration: InputDecoration(
                    labelText: l10n.weekStartLabel,
                    prefixIcon: const Icon(Icons.first_page_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 0,
                      child: Text('الأحد (الافتراضي)'),
                    ),
                    DropdownMenuItem(value: 6, child: Text('السبت')),
                    DropdownMenuItem(value: 1, child: Text('الإثنين')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _weekStart = val);
                  },
                ),
                const SizedBox(height: 24),

                // Section 3: Rules & Limits
                _buildSectionHeader(
                  title: 'قواعد التعديل والتنبيهات',
                  icon: Icons.tune_rounded,
                ),
                const SizedBox(height: 12),

                _buildStepperCard(
                  title: l10n.editWindowDaysLabel,
                  subtitle: 'يُسمح للمعلم بتعديل وحذف سجلاته خلال هذه المدة فقط، بعدها يصبح التعديل للمدير حصراً.',
                  value: _editWindowDays,
                  min: 1,
                  max: 14,
                  onChanged: (v) => setState(() => _editWindowDays = v),
                ),
                const SizedBox(height: 12),

                _buildStepperCard(
                  title: l10n.absenceAlertStreakLabel,
                  subtitle: 'يظهر تنبيه في لوحة المدير عند غياب الطالب لعدد متتابع من الأيام.',
                  value: _absenceAlertStreak,
                  min: 1,
                  max: 30,
                  onChanged: (v) => setState(() => _absenceAlertStreak = v),
                ),
                const SizedBox(height: 12),

                _buildStepperCard(
                  title: l10n.noRecitationAlertDaysLabel,
                  subtitle: 'يظهر تنبيه في لوحة المدير عند مرور هذا العدد من الأيام دون تسميع جديد.',
                  value: _noRecitationAlertDays,
                  min: 1,
                  max: 60,
                  onChanged: (v) => setState(() => _noRecitationAlertDays = v),
                ),
                const SizedBox(height: 12),

                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      l10n.excusedCountsAsAbsentLabel,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'عند التفعيل، تُحسب جلسة «بعذر» ضمن نسب الغياب بدلاً من استثنائها',
                    ),
                    value: _excusedCountsAsAbsent,
                    activeTrackColor: AppTheme.primaryGreen,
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
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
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

  Widget _buildSectionHeader({required String title, required IconData icon}) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryGreenDark, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryGreenDark,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickNavSection(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildNavTile(
          icon: Icons.beach_access_rounded,
          title: l10n.holidaysTitle,
          subtitle: l10n.holidaysSubtitle,
          color: Colors.teal.shade700,
          onTap: () => context.push(AppRoutes.adminSettingsHolidays),
        ),
        const SizedBox(height: 10),
        _buildNavTile(
          icon: Icons.stars_rounded,
          title: l10n.gradeScaleTitle,
          subtitle: l10n.gradeScaleSubtitle,
          color: Colors.amber.shade900,
          onTap: () => context.push(AppRoutes.adminSettingsGrades),
        ),
        const SizedBox(height: 10),
        _buildNavTile(
          icon: Icons.history_edu_rounded,
          title: l10n.auditLogTitle,
          subtitle: l10n.auditLogSubtitle,
          color: Colors.indigo.shade700,
          onTap: () => context.push(AppRoutes.adminAuditLog),
        ),
      ],
    );
  }

  Widget _buildNavTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: color,
          radius: 20,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildStepperCard({
    required String title,
    required String subtitle,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: value > min ? () => onChanged(value - 1) : null,
                  ),
                  Text(
                    value.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppTheme.primaryGreenDark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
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
