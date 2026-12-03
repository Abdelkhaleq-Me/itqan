import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart' as domain;
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/profile/presentation/providers/profile_notifier.dart';
import 'package:itqan/features/recitation/presentation/providers/today_recitations_provider.dart';
import 'package:itqan/features/reports/presentation/providers/reports_provider.dart';
import 'package:itqan/features/reports/presentation/providers/teacher_activity_provider.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/features/teachers/presentation/providers/teachers_provider.dart';

class AuthNotifier extends Notifier<domain.AuthState> {
  late AuthRepository _repository;
  bool _isDisposed = false;

  @override
  domain.AuthState build() {
    _isDisposed = false;
    var disposed = false;
    _repository = ref.watch(authRepositoryProvider);
    final sub = _repository.onAuthStateChange.listen((event) {
      if (disposed || _isDisposed) return;
      if (event == domain.AuthSessionEvent.signedOut &&
          state.status == domain.AuthStatus.authenticated) {
        state = domain.AuthState.unauthenticated();
        _invalidateUserScopedProviders();
      }
    });
    ref.onDispose(() {
      disposed = true;
      _isDisposed = true;
      sub.cancel();
    });
    unawaited(_initSession(() => disposed || _isDisposed));
    return domain.AuthState.initial();
  }

  Future<void> _initSession(bool Function() isDisposed) async {
    try {
      final profile = await _repository.getCurrentUserProfile();
      if (isDisposed()) return;
      if (state.status != domain.AuthStatus.initial) return;
      if (profile != null) {
        state = domain.AuthState.authenticated(profile);
      } else {
        state = domain.AuthState.unauthenticated();
      }
    } catch (_) {
      if (isDisposed()) return;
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
      if (_isDisposed) return false;
      state = domain.AuthState.authenticated(profile);
      ref.invalidate(classesNotifierProvider);
      return true;
    } on AuthFailure catch (e) {
      if (_isDisposed) return false;
      state = domain.AuthState.unauthenticated(errorMessage: e.message);
      return false;
    } catch (e, st) {
      if (_isDisposed) return false;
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
      if (_isDisposed) return false;
      state = domain.AuthState.authenticated(updatedProfile);
      ref.invalidate(classesNotifierProvider);
      return true;
    } on AuthFailure catch (e) {
      if (_isDisposed) return false;
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (e, st) {
      if (_isDisposed) return false;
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
      if (!_isDisposed) {
        state = domain.AuthState.unauthenticated();
        _invalidateUserScopedProviders();
      }
    }
  }

  void _invalidateUserScopedProviders() {
    ref.invalidate(classesNotifierProvider);
    ref.invalidate(classActiveFilterProvider);
    ref.invalidate(classSearchQueryProvider);
    ref.invalidate(attendanceProvider);
    ref.invalidate(todayRecitationsProvider);
    ref.invalidate(studentsNotifierProvider);
    ref.invalidate(selectedStudentIdsProvider);
    ref.invalidate(studentClassFilterProvider);
    ref.invalidate(studentStatusFilterProvider);
    ref.invalidate(studentSearchQueryProvider);
    ref.invalidate(reportsFilterProvider);
    ref.invalidate(teacherActivityReportProvider);
    ref.invalidate(teachersNotifierProvider);
    ref.invalidate(teacherActiveFilterProvider);
    ref.invalidate(teacherSearchQueryProvider);
    ref.invalidate(profileNotifierProvider);
    ref.invalidate(schoolSettingsProvider);
    ref.invalidate(holidaysProvider);
    ref.invalidate(gradeScaleProvider);
    ref.invalidate(auditLogNotifierProvider);
    ref.invalidate(auditLogTableFilterProvider);
    ref.invalidate(auditLogDateRangeProvider);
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
