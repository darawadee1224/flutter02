class Task {
  String id;
  String title;
  String description;
  DateTime? dueDate;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.isCompleted = false,
  });

  bool isOverdue() => dueDate != null && !isCompleted && DateTime.now().isAfter(dueDate!);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'dueDate': dueDate?.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        description: (json['description'] ?? '') as String,
        dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
        isCompleted: (json['isCompleted'] ?? false) as bool,
      );

  @override
  String toString() {
    final due = dueDate != null ? dueDate!.toLocal().toString().split('.').first : 'No due';
    final status = isCompleted ? 'Completed' : (isOverdue() ? 'Overdue' : 'Pending');
    return '[$id] $title - $description (due: $due) <$status>';
  }
}