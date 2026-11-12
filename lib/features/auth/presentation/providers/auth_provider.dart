import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart' as domain;
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';

class AuthNotifier extends Notifier<domain.AuthState> {
  late AuthRepository _repository;

  @override
  domain.AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    _initSession();
    return domain.AuthState.initial();
  }

  Future<void> _initSession() async {
    try {
      final profile = await _repository.getCurrentUserProfile();
      if (profile != null) {
        state = domain.AuthState.authenticated(profile);
      } else {
        state = domain.AuthState.unauthenticated();
      }
    } catch (_) {
      state = domain.AuthState.unauthenticated();
    }
  }

  /// Attempts to sign in with username and password.
  /// Returns true if successful.
  Future<bool> signIn(String username, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _repository.signIn(
        username: username,
        password: password,
      );
      ref.invalidate(classesNotifierProvider);
      ref.invalidate(teacherAssignedClassesProvider);
      state = domain.AuthState.authenticated(profile);
      return true;
    } on AuthFailure catch (e) {
      state = domain.AuthState.unauthenticated(errorMessage: e.message);
      return false;
    } catch (_) {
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
      ref.invalidate(classesNotifierProvider);
      ref.invalidate(teacherAssignedClassesProvider);
      state = domain.AuthState.authenticated(updatedProfile);
      return true;
    } on AuthFailure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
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
    await _repository.signOut();
    ref.invalidate(classesNotifierProvider);
    ref.invalidate(teacherAssignedClassesProvider);
    state = domain.AuthState.unauthenticated();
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
