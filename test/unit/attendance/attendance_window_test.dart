import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/attendance/data/attendance_repository.dart';

void main() {
  group('isAttendanceEditable', () {
    final now = DateTime(2026, 11, 10, 10, 30); // Tuesday Nov 10, 2026

    test('admin can always edit regardless of date or window', () {
      final oldDate = DateTime(2026, 10, 1); // Over a month ago
      final result = isAttendanceEditable(
        sessionDate: oldDate,
        isAdmin: true,
        editWindowDays: 3,
        now: now,
      );
      expect(result, isTrue);
    });

    test('teacher can edit today', () {
      final today = DateTime(2026, 11, 10);
      final result = isAttendanceEditable(
        sessionDate: today,
        isAdmin: false,
        editWindowDays: 3,
        now: now,
      );
      expect(result, isTrue);
    });

    test('teacher can edit within edit window (1, 2, 3 days ago)', () {
      // 1 day ago (Nov 9)
      expect(
        isAttendanceEditable(
          sessionDate: DateTime(2026, 11, 9),
          isAdmin: false,
          editWindowDays: 3,
          now: now,
        ),
        isTrue,
      );

      // 2 days ago (Nov 8)
      expect(
        isAttendanceEditable(
          sessionDate: DateTime(2026, 11, 8),
          isAdmin: false,
          editWindowDays: 3,
          now: now,
        ),
        isTrue,
      );

      // Exactly 3 days ago (Nov 7)
      expect(
        isAttendanceEditable(
          sessionDate: DateTime(2026, 11, 7),
          isAdmin: false,
          editWindowDays: 3,
          now: now,
        ),
        isTrue,
      );
    });

    test('teacher cannot edit past edit window (4 days ago or more)', () {
      // 4 days ago (Nov 6)
      expect(
        isAttendanceEditable(
          sessionDate: DateTime(2026, 11, 6),
          isAdmin: false,
          editWindowDays: 3,
          now: now,
        ),
        isFalse,
      );

      // 10 days ago (Oct 31)
      expect(
        isAttendanceEditable(
          sessionDate: DateTime(2026, 10, 31),
          isAdmin: false,
          editWindowDays: 3,
          now: now,
        ),
        isFalse,
      );
    });

    test('custom edit window size is respected', () {
      // Window of 5 days: 4 days ago is allowed, 6 days ago is blocked
      expect(
        isAttendanceEditable(
          sessionDate: DateTime(2026, 11, 6),
          isAdmin: false,
          editWindowDays: 5,
          now: now,
        ),
        isTrue,
      );

      expect(
        isAttendanceEditable(
          sessionDate: DateTime(2026, 11, 4),
          isAdmin: false,
          editWindowDays: 5,
          now: now,
        ),
        isFalse,
      );
    });

    test('future dates are strictly blocked for both teachers and admins', () {
      final tomorrow = DateTime(2026, 11, 11);
      final nextWeek = DateTime(2026, 11, 17);

      // Teacher blocked
      expect(
        isAttendanceEditable(
          sessionDate: tomorrow,
          isAdmin: false,
          editWindowDays: 3,
          now: now,
        ),
        isFalse,
      );

      // Admin blocked by DB trigger (cannot record future dates)
      expect(
        isAttendanceEditable(
          sessionDate: tomorrow,
          isAdmin: true,
          editWindowDays: 3,
          now: now,
        ),
        isFalse,
      );

      expect(
        isAttendanceEditable(
          sessionDate: nextWeek,
          isAdmin: true,
          editWindowDays: 3,
          now: now,
        ),
        isFalse,
      );
    });
  });
}
