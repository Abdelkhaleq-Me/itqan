import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/app_update/presentation/providers/app_update_provider.dart';
import 'package:itqan/features/app_update/presentation/widgets/app_update_dialog.dart';

class AppUpdateCheckerGate extends ConsumerStatefulWidget {
  final Widget child;
  final GlobalKey<NavigatorState>? navigatorKey;

  const AppUpdateCheckerGate({
    super.key,
    required this.child,
    this.navigatorKey,
  });

  @override
  ConsumerState<AppUpdateCheckerGate> createState() =>
      _AppUpdateCheckerGateState();
}

class _AppUpdateCheckerGateState extends ConsumerState<AppUpdateCheckerGate> {
  bool _dialogShown = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AppUpdateInfo>>(appUpdateCheckerProvider, (_, next) {
      next.whenData((info) {
        if (info.hasUpdate && !_dialogShown && mounted) {
          _dialogShown = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final navContext =
                widget.navigatorKey?.currentContext ??
                Navigator.maybeOf(context)?.context;
            if (navContext != null) {
              AppUpdateDialog.show(navContext, info);
            } else {
              _dialogShown = false;
            }
          });
        }
      });
    });

    return widget.child;
  }
}
