import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/design_system.dart';
import 'package:itqan/features/attendance/domain/models/attendance_status.dart';
import 'package:itqan/features/recitation/domain/models/grade_scale.dart';
import 'package:itqan/l10n/app_localizations.dart';

Widget _wrapWithApp(Widget child, {bool isDark = false}) {
  return MaterialApp(
    locale: const Locale('ar'),
    theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  group('Design System Components Test Suite', () {
    testWidgets(
      'AppTopBar renders title, subtitle, leading profile and trailing notification slots',
      (tester) async {
        await tester.pumpWidget(
          _wrapWithApp(
            const AppTopBar(
              title: 'عنوان الترويسة',
              subtitle: 'عنوان فرعي توضيحي',
              leadingProfileSlot: Text('PROFILESIGN'),
              trailingNotificationSlot: Text('NOTIFSIGN'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('عنوان الترويسة'), findsOneWidget);
        expect(find.text('عنوان فرعي توضيحي'), findsOneWidget);
        expect(find.text('PROFILESIGN'), findsOneWidget);
        expect(find.text('NOTIFSIGN'), findsOneWidget);
      },
    );

    testWidgets(
      'AppButton handles tap, loading state, and respects min touch target size',
      (tester) async {
        bool tapped = false;

        await tester.pumpWidget(
          _wrapWithApp(
            AppButton.filled(
              label: 'زر تجريبي',
              isPrimaryLarge: true,
              onPressed: () => tapped = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final buttonFinder = find.text('زر تجريبي');
        expect(buttonFinder, findsOneWidget);

        final size = tester.getSize(find.byType(FilledButton));
        expect(
          size.height,
          greaterThanOrEqualTo(AppTouchTargets.primaryTarget),
        );

        await tester.tap(buttonFinder);
        expect(tapped, isTrue);

        // Loading state test
        await tester.pumpWidget(
          _wrapWithApp(
            AppButton.filled(
              label: 'زر جاري التحميل',
              isLoading: true,
              onPressed: () => tapped = false,
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('زر جاري التحميل'), findsNothing);
      },
    );

    testWidgets('AppCard renders child and responds to tap', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        _wrapWithApp(
          AppCard(
            onTap: () => tapped = true,
            child: const Text('محتوى البطاقة'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('محتوى البطاقة'), findsOneWidget);
      await tester.tap(find.text('محتوى البطاقة'));
      expect(tapped, isTrue);
    });

    testWidgets(
      'StatTile displays label and large bold number with trailing widget',
      (tester) async {
        await tester.pumpWidget(
          _wrapWithApp(
            const StatTile(
              label: 'معدل الحضور',
              value: '95%',
              trailingWidget: Icon(Icons.star),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('معدل الحضور'), findsOneWidget);
        expect(find.text('95%'), findsOneWidget);
        expect(find.byIcon(Icons.star), findsOneWidget);
      },
    );

    testWidgets(
      'AttendanceChip cycles through states on tap with haptic feedback',
      (tester) async {
        AttendanceStatus current = AttendanceStatus.present;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return _wrapWithApp(
                AttendanceChip(
                  status: current,
                  onStatusChanged: (newStatus) {
                    setState(() => current = newStatus);
                  },
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('حاضر'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

        // Tap should advance to absent
        await tester.tap(find.byType(AttendanceChip));
        await tester.pumpAndSettle();

        expect(current, AttendanceStatus.absent);
        expect(find.text('غائب'), findsOneWidget);
        expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
      },
    );

    testWidgets('GradeTile renders grade details and triggers selection', (
      tester,
    ) async {
      GradeScale selected = GradeScale.excellent;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return _wrapWithApp(
              Column(
                children: [
                  GradeTile(
                    grade: GradeScale.excellent,
                    isSelected: selected == GradeScale.excellent,
                    onTap: () =>
                        setState(() => selected = GradeScale.excellent),
                  ),
                  GradeTile(
                    grade: GradeScale.weak,
                    isSelected: selected == GradeScale.weak,
                    onTap: () => setState(() => selected = GradeScale.weak),
                  ),
                ],
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ممتاز'), findsOneWidget);
      expect(find.text('95 درجة'), findsOneWidget);
      expect(find.text('ضعيف'), findsOneWidget);
      expect(find.text('40 درجة'), findsOneWidget);

      // Tap on weak tile
      await tester.tap(find.text('ضعيف'));
      await tester.pumpAndSettle();

      expect(selected, GradeScale.weak);
    });

    testWidgets('Avatar extracts initials correctly and displays fallback', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapWithApp(const Avatar(name: 'محمد الأمين')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'م'
          'ا',
        ),
        findsOneWidget,
      );
    });

    testWidgets('AppSearchField allows typing and clearing text', (
      tester,
    ) async {
      String searched = '';
      final controller = TextEditingController();

      await tester.pumpWidget(
        _wrapWithApp(
          AppSearchField(
            controller: controller,
            hintText: 'ابحث عن طالب',
            onChanged: (val) => searched = val,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'أحمد');
      await tester.pumpAndSettle();

      expect(searched, 'أحمد');
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(controller.text, isEmpty);
    });

    testWidgets('EmptyState and ErrorState render titles and action buttons', (
      tester,
    ) async {
      bool actionFired = false;
      bool retryFired = false;

      await tester.pumpWidget(
        _wrapWithApp(
          Column(
            children: [
              EmptyState(
                title: 'لا توجد بيانات',
                actionLabel: 'إضافة عنصر',
                onAction: () => actionFired = true,
              ),
              ErrorState(
                message: 'حدث خطأ في الشبكة',
                onRetry: () => retryFired = true,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('لا توجد بيانات'), findsOneWidget);
      expect(find.text('إضافة عنصر'), findsOneWidget);
      expect(find.text('حدث خطأ في الشبكة'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      await tester.tap(find.text('إضافة عنصر'));
      expect(actionFired, isTrue);

      await tester.tap(find.text('إعادة المحاولة'));
      expect(retryFired, isTrue);
    });

    testWidgets(
      'EmptyState and ErrorState do not overflow in tight vertical constraints (e.g. 95px)',
      (tester) async {
        await tester.pumpWidget(
          _wrapWithApp(
            const SizedBox(
              height: 95,
              width: 400,
              child: EmptyState(
                title: 'لا يوجد طلبة',
                icon: Icons.people_outline_rounded,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('لا يوجد طلبة'), findsOneWidget);

        await tester.pumpWidget(
          _wrapWithApp(
            const SizedBox(
              height: 95,
              width: 400,
              child: ErrorState(message: 'تعذر تحميل البيانات'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('تعذر تحميل البيانات'), findsOneWidget);
      },
    );

    testWidgets('BrandLogo renders CustomPaint with octagram', (tester) async {
      await tester.pumpWidget(_wrapWithApp(const BrandLogo(size: 80)));
      await tester.pumpAndSettle();

      expect(find.byType(BrandLogo), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });
}
