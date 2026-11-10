import 'package:flutter/material.dart';

enum AttendanceStatus {
  present('present'),
  absent('absent'),
  late('late'),
  excused('excused');

  final String code;
  const AttendanceStatus(this.code);

  static AttendanceStatus fromString(String? value) {
    return AttendanceStatus.values.firstWhere(
      (status) => status.code.toLowerCase() == (value ?? '').toLowerCase(),
      orElse: () => AttendanceStatus.present,
    );
  }

  /// Single-tap cycle: present -> absent -> late -> excused -> present
  AttendanceStatus get next {
    switch (this) {
      case AttendanceStatus.present:
        return AttendanceStatus.absent;
      case AttendanceStatus.absent:
        return AttendanceStatus.late;
      case AttendanceStatus.late:
        return AttendanceStatus.excused;
      case AttendanceStatus.excused:
        return AttendanceStatus.present;
    }
  }

  String get labelAr {
    switch (this) {
      case AttendanceStatus.present:
        return 'حاضر';
      case AttendanceStatus.absent:
        return 'غائب';
      case AttendanceStatus.late:
        return 'متأخر';
      case AttendanceStatus.excused:
        return 'بعذر';
    }
  }

  IconData get icon {
    switch (this) {
      case AttendanceStatus.present:
        return Icons.check_circle_rounded;
      case AttendanceStatus.absent:
        return Icons.cancel_rounded;
      case AttendanceStatus.late:
        return Icons.access_time_filled_rounded;
      case AttendanceStatus.excused:
        return Icons.verified_user_rounded;
    }
  }

  Color get color {
    switch (this) {
      case AttendanceStatus.present:
        return const Color(0xFF2E7D32); // Forest Green
      case AttendanceStatus.absent:
        return const Color(0xFFC62828); // Vibrant Red
      case AttendanceStatus.late:
        return const Color(0xFFEF6C00); // Amber/Orange
      case AttendanceStatus.excused:
        return const Color(0xFF1565C0); // Royal Blue
    }
  }

  Color get backgroundColor {
    switch (this) {
      case AttendanceStatus.present:
        return const Color(0xFFE8F5E9);
      case AttendanceStatus.absent:
        return const Color(0xFFFFEBEE);
      case AttendanceStatus.late:
        return const Color(0xFFFFF3E0);
      case AttendanceStatus.excused:
        return const Color(0xFFE3F2FD);
    }
  }
}
