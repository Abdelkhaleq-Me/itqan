import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/constants/app_constants.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart'
    show AuthSessionEvent;
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockResilientAuthRepository implements AuthRepository {
  bool updateUserCalled = false;
  bool completeRpcCalled = false;
  bool simulateSamePasswordOnUpdate = false;
  bool simulateOtherAuthError = false;
  UserProfile? currentUserProfile;

  @override
  Stream<AuthSessionEvent> get onAuthStateChange => const Stream.empty();

  @override
  Future<UserProfile?> getCurrentUserProfile() async => currentUserProfile;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<UserProfile> changePassword({required String newPassword}) async {
    if (currentUserProfile == null) {
      throw const AuthFailure('لا توجد جلسة نشطة. يرجى تسجيل الدخول أولاً.');
    }

    if (newPassword.length < AppConstants.minPasswordLength) {
      throw const AuthFailure(
        'كلمة السر يجب ألا تقل عن ${AppConstants.minPasswordLength} أحرف',
      );
    }

    try {
      updateUserCalled = true;
      if (simulateSamePasswordOnUpdate) {
        try {
          throw const AuthException(
            'New password should be different from the old password',
            code: 'same_password',
          );
        } on AuthException catch (e) {
          final msg = e.message.toLowerCase();
          final isSamePassword =
              e.code == 'same_password' ||
              msg.contains('different from the old password') ||
              msg.contains('same_password');

          if (!isSamePassword) {
            rethrow;
          }
        }
      } else if (simulateOtherAuthError) {
        throw const AuthException(
          'Password should be at least 6 characters',
          code: 'weak_password',
        );
      }

      completeRpcCalled = true;
      currentUserProfile = currentUserProfile!.copyWith(
        mustChangePassword: false,
      );
      return currentUserProfile!;
    } on AuthException catch (e) {
      throw AuthFailure(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw AuthFailure(NetworkErrorMapper.toArabicMessage(e));
    }
  }
}

void main() {
  group('ChangePassword Resilience & Error Handling', () {
    late MockResilientAuthRepository repo;

    setUp(() {
      repo = MockResilientAuthRepository();
      repo.currentUserProfile = UserProfile(
        id: 'teacher-1',
        fullName: 'الشيخ بشير',
        username: 'admin1',
        role: UserRole.teacher,
        isActive: true,
        mustChangePassword: true,
        createdAt: DateTime.now(),
      );
    });

    test('recovers from same_password error on retry and completes password change', () async {
      // Simulating the user retrying after a previous partial failure
      repo.simulateSamePasswordOnUpdate = true;

      final result = await repo.changePassword(newPassword: 'MyNewSecurePass1');

      expect(repo.updateUserCalled, isTrue);
      expect(repo.completeRpcCalled, isTrue);
      expect(result.mustChangePassword, isFalse);
      expect(result.username, 'admin1');
    });

    test('validates minimum password length', () async {
      expect(
        () => repo.changePassword(newPassword: '123'),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            contains('كلمة السر يجب ألا تقل عن'),
          ),
        ),
      );
      expect(repo.updateUserCalled, isFalse);
    });

    test(
      'propagates non-same_password AuthException as Arabic error',
      () async {
        repo.simulateOtherAuthError = true;

        expect(
          () => repo.changePassword(newPassword: 'shortpass'),
          throwsA(
            isA<AuthFailure>().having(
              (e) => e.message,
              'message',
              contains('كلمة السر يجب ألا تقل عن 6 أحرف'),
            ),
          ),
        );
        expect(repo.completeRpcCalled, isFalse);
      },
    );

    test('handles no active user session gracefully', () async {
      repo.currentUserProfile = null;

      expect(
        () => repo.changePassword(newPassword: 'ValidPass123'),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            contains('لا توجد جلسة نشطة'),
          ),
        ),
      );
    });
  });
}
