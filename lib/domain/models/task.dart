class Task {
  final int id;
  final String title;
  final String? description;
  final DateTime scheduledAt;
  final bool isCompleted;

  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.scheduledAt,
    this.isCompleted = false,
  });

  Task copyWith({
    String? title,
    String? description,
    DateTime? scheduledAt,
    bool? isCompleted,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}