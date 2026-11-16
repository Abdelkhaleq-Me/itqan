import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart' as domain;
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/recitation/presentation/providers/today_recitations_provider.dart';
import 'package:itqan/features/reports/presentation/providers/reports_provider.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthNotifier extends Notifier<domain.AuthState> {
  late AuthRepository _repository;

  @override
  domain.AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    final sub = _repository.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedOut &&
          state.status == domain.AuthStatus.authenticated) {
        state = domain.AuthState.unauthenticated();
        _invalidateUserScopedProviders();
      }
    });
    ref.onDispose(sub.cancel);
    _initSession();
    return domain.AuthState.initial();
  }

  Future<void> _initSession() async {
    try {
      final profile = await _repository.getCurrentUserProfile();
      if (state.status != domain.AuthStatus.initial) return;
      if (profile != null) {
        state = domain.AuthState.authenticated(profile);
      } else {
        state = domain.AuthState.unauthenticated();
      }
    } catch (_) {
      if (state.status == domain.AuthStatus.initial) {
        state = domain.AuthState.unauthenticated();
      }
    }
  }

  /// Attempts to sign in with username and password.
  /// Optionally verifies [expectedRole].
  /// Returns true if successful.
  Future<bool> signIn(
    String username,
    String password, {
    UserRole? expectedRole,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _repository.signIn(
        username: username,
        password: password,
        expectedRole: expectedRole,
      );
      state = domain.AuthState.authenticated(profile);
      ref.invalidate(classesNotifierProvider);
      return true;
    } on AuthFailure catch (e) {
      state = domain.AuthState.unauthenticated(errorMessage: e.message);
      return false;
    } catch (e, st) {
      debugPrint('AuthNotifier.signIn unexpected error: $e\n$st');
      state = domain.AuthState.unauthenticated(
        errorMessage: 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.',
      );
      return false;
    }
  }

  /// Changes the temporary password and updates profile.
  /// Returns true if successful.
  Future<bool> changePassword(String newPassword) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updatedProfile = await _repository.changePassword(
        newPassword: newPassword,
      );
      state = domain.AuthState.authenticated(updatedProfile);
      ref.invalidate(classesNotifierProvider);
      return true;
    } on AuthFailure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (e, st) {
      debugPrint('AuthNotifier.changePassword unexpected error: $e\n$st');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'فشل تغيير كلمة السر. يرجى المحاولة لاحقاً.',
      );
      return false;
    }
  }

  /// Signs out and sets state to unauthenticated.
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    try {
      await _repository.signOut();
    } catch (e, st) {
      debugPrint('AuthNotifier.signOut repository error: $e\n$st');
    } finally {
      state = domain.AuthState.unauthenticated();
      _invalidateUserScopedProviders();
    }
  }

  void _invalidateUserScopedProviders() {
    ref.invalidate(classesNotifierProvider);
    ref.invalidate(attendanceProvider);
    ref.invalidate(todayRecitationsProvider);
    ref.invalidate(studentsNotifierProvider);
    ref.invalidate(selectedStudentIdsProvider);
    ref.invalidate(studentClassFilterProvider);
    ref.invalidate(studentStatusFilterProvider);
    ref.invalidate(studentSearchQueryProvider);
    ref.invalidate(reportsFilterProvider);
    ref.invalidate(teachersNotifierProvider);
    ref.invalidate(teacherActiveFilterProvider);
    ref.invalidate(teacherSearchQueryProvider);
    ref.invalidate(auditLogNotifierProvider);
  }

  void updateCurrentProfile(UserProfile newProfile) {
    if (state.status == domain.AuthStatus.authenticated) {
      state = domain.AuthState.authenticated(newProfile);
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, domain.AuthState>(
  AuthNotifier.new,
);
