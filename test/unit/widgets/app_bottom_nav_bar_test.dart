import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/core/design_system/widgets/app_bottom_nav_bar.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sp;

class _FakeAuthRepo implements AuthRepository {
  @override
  Stream<sp.AuthState> get onAuthStateChange => const Stream.empty();

  @override
  Future<UserProfile?> getCurrentUserProfile() async => null;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
  }) async => throw UnimplementedError();

  @override
  Future<UserProfile> changePassword({required String newPassword}) async =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

Widget _buildNavBarTestApp({
  required UserRole role,
  required String currentRoute,
}) {
  final profile = UserProfile(
    id: 'user-id-1',
    fullName: 'مستخدم تجريبي',
    username: 'testuser',
    role: role,
    isActive: true,
    mustChangePassword: false,
    createdAt: DateTime(2026),
  );

  final authState = AuthState(
    status: AuthStatus.authenticated,
    profile: profile,
  );

  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
      authNotifierProvider.overrideWith(() => _FixedAuthNotifier(authState)),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar')],
      locale: const Locale('ar'),
      home: Scaffold(
        bottomNavigationBar: AppBottomNavBar(currentRoute: currentRoute),
      ),
    ),
  );
}

class _FixedAuthNotifier extends AuthNotifier {
  final AuthState initial;
  _FixedAuthNotifier(this.initial);

  @override
  AuthState build() => initial;
}

void main() {
  group('AppBottomNavBar Tests', () {
    testWidgets('renders Teacher nav items when user is teacher', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildNavBarTestApp(
          role: UserRole.teacher,
          currentRoute: AppRoutes.teacher,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('اليوم'), findsOneWidget);
      expect(find.text('الحضور'), findsOneWidget);
      expect(find.text('التقارير'), findsOneWidget);
      expect(find.text('الملف الشخصي'), findsOneWidget);
      expect(find.text('الرئيسية'), findsNothing);
    });

    testWidgets('renders Admin nav items when user is admin', (tester) async {
      await tester.pumpWidget(
        _buildNavBarTestApp(
          role: UserRole.admin,
          currentRoute: AppRoutes.admin,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('الطبقات'), findsOneWidget);
      expect(find.text('إدارة المعلمين'), findsOneWidget);
      expect(find.text('الطلبة'), findsOneWidget);
      expect(find.text('الملف الشخصي'), findsOneWidget);
      expect(find.text('اليوم'), findsNothing);
    });
  });
}
