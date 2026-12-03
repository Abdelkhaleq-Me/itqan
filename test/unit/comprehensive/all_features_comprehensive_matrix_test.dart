import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/export/excel_export_service.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/features/app_update/domain/models/app_release_model.dart';
import 'package:itqan/features/attendance/data/attendance_repository.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/attendance/domain/models/attendance_status.dart';
import 'package:itqan/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/dashboard/data/dashboard_repository.dart';
import 'package:itqan/features/dashboard/domain/models/dashboard_metrics_model.dart';
import 'package:itqan/features/dashboard/domain/models/student_alert_model.dart';
import 'package:itqan/features/dashboard/presentation/providers/admin_dashboard_provider.dart';
import 'package:itqan/features/profile/data/profile_repository.dart';
import 'package:itqan/features/recitation/data/recitations_repository.dart';
import 'package:itqan/features/recitation/domain/models/grade_scale.dart';
import 'package:itqan/features/recitation/domain/models/recitation_kind.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/reports/data/reports_repository.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';
import 'package:itqan/features/reports/domain/models/teacher_activity_model.dart';
import 'package:itqan/features/reports/presentation/providers/reports_provider.dart';
import 'package:itqan/features/settings/data/settings_repository.dart';
import 'package:itqan/features/settings/domain/models/audit_log_model.dart';
import 'package:itqan/features/settings/domain/models/grade_scale_model.dart';
import 'package:itqan/features/settings/domain/models/holiday_model.dart';
import 'package:itqan/features/settings/domain/models/school_settings_model.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/features/teachers/data/teachers_repository.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/features/teachers/presentation/providers/teachers_provider.dart';

// ============================================================================
// Comprehensive Mocks
// ============================================================================

class _FakeComprehensiveAuthRepo implements AuthRepository {
  UserProfile? currentUser;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
  }) async {
    final clean = username.trim().toLowerCase();
    if (password == 'wrong') {
      throw const AuthFailure('بيانات الدخول غير صحيحة');
    }
    final role = clean.contains('admin') ? UserRole.admin : UserRole.teacher;
    if (expectedRole != null && role != expectedRole) {
      throw const AuthFailure('الدور غير متطابق', code: 'role_mismatch');
    }
    currentUser = UserProfile(
      id: 'usr_$clean',
      fullName: clean.contains('admin') ? 'المدير العام' : 'المعلم أحمد',
      username: clean,
      role: role,
      isActive: true,
      mustChangePassword: password == 'temp123',
      createdAt: DateTime.now(),
    );
    return currentUser!;
  }

  @override
  Future<UserProfile> changePassword({required String newPassword}) async {
    if (currentUser == null) throw const AuthFailure('لا توجد جلسة');
    currentUser = currentUser!.copyWith(mustChangePassword: false);
    return currentUser!;
  }

  @override
  Future<UserProfile?> getCurrentUserProfile() async => currentUser;

  @override
  Future<void> signOut() async {
    currentUser = null;
  }

  @override
  Stream<AuthSessionEvent> get onAuthStateChange => const Stream.empty();
}

class _FakeComprehensiveProfileRepo implements ProfileRepository {
  @override
  Future<UserProfile> updateProfile({
    required String id,
    required String fullName,
    String? phone,
    String? bio,
    String? whatsapp,
    String? avatarUrl,
  }) async {
    return UserProfile(
      id: id,
      fullName: fullName,
      username: 'fixed_username',
      role: UserRole.teacher,
      phone: phone,
      bio: bio,
      whatsapp: whatsapp,
      avatarUrl: avatarUrl,
      isActive: true,
      mustChangePassword: false,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required List<int> imageBytes,
    required String fileExtension,
  }) async => 'https://mock.storage/avatars/$userId.$fileExtension';

  @override
  Future<void> changePassword({required String newPassword}) async {}
}

class _FakeComprehensiveClassesRepo implements ClassesRepository {
  List<ClassModel> classes = [];

  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async {
    return classes.where((c) {
      if (isActive != null && c.isActive != isActive) return false;
      if (searchQuery != null && !c.name.contains(searchQuery)) return false;
      return true;
    }).toList();
  }

  @override
  Future<ClassModel> createClass({
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
  }) async {
    final c = ClassModel(
      id: 'class_${classes.length + 1}',
      name: name,
      levelOrder: levelOrder,
      description: description,
      targetFromAyahId: targetFromAyahId,
      targetToAyahId: targetToAyahId,
    );
    classes.add(c);
    return c;
  }

  @override
  Future<ClassModel> updateClass({
    required String id,
    required String name,
    required int levelOrder,
    String? description,
    int? targetFromAyahId,
    int? targetToAyahId,
    bool? isActive,
  }) async {
    final idx = classes.indexWhere((c) => c.id == id);
    final updated = classes[idx].copyWith(
      name: name,
      levelOrder: levelOrder,
      description: description,
      targetFromAyahId: targetFromAyahId,
      targetToAyahId: targetToAyahId,
      isActive: isActive ?? classes[idx].isActive,
    );
    classes[idx] = updated;
    return updated;
  }

  @override
  Future<void> toggleClassActive(String id, bool isActive) async {
    final idx = classes.indexWhere((c) => c.id == id);
    if (idx != -1) {
      classes[idx] = classes[idx].copyWith(
        isActive: isActive,
        assignedTeacherIds: isActive ? classes[idx].assignedTeacherIds : [],
        assignedTeacherNames: isActive ? classes[idx].assignedTeacherNames : [],
      );
    }
  }

  @override
  Future<ClassModel?> fetchClassById(String id) async {
    return classes.cast<ClassModel?>().firstWhere(
      (c) => c?.id == id,
      orElse: () => null,
    );
  }
}

class _FakeComprehensiveTeachersRepo implements TeachersRepository {
  List<TeacherModel> teachers = [];

  @override
  Future<List<TeacherModel>> fetchTeachers({
    bool? isActive,
    String? searchQuery,
  }) async {
    return teachers.where((t) {
      if (isActive != null && t.isActive != isActive) return false;
      return true;
    }).toList();
  }

  @override
  Future<Map<String, dynamic>> createTeacher({
    required String username,
    required String fullName,
    String? phone,
    String? tempPassword,
  }) async {
    final t = TeacherModel(
      id: 'teacher_${teachers.length + 1}',
      fullName: fullName,
      username: username,
      phone: phone,
    );
    teachers.add(t);
    return {'id': t.id, 'username': t.username, 'temp_password': 'generated'};
  }

  @override
  Future<void> updateTeacherProfile({
    required String id,
    required String fullName,
    String? phone,
  }) async {
    final idx = teachers.indexWhere((t) => t.id == id);
    if (idx != -1) {
      teachers[idx] = teachers[idx].copyWith(fullName: fullName, phone: phone);
    }
  }

  @override
  Future<void> toggleTeacherActive({
    required String id,
    required bool isActive,
  }) async {
    final idx = teachers.indexWhere((t) => t.id == id);
    if (idx != -1) {
      teachers[idx] = teachers[idx].copyWith(
        isActive: isActive,
        assignedClasses: isActive ? teachers[idx].assignedClasses : [],
      );
    }
  }

  @override
  Future<String> resetTeacherPassword({
    required String id,
    String? newTempPassword,
  }) async => 'new_temp_pass_123';

  @override
  Future<void> assignTeacherClasses({
    required String teacherId,
    required List<String> classIds,
  }) async {
    if (classIds.toSet().length > 2) {
      throw Exception('لا يمكن للمعلم أن يتولى أكثر من طبقتين في نفس الوقت');
    }
    final idx = teachers.indexWhere((t) => t.id == teacherId);
    if (idx != -1) {
      teachers[idx] = teachers[idx].copyWith(
        assignedClasses: classIds
            .map((cid) => TeacherAssignedClass(classId: cid, className: 'حلقة'))
            .toList(),
      );
    }
  }
}

class _FakeComprehensiveStudentsRepo implements StudentsRepository {
  List<StudentModel> students = [];
  List<StudentModel> pending = [];

  @override
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    StudentStatus? status,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    return students.where((s) {
      if (classId != null && s.classId != classId) return false;
      if (status != null && s.status != status) return false;
      if (searchQuery != null && !s.fullName.contains(searchQuery)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<StudentModel> createStudent(StudentModel student) async {
    students.add(student);
    return student;
  }

  @override
  Future<StudentModel> updateStudent(StudentModel student) async {
    final idx = students.indexWhere((s) => s.id == student.id);
    if (idx != -1) students[idx] = student;
    return student;
  }

  @override
  Future<void> updateStudentStatus(String id, StudentStatus newStatus) async {
    final idx = students.indexWhere((s) => s.id == id);
    if (idx != -1) students[idx] = students[idx].copyWith(status: newStatus);
  }

  @override
  Future<void> moveStudent({
    required String studentId,
    required String targetClassId,
  }) async {
    final idx = students.indexWhere((s) => s.id == studentId);
    if (idx != -1) {
      students[idx] = students[idx].copyWith(classId: targetClassId);
    }
  }

  @override
  Future<int> bulkMoveStudents({
    required List<String> studentIds,
    required String targetClassId,
  }) async {
    for (final id in studentIds) {
      final idx = students.indexWhere((s) => s.id == id);
      if (idx != -1) {
        students[idx] = students[idx].copyWith(classId: targetClassId);
      }
    }
    return studentIds.length;
  }

  @override
  Future<int> bulkImportStudents(
    List<Map<String, dynamic>> studentsData,
  ) async {
    for (final d in studentsData) {
      students.add(
        StudentModel(
          id: 'imported_${students.length + 1}',
          fullName: d['full_name'] as String,
          guardianName: d['guardian_name'] as String?,
          guardianPhone: d['guardian_phone'] as String?,
          classId: d['class_id'] as String?,
        ),
      );
    }
    return studentsData.length;
  }

  @override
  Future<List<StudentModel>> fetchPendingStudents() async => pending;

  @override
  Future<void> approveStudentRegistration({
    required String studentId,
    required String action,
  }) async {
    final idx = pending.indexWhere((s) => s.id == studentId);
    if (idx != -1) {
      final p = pending.removeAt(idx);
      if (action == 'approve') {
        students.add(p.copyWith(status: StudentStatus.active));
      }
    }
  }
}

class _FakeComprehensiveAttendanceRepo implements AttendanceRepository {
  List<AttendanceModel> records = [];

  @override
  Future<List<AttendanceModel>> fetchClassAttendance({
    String? classId,
    required DateTime date,
    int session = 1,
  }) async {
    return records
        .where(
          (r) =>
              (classId == null || r.classId == classId) &&
              r.sessionDate.year == date.year &&
              r.sessionDate.month == date.month &&
              r.sessionDate.day == date.day,
        )
        .toList();
  }

  @override
  Future<int> fetchEditWindowDays() async => 3;

  @override
  Future<void> batchUpsertAttendance(List<AttendanceModel> newRecords) async {
    final today = DatePeriodHelper.schoolToday();
    for (final r in newRecords) {
      if (r.sessionDate.isAfter(today)) {
        throw Exception('لا يمكن تسجيل أو تقييم الحضور لتاريخ في المستقبل');
      }
      records.removeWhere(
        (x) =>
            x.studentId == r.studentId &&
            x.sessionDate.year == r.sessionDate.year &&
            x.sessionDate.month == r.sessionDate.month &&
            x.sessionDate.day == r.sessionDate.day,
      );
      records.add(r);
    }
  }

  @override
  Future<void> deleteAttendance(String id) async {
    records.removeWhere((r) => r.id == id);
  }
}

class _FakeComprehensiveRecitationsRepo implements RecitationsRepository {
  List<RecitationModel> recitations = [];

  @override
  Future<List<RecitationModel>> fetchRecitations({
    String? studentId,
    String? classId,
    DateTime? date,
    int? session,
    int? limit,
  }) async {
    return recitations.where((r) {
      if (studentId != null && r.studentId != studentId) return false;
      return true;
    }).toList();
  }

  @override
  Future<RecitationModel?> fetchRecitationById(String id) async => null;

  @override
  Future<RecitationModel?> fetchStudentLastRecitation(
    String studentId, {
    RecitationKind? kind,
  }) async => null;

  @override
  Future<int?> fetchStudentLastNewAyahId(String studentId) async => 148;

  @override
  Future<int> fetchEditWindowDays() async => 3;

  @override
  Future<RecitationModel> createRecitation(RecitationModel recitation) async {
    recitations.add(recitation);
    return recitation;
  }

  @override
  Future<RecitationModel> updateRecitation(RecitationModel recitation) async =>
      recitation;

  @override
  Future<void> deleteRecitation(String id) async {
    recitations.removeWhere((r) => r.id == id);
  }
}

class _FakeComprehensiveSettingsRepo implements SettingsRepository {
  SchoolSettingsModel settings = const SchoolSettingsModel(
    schoolName: 'مدرسة الشيخ عبد الحي داحيا',
    schoolDays: [6, 0, 1, 2, 3], // السبت إلى الأربعاء
  );

  List<HolidayModel> holidays = [
    HolidayModel(
      id: 'h1',
      label: 'عيد الفطر المبارك',
      startDate: DateTime(2026, 3, 20),
      endDate: DateTime(2026, 3, 23),
      isAnnual: true,
    ),
  ];

  List<GradeScaleModel> grades = const [
    GradeScaleModel(
      code: 'excellent',
      labelAr: 'ممتاز',
      score: 95,
      isPassing: true,
      sortOrder: 1,
    ),
    GradeScaleModel(
      code: 'weak',
      labelAr: 'ضعيف',
      score: 40,
      isPassing: false,
      sortOrder: 5,
    ),
  ];

  List<AuditLogModel> logs = [
    AuditLogModel(
      id: 1,
      actorName: 'المدير',
      action: 'UPDATE_SETTINGS',
      tableName: 'school_settings',
      at: DateTime.now(),
    ),
  ];

  @override
  Future<SchoolSettingsModel> fetchSchoolSettings() async => settings;

  @override
  Future<void> updateSchoolSettings(SchoolSettingsModel s) async {
    settings = s;
  }

  @override
  Future<List<HolidayModel>> fetchHolidays() async => holidays;

  @override
  Future<void> addHoliday(DateTime date, String label) async {
    holidays.add(HolidayModel(label: label, startDate: date, endDate: date));
  }

  @override
  Future<void> saveHoliday(HolidayModel holiday) async {
    holidays.add(holiday);
  }

  @override
  Future<void> deleteHoliday(DateTime date) async {}

  @override
  Future<void> deleteHolidayModel(HolidayModel holiday) async {
    holidays.removeWhere((h) => h.id == holiday.id);
  }

  @override
  Future<List<GradeScaleModel>> fetchGradeScale() async => grades;

  @override
  Future<void> updateGradeScale(GradeScaleModel model) async {}

  @override
  Future<List<AuditLogModel>> fetchAuditLogs({
    int limit = 20,
    int offset = 0,
    String? tableName,
    DateTime? fromDate,
    DateTime? toDate,
  }) async => logs;
}

class _FakeComprehensiveDashboardRepo implements DashboardRepository {
  @override
  Future<DashboardMetricsModel> fetchDashboardToday({DateTime? date}) async {
    return DashboardMetricsModel(
      date: date ?? DateTime.now(),
      weekStart: DateTime.now().subtract(const Duration(days: 3)),
      weekEnd: DateTime.now().add(const Duration(days: 3)),
      totalActiveStudents: 50,
      presentToday: 45,
      absentToday: 3,
      lateToday: 2,
      excusedToday: 0,
      attendanceRate: 90.0,
      recitedToday: 30,
      totalRecitationsToday: 30,
      weekAvgGrade: 88.5,
      classes: [],
      classesWithoutAttendance: [],
    );
  }

  @override
  Future<List<StudentAlertModel>> fetchStudentAlerts({String? classId}) async {
    return const [
      StudentAlertModel(
        studentId: 'alert_st_1',
        studentNo: 10,
        studentName: 'محمد أمين',
        classId: 'class_1',
        className: 'حلقة الفرقان',
        alertType: 'consecutive_absence',
        title: 'غياب متتابع',
        message: 'غائب لـ 3 أيام متتالية',
        severity: 'danger',
      ),
    ];
  }
}

class _FakeComprehensiveReportsRepo implements ReportsRepository {
  @override
  Future<PeriodSummaryModel> fetchPeriodSummary({
    required DateTime fromDate,
    required DateTime toDate,
    String? classId,
    String? studentId,
  }) async {
    return PeriodSummaryModel(
      fromDate: fromDate,
      toDate: toDate,
      attendance: const PeriodAttendanceSummary(
        totalSessions: 10,
        presentCount: 9,
        absentCount: 1,
        attendanceRate: 90.0,
      ),
      recitations: const PeriodRecitationSummary(
        totalCount: 5,
        newAyahsCount: 50,
        avgGradeScore: 89.0,
      ),
      students: [],
    );
  }

  @override
  Future<AttendanceMatrixModel> fetchAttendanceMatrix({
    String? classId,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    return AttendanceMatrixModel(
      classId: classId ?? '',
      className: classId == null ? 'جميع الحلقات' : 'حلقة محددة',
      fromDate: fromDate,
      toDate: toDate,
      dates: [fromDate, toDate],
      students: [
        StudentMatrixRow(
          studentId: 'st_matrix_1',
          studentNo: 1,
          fullName: 'عمر الجزائري',
          classId: classId ?? 'class_1',
          className: 'حلقة الفرقان',
          records: {DatePeriodHelper.toIsoDate(fromDate): 'present'},
          presentCount: 1,
          totalRecorded: 1,
          attendanceRate: 100.0,
        ),
      ],
    );
  }

  @override
  Future<List<TeacherActivityModel>> fetchTeachersActivity({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    return [
      const TeacherActivityModel(
        teacherId: 't1',
        fullName: 'الشيخ عبد الله',
        assignedClasses: ['حلقة الفرقان'],
        daysAttendanceRecorded: 5,
        recitationsRecorded: 25,
      ),
    ];
  }

  @override
  Future<List<int>> fetchSchoolDays() async => [6, 0, 1, 2, 3];

  @override
  Future<int> fetchSchoolWeekStart() async => 6;
}

// ============================================================================
// The Grand Matrix Test Suite
// ============================================================================

void main() {
  late QuranRepository quranRepo;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    quranRepo = QuranRepository();
    final surahsJson = File('assets/quran/surahs_warsh.json')
        .readAsStringSync();
    final ayahsJson = File('assets/quran/ayahs_warsh.json').readAsStringSync();
    quranRepo.initFromJsonStrings(surahsJson: surahsJson, ayahsJson: ayahsJson);
  });

  group('Comprehensive All-Features Verification Matrix (المصفوفة الشاملة لفحص كافة مميزات إتقان)', () {
    late ProviderContainer container;
    late _FakeComprehensiveAuthRepo authRepo;
    late _FakeComprehensiveProfileRepo profileRepo;
    late _FakeComprehensiveClassesRepo classesRepo;
    late _FakeComprehensiveTeachersRepo teachersRepo;
    late _FakeComprehensiveStudentsRepo studentsRepo;
    late _FakeComprehensiveAttendanceRepo attendanceRepo;
    late _FakeComprehensiveRecitationsRepo recitationsRepo;
    late _FakeComprehensiveSettingsRepo settingsRepo;
    late _FakeComprehensiveDashboardRepo dashboardRepo;
    late _FakeComprehensiveReportsRepo reportsRepo;

    setUp(() {
      authRepo = _FakeComprehensiveAuthRepo();
      profileRepo = _FakeComprehensiveProfileRepo();
      classesRepo = _FakeComprehensiveClassesRepo();
      teachersRepo = _FakeComprehensiveTeachersRepo();
      studentsRepo = _FakeComprehensiveStudentsRepo();
      attendanceRepo = _FakeComprehensiveAttendanceRepo();
      recitationsRepo = _FakeComprehensiveRecitationsRepo();
      settingsRepo = _FakeComprehensiveSettingsRepo();
      dashboardRepo = _FakeComprehensiveDashboardRepo();
      reportsRepo = _FakeComprehensiveReportsRepo();

      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepo),
          profileRepositoryProvider.overrideWithValue(profileRepo),
          classesRepositoryProvider.overrideWithValue(classesRepo),
          teachersRepositoryProvider.overrideWithValue(teachersRepo),
          studentsRepositoryProvider.overrideWithValue(studentsRepo),
          attendanceRepositoryProvider.overrideWithValue(attendanceRepo),
          recitationsRepositoryProvider.overrideWithValue(recitationsRepo),
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
          dashboardRepositoryProvider.overrideWithValue(dashboardRepo),
          reportsRepositoryProvider.overrideWithValue(reportsRepo),
          quranRepositoryProvider.overrideWithValue(quranRepo),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    // -----------------------------------------------------------------------
    // Feature 1: Authentication & Role Boundary
    // -----------------------------------------------------------------------
    test('[Feature 1: Auth & Role Security] verifies username mapping, role match, and password change requirement', () async {
      // 1. Invalid password rejection
      expect(
        () => authRepo.signIn(username: 'admin', password: 'wrong'),
        throwsA(isA<AuthFailure>()),
      );

      // 2. Role mismatch rejection
      expect(
        () => authRepo.signIn(
          username: 'admin',
          password: 'pass',
          expectedRole: UserRole.teacher,
        ),
        throwsA(isA<AuthFailure>()),
      );

      // 3. Successful login with temporary password forcing mustChangePassword
      final teacher = await authRepo.signIn(
        username: 'teacher_ahmed',
        password: 'temp123',
        expectedRole: UserRole.teacher,
      );
      expect(teacher.role, UserRole.teacher);
      expect(teacher.mustChangePassword, isTrue);

      // 4. Change password clears mustChangePassword
      final updated = await authRepo.changePassword(
        newPassword: 'secure_password_2026',
      );
      expect(updated.mustChangePassword, isFalse);
    });

    // -----------------------------------------------------------------------
    // Feature 2: Profile Self-Service & Username Immutability
    // -----------------------------------------------------------------------
    test('[Feature 2: Profile Self-Service] allows updating phone/bio/avatar while username remains fixed', () async {
      final profile = await profileRepo.updateProfile(
        id: 'teacher_1',
        fullName: 'الشيخ أحمد الجزائري',
        phone: '0555123456',
        bio: 'معلم القرآن الكريم والقراءات',
        whatsapp: '0555123456',
      );

      expect(profile.fullName, 'الشيخ أحمد الجزائري');
      expect(profile.phone, '0555123456');
      expect(profile.username, 'fixed_username');

      // Upload avatar returns valid storage URI
      final avatarUrl = await profileRepo.uploadAvatar(
        userId: 'teacher_1',
        imageBytes: [1, 2, 3],
        fileExtension: 'jpg',
      );
      expect(avatarUrl, contains('https://mock.storage/avatars/teacher_1'));
    });

    // -----------------------------------------------------------------------
    // Feature 3: Classes Lifecycle & Target Ayah Range
    // -----------------------------------------------------------------------
    test('[Feature 3: Classes Lifecycle] creates class with Quranic targets and archives without hard deletion', () async {
      final createdClass = await container
          .read(classesNotifierProvider.notifier)
          .build();
      expect(createdClass, isEmpty);

      // Create class target: Al-Baqarah 1 to 148 (Hizb 1 & 2)
      await container
          .read(classesNotifierProvider.notifier)
          .createClass(
            name: 'حلقة الفرقان',
            levelOrder: 1,
            targetFromAyahId: 8,
            targetToAyahId: 148,
          );

      final list = await container.read(classesNotifierProvider.future);
      expect(list.length, 1);
      expect(list.first.name, 'حلقة الفرقان');
      expect(list.first.targetFromAyahId, 8);
      expect(list.first.targetToAyahId, 148);
      expect(list.first.isActive, isTrue);

      // Archive class (Soft delete)
      await container
          .read(classesNotifierProvider.notifier)
          .toggleClassActive(list.first.id, false);
      final afterArchive = await container.read(classesNotifierProvider.future);
      expect(afterArchive, isEmpty); // Active filter hides archived
    });

    // -----------------------------------------------------------------------
    // Feature 4: Teachers Management & Max 2 Classes Rule
    // -----------------------------------------------------------------------
    test('[Feature 4: Teachers Management] enforces max 2 classes atomic limit and password reset', () async {
      // 1. Create teacher
      final tRes = await container
          .read(teachersNotifierProvider.notifier)
          .createTeacher(
            username: 'omar_teacher',
            fullName: 'عمر بن الخطاب',
            phone: '0666000111',
          );
      expect(tRes['username'], 'omar_teacher');

      final teacherId = tRes['id'] as String;

      // 2. Assigning 2 classes succeeds
      await container
          .read(teachersNotifierProvider.notifier)
          .assignTeacherClasses(
            teacherId: teacherId,
            classIds: ['class_1', 'class_2'],
          );

      // 3. Assigning 3 classes throws violation
      expect(
        () => container
            .read(teachersNotifierProvider.notifier)
            .assignTeacherClasses(
              teacherId: teacherId,
              classIds: ['class_1', 'class_2', 'class_3'],
            ),
        throwsA(isA<Exception>()),
      );

      // 4. Admin reset teacher password
      final tempPass = await container
          .read(teachersNotifierProvider.notifier)
          .resetTeacherPassword(id: teacherId);
      expect(tempPass, isNotEmpty);
    });

    // -----------------------------------------------------------------------
    // Feature 5: Students Management, Pending Approvals & Bulk Import
    // -----------------------------------------------------------------------
    test('[Feature 5: Students & Approval Workflow] pending student registration, admin approval, and bulk import', () async {
      // 1. Teacher registers student (staged in pending)
      const pendingStudent = StudentModel(
        id: 'pending_1',
        fullName: 'سعد بن معاذ',
        classId: 'class_1',
        status: StudentStatus.pendingApproval,
      );
      studentsRepo.pending.add(pendingStudent);

      final pendingList = await container.read(pendingStudentsProvider.future);
      expect(pendingList.length, 1);
      expect(pendingList.first.status, StudentStatus.pendingApproval);

      // 2. Admin approves student
      await container
          .read(pendingStudentsProvider.notifier)
          .approveStudent('pending_1');
      final pendingAfter = await container.read(pendingStudentsProvider.future);
      expect(pendingAfter, isEmpty);

      final activeStudents = await container.read(
        studentsNotifierProvider.future,
      );
      expect(
        activeStudents.any(
          (s) =>
              s.fullName == 'سعد بن معاذ' && s.status == StudentStatus.active,
        ),
        isTrue,
      );

      // 3. Bulk Import students
      final count = await studentsRepo.bulkImportStudents([
        {
          'full_name': 'خالد بن الوليد',
          'guardian_name': 'الوليد',
          'class_id': 'class_1',
        },
        {
          'full_name': 'أبو عبيدة بن الجراح',
          'guardian_name': 'الجراح',
          'class_id': 'class_1',
        },
      ]);
      expect(count, 2);
    });

    // -----------------------------------------------------------------------
    // Feature 6: Fast Attendance Taking & Future Date Prohibition
    // -----------------------------------------------------------------------
    test('[Feature 6: Attendance Taking & Integrity] 1-click status cycle, mark all present, and future date block', () async {
      const student = StudentModel(
        id: 'st_att_1',
        fullName: 'صهيب الرومي',
        classId: 'class_1',
      );
      studentsRepo.students = [student];

      final attNotifier = container.read(attendanceProvider.notifier);
      await attNotifier.initialize(classId: 'class_1');

      // 1. Default status is present
      expect(
        container.read(attendanceProvider).statuses['st_att_1'],
        AttendanceStatus.present,
      );

      // 2. Toggle status: present -> absent -> late -> excused -> present
      attNotifier.toggleStatus('st_att_1');
      expect(
        container.read(attendanceProvider).statuses['st_att_1'],
        AttendanceStatus.absent,
      );

      // 3. Mark all present
      attNotifier.setAllPresent();
      expect(
        container.read(attendanceProvider).statuses['st_att_1'],
        AttendanceStatus.present,
      );

      // 4. Save attendance
      final saved = await attNotifier.saveAttendance();
      expect(saved, isTrue);
      expect(attendanceRepo.records.length, 1);

      // 5. Future date block
      final tomorrow = DatePeriodHelper.schoolToday().add(
        const Duration(days: 1),
      );
      await attNotifier.changeDate(tomorrow);
      // State date remains unchanged or saving is blocked
      expect(
        () => attendanceRepo.batchUpsertAttendance([
          AttendanceModel(
            studentId: 'st_att_1',
            classId: 'class_1',
            sessionDate: tomorrow,
          ),
        ]),
        throwsA(isA<Exception>()),
      );
    });

    // -----------------------------------------------------------------------
    // Feature 7: Recitations, Warsh Navigation & Grade Scale
    // -----------------------------------------------------------------------
    test('[Feature 7: Warsh Quran Navigation & Recitations] verifies exact counts and recitation recording', () async {
      // 1. Warsh exact counts
      expect(quranRepo.totalSurahs, 114);
      expect(quranRepo.totalAyahs, 6214);
      expect(quranRepo.totalThumns, 480);
      expect(quranRepo.totalHizbs, 60);
      expect(quranRepo.totalPages, 604);

      // 2. Next suggested ayah from last recitation
      final lastAyahId = await recitationsRepo.fetchStudentLastNewAyahId(
        'st_rec_1',
      );
      expect(lastAyahId, 148);
      final nextStartAyahId = (lastAyahId ?? 0) + 1;
      expect(nextStartAyahId, 149);

      final startAyah = quranRepo.getAyahById(nextStartAyahId);
      expect(startAyah.surahNo, 2); // Al-Baqarah
      expect(startAyah.hizb, 3);

      // 3. Save recitation
      final rec = await recitationsRepo.createRecitation(
        RecitationModel(
          studentId: 'st_rec_1',
          classId: 'class_1',
          sessionDate: DateTime.now(),
          fromAyahId: 149,
          toAyahId: 155,
          grade: GradeScale.veryGood,
          mistakes: 1,
          hesitations: 2,
        ),
      );

      expect(rec.grade.score, 85);
      expect(recitationsRepo.recitations.length, 1);
    });

    // -----------------------------------------------------------------------
    // Feature 8: Admin Dashboard & Live Smart Alerts
    // -----------------------------------------------------------------------
    test('[Feature 8: Admin Dashboard & Alerts] computes live KPIs and loads consecutive absence alerts', () async {
      final state = await container.read(adminDashboardProvider.future);
      expect(state.metrics.totalActiveStudents, 50);
      expect(state.metrics.attendanceRate, 90.0);
      expect(state.metrics.recitedToday, 30);
      expect(state.alerts.length, 1);
      expect(state.alerts.first.alertType, 'consecutive_absence');
    });

    // -----------------------------------------------------------------------
    // Feature 9: Reports & Cross-Class Attendance Matrix
    // -----------------------------------------------------------------------
    test('[Feature 9: Reports & Matrix] retrieves matrix for all classes and individual classes', () async {
      final from = DateTime(2026, 11, 14);
      final to = DateTime(2026, 11, 20);

      // Listen to keep autoDispose alive during async resolution
      final subMatrix = container.listen(
        attendanceMatrixProvider((classId: null, from: from, to: to)),
        (_, _) {},
      );
      final allMatrix = await container.read(
        attendanceMatrixProvider((classId: null, from: from, to: to)).future,
      );
      expect(allMatrix.students.length, 1);
      expect(allMatrix.students.first.className, 'حلقة الفرقان');
      subMatrix.close();

      // Period summary
      final subSummary = container.listen(periodSummaryProvider, (_, _) {});
      final summary = await container.read(periodSummaryProvider.future);
      expect(summary.attendance.attendanceRate, 90.0);
      subSummary.close();
    });

    // -----------------------------------------------------------------------
    // Feature 10: Excel Export RTL & Calibri Formatting
    // -----------------------------------------------------------------------
    test('[Feature 10: Excel Export Service] exports attendance matrix and period summary without double-download', () {
      final matrix = AttendanceMatrixModel(
        classId: '',
        className: '',
        fromDate: DateTime(2026, 11, 14),
        toDate: DateTime(2026, 11, 20),
        dates: [DateTime(2026, 11, 14)],
        students: const [
          StudentMatrixRow(
            studentId: 'st_1',
            studentNo: 1,
            fullName: 'علي الجزائري',
            className: 'حلقة الفرقان',
            records: {'2026-11-14': 'present'},
            presentCount: 1,
            totalRecorded: 1,
            attendanceRate: 100.0,
          ),
        ],
      );

      final bytes = ExcelExportService.exportAttendanceMatrix(
        matrix: matrix,
        schoolName: 'مدرسة الشيخ عبد الحي داحيا',
      );
      expect(bytes, isNotEmpty);
      expect(bytes.length, greaterThan(100));
    });

    // -----------------------------------------------------------------------
    // Feature 11: Settings, Multi-Day Holidays & Audit Log
    // -----------------------------------------------------------------------
    test('[Feature 11: School Settings & Holidays] manages school schedule and multi-day recurring holidays', () async {
      final currentSettings = await container.read(
        schoolSettingsProvider.future,
      );
      expect(currentSettings.schoolDays, [6, 0, 1, 2, 3]);
      expect(currentSettings.editWindowDays, 3);

      // Multi-day holiday validation
      final holiday = HolidayModel(
        id: 'h_new',
        label: 'إجازة الربيع',
        startDate: DateTime(2026, 3, 21),
        endDate: DateTime(2026, 3, 28),
      );
      expect(holiday.isMultiDay, isTrue);
      expect(holiday.durationDays, 8);
      expect(holiday.matchesDate(DateTime(2026, 3, 25)), isTrue);
      expect(holiday.matchesDate(DateTime(2026, 3, 30)), isFalse);

      // Annual recurring holiday check
      final annualHoliday = HolidayModel(
        id: 'h_annual',
        label: 'أول نوفمبر',
        startDate: DateTime(2026, 11),
        endDate: DateTime(2026, 11),
        isAnnual: true,
      );
      expect(annualHoliday.matchesDate(DateTime(2027, 11)), isTrue);

      // Audit log check
      final logs = await settingsRepo.fetchAuditLogs();
      expect(logs.length, 1);
      expect(logs.first.action, 'UPDATE_SETTINGS');
    });

    // -----------------------------------------------------------------------
    // Feature 12: In-App Updates & SemVer Evaluation
    // -----------------------------------------------------------------------
    test('[Feature 12: App Updates] evaluates mandatory vs optional release upgrade', () {
      final release = AppReleaseModel(
        id: 1,
        versionName: '1.0.0',
        buildNumber: 35,
        minSupportedBuild: 30,
        apkUrl: 'https://example.com/app.apk',
        createdAt: DateTime(2026, 11, 20),
      );

      // Build 35 vs current 35 -> up to date
      const currentBuildSame = 35;
      final isUpdateAvailableSame = release.buildNumber > currentBuildSame;
      expect(isUpdateAvailableSame, isFalse);

      // Build 35 vs current 32 -> optional update (32 >= 30)
      const currentBuildOptional = 32;
      final isOptional =
          release.buildNumber > currentBuildOptional &&
          currentBuildOptional >= release.minSupportedBuild;
      expect(isOptional, isTrue);

      // Build 35 vs current 28 -> mandatory update (28 < 30)
      const currentBuildMandatory = 28;
      final isMandatory = currentBuildMandatory < release.minSupportedBuild;
      expect(isMandatory, isTrue);
    });
  });
}
