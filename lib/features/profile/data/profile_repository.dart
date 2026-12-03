import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/constants/app_constants.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ProfileRepository {
  Future<UserProfile> updateProfile({
    required String id,
    required String fullName,
    String? phone,
    String? bio,
    String? whatsapp,
    String? avatarUrl,
  });

  Future<String> uploadAvatar({
    required String userId,
    required Uint8List imageBytes,
    required String fileExtension,
  });

  Future<void> changePassword({required String newPassword});
}

class SupabaseProfileRepository implements ProfileRepository {
  final SupabaseClient _client;

  SupabaseProfileRepository(this._client);

  @override
  Future<UserProfile> updateProfile({
    required String id,
    required String fullName,
    String? phone,
    String? bio,
    String? whatsapp,
    String? avatarUrl,
  }) async {
    final cleanFullName = fullName.trim();

    if (cleanFullName.isEmpty) {
      throw Exception('الاسم الكامل حقل إجباري');
    }

    try {
      final payload = <String, dynamic>{
        'full_name': cleanFullName,
        'phone': phone?.trim().isEmpty == true ? null : phone?.trim(),
        'bio': bio?.trim().isEmpty == true ? null : bio?.trim(),
        'whatsapp': whatsapp?.trim().isEmpty == true ? null : whatsapp?.trim(),
      };

      if (avatarUrl != null) {
        payload['avatar_url'] = avatarUrl;
      }

      final response = await _client
          .from('profiles')
          .update(payload)
          .eq('id', id)
          .select()
          .single();

      return UserProfile.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == '23505' || e.message.contains('unique')) {
        throw Exception('اسم المستخدم مستخدم مسبقاً، يرجى اختيار اسم آخر');
      }
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل تحديث الملف الشخصي');
    }
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List imageBytes,
    required String fileExtension,
  }) async {
    const maxAvatarSizeBytes = 2 * 1024 * 1024; // 2 MB
    if (imageBytes.lengthInBytes > maxAvatarSizeBytes) {
      throw Exception('حجم الصورة يتجاوز الحد الأقصى المسموح به (2 ميغابايت)');
    }

    try {
      const allowedExts = {'jpg', 'jpeg', 'png', 'webp'};
      final rawExt = fileExtension.replaceAll('.', '').toLowerCase();
      final sanitizedExt = allowedExts.contains(rawExt) ? rawExt : 'jpg';
      final mimeExt = sanitizedExt == 'jpg' ? 'jpeg' : sanitizedExt;
      final path =
          '$userId/${DateTime.now().millisecondsSinceEpoch}.$sanitizedExt';

      await _client.storage
          .from('avatars')
          .uploadBinary(
            path,
            imageBytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: 'image/$mimeExt',
            ),
          );

      final publicUrl = _client.storage.from('avatars').getPublicUrl(path);
      return publicUrl;
    } on StorageException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل رفع الصورة الرمزية');
    }
  }

  @override
  Future<void> changePassword({required String newPassword}) async {
    final trimmed = newPassword.trim();
    if (trimmed.length < AppConstants.minPasswordLength) {
      throw Exception(
        'كلمة السر يجب ألا تقل عن ${AppConstants.minPasswordLength} أحرف',
      );
    }

    try {
      // 1. Update password in Supabase Auth
      try {
        await _client.auth.updateUser(UserAttributes(password: trimmed));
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
      // 2. Mark must_change_password as false in profiles via secure RPC
      await _client.rpc('complete_password_change');
    } on AuthException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } on PostgrestException catch (e) {
      throw Exception(NetworkErrorMapper.toArabicMessage(e));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل تغيير كلمة السر');
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseProfileRepository(client);
});
