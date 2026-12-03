import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/auth_state.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/screens/login_screen.dart';
import 'package:itqan/features/auth/presentation/screens/welcome_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<AuthSessionEvent> get onAuthStateChange => const Stream.empty();

  @override
  Future<UserProfile?> getCurrentUserProfile() async => null;

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
  }) async => throw UnimplementedError();

  @override
  Future<UserProfile> changePassword({required String newPassword}) async =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    final fontLoaderTajawal = FontLoader('Tajawal');
    final regular = await File('assets/fonts/Tajawal-Regular.ttf')
        .readAsBytes();
    fontLoaderTajawal.addFont(Future.value(ByteData.view(regular.buffer)));
    final medium = await File('assets/fonts/Tajawal-Medium.ttf').readAsBytes();
    fontLoaderTajawal.addFont(Future.value(ByteData.view(medium.buffer)));
    final bold = await File('assets/fonts/Tajawal-Bold.ttf').readAsBytes();
    fontLoaderTajawal.addFont(Future.value(ByteData.view(bold.buffer)));
    await fontLoaderTajawal.load();

    final fontLoaderMaghribi = FontLoader('BouazziMaghribi');
    final maghribiBytes = await File('assets/fonts/BouazziMaghribi-Regular.ttf')
        .readAsBytes();
    fontLoaderMaghribi.addFont(
      Future.value(ByteData.view(maghribiBytes.buffer)),
    );
    await fontLoaderMaghribi.load();
  });

  testWidgets('Capture WelcomeScreen in Light and Dark themes', (tester) async {
    final screenshotDir = Directory('docs/screenshots');
    if (!screenshotDir.existsSync()) {
      screenshotDir.createSync(recursive: true);
    }

    final globalKey = GlobalKey();

    Widget buildTestHarness(ThemeMode mode) {
      return ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('ar')],
          home: RepaintBoundary(key: globalKey, child: const WelcomeScreen()),
        ),
      );
    }

    Future<void> saveScreenshot(String path) async {
      await tester.runAsync(() async {
        final boundary =
            globalKey.currentContext?.findRenderObject()
                as RenderRepaintBoundary?;
        if (boundary != null) {
          final image = await boundary.toImage(pixelRatio: 2.0);
          final byteData = await image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (byteData != null) {
            final file = File(path);
            await file.writeAsBytes(byteData.buffer.asUint8List());
          }
        }
      });
    }

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;

    // 1. Light Theme
    await tester.pumpWidget(buildTestHarness(ThemeMode.light));
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/welcome_light.png');

    // 2. Dark Theme
    await tester.pumpWidget(buildTestHarness(ThemeMode.dark));
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/welcome_dark.png');

    expect(File('docs/screenshots/welcome_light.png').existsSync(), isTrue);
    expect(File('docs/screenshots/welcome_dark.png').existsSync(), isTrue);
  });

  testWidgets('Capture LoginScreen in Light and Dark themes', (tester) async {
    final screenshotDir = Directory('docs/screenshots');
    if (!screenshotDir.existsSync()) {
      screenshotDir.createSync(recursive: true);
    }

    final globalKey = GlobalKey();

    Widget buildTestHarness(ThemeMode mode, String role) {
      return ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('ar')],
          home: RepaintBoundary(
            key: globalKey,
            child: LoginScreen(initialRole: role),
          ),
        ),
      );
    }

    Future<void> saveScreenshot(String path) async {
      await tester.runAsync(() async {
        final boundary =
            globalKey.currentContext?.findRenderObject()
                as RenderRepaintBoundary?;
        if (boundary != null) {
          final image = await boundary.toImage(pixelRatio: 2.0);
          final byteData = await image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (byteData != null) {
            final file = File(path);
            await file.writeAsBytes(byteData.buffer.asUint8List());
          }
        }
      });
    }

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;

    // 1. Light Theme (Teacher)
    await tester.pumpWidget(buildTestHarness(ThemeMode.light, 'teacher'));
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/login_teacher_light.png');

    // 2. Dark Theme (Admin)
    await tester.pumpWidget(buildTestHarness(ThemeMode.dark, 'admin'));
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/login_admin_dark.png');

    expect(
      File('docs/screenshots/login_teacher_light.png').existsSync(),
      isTrue,
    );
    expect(File('docs/screenshots/login_admin_dark.png').existsSync(), isTrue);
  });
}
