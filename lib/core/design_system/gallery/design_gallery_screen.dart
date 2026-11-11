import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/design_system/design_system.dart';
import 'package:itqan/features/attendance/domain/models/attendance_status.dart';
import 'package:itqan/features/recitation/domain/models/grade_scale.dart';

/// Interactive gallery screen demonstrating every design system component
/// in both light and dark themes. Accessible at `/debug/design`.
class DesignGalleryScreen extends ConsumerStatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  ConsumerState<DesignGalleryScreen> createState() =>
      _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends ConsumerState<DesignGalleryScreen> {
  AttendanceStatus _activeAttendanceStatus = AttendanceStatus.present;
  GradeScale _activeGrade = GradeScale.excellent;
  String _activeFilterId = 'all';
  bool _isLoadingButton = false;
  bool _isSelectionMode = false;
  bool _selectedStudent = false;
  final _textController = TextEditingController(text: 'أحمد بن علي');

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = theme.brightness == Brightness.dark;

    return AppScaffold(
      appBar: AppTopBar(
        title: 'معرض نظام التصميم',
        subtitle: 'المكونات والأنماط البصرية لإتقان',
        leadingProfileSlot: const Avatar(name: 'المدير', radius: 18),
        trailingNotificationSlot: Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.notifications_rounded, size: 20),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'التحويل للمظهر الفاتح' : 'التحويل للمظهر الداكن',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Theme and Brand Header
            AppCard(
              padding: EdgeInsets.zero,
              child: BrandTessellationDecoration(
                patternColor: theme.colorScheme.primary,
                opacity: 0.07,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      const BrandLogo(size: 64, showOuterGlow: true),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'إِتْقَان — الهوية البصرية',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'الوضع الحالي: ${themeMode == ThemeMode.dark
                                  ? "داكن"
                                  : themeMode == ThemeMode.light
                                  ? "فاتح"
                                  : "تلقائي (النظام)"}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // 2. Buttons
            const SectionHeader(
              title: 'الأزرار (AppButton)',
              subtitle:
                  'ارتفاع لا يقل عن 48dp وللأساسية 56dp مع مؤشر تحميل مدمج',
            ),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                SizedBox(
                  width: 170,
                  child: AppButton.filled(
                    label: 'زر رئيسي 56dp',
                    isPrimaryLarge: true,
                    onPressed: () {},
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: AppButton.tonal(
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: 'زر لوني (Tonal)',
                    onPressed: () {},
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: AppButton.outlined(label: 'زر محدد', onPressed: () {}),
                ),
                SizedBox(
                  width: 130,
                  child: AppButton.text(label: 'زر نصي', onPressed: () {}),
                ),
                SizedBox(
                  width: 150,
                  child: AppButton.filled(
                    isLoading: _isLoadingButton,
                    label: 'تبديل التحميل',
                    onPressed: () {
                      setState(() => _isLoadingButton = !_isLoadingButton);
                      Future.delayed(const Duration(seconds: 2), () {
                        if (mounted) setState(() => _isLoadingButton = false);
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // 3. Attendance Chips
            const SectionHeader(
              title: 'شرائح الحضور (AttendanceChip)',
              subtitle:
                  'أيقونة ولون ونص مع التبديل السريع بنقرة واحدة واهتزاز لمسي',
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('انقر على الشريحة للتبديل الدوري للحالة:'),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      AttendanceChip(
                        status: _activeAttendanceStatus,
                        onStatusChanged: (newStatus) {
                          setState(() => _activeAttendanceStatus = newStatus);
                        },
                      ),
                      const AttendanceChip(
                        status: AttendanceStatus.absent,
                        isEditable: false,
                      ),
                      const AttendanceChip(
                        status: AttendanceStatus.late,
                        isEditable: false,
                      ),
                      const AttendanceChip(
                        status: AttendanceStatus.excused,
                        isEditable: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // 4. Grade Tiles
            const SectionHeader(
              title: 'سلّم التقييم الخماسي (GradeTile)',
              subtitle: 'بطاقات التقييم الخمس الكبيرة (ممتاز إلى ضعيف)',
            ),
            Column(
              children: GradeScale.values.map((g) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: GradeTile(
                    grade: g,
                    isSelected: _activeGrade == g,
                    onTap: () => setState(() => _activeGrade = g),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),

            // 5. Statistics & KPI Tiles
            const SectionHeader(
              title: 'بطاقات الإحصائيات (StatTile & ProgressRing)',
              subtitle: 'أرقام كبيرة وعريضة وحلقات إنجاز متحركة',
            ),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'نسبة الحضور',
                    value: '94%',
                    subtitle: '28 من 30 طالباً',
                    trailingWidget: const ProgressRing(
                      progress: 0.94,
                      size: 40,
                      strokeWidth: 4,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatTile(
                    label: 'سَمَّعوا اليوم',
                    value: '18',
                    subtitle: 'من أصل 24 طالباً',
                    accentColor: AppColors.gold,
                    leadingIcon: const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // 6. Student List Tile
            SectionHeader(
              title: 'عنصر قائمة الطالب (StudentListTile)',
              subtitle: 'تصميم مريح مع بديل الأحرف الأولى ووضع التحديد الجماعي',
              trailing: TextButton.icon(
                icon: Icon(
                  _isSelectionMode
                      ? Icons.close_rounded
                      : Icons.checklist_rounded,
                  size: 18,
                ),
                label: Text(_isSelectionMode ? 'إلغاء التحديد' : 'تحديد متعدد'),
                onPressed: () {
                  setState(() => _isSelectionMode = !_isSelectionMode);
                },
              ),
            ),
            StudentListTile(
              studentId: 'demo-student-1',
              name: 'عمر بن الخطاب الجزائري',
              subtitle: 'الحزب 4 · سورة البقرة · الآية 142',
              isSelectionMode: _isSelectionMode,
              isSelected: _selectedStudent,
              onSelectChanged: (val) {
                setState(() => _selectedStudent = val ?? false);
              },
              trailing: const AttendanceChip(
                status: AttendanceStatus.present,
                isEditable: false,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            StudentListTile(
              studentId: 'demo-student-2',
              name: 'ياسين بن عبد الرحمن',
              subtitle: 'الحزب 12 · سورة المائدة · الثمن 3',
              isSelectionMode: _isSelectionMode,
              isSelected: false,
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.goldLight,
                  borderRadius: AppRadii.sm,
                  border: Border.all(color: AppColors.gold),
                ),
                child: const Text(
                  'ممتاز 95',
                  style: TextStyle(
                    color: AppColors.goldDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // 7. Search & Filter Bar
            const SectionHeader(title: 'البحث والتصفية (Search & Filter)'),
            AppSearchField(
              hintText: 'ابحث عن طالب أو حلقة أو سورة...',
              onChanged: (_) {},
            ),
            const SizedBox(height: AppSpacing.md),
            FilterChipsBar(
              selectedId: _activeFilterId,
              items: const [
                FilterChipItem(id: 'all', label: 'الكل', count: 42),
                FilterChipItem(id: 'active', label: 'النشطون', count: 38),
                FilterChipItem(id: 'pending', label: 'المعلقون', count: 4),
                FilterChipItem(id: 'paused', label: 'متوقفون', count: 2),
              ],
              onSelected: (id) => setState(() => _activeFilterId = id),
            ),
            const SizedBox(height: AppSpacing.xl),

            // 8. Form Section & Text Fields
            FormSection(
              title: 'نموذج إدخال البيانات (FormSection & AppTextField)',
              description:
                  'حقول متجاوبة مع زر إظهار كلمة السر وزر المسح الفوري',
              child: Column(
                children: [
                  AppTextField(
                    labelText: 'اسم المستخدم',
                    hintText: 'مثال: omar',
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    showClear: true,
                    controller: _textController,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const AppTextField(
                    labelText: 'كلمة السر',
                    hintText: 'أدخل كلمة السر',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                    isPassword: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // 9. Interactive Dialogs & Sheets Triggers
            const SectionHeader(
              title: 'النوافذ والتنبيهات (Sheets, Dialogs & Snackbars)',
            ),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                AppButton.tonal(
                  isFullWidth: false,
                  label: 'فتح نافذة سفلية',
                  onPressed: () {
                    AppBottomSheet.show(
                      context: context,
                      title: 'تفاصيل الحضور والتسميع',
                      subtitle: 'معلومات الحصة الحالية',
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'محتوى النافذة السفلية بحواف 24dp متناسقة مع اتجاه RTL ومقبض سحب في الأعلى.',
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppButton.filled(
                              label: 'تمت المراجعة',
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                AppButton.tonal(
                  isFullWidth: false,
                  label: 'تأكيد إجراء حساس',
                  onPressed: () async {
                    final confirmed = await ConfirmDestructiveDialog.show(
                      context: context,
                      title: 'أرشفة ملف الطالب',
                      message: 'هل أنت متأكد من رغبتك في نقل الطالب إلى الأرشيف؟ يمكن استعادته لاحقاً من قِبل المدير.',
                    );
                    if (context.mounted) {
                      AppSnackbar.show(
                        context,
                        message: confirmed ? 'تم التأكيد' : 'تم الإلغاء',
                        type: confirmed
                            ? AppSnackbarType.warning
                            : AppSnackbarType.info,
                      );
                    }
                  },
                ),
                AppButton.tonal(
                  isFullWidth: false,
                  label: 'رسالة مع تراجع (Snackbar Undo)',
                  onPressed: () {
                    AppSnackbar.showSuccess(
                      context,
                      message: 'تم حفظ الحضور بنجاح',
                      onUndo: () {
                        AppSnackbar.showInfo(
                          context,
                          message: 'تم التراجع عن الحفظ',
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // 10. Skeleton Loading Placeholder
            const SectionHeader(
              title: 'هياكل التحميل (SkeletonList)',
              subtitle: 'هياكل متحركة متناغمة بديلة للمؤشرات الدائرية',
            ),
            const SkeletonList(itemCount: 2),
            const SizedBox(height: AppSpacing.xl),

            // 11. Empty & Error States
            const SectionHeader(
              title: 'شاشات الحالات الخاصة (Empty & Error States)',
            ),
            AppCard(
              child: EmptyState(
                isCompact: true,
                title: 'لا يوجد طلبة في هذه الحلقة',
                subtitle:
                    'أضف طالباً جديداً لبدء تسجيل الحضور والتسميع اليومي.',
                actionLabel: 'إضافة طالب',
                onAction: () {},
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: ErrorState(
                isCompact: true,
                message: 'تعذر الاتصال بالخادم، يُرجى التحقق من الشبكة.',
                onRetry: () {},
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}
