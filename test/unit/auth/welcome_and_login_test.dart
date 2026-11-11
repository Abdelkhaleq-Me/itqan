import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/presentation/screens/login_screen.dart';
import 'package:itqan/features/auth/presentation/screens/welcome_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sp;

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<sp.AuthState> get onAuthStateChange => const Stream.empty();

  @override
  Future<UserProfile?> getCurrentUserProfile() async => null;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
  }) async => throw UnimplementedError();

  @override
  Future<UserProfile> changePassword({required String newPassword}) async =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

Widget _buildTestApp(Widget child) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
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
    testWidgets('renders brand, title, and both role cards', (tester) async {
      await tester.pumpWidget(_buildTestApp(const WelcomeScreen()));
      await tester.pumpAndSettle();

      expect(find.textContaining('إِتْقَان'), findsOneWidget);
      expect(find.textContaining('متابعة الحفظ بإتقان'), findsOneWidget);
      expect(find.textContaining('الدخول كمدير'), findsOneWidget);
      expect(find.textContaining('الدخول كمعلم'), findsOneWidget);
      expect(find.byIcon(Icons.admin_panel_settings_rounded), findsOneWidget);
      expect(find.byIcon(Icons.school_rounded), findsOneWidget);
    });
  });

  group('LoginScreen Adaptive Role Tests', () {
    testWidgets('renders Teacher role variant correctly', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const LoginScreen(initialRole: 'teacher')),
      );
      await tester.pumpAndSettle();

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

      expect(find.textContaining('الدخول كمدير'), findsWidgets);
      expect(find.textContaining('المدير'), findsWidgets);
      expect(find.textContaining('تغيير الدور'), findsOneWidget);
    });
  });
}
