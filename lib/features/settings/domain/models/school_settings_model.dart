class SchoolSettingsModel {
  final int id;
  final String schoolName;
  final List<int> schoolDays;
  final int weekStart;
  final int sessionsPerDay;
  final int editWindowDays;
  final int absenceAlertStreak;
  final int noRecitationAlertDays;
  final bool excusedCountsAsAbsent;

  const SchoolSettingsModel({
    this.id = 1,
    required this.schoolName,
    required this.schoolDays,
    this.weekStart = 6,
    this.sessionsPerDay = 1,
    this.editWindowDays = 3,
    this.absenceAlertStreak = 3,
    this.noRecitationAlertDays = 7,
    this.excusedCountsAsAbsent = false,
  });

  factory SchoolSettingsModel.fromMap(Map<String, dynamic> map) {
    List<int> parseDays(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => (e as num).toInt()).toList();
      }
      return [6, 0, 1, 2, 3];
    }

    return SchoolSettingsModel(
      id: (map['id'] as num?)?.toInt() ?? 1,
      schoolName:
          map['school_name'] as String? ?? 'مدرسة الشيخ الحاج عبدالحي داحيا',
      schoolDays: parseDays(map['school_days']),
      weekStart: (map['week_start'] as num?)?.toInt() ?? 6,
      sessionsPerDay: (map['sessions_per_day'] as num?)?.toInt() ?? 1,
      editWindowDays: (map['edit_window_days'] as num?)?.toInt() ?? 3,
      absenceAlertStreak: (map['absence_alert_streak'] as num?)?.toInt() ?? 3,
      noRecitationAlertDays:
          (map['no_recitation_alert_days'] as num?)?.toInt() ?? 7,
      excusedCountsAsAbsent: map['excused_counts_as_absent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'school_name': schoolName,
      'school_days': schoolDays,
      'week_start': weekStart,
      'sessions_per_day': sessionsPerDay,
      'edit_window_days': editWindowDays,
      'absence_alert_streak': absenceAlertStreak,
      'no_recitation_alert_days': noRecitationAlertDays,
      'excused_counts_as_absent': excusedCountsAsAbsent,
    };
  }

  SchoolSettingsModel copyWith({
    int? id,
    String? schoolName,
    List<int>? schoolDays,
    int? weekStart,
    int? sessionsPerDay,
    int? editWindowDays,
    int? absenceAlertStreak,
    int? noRecitationAlertDays,
    bool? excusedCountsAsAbsent,
  }) {
    return SchoolSettingsModel(
      id: id ?? this.id,
      schoolName: schoolName ?? this.schoolName,
      schoolDays: schoolDays ?? this.schoolDays,
      weekStart: weekStart ?? this.weekStart,
      sessionsPerDay: sessionsPerDay ?? this.sessionsPerDay,
      editWindowDays: editWindowDays ?? this.editWindowDays,
      absenceAlertStreak: absenceAlertStreak ?? this.absenceAlertStreak,
      noRecitationAlertDays:
          noRecitationAlertDays ?? this.noRecitationAlertDays,
      excusedCountsAsAbsent:
          excusedCountsAsAbsent ?? this.excusedCountsAsAbsent,
    );
  }
}
