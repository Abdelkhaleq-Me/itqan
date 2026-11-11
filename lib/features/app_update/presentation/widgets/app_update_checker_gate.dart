import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/app_update/presentation/providers/app_update_provider.dart';
import 'package:itqan/features/app_update/presentation/widgets/app_update_dialog.dart';

class AppUpdateCheckerGate extends ConsumerStatefulWidget {
  final Widget child;

  const AppUpdateCheckerGate({super.key, required this.child});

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
            if (mounted) {
              AppUpdateDialog.show(context, info);
            }
          });
        }
      });
    });

    return widget.child;
  }
}
