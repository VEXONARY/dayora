class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.taskId,
    required this.title,
    this.sortOrder = 0,
    this.isCompleted = false,
  });

  final String id;
  final String taskId;
  final String title;
  final int sortOrder;
  final bool isCompleted;

  ChecklistItem copyWith({
    String? title,
    int? sortOrder,
    bool? isCompleted,
  }) {
    return ChecklistItem(
      id: id,
      taskId: taskId,
      title: title ?? this.title,
      sortOrder: sortOrder ?? this.sortOrder,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
