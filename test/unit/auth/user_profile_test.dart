import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';

void main() {
  group('UserProfile model', () {
    test('parses from valid JSON map correctly', () {
      final json = {
        'id': 'b1145d2d-c90c-4a25-9537-74519c113f8a',
        'full_name': 'الشيخ عبد الرحمن',
        'username': 'abdelrahman',
        'role': 'admin',
        'phone': '0555123456',
        'avatar_url': 'https://example.com/avatar.jpg',
        'bio': 'نبذة تعريفية',
        'whatsapp': '0555998877',
        'is_active': true,
        'must_change_password': true,
        'created_at': '2026-11-10T00:00:00.000Z',
      };

      final profile = UserProfile.fromJson(json);

      expect(profile.id, 'b1145d2d-c90c-4a25-9537-74519c113f8a');
      expect(profile.fullName, 'الشيخ عبد الرحمن');
      expect(profile.username, 'abdelrahman');
      expect(profile.role, UserRole.admin);
      expect(profile.phone, '0555123456');
      expect(profile.avatarUrl, 'https://example.com/avatar.jpg');
      expect(profile.bio, 'نبذة تعريفية');
      expect(profile.whatsapp, '0555998877');
      expect(profile.isActive, isTrue);
      expect(profile.mustChangePassword, isTrue);
      expect(profile.createdAt, DateTime.parse('2026-11-10T00:00:00.000Z'));
    });

    test('handles default fallbacks for missing optional fields', () {
      final minimalJson = {'id': 'test-uuid'};

      final profile = UserProfile.fromJson(minimalJson);

      expect(profile.id, 'test-uuid');
      expect(profile.fullName, isEmpty);
      expect(profile.username, isEmpty);
      expect(profile.role, UserRole.teacher); // default fallback
      expect(profile.phone, isNull);
      expect(profile.isActive, isTrue); // default true
      expect(profile.mustChangePassword, isFalse); // default false
    });

    test('serializes to JSON accurately', () {
      final profile = UserProfile(
        id: 'uuid-123',
        fullName: 'الأستاذ كمال',
        username: 'kamal',
        role: UserRole.teacher,
        phone: '0661234567',
        isActive: true,
        mustChangePassword: false,
        createdAt: DateTime.parse('2026-11-10T00:00:00.000Z'),
      );

      final map = profile.toJson();

      expect(map['id'], 'uuid-123');
      expect(map['full_name'], 'الأستاذ كمال');
      expect(map['username'], 'kamal');
      expect(map['role'], 'teacher');
      expect(map['phone'], '0661234567');
      expect(map['is_active'], isTrue);
      expect(map['must_change_password'], isFalse);
    });

    test('copyWith updates specified fields only', () {
      final original = UserProfile(
        id: 'orig-id',
        fullName: 'Original Name',
        username: 'orig',
        role: UserRole.teacher,
        isActive: true,
        mustChangePassword: true,
        createdAt: DateTime.now(),
      );

      final updated = original.copyWith(
        mustChangePassword: false,
        fullName: 'New Name',
      );

      expect(updated.mustChangePassword, isFalse);
      expect(updated.fullName, 'New Name');
      expect(updated.id, original.id);
      expect(updated.username, original.username);
      expect(updated.role, original.role);
    });
  });

  group('UserRole enum', () {
    test('parses correctly case-insensitively', () {
      expect(UserRole.fromString('ADMIN'), UserRole.admin);
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.fromString('TEACHER'), UserRole.teacher);
      expect(UserRole.fromString('teacher'), UserRole.teacher);
      expect(UserRole.fromString(null), UserRole.teacher);
      expect(UserRole.fromString('unknown_role'), UserRole.teacher);
    });
  });
}
