import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/screens/login_screen.dart';
import 'package:itqan/features/auth/presentation/screens/welcome_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeAuthRepository implements AuthRepository {
  UserRole? lastExpectedRole;
  String? lastUsername;
  AuthFailure? failureToThrow;

  @override
  Stream<AuthSessionEvent> get onAuthStateChange => const Stream.empty();

  @override
  Future<UserProfile?> getCurrentUserProfile() async => null;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
  }) async {
    lastUsername = username;
    lastExpectedRole = expectedRole;
    if (failureToThrow != null) {
      throw failureToThrow!;
    }
    return UserProfile(
      id: 'test_id',
      fullName: 'مستخدم تجريبي',
      username: username,
      role: expectedRole ?? UserRole.teacher,
      isActive: true,
      mustChangePassword: false,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserProfile> changePassword({required String newPassword}) async =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

Widget _buildTestApp(Widget child, [_FakeAuthRepository? repo]) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repo ?? _FakeAuthRepository()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar')],
      locale: const Locale('ar'),
      home: child,
    ),
  );
}

void main() {
  group('WelcomeScreen Widget Tests', () {
    testWidgets(
      'renders brand, school name in Maghrebi script, and both role cards',
      (tester) async {
        await tester.pumpWidget(_buildTestApp(const WelcomeScreen()));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('مدرسة الشيخ الحاج عبد الحي داحيا'),
          findsWidgets,
        );
        expect(find.textContaining('رحمه الله تعالى'), findsWidgets);
        expect(find.textContaining('للتعليم القرآني'), findsOneWidget);
        expect(find.textContaining('الدخول كمدير'), findsOneWidget);
        expect(find.textContaining('الدخول كمعلم'), findsOneWidget);
        expect(find.byIcon(Icons.admin_panel_settings_rounded), findsOneWidget);
        expect(find.byIcon(Icons.school_rounded), findsOneWidget);
      },
    );
  });

  group('LoginScreen Adaptive Role Tests', () {
    testWidgets('renders Teacher role variant correctly', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const LoginScreen(initialRole: 'teacher')),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('مدرسة الشيخ الحاج عبد الحي داحيا'),
        findsWidgets,
      );
      expect(find.textContaining('رحمه الله تعالى'), findsWidgets);
      expect(find.textContaining('الدخول كمعلم'), findsWidgets);
      expect(find.textContaining('معلم'), findsWidgets);
      expect(find.textContaining('تغيير الدور'), findsOneWidget);
      expect(find.textContaining('اسم المستخدم'), findsOneWidget);
      expect(find.text('كلمة السر'), findsOneWidget);
      expect(find.textContaining('تسجيل الدخول'), findsOneWidget);
    });

    testWidgets('renders Admin role variant correctly', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const LoginScreen(initialRole: 'admin')),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('مدرسة الشيخ الحاج عبد الحي داحيا'),
        findsWidgets,
      );
      expect(find.textContaining('الدخول كمدير'), findsWidgets);
      expect(find.textContaining('المدير'), findsWidgets);
      expect(find.textContaining('تغيير الدور'), findsOneWidget);
    });

    testWidgets('toggles role in place without losing form inputs', (
      tester,
    ) async {
      final repo = _FakeAuthRepository();
      await tester.pumpWidget(
        _buildTestApp(const LoginScreen(initialRole: 'admin'), repo),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('الدخول كمدير'), findsWidgets);

      // Enter credentials
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'teacher1');
      await tester.enterText(textFields.at(1), 'password123');
      await tester.pumpAndSettle();

      // Tap Switch Role
      await tester.tap(find.textContaining('تغيير الدور'));
      await tester.pumpAndSettle();

      // Role title changed to Teacher
      expect(find.textContaining('الدخول كمعلم'), findsWidgets);

      // Preserved inputs
      expect(find.text('teacher1'), findsOneWidget);
      expect(find.text('password123'), findsOneWidget);

      // Submit form
      await tester.tap(find.textContaining('تسجيل الدخول'));
      await tester.pumpAndSettle();

      // Verified expectedRole sent as teacher
      expect(repo.lastExpectedRole, equals(UserRole.teacher));
      expect(repo.lastUsername, equals('teacher1'));
    });

    testWidgets(
      'displays role mismatch error and clears it when toggling role',
      (tester) async {
        final repo = _FakeAuthRepository()
          ..failureToThrow = const AuthFailure(
            'هذا الحساب مسجَّل كمعلم، اختر «الدخول كمعلم»',
            code: 'role_mismatch',
          );

        await tester.pumpWidget(
          _buildTestApp(const LoginScreen(initialRole: 'admin'), repo),
        );
        await tester.pumpAndSettle();

        // Enter credentials and submit
        final textFields = find.byType(TextField);
        await tester.enterText(textFields.at(0), 'teacher1');
        await tester.enterText(textFields.at(1), 'password123');
        await tester.tap(find.textContaining('تسجيل الدخول'));
        await tester.pumpAndSettle();

        // Error message appears in error box
        expect(
          find.text('هذا الحساب مسجَّل كمعلم، اختر «الدخول كمعلم»'),
          findsWidgets,
        );

        // Tap Switch Role to correct it
        await tester.tap(find.textContaining('تغيير الدور'));
        await tester.pumpAndSettle();

        // Role is now teacher and error message is cleared
        expect(find.textContaining('الدخول كمعلم'), findsWidgets);
        expect(
          find.text('هذا الحساب مسجَّل كمعلم، اختر «الدخول كمعلم»'),
          findsNothing,
        );
      },
    );
  });
}
