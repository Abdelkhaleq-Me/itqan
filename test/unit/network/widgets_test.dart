import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/utils/connectivity_provider.dart';
import 'package:itqan/core/widgets/app_error_view.dart';
import 'package:itqan/core/widgets/offline_banner_widget.dart';
import 'package:itqan/l10n/app_localizations.dart';

Widget createTestApp(Widget child, {List<dynamic> overrides = const []}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('Network UI Components', () {
    testWidgets('AppErrorView displays Arabic error and invokes onRetry', (
      tester,
    ) async {
      bool retried = false;

      await tester.pumpWidget(
        createTestApp(
          AppErrorView(
            error: const NoInternetException(),
            onRetry: () => retried = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('لا يوجد اتصال بالإنترنت، يُرجى التحقق من الشبكة'),
        findsOneWidget,
      );
      expect(find.text('تعذر الاتصال بالخادم'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

      final retryBtn = find.text('إعادة المحاولة');
      expect(retryBtn, findsOneWidget);

      await tester.tap(retryBtn);
      expect(retried, isTrue);
    });

    testWidgets('AppErrorView compact mode renders within Card', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestApp(
          AppErrorView(
            message: 'خطأ مخصص في المؤشرات',
            isCompact: true,
            onRetry: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('خطأ مخصص في المؤشرات'), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets(
      'OfflineBannerWidget reacts to connectivityProvider offline status',
      (tester) async {
        final notifier = ConnectivityNotifier();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [connectivityProvider.overrideWith((ref) => notifier)],
            child: const MaterialApp(
              locale: Locale('ar'),
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Stack(
                  children: [
                    Center(child: Text('المحتوى الأساسي')),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: OfflineBannerWidget(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // 1. Initially online
        notifier.setStatusForTesting(NetworkConnectivityStatus.connected);
        await tester.pumpAndSettle();

        final animatedSlide = tester.widget<AnimatedSlide>(
          find.byType(AnimatedSlide),
        );
        expect(animatedSlide.offset, equals(const Offset(0, -1.2)));

        // 2. Network lost -> offline banner slides in
        notifier.setStatusForTesting(NetworkConnectivityStatus.disconnected);
        await tester.pumpAndSettle();

        final visibleSlide = tester.widget<AnimatedSlide>(
          find.byType(AnimatedSlide),
        );
        expect(visibleSlide.offset, equals(Offset.zero));
        expect(
          find.text('لا يوجد اتصال بالإنترنت (وضع عدم الاتصال)'),
          findsOneWidget,
        );

        // 3. Network restored -> slides out
        notifier.setStatusForTesting(NetworkConnectivityStatus.connected);
        await tester.pumpAndSettle();

        final restoredSlide = tester.widget<AnimatedSlide>(
          find.byType(AnimatedSlide),
        );
        expect(restoredSlide.offset, equals(const Offset(0, -1.2)));
      },
    );
  });
}
