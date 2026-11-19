enum TaskPriority { high, medium, low }

extension TaskPriorityLabel on TaskPriority {
  String get label => switch (this) {
        TaskPriority.high => 'Tinggi',
        TaskPriority.medium => 'Sedang',
        TaskPriority.low => 'Rendah',
      };
}

class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.dateLabel,
    required this.priority,
    this.isDone = false,
  });

  final int id;
  final String title;
  final String description;
  final String dateLabel;
  final TaskPriority priority;
  bool isDone;

  String get supportingText => description.isNotEmpty
      ? description
      : dateLabel.isNotEmpty
          ? dateLabel
          : 'Tanpa deskripsi';
}
