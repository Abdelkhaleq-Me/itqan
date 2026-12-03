import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/constants/app_constants.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart'
    show AuthSessionEvent;
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  /// Optionally validates that the resolved profile matches [expectedRole].
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
  });

  /// Changes the current authenticated user's password and clears [mustChangePassword].
  Future<UserProfile> changePassword({required String newPassword});

  /// Signs out the current user session.
  Future<void> signOut();

  /// Retrieves the current authenticated user's profile, if a session exists.
  Future<UserProfile?> getCurrentUserProfile();

  /// Stream of domain auth session change events.
  Stream<AuthSessionEvent> get onAuthStateChange;
}

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient _client;

  AuthRepositoryImpl(this._client);

  @override
  Stream<AuthSessionEvent> get onAuthStateChange =>
      _client.auth.onAuthStateChange.map((data) {
        switch (data.event) {
          case AuthChangeEvent.signedIn:
            return AuthSessionEvent.signedIn;
          case AuthChangeEvent.signedOut:
            return AuthSessionEvent.signedOut;
          case AuthChangeEvent.tokenRefreshed:
            return AuthSessionEvent.tokenRefreshed;
          case AuthChangeEvent.userUpdated:
            return AuthSessionEvent.userUpdated;
          default:
            return AuthSessionEvent.other;
        }
      });

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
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

      if (expectedRole != null && profile.role != expectedRole) {
        await _client.auth.signOut();
        await _clearCachedProfileLocally();
        final message = profile.role == UserRole.teacher
            ? 'هذا الحساب مسجَّل كمعلم، اختر «الدخول كمعلم»'
            : 'هذا الحساب مسجَّل كمدير، اختر «الدخول كمدير»';
        throw AuthFailure(message, code: 'role_mismatch');
      }

      await _cacheProfileLocally(profile);
      return profile;
    } on AuthException catch (e) {
      throw AuthFailure(NetworkErrorMapper.toArabicMessage(e));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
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
      throw const AuthFailure(
        'كلمة السر يجب ألا تقل عن ${AppConstants.minPasswordLength} أحرف',
      );
    }

    try {
      // 1. Update password in Supabase Auth
      try {
        await _client.auth.updateUser(UserAttributes(password: newPassword));
      } on AuthException catch (e) {
        final msg = e.message.toLowerCase();
        final isSamePassword =
            e.code == 'same_password' ||
            msg.contains('different from the old password') ||
            msg.contains('same_password');

        // If the password in auth.users was already updated to this newPassword
        // (e.g. from an immediate previous attempt where the subsequent RPC failed),
        // we can safely proceed to step 2 to complete the password change process.
        if (!isSamePassword) {
          rethrow;
        }
      }

      // 2. Mark must_change_password as false in profiles via secure RPC
      final updatedData = await _client.rpc('complete_password_change');
      final updatedProfile = UserProfile.fromJson(
        Map<String, dynamic>.from(updatedData as Map),
      );
      await _cacheProfileLocally(updatedProfile);
      return updatedProfile;
    } on AuthException catch (e) {
      throw AuthFailure(NetworkErrorMapper.toArabicMessage(e));
    } on PostgrestException catch (e) {
      throw AuthFailure(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw AuthFailure(NetworkErrorMapper.toArabicMessage(e));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _clearCachedProfileLocally();
      await _client.auth.signOut();
    } catch (e, st) {
      assert(() {
        debugPrint('AuthRepository.signOut error: $e\n$st');
        return true;
      }());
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
      if (profile != null) {
        await _cacheProfileLocally(profile);
      }
      return profile;
    } on PostgrestException catch (e) {
      final isAuthErr =
          (e.code?.startsWith('PGRST30') == true) || e.code == '401';
      if (isAuthErr) return null;
      final cached = await _getCachedProfileLocally();
      if (cached != null && cached.id == user.id && cached.isActive) {
        return cached;
      }
      return null;
    } catch (_) {
      // Offline fallback 1: Cached local profile
      final cached = await _getCachedProfileLocally();
      if (cached != null && cached.id == user.id && cached.isActive) {
        return cached;
      }

      // Offline fallback 2: Server-controlled appMetadata
      final appMeta = user.appMetadata;
      final userMeta = user.userMetadata;
      final serverRole = appMeta['role'] as String?;
      final serverIsActive = (appMeta['is_active'] as bool?) ?? true;
      if (serverRole != null && serverIsActive) {
        return UserProfile(
          id: user.id,
          username:
              (userMeta?['username'] as String?) ??
              user.email?.split('@').first ??
              '',
          fullName: (userMeta?['full_name'] as String?) ?? '',
          role: UserRole.fromString(serverRole),
          isActive: true,
          mustChangePassword:
              (appMeta['must_change_password'] as bool?) ?? false,
          phone: userMeta?['phone'] as String?,
          whatsapp: userMeta?['whatsapp'] as String?,
          avatarUrl: userMeta?['avatar_url'] as String?,
          bio: userMeta?['bio'] as String?,
          createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now(),
        );
      }
      return null;
    }
  }

  static const _cachedProfileKey = 'itqan_cached_user_profile';

  Future<void> _cacheProfileLocally(UserProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cachedProfileKey, jsonEncode(profile.toJson()));
    } catch (e, st) {
      assert(() {
        debugPrint('AuthRepository._cacheProfileLocally error: $e\n$st');
        return true;
      }());
    }
  }

  Future<UserProfile?> _getCachedProfileLocally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cachedProfileKey);
      if (raw != null) {
        return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (e, st) {
      assert(() {
        debugPrint('AuthRepository._getCachedProfileLocally error: $e\n$st');
        return true;
      }());
    }
    return null;
  }

  Future<void> _clearCachedProfileLocally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cachedProfileKey);
    } catch (e, st) {
      assert(() {
        debugPrint('AuthRepository._clearCachedProfileLocally error: $e\n$st');
        return true;
      }());
    }
  }

  Future<UserProfile?> _fetchProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (data == null) return null;
    return UserProfile.fromJson(data);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthRepositoryImpl(client);
});
