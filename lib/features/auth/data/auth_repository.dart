import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/constants/app_constants.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Exception thrown when authentication fails.
class AuthFailure implements Exception {
  final String message;
  final String? code;

  const AuthFailure(this.message, {this.code});

  @override
  String toString() => message;
}

abstract class AuthRepository {
  /// Signs in a user using their username and password.
  /// The username is normalized and mapped to `username@school.local`.
  Future<UserProfile> signIn({
    required String username,
    required String password,
  });

  /// Changes the current authenticated user's password and clears [mustChangePassword].
  Future<UserProfile> changePassword({required String newPassword});

  /// Signs out the current user session.
  Future<void> signOut();

  /// Retrieves the current authenticated user's profile, if a session exists.
  Future<UserProfile?> getCurrentUserProfile();

  /// Stream of Supabase auth state change events.
  Stream<AuthState> get onAuthStateChange;
}

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient _client;

  AuthRepositoryImpl(this._client);

  @override
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
  }) async {
    final cleanUsername = username.trim().toLowerCase();
    if (cleanUsername.isEmpty || password.isEmpty) {
      throw const AuthFailure('يرجى إدخال اسم المستخدم وكلمة السر');
    }

    final email = cleanUsername.contains('@')
        ? cleanUsername
        : '$cleanUsername${AppConstants.schoolDomain}';

    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw const AuthFailure('تعذّر تسجيل الدخول. يرجى التحقق من البيانات.');
      }

      final profile = await _fetchProfile(user.id);
      if (profile == null) {
        await _client.auth.signOut();
        throw const AuthFailure('لم يتم العثور على الملف الشخصي لهذا الحساب.');
      }

      if (!profile.isActive) {
        await _client.auth.signOut();
        throw const AuthFailure('هذا الحساب معطّل. يرجى مراجعة إدارة المدرسة.');
      }

      return profile;
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('invalid login credentials') ||
          e.statusCode == '400') {
        throw const AuthFailure('اسم المستخدم أو كلمة السر غير صحيحة');
      }
      throw AuthFailure(e.message);
    } on AuthFailure {
      rethrow;
    } catch (e) {
      throw AuthFailure(
        'تعذّر الاتصال بالخادم. يرجى التحقق من اتصال الإنترنت.',
      );
    }
  }

  @override
  Future<UserProfile> changePassword({required String newPassword}) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthFailure('لا توجد جلسة نشطة. يرجى تسجيل الدخول أولاً.');
    }

    if (newPassword.length < AppConstants.minPasswordLength) {
      throw AuthFailure(
        'كلمة السر يجب ألا تقل عن ${AppConstants.minPasswordLength} أحرف',
      );
    }

    try {
      // 1. Update password in Supabase Auth
      await _client.auth.updateUser(UserAttributes(password: newPassword));

      // 2. Mark must_change_password as false in profiles table
      final updatedData = await _client
          .from('profiles')
          .update({'must_change_password': false})
          .eq('id', user.id)
          .select()
          .single();

      return UserProfile.fromJson(updatedData);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (e) {
      throw AuthFailure('فشل تحديث كلمة السر. يرجى المحاولة لاحقاً.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (_) {
      // Silent catch on sign out error
    }
  }

  @override
  Future<UserProfile?> getCurrentUserProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    try {
      final profile = await _fetchProfile(user.id);
      if (profile != null && !profile.isActive) {
        await signOut();
        return null;
      }
      return profile;
    } catch (_) {
      return null;
    }
  }

  Future<UserProfile?> _fetchProfile(String userId) async {
    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (data == null) return null;
      return UserProfile.fromJson(data);
    } catch (e) {
      return null;
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthRepositoryImpl(client);
});
