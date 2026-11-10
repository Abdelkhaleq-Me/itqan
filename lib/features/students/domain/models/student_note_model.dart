class StudentNoteModel {
  final String id;
  final String studentId;
  final String authorId;
  final String? authorName;
  final String body;
  final DateTime createdAt;

  const StudentNoteModel({
    required this.id,
    required this.studentId,
    required this.authorId,
    this.authorName,
    required this.body,
    required this.createdAt,
  });

  factory StudentNoteModel.fromJson(Map<String, dynamic> json) {
    String? author;
    final profilesRaw = json['profiles'];
    if (profilesRaw is Map<String, dynamic>) {
      author = profilesRaw['full_name']?.toString();
    } else if (json['author_name'] != null) {
      author = json['author_name'].toString();
    }

    return StudentNoteModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      authorId: json['author_id']?.toString() ?? '',
      authorName: author,
      body: json['body']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'student_id': studentId, 'author_id': authorId, 'body': body};
  }
}
