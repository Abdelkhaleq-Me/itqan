import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/data/classes_repository.dart';
import 'package:itqan/features/classes/domain/models/class_model.dart';
import 'package:itqan/features/profile/data/profile_repository.dart';
import 'package:itqan/features/profile/presentation/screens/profile_screen.dart';
import 'package:itqan/features/profile/presentation/widgets/change_password_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _FakeHttpClient();
  }
}

class _FakeHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    return _FakeHttpClientRequest();
  }
}

class _FakeHttpClientRequest extends Fake implements HttpClientRequest {
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async {
    return _FakeHttpClientResponse();
  }
}

class _FakeHttpHeaders extends Fake implements HttpHeaders {
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _FakeHttpClientResponse extends Fake implements HttpClientResponse {
  static final _transparentPixelPng = Uint8List.fromList([
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0A,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0x00,
    0x01,
    0x00,
    0x00,
    0x05,
    0x00,
    0x01,
    0x0D,
    0x0A,
    0x2D,
    0xB4,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]);

  @override
  int get statusCode => 200;

  @override
  int get contentLength => _transparentPixelPng.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream.value(_transparentPixelPng).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _FakeProfileRepository implements ProfileRepository {
  UserProfile? lastUpdatedProfile;
  String? lastChangedPassword;
  Uint8List? lastUploadedBytes;
  String? lastUploadedExt;
  int uploadCount = 0;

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
      username: 'teacher1',
      phone: phone,
      bio: bio,
      whatsapp: whatsapp,
      avatarUrl: avatarUrl,
      role: UserRole.teacher,
      isActive: true,
      mustChangePassword: false,
      createdAt: DateTime.now(),
    );
    lastUpdatedProfile = updated;
    return updated;
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List imageBytes,
    required String fileExtension,
  }) async {
    uploadCount++;
    lastUploadedBytes = imageBytes;
    lastUploadedExt = fileExtension;
    return 'https://example.com/avatar.png';
  }

  @override
  Future<void> changePassword({required String newPassword}) async {
    lastChangedPassword = newPassword;
  }
}

class _FakeImagePicker extends Fake implements ImagePicker {
  final XFile? fileToReturn;
  _FakeImagePicker(this.fileToReturn);

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    return fileToReturn;
  }
}

class _FakeClassesRepository implements ClassesRepository {
  @override
  Future<List<ClassModel>> fetchClasses({
    bool? isActive,
    String? searchQuery,
  }) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthNotifier extends Notifier<AuthState> implements AuthNotifier {
  final UserProfile profile;
  _FakeAuthNotifier(this.profile);

  @override
  AuthState build() {
    return AuthState.authenticated(profile);
  }

  @override
  void updateCurrentProfile(UserProfile updated) {
    state = AuthState.authenticated(updated);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = _TestHttpOverrides();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );
  });

  Widget createSubject({
    required _FakeProfileRepository profileRepo,
    required UserProfile profile,
    Widget? home,
  }) {
    return ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(profileRepo),
        classesRepositoryProvider.overrideWithValue(_FakeClassesRepository()),
        authNotifierProvider.overrideWith(() => _FakeAuthNotifier(profile)),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('ar'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar')],
        home: home ?? const ProfileScreen(),
      ),
    );
  }

  testWidgets(
    'ProfileScreen renders profile details and asserts role is read-only',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final profile = UserProfile(
        id: 'teacher_1',
        fullName: 'الشيخ عبد الله بن عمار',
        username: 'abdullah_teacher',
        phone: '0555123456',
        bio: 'معلم القراءات ورواية ورش بمعهد الإتقان',
        role: UserRole.teacher,
        isActive: true,
        mustChangePassword: false,
        createdAt: DateTime.now(),
      );

      final profileRepo = _FakeProfileRepository();

      await tester.pumpWidget(
        createSubject(profileRepo: profileRepo, profile: profile),
      );
      await tester.pumpAndSettle();

      // Verify name and username
      expect(find.text('الشيخ عبد الله بن عمار'), findsWidgets);
      expect(find.text('@abdullah_teacher'), findsOneWidget);

      // Verify role is displayed as a badge, NOT an editable field
      expect(find.text('معلم'), findsOneWidget);
      // There are no form fields for role or is_active
      expect(find.widgetWithText(TextFormField, 'الدور'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'الحالة'), findsNothing);

      // Verify editable fields have pre-filled text
      expect(find.text('0555123456'), findsOneWidget);
      expect(
        find.text('معلم القراءات ورواية ورش بمعهد الإتقان'),
        findsOneWidget,
      );
    },
  );

  testWidgets('ProfileScreen updates profile details and calls updateProfile', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final profile = UserProfile(
      id: 'teacher_1',
      fullName: 'الشيخ عبد الله',
      username: 'abdullah_teacher',
      phone: '0555123456',
      bio: 'سيرة قديمة',
      role: UserRole.teacher,
      isActive: true,
      mustChangePassword: false,
      createdAt: DateTime.now(),
    );

    final profileRepo = _FakeProfileRepository();

    await tester.pumpWidget(
      createSubject(profileRepo: profileRepo, profile: profile),
    );
    await tester.pumpAndSettle();

    // Find full name text field and enter new name
    final nameField = find.byType(TextFormField).at(0);
    await tester.enterText(nameField, 'الشيخ عبد الله التميمي');

    // Find bio field and enter new bio
    final bioField = find.byType(TextFormField).at(4);
    await tester.enterText(bioField, 'معلم مجاز برواية ورش عن نافع');
    await tester.pumpAndSettle();

    // Scroll down to save button and tap it
    final saveButton = find.text('حفظ التغييرات');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(profileRepo.lastUpdatedProfile, isNotNull);
    expect(profileRepo.lastUpdatedProfile?.fullName, 'الشيخ عبد الله التميمي');
    expect(profileRepo.lastUpdatedProfile?.bio, 'معلم مجاز برواية ورش عن نافع');
    expect(find.text('تم حفظ تعديلات الملف الشخصي بنجاح'), findsOneWidget);
  });

  testWidgets(
    'ChangePasswordDialog validates length >= 8 and matching passwords',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final profileRepo = _FakeProfileRepository();

      await tester.pumpWidget(
        createSubject(
          profileRepo: profileRepo,
          profile: UserProfile(
            id: 'u_1',
            fullName: 'المستخدم',
            username: 'user1',
            role: UserRole.teacher,
            isActive: true,
            mustChangePassword: false,
            createdAt: DateTime.now(),
          ),
          home: const Scaffold(body: ChangePasswordDialog()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تغيير كلمة السر'), findsOneWidget);

      final textFields = find.byType(TextFormField);

      // Enter short password (< 8 chars)
      await tester.enterText(textFields.at(0), '12345');
      await tester.enterText(textFields.at(1), '12345');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'تأكيد'));
      await tester.pumpAndSettle();

      expect(profileRepo.lastChangedPassword, isNull);
      expect(find.text('كلمة السر يجب ألا تقل عن 8 أحرف'), findsOneWidget);

      // Enter mismatched passwords
      await tester.enterText(textFields.at(0), 'Password123');
      await tester.enterText(textFields.at(1), 'Different123');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'تأكيد'));
      await tester.pumpAndSettle();

      expect(profileRepo.lastChangedPassword, isNull);
      expect(find.text('كلمتا السر غير متطابقتين'), findsOneWidget);

      // Enter valid matching passwords
      await tester.enterText(textFields.at(0), 'ValidSecret123');
      await tester.enterText(textFields.at(1), 'ValidSecret123');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'تأكيد'));
      await tester.pumpAndSettle();

      expect(profileRepo.lastChangedPassword, 'ValidSecret123');
    },
  );

  testWidgets(
    'ProfileScreen picks image, crops to square, and uploads cropped bytes',
    (tester) async {
      final profile = UserProfile(
        id: 'teacher_1',
        fullName: 'الشيخ عبد الله بن عمار',
        username: 'abdullah_teacher',
        role: UserRole.teacher,
        isActive: true,
        mustChangePassword: false,
        createdAt: DateTime.now(),
      );

      final profileRepo = _FakeProfileRepository();
      final rawImageBytes = Uint8List.fromList([10, 20, 30, 40]);
      final croppedImageBytes = Uint8List.fromList([100, 200, 255]);
      final fakePicker = _FakeImagePicker(
        XFile.fromData(rawImageBytes, name: 'photo.jpg'),
      );
      Uint8List? receivedRawForCropping;

      await tester.pumpWidget(
        createSubject(
          profileRepo: profileRepo,
          profile: profile,
          home: ProfileScreen(
            imagePicker: fakePicker,
            imageCropper: (context, bytes) async {
              receivedRawForCropping = bytes;
              return croppedImageBytes;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap avatar to open bottom sheet
      await tester.tap(find.byType(CircleAvatar));
      await tester.pumpAndSettle();

      expect(find.text('التقاط صورة بالكاميرا'), findsOneWidget);
      expect(find.text('اختيار من المعرض'), findsOneWidget);

      // Tap choose from gallery
      await tester.tap(find.text('اختيار من المعرض'));
      await tester.pumpAndSettle();

      // Verify that cropper received the raw bytes
      expect(receivedRawForCropping, equals(rawImageBytes));

      // Verify repository was called with the cropped bytes
      expect(profileRepo.uploadCount, equals(1));
      expect(profileRepo.lastUploadedBytes, equals(croppedImageBytes));
      expect(find.text('تم تحديث الصورة الشخصية بنجاح'), findsOneWidget);
    },
  );

  testWidgets('ProfileScreen cancels cropping and does NOT upload any image', (
    tester,
  ) async {
    final profile = UserProfile(
      id: 'teacher_1',
      fullName: 'الشيخ عبد الله بن عمار',
      username: 'abdullah_teacher',
      role: UserRole.teacher,
      isActive: true,
      mustChangePassword: false,
      createdAt: DateTime.now(),
    );

    final profileRepo = _FakeProfileRepository();
    final rawImageBytes = Uint8List.fromList([10, 20, 30, 40]);
    final fakePicker = _FakeImagePicker(
      XFile.fromData(rawImageBytes, name: 'photo.jpg'),
    );

    await tester.pumpWidget(
      createSubject(
        profileRepo: profileRepo,
        profile: profile,
        home: ProfileScreen(
          imagePicker: fakePicker,
          imageCropper: (context, bytes) async {
            // User cancelled cropping
            return null;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap avatar to open bottom sheet
    await tester.tap(find.byType(CircleAvatar));
    await tester.pumpAndSettle();

    // Tap take photo
    await tester.tap(find.text('التقاط صورة بالكاميرا'));
    await tester.pumpAndSettle();

    // Verify repository was NOT called
    expect(profileRepo.uploadCount, equals(0));
    expect(profileRepo.lastUploadedBytes, isNull);
    expect(find.text('تم تحديث الصورة الشخصية بنجاح'), findsNothing);
  });
}
