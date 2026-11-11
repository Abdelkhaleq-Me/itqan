enum StudentStatus {
  active('active', 'نشط'),
  pendingApproval('pending_approval', 'بانتظار الاعتماد'),
  paused('paused', 'منقطع مؤقتاً'),
  graduated('graduated', 'متخرج'),
  left('left', 'مغادر');

  final String value;
  final String label;

  const StudentStatus(this.value, this.label);

  static StudentStatus fromString(String? val) {
    if (val == null) return StudentStatus.active;
    final clean = val.trim().toLowerCase();
    for (final status in StudentStatus.values) {
      if (status.value == clean) return status;
    }
    return StudentStatus.active;
  }
}
