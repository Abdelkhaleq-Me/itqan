import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_bottom_nav_bar.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/app_top_bar.dart';
import 'package:itqan/core/design_system/widgets/avatar.dart';
import 'package:itqan/core/design_system/widgets/empty_state.dart';
import 'package:itqan/core/design_system/widgets/error_state.dart';
import 'package:itqan/core/design_system/widgets/section_header.dart';
import 'package:itqan/core/design_system/widgets/stat_tile.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/recitation/presentation/providers/today_recitations_provider.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/features/students/presentation/screens/teacher_student_registration_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class TeacherTodayScreen extends ConsumerStatefulWidget {
  const TeacherTodayScreen({super.key});

  @override
  ConsumerState<TeacherTodayScreen> createState() => _TeacherTodayScreenState();
}

class _TeacherTodayScreenState extends ConsumerState<TeacherTodayScreen> {
  String? _selectedClassId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() {
    final classesState = ref.read(teacherAssignedClassesProvider);
    final classes = classesState.value ?? [];

    if ((_selectedClassId == null ||
            !classes.any((c) => c.id == _selectedClassId)) &&
        classes.isNotEmpty) {
      _selectedClassId = classes.first.id;
    }

    if (_selectedClassId != null) {
      ref
          .read(todayRecitationsProvider.notifier)
          .load(classId: _selectedClassId!);
    }
  }

  void _onClassChanged(String newClassId) {
    if (newClassId != _selectedClassId) {
      setState(() => _selectedClassId = newClassId);
      ref.read(todayRecitationsProvider.notifier).load(classId: newClassId);
    }
  }

  Future<void> _refresh() async {
    await ref.read(teacherAssignedClassesProvider.notifier).refresh();
    if (!mounted) return;
    final updatedClasses = ref.read(teacherAssignedClassesProvider).value ?? [];
    if (updatedClasses.isNotEmpty) {
      if (_selectedClassId == null ||
          !updatedClasses.any((c) => c.id == _selectedClassId)) {
        setState(() {
          _selectedClassId = updatedClasses.first.id;
        });
      }
    } else {
      if (_selectedClassId != null) {
        setState(() {
          _selectedClassId = null;
        });
      }
    }

    await Future.wait([
      if (_selectedClassId != null)
        ref.read(todayRecitationsProvider.notifier).refresh(),
      ref.refresh(pendingStudentsProvider.future),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);
    final profile = authState.profile;
    final classesState = ref.watch(teacherAssignedClassesProvider);
    final classes = classesState.value ?? [];

    ref.listen<AsyncValue<List<ClassModel>>>(teacherAssignedClassesProvider, (
      prev,
      next,
    ) {
      final nextClasses = next.value ?? [];
      if (nextClasses.isNotEmpty) {
        if (_selectedClassId == null ||
            !nextClasses.any((c) => c.id == _selectedClassId)) {
          setState(() {
            _selectedClassId = nextClasses.first.id;
          });
          ref
              .read(todayRecitationsProvider.notifier)
              .load(classId: nextClasses.first.id);
        }
      } else {
        if (_selectedClassId != null) {
          setState(() {
            _selectedClassId = null;
          });
        }
      }
    });
    final todayState = ref.watch(todayRecitationsProvider);
    final quranRepo = ref.watch(quranRepositoryProvider);

    final dateFormat = DateFormat('EEEE d MMMM yyyy', 'ar');

    return Scaffold(
      appBar: AppTopBar(
        title: l10n.teacherTodayTitle,
        leadingProfileSlot: Avatar(
          name: profile?.fullName ?? l10n.roleTeacher,
          imageUrl: profile?.avatarUrl,
          radius: 18,
          onTap: () => context.push(AppRoutes.profile),
        ),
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
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Welcome & Date Banner
                      AppCard(
                        onTap: () => context.push(AppRoutes.profile),
                        child: Row(
                          children: [
                            Avatar(
                              name: profile?.fullName ?? l10n.roleTeacher,
                              imageUrl: profile?.avatarUrl,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.welcomeUser(
                                      profile?.fullName ?? l10n.roleTeacher,
                                    ),
                                    style: AppTypography.titleMedium.copyWith(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    dateFormat.format(
                                      DatePeriodHelper.schoolToday(),
                                    ),
                                    style: AppTypography.bodySmall.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (classes.isEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E2620)
                                : colorScheme.surfaceContainerHighest
                                      .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? colorScheme.outlineVariant
                                  : colorScheme.outlineVariant.withValues(
                                      alpha: 0.5,
                                    ),
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.school_outlined,
                                size: 56,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.noClassAssignedTitle,
                                style: AppTypography.titleMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.noClassAssignedBody,
                                style: AppTypography.bodySmall.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                onPressed: _refresh,
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 18,
                                ),
                                label: Text(l10n.refreshDataButton),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        // Class Selector (Chips if multiple classes, per SPEC.md: "تبديل بين طبقتيه")
                        if (classes.length > 1) ...[
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: classes.map((c) {
                                final isSelected = _selectedClassId == c.id;
                                return Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 8,
                                  ),
                                  child: ChoiceChip(
                                    label: Text(
                                      c.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? colorScheme.onPrimary
                                            : colorScheme.onSurface,
                                      ),
                                    ),
                                    selected: isSelected,
                                    selectedColor: colorScheme.primary,
                                    backgroundColor:
                                        colorScheme.surfaceContainer,
                                    onSelected: (selected) {
                                      if (selected) {
                                        _onClassChanged(c.id);
                                      }
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ] else ...[
                          // Single assigned class indicator
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: isDark ? 0.2 : 0.08,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(
                                      alpha: 0.15,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.school_rounded,
                                    size: 18,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        classes.first.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                      if (classes.first.description != null &&
                                          classes
                                              .first
                                              .description!
                                              .isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          classes.first.description!,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(
                                      alpha: isDark ? 0.3 : 0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    l10n.levelOrderText(
                                      classes.first.levelOrder,
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Today's Metrics Bar
                        Row(
                          children: [
                            Expanded(
                              child: StatTile(
                                label: l10n.attendeesStat,
                                value: '${todayState.presentCount}',
                                leadingIcon: Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: isDark
                                      ? const Color(0xFF81C784)
                                      : AppColors.present,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: StatTile(
                                label: l10n.recitedToday,
                                value: '${todayState.recitedCount}',
                                leadingIcon: Icon(
                                  Icons.record_voice_over_rounded,
                                  color: isDark
                                      ? const Color(0xFFFFD54F)
                                      : AppColors.gold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: StatTile(
                                label: l10n.remainingStat,
                                value: '${todayState.remainingCount}',
                                leadingIcon: Icon(
                                  Icons.pending_actions_rounded,
                                  color: isDark
                                      ? const Color(0xFFFFB74D)
                                      : AppColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Quick Take Attendance Card (Touch target >= 56dp)
                        AppCard(
                          onTap: () async {
                            final classId =
                                _selectedClassId ??
                                (classes.isNotEmpty ? classes.first.id : null);
                            await context.push(
                              classId != null
                                  ? '${AppRoutes.attendance}?classId=$classId'
                                  : AppRoutes.attendance,
                            );
                            await _refresh();
                          },
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(
                                    alpha: isDark ? 0.2 : 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.how_to_reg_rounded,
                                  color: colorScheme.primary,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.takeAttendanceCardTitle,
                                      style: AppTypography.titleMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.takeAttendanceCardSubtitle,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Pending Students in This Class (Teacher View)
                        Builder(
                          builder: (context) {
                            final pendingList =
                                ref
                                    .watch(pendingStudentsProvider)
                                    .asData
                                    ?.value ??
                                [];
                            final classPending = pendingList
                                .where((s) => s.classId == _selectedClassId)
                                .toList();
                            if (classPending.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF332005)
                                    : Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark
                                      ? const Color(0xFFFFB74D)
                                            .withValues(alpha: 0.3)
                                      : Colors.orange.shade200,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.pending_actions_rounded,
                                        size: 18,
                                        color: isDark
                                            ? const Color(0xFFFFB74D)
                                            : Colors.orange.shade800,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l10n.pendingApprovalStudentsCount(
                                          classPending.length,
                                        ),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? const Color(0xFFFFCC80)
                                              : Colors.orange.shade900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: classPending.map((s) {
                                      return Chip(
                                        backgroundColor: colorScheme.surface,
                                        side: BorderSide(
                                          color: isDark
                                              ? const Color(0xFFFFB74D)
                                                    .withValues(alpha: 0.4)
                                              : Colors.orange.shade300,
                                        ),
                                        avatar: CircleAvatar(
                                          backgroundColor: isDark
                                              ? const Color(0xFFFFB74D)
                                              : Colors.orange,
                                          child: const Icon(
                                            Icons.hourglass_empty_rounded,
                                            size: 12,
                                            color: Colors.white,
                                          ),
                                        ),
                                        label: Text(
                                          s.fullName,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark
                                                ? const Color(0xFFFFCC80)
                                                : Colors.orange.shade900,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        // Section Header: Today's Recitations Roster
                        SectionHeader(
                          title: l10n.todayRecitationsTitle,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${todayState.recitedCount} / ${todayState.totalStudents}',
                              style: AppTypography.labelMedium.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),

              // Student List
              if (classes.isEmpty)
                const SliverToBoxAdapter(child: SizedBox.shrink())
              else if (todayState.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (todayState.errorMessage != null &&
                  todayState.items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorState(
                    message: todayState.errorMessage ?? l10n.errorUnknown,
                    onRetry: _refresh,
                  ),
                )
              else if (todayState.items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    title: l10n.noStudentsInClass,
                    icon: Icons.people_outline_rounded,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final item = todayState.items[index];
                      final student = item.student;
                      final recitation = item.recitation;
                      final hasRecited = item.hasRecited;

                      String rangeText = '';
                      if (hasRecited && quranRepo.isInitialized) {
                        try {
                          rangeText = quranRepo.formatAyahRange(
                            recitation!.fromAyahId,
                            recitation.toAyahId,
                          );
                        } catch (e) {
                          debugPrint(
                            'TeacherTodayScreen formatAyahRange error: $e',
                          );
                        }
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              // Student Order / Avatar
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: hasRecited
                                    ? (isDark
                                          ? AppColors.presentDarkContainer
                                          : AppColors.presentLight)
                                    : colorScheme.surfaceContainerHighest,
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: hasRecited
                                        ? (isDark
                                              ? const Color(0xFF81C784)
                                              : AppColors.present)
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Student Details & Recitation Status
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.fullName,
                                      style: AppTypography.titleMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    if (hasRecited) ...[
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: item.recitations.map((r) {
                                          return InkWell(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            onTap: () async {
                                              final classId =
                                                  _selectedClassId ??
                                                  student.classId ??
                                                  '';
                                              final res = await context.push(
                                                '/recitations/edit/${r.id}?studentId=${student.id}&classId=$classId&studentName=${Uri.encodeComponent(student.fullName)}',
                                              );
                                              if (res == true && mounted) {
                                                await _refresh();
                                              }
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: r.grade.backgroundColor,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: r.grade.color
                                                      .withValues(alpha: 0.35),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    '${r.kind.labelAr} • ${r.grade.labelAr}',
                                                    style: TextStyle(
                                                      color: r.grade.color,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Icon(
                                                    Icons.edit_outlined,
                                                    size: 11,
                                                    color: r.grade.color,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                      if (rangeText.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          rangeText,
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ] else ...[
                                      Text(
                                        l10n.notRecitedToday,
                                        style: AppTypography.bodySmall.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              // Action: Recite or Add Additional / Edit Buttons (Touch target >= 48dp)
                              if (!hasRecited)
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    foregroundColor: colorScheme.onPrimary,
                                    minimumSize: const Size(
                                      100,
                                      AppTouchTargets.minTarget,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                  onPressed: () async {
                                    final classId =
                                        _selectedClassId ??
                                        student.classId ??
                                        '';
                                    final res = await context.push(
                                      '${AppRoutes.recitationNew}?studentId=${student.id}&classId=$classId&studentName=${Uri.encodeComponent(student.fullName)}',
                                    );
                                    if (res == true) {
                                      await _refresh();
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.record_voice_over_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    l10n.startRecitation,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              else
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: l10n.addExtraRecitationTooltip,
                                      style: IconButton.styleFrom(
                                        minimumSize: const Size(
                                          AppTouchTargets.minTarget,
                                          AppTouchTargets.minTarget,
                                        ),
                                        foregroundColor: colorScheme.primary,
                                      ),
                                      icon: const Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 22,
                                      ),
                                      onPressed: () async {
                                        final classId =
                                            _selectedClassId ??
                                            student.classId ??
                                            '';
                                        final res = await context.push(
                                          '${AppRoutes.recitationNew}?studentId=${student.id}&classId=$classId&studentName=${Uri.encodeComponent(student.fullName)}',
                                        );
                                        if (res == true) {
                                          await _refresh();
                                        }
                                      },
                                    ),
                                    IconButton(
                                      tooltip: l10n.editRecitationTitle,
                                      style: IconButton.styleFrom(
                                        minimumSize: const Size(
                                          AppTouchTargets.minTarget,
                                          AppTouchTargets.minTarget,
                                        ),
                                        foregroundColor:
                                            colorScheme.onSurfaceVariant,
                                      ),
                                      icon: const Icon(
                                        Icons.edit_note_rounded,
                                        size: 24,
                                      ),
                                      onPressed: () async {
                                        final classId =
                                            _selectedClassId ??
                                            student.classId ??
                                            '';
                                        final res = await context.push(
                                          '/recitations/edit/${recitation!.id}?studentId=${student.id}&classId=$classId&studentName=${Uri.encodeComponent(student.fullName)}',
                                        );
                                        if (res == true) {
                                          await _refresh();
                                        }
                                      },
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      );
                    }, childCount: todayState.items.length),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentRoute: AppRoutes.teacher,
      ),
      floatingActionButton: classes.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () async {
                final selectedClass = classes.firstWhere(
                  (c) => c.id == _selectedClassId,
                  orElse: () => classes.first,
                );
                final res = await TeacherStudentRegistrationDialog.show(
                  context,
                  assignedClass: selectedClass,
                );
                if (res == true) {
                  await _refresh();
                }
              },
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(
                l10n.registerStudentButton,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
    );
  }
}
