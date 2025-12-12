class Task {
  final int? id;
  final String title;
  final String? note;
  final String dateD;
  final String dateF;
  final int remind;
  final String repeat;
  final String color;
  final bool completed;
  final String? userId;
  final DateTime? createdAt;

  Task({
    this.id,
    required this.title,
    this.note,
    required this.dateD,
    required this.dateF,
    required this.remind,
    required this.repeat,
    required this.color,
    this.completed = false,
    this.userId,
    this.createdAt,
  });

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String? ?? 'Sans titre',
      note: map['note'] as String?,
      dateD: map['dateD']?.toString() ?? '',
      dateF: map['dateF']?.toString() ?? '',
      remind: _parseInt(map['remind']) ?? 0,
      repeat: map['repeat']?.toString() ?? 'None',
      color: map['color']?.toString() ?? 'FFFFFFFF',
      completed: _parseBool(map['completed']) ?? false,
      userId: map['user_id']?.toString(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool? _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return null;
  }

  Map<String, dynamic> toMap() {
    final map = {
      'title': title,
      'note': note,
      'dateD': dateD,
      'dateF': dateF,
      'remind': remind,
      'repeat': repeat,
      'color': color,
      'completed': completed,
    };

    if (userId != null) {
      map['user_id'] = userId;
    }

    return map;
  }
}