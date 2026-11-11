import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/design_system.dart';
import 'package:itqan/core/design_system/gallery/design_gallery_screen.dart';
import 'package:itqan/core/utils/connectivity_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class _FakeConnectivityNotifier extends StateNotifier<NetworkConnectivityStatus>
    implements ConnectivityNotifier {
  _FakeConnectivityNotifier() : super(NetworkConnectivityStatus.connected);

  @override
  void setStatusForTesting(NetworkConnectivityStatus status) {
    state = status;
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fontLoader = FontLoader('Tajawal');
    final regular = await File('assets/fonts/Tajawal-Regular.ttf')
        .readAsBytes();
    fontLoader.addFont(Future.value(ByteData.view(regular.buffer)));
    final medium = await File('assets/fonts/Tajawal-Medium.ttf').readAsBytes();
    fontLoader.addFont(Future.value(ByteData.view(medium.buffer)));
    final bold = await File('assets/fonts/Tajawal-Bold.ttf').readAsBytes();
    fontLoader.addFont(Future.value(ByteData.view(bold.buffer)));
    await fontLoader.load();
  });

  testWidgets('Capture Design Gallery Screen in Light and Dark themes', (
    tester,
  ) async {
    final screenshotDir = Directory('docs/screenshots');
    if (!screenshotDir.existsSync()) {
      screenshotDir.createSync(recursive: true);
    }

    final globalKey = GlobalKey();

    Widget buildTestHarness(ThemeMode mode) {
      return ProviderScope(
        overrides: [
          connectivityProvider.overrideWith(
            (ref) => _FakeConnectivityNotifier(),
          ),
          themeModeProvider.overrideWith(() {
            final notifier = ThemeModeNotifier();
            return notifier;
          }),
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
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: globalKey,
            child: const DesignGalleryScreen(),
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

    tester.view.physicalSize = const Size(360 * 2.0, 780 * 2.0);
    tester.view.devicePixelRatio = 2.0;

    // 1. Light Theme Captures
    await tester.pumpWidget(buildTestHarness(ThemeMode.light));
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/gallery_light.png');

    // Scroll to middle (Grade tiles & Stat tiles)
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -650),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/gallery_light_scroll2.png');

    // Scroll to bottom (Search, Form, Empty/Error states)
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -750),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/gallery_light_scroll3.png');

    // 2. Dark Theme Captures
    await tester.pumpWidget(buildTestHarness(ThemeMode.dark));
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/gallery_dark.png');

    // Scroll to middle
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -650),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/gallery_dark_scroll2.png');

    // Scroll to bottom
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -750),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await saveScreenshot('docs/screenshots/gallery_dark_scroll3.png');

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();

    expect(File('docs/screenshots/gallery_light.png').existsSync(), isTrue);
    expect(File('docs/screenshots/gallery_dark.png').existsSync(), isTrue);
  });
}
