import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/attendance/presentation/widgets/absent_whatsapp_sheet.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/l10n/app_localizations.dart';

void main() {
  Widget createSheet({
    required List<StudentModel> students,
    Future<bool> Function(StudentModel student, String message)? onSendOverride,
  }) {
    return MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(
        body: AbsentWhatsAppSheet(
          absentStudents: students,
          sessionDate: DateTime(2026, 12, 2),
          notes: const {'s1': 'غياب بدون عذر'},
          schoolName: 'مدرسة الإتقان',
          onSendOverride: onSendOverride,
        ),
      ),
    );
  }

  testWidgets(
    'displays absent students, disables missing phone, and marks opened on send',
    (tester) async {
      String? sentStudentId;
      String? sentMessage;

      final students = [
        const StudentModel(
          id: 's1',
          fullName: 'أحمد بن علي',
          guardianName: 'علي محمد',
          guardianPhone: '0666123456',
          className: 'حلقة الفجر',
        ),
        const StudentModel(
          id: 's2',
          fullName: 'يوسف بلحاج',
          guardianName: 'بلحاج',
          className: 'حلقة الفجر',
        ),
      ];

      await tester.pumpWidget(
        createSheet(
          students: students,
          onSendOverride: (student, message) async {
            sentStudentId = student.id;
            sentMessage = message;
            return true;
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إشعار أولياء أمور الغائبين'), findsOneWidget);
      expect(find.text('أحمد بن علي'), findsOneWidget);
      expect(find.text('يوسف بلحاج'), findsOneWidget);
      expect(
        find.textContaining('رقم الولي غير مسجل أو غير صالح'),
        findsOneWidget,
      );

      // Tap send button for the student with valid phone
      final enabledSendBtn = find.widgetWithText(FilledButton, 'إرسال واتساب');
      expect(enabledSendBtn, findsOneWidget);
      await tester.tap(enabledSendBtn);
      await tester.pumpAndSettle();

      expect(sentStudentId, equals('s1'));
      expect(sentMessage, contains('أحمد بن علي'));
      expect(sentMessage, contains('غياب بدون عذر'));
      expect(find.text('تم الفتح'), findsOneWidget);
    },
  );
}
