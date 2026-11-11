class AuditLogModel {
  final int id;
  final String? actorId;
  final String actorName;
  final String action;
  final String tableName;
  final String? recordId;
  final Map<String, dynamic>? oldData;
  final Map<String, dynamic>? newData;
  final DateTime at;

  const AuditLogModel({
    required this.id,
    this.actorId,
    required this.actorName,
    required this.action,
    required this.tableName,
    this.recordId,
    this.oldData,
    this.newData,
    required this.at,
  });

  factory AuditLogModel.fromMap(Map<String, dynamic> map) {
    Map<String, dynamic>? parseJson(dynamic raw) {
      if (raw == null) return null;
      if (raw is Map<String, dynamic>) return raw;
      if (raw is Map) return Map<String, dynamic>.from(raw);
      return null;
    }

    return AuditLogModel(
      id: (map['id'] as num).toInt(),
      actorId: map['actor_id'] as String?,
      actorName: map['actor_name'] as String? ?? 'غير محدد',
      action: map['action'] as String? ?? 'UPDATE',
      tableName: map['table_name'] as String? ?? '',
      recordId: map['record_id'] as String?,
      oldData: parseJson(map['old_data']),
      newData: parseJson(map['new_data']),
      at: DateTime.parse(map['at'] as String),
    );
  }
}
