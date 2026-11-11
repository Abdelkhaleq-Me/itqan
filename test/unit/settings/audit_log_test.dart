import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/settings/domain/models/audit_log_model.dart';

void main() {
  group('AuditLogModel', () {
    test('parses from valid Map with JSON diffs', () {
      final map = {
        'id': 101,
        'actor_id': '00000000-0000-0000-0000-000000000001',
        'actor_name': 'الشيخ المدير',
        'action': 'UPDATE',
        'table_name': 'students',
        'record_id': 'student-123',
        'old_data': {'full_name': 'زيد', 'class_id': 'c1'},
        'new_data': {'full_name': 'زيد بن ثابت', 'class_id': 'c2'},
        'at': '2026-11-10T14:30:00Z',
      };

      final model = AuditLogModel.fromMap(map);

      expect(model.id, 101);
      expect(model.actorId, '00000000-0000-0000-0000-000000000001');
      expect(model.actorName, 'الشيخ المدير');
      expect(model.action, 'UPDATE');
      expect(model.tableName, 'students');
      expect(model.recordId, 'student-123');
      expect(model.oldData?['full_name'], 'زيد');
      expect(model.newData?['full_name'], 'زيد بن ثابت');
      expect(model.at, DateTime.parse('2026-11-10T14:30:00Z'));
    });

    test('handles null diffs gracefully on DELETE and INSERT', () {
      final deleteMap = {
        'id': 102,
        'action': 'DELETE',
        'table_name': 'recitations',
        'record_id': 'rec-55',
        'old_data': {'id': 'rec-55', 'score': 85},
        'new_data': null,
        'at': '2026-11-10T15:00:00Z',
      };

      final model = AuditLogModel.fromMap(deleteMap);
      expect(model.id, 102);
      expect(model.action, 'DELETE');
      expect(model.oldData, isNotNull);
      expect(model.newData, isNull);
    });
  });
}
