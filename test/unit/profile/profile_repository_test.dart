import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/profile/data/profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockProfileRepository implements ProfileRepository {
  UserProfile? mockProfile;
  String? lastUpdatedPassword;

  @override
  Future<UserProfile> updateProfile({
    required String id,
    required String fullName,
    String? phone,
    String? bio,
    String? whatsapp,
    String? avatarUrl,
  }) async {
    final updated = UserProfile(
      id: id,
      fullName: fullName,
      username: mockProfile?.username ?? 'user_name',
      role: mockProfile?.role ?? UserRole.teacher,
      phone: phone,
      bio: bio,
      whatsapp: whatsapp,
      avatarUrl: avatarUrl ?? mockProfile?.avatarUrl,
      isActive: mockProfile?.isActive ?? true,
      mustChangePassword: mockProfile?.mustChangePassword ?? false,
      createdAt: mockProfile?.createdAt ?? DateTime.now(),
    );
    mockProfile = updated;
    return updated;
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required dynamic imageBytes,
    required String fileExtension,
  }) async {
    final url = 'https://mock.storage/avatars/$userId/avatar.$fileExtension';
    return url;
  }

  @override
  Future<void> changePassword({required String newPassword}) async {
    lastUpdatedPassword = newPassword;
  }
}

void main() {
  group('ProfileRepository & Self-Service Updates', () {
    late MockProfileRepository repo;

    setUp(() {
      repo = MockProfileRepository();
      repo.mockProfile = UserProfile(
        id: 'user-1',
        fullName: 'الاسم القديم',
        username: 'old_username',
        role: UserRole.teacher,
        isActive: true,
        mustChangePassword: false,
        createdAt: DateTime(2026),
      );
    });

    test(
      'updates profile fields while preserving role and active status',
      () async {
        final res = await repo.updateProfile(
          id: 'user-1',
          fullName: 'الاسم الجديد',
          phone: '0555001122',
          bio: 'معلم قرآن',
          whatsapp: '0555001122',
        );

        expect(res.fullName, 'الاسم الجديد');
        expect(res.username, 'old_username');
        expect(res.phone, '0555001122');
        expect(res.bio, 'معلم قرآن');
        expect(res.whatsapp, '0555001122');
        expect(res.role, UserRole.teacher);
        expect(res.isActive, true);
      },
    );

    test('uploads avatar and returns public storage url', () async {
      final url = await repo.uploadAvatar(
        userId: 'user-1',
        imageBytes: [1, 2, 3],
        fileExtension: 'jpg',
      );

      expect(url, 'https://mock.storage/avatars/user-1/avatar.jpg');
    });

    test('changes password successfully', () async {
      await repo.changePassword(newPassword: 'newSecretPassword123');
      expect(repo.lastUpdatedPassword, 'newSecretPassword123');
    });

    test(
      'SupabaseProfileRepository rejects avatar exceeding 2MB before upload',
      () async {
        final client = SupabaseClient('https://mock.supabase.co', 'anon-key');
        final realRepo = SupabaseProfileRepository(client);
        final oversizedBytes = Uint8List(2 * 1024 * 1024 + 1);

        expect(
          () => realRepo.uploadAvatar(
            userId: 'user-1',
            imageBytes: oversizedBytes,
            fileExtension: 'png',
          ),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'message',
              contains('حجم الصورة يتجاوز الحد الأقصى المسموح به (2 ميغابايت)'),
            ),
          ),
        );
      },
    );
  });
}
