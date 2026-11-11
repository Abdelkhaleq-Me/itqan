class HolidayModel {
  final DateTime holidayDate;
  final String label;

  const HolidayModel({required this.holidayDate, required this.label});

  factory HolidayModel.fromMap(Map<String, dynamic> map) {
    return HolidayModel(
      holidayDate: DateTime.parse(map['holiday_date'] as String),
      label: map['label'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    final y = holidayDate.year.toString().padLeft(4, '0');
    final m = holidayDate.month.toString().padLeft(2, '0');
    final d = holidayDate.day.toString().padLeft(2, '0');
    return {'holiday_date': '$y-$m-$d', 'label': label};
  }
}
