import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/app/app.dart';
import 'package:itqan/app/router/app_router.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/dashboard/domain/models/dashboard_metrics_model.dart';
import 'package:itqan/features/dashboard/presentation/providers/admin_dashboard_provider.dart';
import 'package:itqan/features/recitation/presentation/providers/today_recitations_provider.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';

class FakeAuthRepository implements AuthRepository {
  UserProfile? _profile;

  @override
  Stream<AuthSessionEvent> get onAuthStateChange => const Stream.empty();

  @override
  Future<UserProfile?> getCurrentUserProfile() async => _profile;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
  }) async {
    final role = username == 'admin' ? UserRole.admin : UserRole.teacher;
    if (expectedRole != null && role != expectedRole) {
      final message = role == UserRole.teacher
          ? 'هذا الحساب مسجَّل كمعلم، اختر «الدخول كمعلم»'
          : 'هذا الحساب مسجَّل كمدير، اختر «الدخول كمدير»';
      throw AuthFailure(message, code: 'role_mismatch');
    }
    _profile = UserProfile(
      id: '${username}_id',
      fullName: username == 'admin' ? 'الشيخ المدير' : 'الأستاذ المعلم',
      username: username,
      role: role,
      isActive: true,
      mustChangePassword: false,
      createdAt: DateTime.now(),
    );
    return _profile!;
  }

  @override
  Future<UserProfile> changePassword({required String newPassword}) async =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {
    _profile = null;
  }
}

class FakeClassesRepository implements ClassesRepository {
  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeStudentsRepository implements StudentsRepository {
  @override
  Future<List<StudentModel>> fetchPendingStudents() async => [];

  @override
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    dynamic status,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeAdminDashboardNotifier
    extends AutoDisposeAsyncNotifier<AdminDashboardState>
    implements AdminDashboardNotifier {
  @override
  Future<AdminDashboardState> build() async {
    return AdminDashboardState(
      metrics: DashboardMetricsModel(
        date: DateTime.now(),
        weekStart: DateTime.now(),
        weekEnd: DateTime.now(),
        totalActiveStudents: 0,
        presentToday: 0,
        absentToday: 0,
        lateToday: 0,
        excusedToday: 0,
        attendanceRate: 0.0,
        recitedToday: 0,
        totalRecitationsToday: 0,
        weekAvgGrade: 0.0,
        classes: [],
      ),
      alerts: [],
    );
  }

  @override
  Future<void> refresh() async {}
}

class FakeTodayRecitationsNotifier extends StateNotifier<TodayClassState>
    implements TodayRecitationsNotifier {
  FakeTodayRecitationsNotifier()
    : super(TodayClassState(date: DateTime.now(), items: []));

  @override
  Future<void> load({
    required String classId,
    DateTime? date,
    bool silent = false,
  }) async {}

  @override
  Future<void> refresh() async {}
}

void main() {
  testWidgets(
    'Admin signIn redirects to /admin and signOut redirects to /welcome',
    (WidgetTester tester) async {
      final fakeRepo = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeRepo),
          classesRepositoryProvider.overrideWithValue(FakeClassesRepository()),
          studentsRepositoryProvider.overrideWithValue(
            FakeStudentsRepository(),
          ),
          adminDashboardProvider.overrideWith(FakeAdminDashboardNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const ItqanApp(),
        ),
      );
      await tester.pumpAndSettle();

      final router = container.read(goRouterProvider);
      expect(router.state.matchedLocation, equals(AppRoutes.welcome));

      // Navigate to Login screen
      router.go('${AppRoutes.login}?role=admin');
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, equals(AppRoutes.login));

      // Sign in as admin
      final success = await container
          .read(authNotifierProvider.notifier)
          .signIn('admin', 'password');
      expect(success, isTrue);

      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, equals(AppRoutes.admin));

      // Sign out
      await container.read(authNotifierProvider.notifier).signOut();
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, equals(AppRoutes.welcome));
    },
  );

  testWidgets(
    'Teacher signIn redirects to /teacher and signOut redirects to /welcome',
    (WidgetTester tester) async {
      final fakeRepo = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeRepo),
          classesRepositoryProvider.overrideWithValue(FakeClassesRepository()),
          studentsRepositoryProvider.overrideWithValue(
            FakeStudentsRepository(),
          ),
          todayRecitationsProvider.overrideWith(
            (ref) => FakeTodayRecitationsNotifier(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const ItqanApp(),
        ),
      );
      await tester.pumpAndSettle();

      final router = container.read(goRouterProvider);
      expect(router.state.matchedLocation, equals(AppRoutes.welcome));

      // Navigate to Login screen
      router.go('${AppRoutes.login}?role=teacher');
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, equals(AppRoutes.login));

      // Sign in as teacher
      final success = await container
          .read(authNotifierProvider.notifier)
          .signIn('teacher', 'password');
      expect(success, isTrue);

      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, equals(AppRoutes.teacher));

      // Sign out
      await container.read(authNotifierProvider.notifier).signOut();
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, equals(AppRoutes.welcome));
    },
  );
}
