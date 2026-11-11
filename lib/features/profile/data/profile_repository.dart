import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ProfileRepository {
  Future<UserProfile> updateProfile({
    required String id,
    required String fullName,
    required String username,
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
    required String username,
    String? phone,
    String? bio,
    String? whatsapp,
    String? avatarUrl,
  }) async {
    final cleanUsername = username.trim().toLowerCase();
    final cleanFullName = fullName.trim();

    if (cleanUsername.isEmpty || cleanFullName.isEmpty) {
      throw Exception('الاسم الكامل واسم المستخدم حقول إجبارية');
    }

    try {
      final payload = <String, dynamic>{
        'full_name': cleanFullName,
        'username': cleanUsername,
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
    try {
      final sanitizedExt = fileExtension.replaceAll('.', '').toLowerCase();
      final path =
          '$userId/${DateTime.now().millisecondsSinceEpoch}.$sanitizedExt';

      await _client.storage
          .from('avatars')
          .uploadBinary(
            path,
            imageBytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: 'image/$sanitizedExt',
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
    if (newPassword.length < 8) {
      throw Exception('كلمة السر يجب ألا تقل عن 8 أحرف');
    }

    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } on AuthException catch (e) {
      throw Exception(e.message);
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
