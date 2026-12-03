import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/app/app.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';

class FakeAuthRepository implements AuthRepository {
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
    throw UnimplementedError();
  }

  @override
  Future<UserProfile> changePassword({required String newPassword}) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  testWidgets('ItqanApp renders WelcomeScreen and navigates to LoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: const ItqanApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify WelcomeScreen branding and role choices
    expect(
      find.textContaining('مدرسة الشيخ الحاج عبد الحي داحيا'),
      findsWidgets,
    );
    expect(find.textContaining('الدخول كمدير'), findsWidgets);
    expect(find.textContaining('الدخول كمعلم'), findsWidgets);

    // Tap on "الدخول كمعلم"
    await tester.tap(find.textContaining('الدخول كمعلم').first);
    await tester.pumpAndSettle();

    // Verify LoginScreen is displayed
    expect(find.textContaining('تسجيل الدخول'), findsWidgets);
  });
}
