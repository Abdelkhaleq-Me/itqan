import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';

void main() {
  group('TeacherModel', () {
    test('parses from valid JSON with joined class_teachers', () {
      final json = {
        'id': 'teacher-uuid-1',
        'full_name': 'الشيخ عثمان',
        'username': 'othman',
        'phone': '0555123456',
        'avatar_url': 'https://example.com/avatar.jpg',
        'bio': 'معلم القرآن الكريم',
        'whatsapp': '0555112233',
        'is_active': true,
        'must_change_password': false,
        'created_at': '2026-11-10T00:00:00.000Z',
        'class_teachers': [
          {
            'class_id': 'class-uuid-1',
            'classes': {'name': 'حلقة نافع'},
          },
          {
            'class_id': 'class-uuid-2',
            'classes': {'name': 'حلقة قالون'},
          },
        ],
      };

      final model = TeacherModel.fromJson(json);

      expect(model.id, 'teacher-uuid-1');
      expect(model.fullName, 'الشيخ عثمان');
      expect(model.username, 'othman');
      expect(model.phone, '0555123456');
      expect(model.avatarUrl, 'https://example.com/avatar.jpg');
      expect(model.bio, 'معلم القرآن الكريم');
      expect(model.whatsapp, '0555112233');
      expect(model.isActive, true);
      expect(model.mustChangePassword, false);
      expect(model.assignedClasses.length, 2);
      expect(model.assignedClassIds, ['class-uuid-1', 'class-uuid-2']);
      expect(model.assignedClassNames, ['حلقة نافع', 'حلقة قالون']);
    });

    test(
      'handles default values when optional fields and classes are absent',
      () {
        final json = {
          'id': 'teacher-uuid-2',
          'full_name': 'الأستاذ أحمد',
          'username': 'ahmed',
        };

        final model = TeacherModel.fromJson(json);

        expect(model.id, 'teacher-uuid-2');
        expect(model.fullName, 'الأستاذ أحمد');
        expect(model.username, 'ahmed');
        expect(model.phone, isNull);
        expect(model.isActive, true);
        expect(model.mustChangePassword, true);
        expect(model.assignedClasses, isEmpty);
        expect(model.assignedClassIds, isEmpty);
        expect(model.assignedClassNames, isEmpty);
      },
    );

    test('copyWith updates specified fields only', () {
      const model = TeacherModel(
        id: 't3',
        fullName: 'الشيخ بلال',
        username: 'bilal',
        phone: '0666000000',
        isActive: true,
      );

      final updated = model.copyWith(
        fullName: 'الشيخ بلال بن رباح',
        isActive: false,
      );

      expect(updated.id, 't3');
      expect(updated.fullName, 'الشيخ بلال بن رباح');
      expect(updated.username, 'bilal');
      expect(updated.phone, '0666000000');
      expect(updated.isActive, false);
    });
  });
}
