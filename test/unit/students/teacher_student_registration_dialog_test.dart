import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/students/presentation/screens/teacher_student_registration_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeStudentsRepository implements StudentsRepository {
  List<StudentModel> students = [];
  StudentModel? lastCreated;

  @override
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    StudentStatus? status,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async => students;

  @override
  Future<StudentModel> createStudent(StudentModel student) async {
    lastCreated = student;
    students.add(student);
    return student;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeStudentsRepository fakeStudentsRepo;

  const testClass = ClassModel(
    id: 'class_alpha',
    name: 'حلقة الإتقان',
    levelOrder: 1,
    targetFromAyahId: 1,
    targetToAyahId: 148,
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );
  });

  setUp(() {
    fakeStudentsRepo = _FakeStudentsRepository();
  });

  Widget createWidget({required ClassModel assignedClass}) {
    return ProviderScope(
      overrides: [
        studentsRepositoryProvider.overrideWithValue(fakeStudentsRepo),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar')],
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: ElevatedButton(
                onPressed: () => TeacherStudentRegistrationDialog.show(
                  ctx,
                  assignedClass: assignedClass,
                ),
                child: const Text('افتح النافذة'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('TeacherStudentRegistrationDialog Widget Tests', () {
    testWidgets('renders dialog with locked assigned class name and notice', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget(assignedClass: testClass));
      await tester.pumpAndSettle();

      // Open Dialog
      await tester.tap(find.text('افتح النافذة'));
      await tester.pumpAndSettle();

      expect(find.text('تسجيل تلميذ جديد في الحلقة'), findsOneWidget);
      expect(find.text('حلقة الإتقان'), findsOneWidget);
      expect(find.textContaining('إلى الشيخ المدير للاعتماد'), findsOneWidget);
      expect(find.text('إرسال طلب التسجيل'), findsOneWidget);
    });

    testWidgets('validates required and minimum length for student name', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget(assignedClass: testClass));
      await tester.pumpAndSettle();

      await tester.tap(find.text('افتح النافذة'));
      await tester.pumpAndSettle();

      final submitBtn = find.text('إرسال طلب التسجيل');

      // 1. Submit with empty name
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('هذا الحقل مطلوب'), findsOneWidget);
      expect(fakeStudentsRepo.lastCreated, isNull);

      // 2. Submit with too short name (1-2 chars)
      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, 'عل');
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('الاسم يجب ألا يقل عن 3 أحرف'), findsOneWidget);
      expect(fakeStudentsRepo.lastCreated, isNull);
    });

    testWidgets(
      'submits student with pendingApproval status for the assigned class',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(createWidget(assignedClass: testClass));
        await tester.pumpAndSettle();

        await tester.tap(find.text('افتح النافذة'));
        await tester.pumpAndSettle();

        // Enter student details
        final textFields = find.byType(TextFormField);
        // Field 0: Full Name
        await tester.enterText(textFields.at(0), 'يوسف بن إبراهيم القاسمي');
        // Field 1: Guardian Name
        await tester.enterText(textFields.at(1), 'إبراهيم القاسمي');
        // Field 2: Guardian Phone
        await tester.enterText(textFields.at(2), '0555123456');
        // Field 3: Notes
        await tester.enterText(textFields.at(3), 'تلميذ مجد وذكي');
        await tester.pumpAndSettle();

        // Submit
        final submitBtn = find.text('إرسال طلب التسجيل');
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        // Verify created student payload integrity
        expect(fakeStudentsRepo.lastCreated, isNotNull);
        expect(
          fakeStudentsRepo.lastCreated!.fullName,
          'يوسف بن إبراهيم القاسمي',
        );
        expect(fakeStudentsRepo.lastCreated!.classId, 'class_alpha');
        expect(
          fakeStudentsRepo.lastCreated!.status,
          StudentStatus.pendingApproval,
        );
        expect(fakeStudentsRepo.lastCreated!.guardianName, 'إبراهيم القاسمي');
        expect(fakeStudentsRepo.lastCreated!.guardianPhone, '0555123456');
        expect(fakeStudentsRepo.lastCreated!.notes, 'تلميذ مجد وذكي');

        // Success confirmation dialog is shown
        expect(find.text('تم إرسال الطلب'), findsOneWidget);
      },
    );
  });
}
