import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/core/domain/value_objects/local_time_of_day.dart';

enum TaskPriority {
  low(0),
  medium(1),
  high(2);

  const TaskPriority(this.weight);

  final int weight;

  static TaskPriority fromStorage(String value) {
    return switch (value) {
      'low' => TaskPriority.low,
      'high' => TaskPriority.high,
      _ => TaskPriority.medium,
    };
  }
}

enum TaskStatus {
  pending,
  completed,
  discarded;

  static TaskStatus fromStorage(String value) {
    return switch (value) {
      'completed' => TaskStatus.completed,
      'discarded' => TaskStatus.discarded,
      _ => TaskStatus.pending,
    };
  }
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.scheduledDate,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
    this.description,
    this.scheduledTime,
    this.durationMinutes,
    this.priority = TaskPriority.medium,
    this.categoryId,
    this.status = TaskStatus.pending,
    this.completedAtEpochMs,
    this.sourceRoutineId,
    this.sortOrder = 0,
  });

  final String id;
  final String title;
  final String? description;
  final LocalDate scheduledDate;
  final LocalTimeOfDay? scheduledTime;
  final int? durationMinutes;
  final TaskPriority priority;
  final String? categoryId;
  final TaskStatus status;
  final int? completedAtEpochMs;
  final String? sourceRoutineId;
  final int sortOrder;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;

  bool get isCompleted => status == TaskStatus.completed;
  bool get isPending => status == TaskStatus.pending;
  bool get isDiscarded => status == TaskStatus.discarded;
  bool get isTimed => scheduledTime != null;

  Task copyWith({
    String? title,
    Object? description = _sentinel,
    LocalDate? scheduledDate,
    Object? scheduledTime = _sentinel,
    Object? durationMinutes = _sentinel,
    TaskPriority? priority,
    Object? categoryId = _sentinel,
    TaskStatus? status,
    Object? completedAtEpochMs = _sentinel,
    Object? sourceRoutineId = _sentinel,
    int? sortOrder,
    int? updatedAtEpochMs,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: identical(description, _sentinel)
          ? this.description
          : description as String?,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: identical(scheduledTime, _sentinel)
          ? this.scheduledTime
          : scheduledTime as LocalTimeOfDay?,
      durationMinutes: identical(durationMinutes, _sentinel)
          ? this.durationMinutes
          : durationMinutes as int?,
      priority: priority ?? this.priority,
      categoryId: identical(categoryId, _sentinel)
          ? this.categoryId
          : categoryId as String?,
      status: status ?? this.status,
      completedAtEpochMs: identical(completedAtEpochMs, _sentinel)
          ? this.completedAtEpochMs
          : completedAtEpochMs as int?,
      sourceRoutineId: identical(sourceRoutineId, _sentinel)
          ? this.sourceRoutineId
          : sourceRoutineId as String?,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAtEpochMs: createdAtEpochMs,
      updatedAtEpochMs: updatedAtEpochMs ?? this.updatedAtEpochMs,
    );
  }
}

const Object _sentinel = Object();
