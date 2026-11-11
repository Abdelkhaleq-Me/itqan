class AppReleaseModel {
  final int id;
  final String versionName;
  final int buildNumber;
  final int minSupportedBuild;
  final String apkUrl;
  final String? notes;
  final DateTime createdAt;

  const AppReleaseModel({
    required this.id,
    required this.versionName,
    required this.buildNumber,
    this.minSupportedBuild = 1,
    required this.apkUrl,
    this.notes,
    required this.createdAt,
  });

  factory AppReleaseModel.fromMap(Map<String, dynamic> map) {
    return AppReleaseModel(
      id: (map['id'] as num).toInt(),
      versionName: map['version_name'] as String,
      buildNumber: (map['build_number'] as num).toInt(),
      minSupportedBuild: (map['min_supported_build'] as num?)?.toInt() ?? 1,
      apkUrl: map['apk_url'] as String,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
