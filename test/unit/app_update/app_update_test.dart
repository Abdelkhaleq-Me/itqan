import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/app_update/domain/models/app_release_model.dart';
import 'package:itqan/features/app_update/presentation/providers/app_update_provider.dart';

void main() {
  group('AppUpdate Evaluation', () {
    test('returns none when latestRelease is null', () {
      final info = evaluateUpdateRequirement(
        currentBuild: 5,
        currentVersion: '1.0.5',
        latestRelease: null,
      );

      expect(info.requirement, UpdateRequirement.none);
      expect(info.hasUpdate, isFalse);
    });

    test('returns none when currentBuild equals latestRelease buildNumber', () {
      final release = AppReleaseModel(
        id: 1,
        versionName: '1.0.5',
        buildNumber: 5,
        apkUrl: 'https://school.local/app.apk',
        createdAt: DateTime.now(),
      );

      final info = evaluateUpdateRequirement(
        currentBuild: 5,
        currentVersion: '1.0.5',
        latestRelease: release,
      );

      expect(info.requirement, UpdateRequirement.none);
      expect(info.hasUpdate, isFalse);
    });

    test('returns optional when buildNumber > currentBuild and currentBuild >= minSupportedBuild', () {
      final release = AppReleaseModel(
        id: 2,
        versionName: '1.1.0',
        buildNumber: 10,
        minSupportedBuild: 5,
        apkUrl: 'https://school.local/app.apk',
        createdAt: DateTime.now(),
      );

      final info = evaluateUpdateRequirement(
        currentBuild: 5,
        currentVersion: '1.0.5',
        latestRelease: release,
      );

      expect(info.requirement, UpdateRequirement.optional);
      expect(info.hasUpdate, isTrue);
      expect(info.isMandatory, isFalse);
      expect(info.release?.versionName, '1.1.0');
    });

    test('returns mandatory when currentBuild < minSupportedBuild', () {
      final release = AppReleaseModel(
        id: 3,
        versionName: '2.0.0',
        buildNumber: 20,
        minSupportedBuild: 15,
        apkUrl: 'https://school.local/app.apk',
        createdAt: DateTime.now(),
      );

      final info = evaluateUpdateRequirement(
        currentBuild: 10,
        currentVersion: '1.1.0',
        latestRelease: release,
      );

      expect(info.requirement, UpdateRequirement.mandatory);
      expect(info.hasUpdate, isTrue);
      expect(info.isMandatory, isTrue);
    });
  });

  group('AppReleaseModel fromMap', () {
    test('parses JSON release payload accurately', () {
      final map = {
        'id': 1,
        'version_name': '1.2.0',
        'build_number': 12,
        'min_supported_build': 8,
        'apk_url': 'https://download.itqan.dz/v1.2.0.apk',
        'notes': 'تحسينات في الأداء وسرعة التحميل',
        'created_at': '2026-11-10T12:00:00Z',
      };

      final model = AppReleaseModel.fromMap(map);
      expect(model.id, 1);
      expect(model.versionName, '1.2.0');
      expect(model.buildNumber, 12);
      expect(model.minSupportedBuild, 8);
      expect(model.apkUrl, 'https://download.itqan.dz/v1.2.0.apk');
      expect(model.notes, 'تحسينات في الأداء وسرعة التحميل');
    });
  });
}
