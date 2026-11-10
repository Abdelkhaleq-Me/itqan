import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/app/router/app_router.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/widgets/offline_banner_widget.dart';
import 'package:itqan/l10n/app_localizations.dart';

class ItqanApp extends ConsumerWidget {
  const ItqanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'إِتْقَان',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      locale: const Locale('ar'),
      builder: (context, child) {
        return Stack(
          children: [
            ?child,
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: OfflineBannerWidget(),
            ),
          ],
        );
      },
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
