import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/app_update/data/app_update_repository.dart';
import 'package:itqan/features/app_update/domain/models/app_release_model.dart';
import 'package:package_info_plus/package_info_plus.dart';

enum UpdateRequirement { none, optional, mandatory }

class AppUpdateInfo {
  final UpdateRequirement requirement;
  final AppReleaseModel? release;
  final int currentBuild;
  final String currentVersion;

  const AppUpdateInfo({
    required this.requirement,
    this.release,
    required this.currentBuild,
    required this.currentVersion,
  });

  bool get hasUpdate => requirement != UpdateRequirement.none;
  bool get isMandatory => requirement == UpdateRequirement.mandatory;
}

AppUpdateInfo evaluateUpdateRequirement({
  required int currentBuild,
  required String currentVersion,
  AppReleaseModel? latestRelease,
}) {
  if (latestRelease == null || latestRelease.buildNumber <= currentBuild) {
    return AppUpdateInfo(
      requirement: UpdateRequirement.none,
      currentBuild: currentBuild,
      currentVersion: currentVersion,
    );
  }

  final isMandatory = currentBuild < latestRelease.minSupportedBuild;
  return AppUpdateInfo(
    requirement: isMandatory
        ? UpdateRequirement.mandatory
        : UpdateRequirement.optional,
    release: latestRelease,
    currentBuild: currentBuild,
    currentVersion: currentVersion,
  );
}

final appUpdateCheckerProvider = FutureProvider<AppUpdateInfo>((ref) async {
  final repo = ref.watch(appUpdateRepositoryProvider);

  int currentBuild = 1;
  String currentVersion = '1.0.0';

  try {
    final packageInfo = await PackageInfo.fromPlatform();
    currentBuild = int.tryParse(packageInfo.buildNumber) ?? 1;
    currentVersion = packageInfo.version;
  } catch (e) {
    assert(() {
      debugPrint('appUpdateInfoProvider: PackageInfo.fromPlatform failed: $e');
      return true;
    }());
  }

  final latestRelease = await repo.fetchLatestRelease();

  return evaluateUpdateRequirement(
    currentBuild: currentBuild,
    currentVersion: currentVersion,
    latestRelease: latestRelease,
  );
});
