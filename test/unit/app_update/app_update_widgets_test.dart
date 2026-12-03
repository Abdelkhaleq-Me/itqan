import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/app_update/domain/models/app_release_model.dart';
import 'package:itqan/features/app_update/presentation/providers/app_update_provider.dart';
import 'package:itqan/features/app_update/presentation/widgets/app_update_checker_gate.dart';
import 'package:itqan/features/app_update/presentation/widgets/app_update_dialog.dart';
import 'package:itqan/l10n/app_localizations.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (message) async => null,
        );
  });

  group('evaluateUpdateRequirement pure function tests', () {
    test('returns none when latest release is null or build <= current', () {
      final info1 = evaluateUpdateRequirement(
        currentBuild: 10,
        currentVersion: '1.2.0',
      );
      expect(info1.requirement, UpdateRequirement.none);
      expect(info1.hasUpdate, isFalse);

      final info2 = evaluateUpdateRequirement(
        currentBuild: 10,
        currentVersion: '1.2.0',
        latestRelease: AppReleaseModel(
          id: 1,
          versionName: '1.2.0',
          buildNumber: 10,
          apkUrl: 'https://example.com/app.apk',
          createdAt: DateTime.now(),
        ),
      );
      expect(info2.requirement, UpdateRequirement.none);
    });

    test(
      'returns optional when build > current and current >= minSupportedBuild',
      () {
        final info = evaluateUpdateRequirement(
          currentBuild: 10,
          currentVersion: '1.2.0',
          latestRelease: AppReleaseModel(
            id: 2,
            versionName: '1.3.0',
            buildNumber: 15,
            minSupportedBuild: 10,
            apkUrl: 'https://example.com/app.apk',
            createdAt: DateTime.now(),
          ),
        );
        expect(info.requirement, UpdateRequirement.optional);
        expect(info.hasUpdate, isTrue);
        expect(info.isMandatory, isFalse);
      },
    );

    test('returns mandatory when current < minSupportedBuild', () {
      final info = evaluateUpdateRequirement(
        currentBuild: 10,
        currentVersion: '1.2.0',
        latestRelease: AppReleaseModel(
          id: 3,
          versionName: '2.0.0',
          buildNumber: 20,
          minSupportedBuild: 15,
          apkUrl: 'https://example.com/app.apk',
          createdAt: DateTime.now(),
        ),
      );
      expect(info.requirement, UpdateRequirement.mandatory);
      expect(info.hasUpdate, isTrue);
      expect(info.isMandatory, isTrue);
    });
  });

  group('AppUpdateDialog widget tests', () {
    Widget buildSubject(AppUpdateInfo info) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('ar'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar')],
        home: Scaffold(body: AppUpdateDialog(updateInfo: info)),
      );
    }

    testWidgets(
      'renders optional update dialog with update and cancel buttons',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final release = AppReleaseModel(
          id: 1,
          versionName: '1.3.0',
          buildNumber: 15,
          minSupportedBuild: 10,
          apkUrl: 'https://example.com/itqan-v1.3.0.apk',
          notes: 'تحسينات وإصلاحات في الأداء والتسميع',
          createdAt: DateTime.now(),
        );

        final info = AppUpdateInfo(
          requirement: UpdateRequirement.optional,
          release: release,
          currentBuild: 10,
          currentVersion: '1.2.0',
        );

        await tester.pumpWidget(buildSubject(info));
        await tester.pumpAndSettle();

        expect(find.text('تحديث جديد متوفر'), findsOneWidget);
        expect(
          find.text('تحسينات وإصلاحات في الأداء والتسميع'),
          findsOneWidget,
        );
        expect(find.text('تحديث الآن'), findsOneWidget);
        expect(find.text('لاحقاً'), findsOneWidget);

        final popScope = tester.widget<PopScope>(find.byType(PopScope));
        expect(popScope.canPop, isTrue);
      },
    );

    testWidgets(
      'renders mandatory update dialog without cancel button and locks back navigation',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final release = AppReleaseModel(
          id: 2,
          versionName: '2.0.0',
          buildNumber: 20,
          minSupportedBuild: 15,
          apkUrl: 'https://example.com/itqan-v2.0.0.apk',
          notes: 'تحديث أمني إجباري هام',
          createdAt: DateTime.now(),
        );

        final info = AppUpdateInfo(
          requirement: UpdateRequirement.mandatory,
          release: release,
          currentBuild: 10,
          currentVersion: '1.2.0',
        );

        await tester.pumpWidget(buildSubject(info));
        await tester.pumpAndSettle();

        expect(find.text('تحديث إلزامي مطلوب'), findsOneWidget);
        expect(find.text('تحديث أمني إجباري هام'), findsOneWidget);
        expect(find.text('تحديث الآن'), findsOneWidget);
        expect(find.text('لاحقاً'), findsNothing);

        final popScope = tester.widget<PopScope>(find.byType(PopScope));
        expect(popScope.canPop, isFalse);
      },
    );
  });

  group('AppUpdateCheckerGate widget tests', () {
    testWidgets('triggers AppUpdateDialog when update info hasUpdate is true', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final release = AppReleaseModel(
        id: 5,
        versionName: '1.4.0',
        buildNumber: 18,
        minSupportedBuild: 10,
        apkUrl: 'https://example.com/app.apk',
        createdAt: DateTime.now(),
      );

      final info = AppUpdateInfo(
        requirement: UpdateRequirement.optional,
        release: release,
        currentBuild: 10,
        currentVersion: '1.2.0',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appUpdateCheckerProvider.overrideWith((ref) => Future.value(info)),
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
            home: const AppUpdateCheckerGate(
              child: Scaffold(body: Center(child: Text('الشاشة الرئيسية'))),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الشاشة الرئيسية'), findsOneWidget);
      expect(find.byType(AppUpdateDialog), findsOneWidget);
      expect(find.text('تحديث جديد متوفر'), findsOneWidget);
    });

    testWidgets(
      'renders AppUpdateDialog without Navigator exception when mounted in MaterialApp.router builder',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final release = AppReleaseModel(
          id: 6,
          versionName: '1.5.0',
          buildNumber: 25,
          minSupportedBuild: 10,
          apkUrl: 'https://example.com/app.apk',
          createdAt: DateTime.now(),
        );

        final info = AppUpdateInfo(
          requirement: UpdateRequirement.optional,
          release: release,
          currentBuild: 10,
          currentVersion: '1.0.0',
        );

        final testNavKey = GlobalKey<NavigatorState>();
        final testRouter = GoRouter(
          navigatorKey: testNavKey,
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) =>
                  const Scaffold(body: Center(child: Text('المحتوى الأساسي'))),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appUpdateCheckerProvider.overrideWith(
                (ref) => Future.value(info),
              ),
            ],
            child: MaterialApp.router(
              theme: AppTheme.lightTheme,
              locale: const Locale('ar'),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('ar')],
              routerConfig: testRouter,
              builder: (context, child) {
                return AppUpdateCheckerGate(
                  navigatorKey: testNavKey,
                  child: child!,
                );
              },
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('المحتوى الأساسي'), findsOneWidget);
        expect(find.byType(AppUpdateDialog), findsOneWidget);
        expect(find.text('تحديث جديد متوفر'), findsOneWidget);
      },
    );

    testWidgets(
      'does not throw Navigator exception when navigatorKey currentContext is null',
      (tester) async {
        final release = AppReleaseModel(
          id: 7,
          versionName: '1.6.0',
          buildNumber: 30,
          minSupportedBuild: 10,
          apkUrl: 'https://example.com/app.apk',
          createdAt: DateTime.now(),
        );

        final info = AppUpdateInfo(
          requirement: UpdateRequirement.optional,
          release: release,
          currentBuild: 10,
          currentVersion: '1.0.0',
        );

        // An unattached GlobalKey whose currentContext is null
        final unattachedKey = GlobalKey<NavigatorState>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appUpdateCheckerProvider.overrideWith(
                (ref) => Future.value(info),
              ),
            ],
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: AppUpdateCheckerGate(
                navigatorKey: unattachedKey,
                child: const Text('محتوى بدون نافيجيتور'),
              ),
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('محتوى بدون نافيجيتور'), findsOneWidget);
      },
    );
  });
}
