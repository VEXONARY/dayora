import 'package:drift/drift.dart';

import 'package:dayora/core/database/app_database.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/core/domain/value_objects/local_time_of_day.dart';
import 'package:dayora/features/tasks/domain/entities/category.dart';
import 'package:dayora/features/tasks/domain/entities/checklist_item.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';

Task taskFromRow(TaskRow row) {
  return Task(
    id: row.id,
    title: row.title,
    description: row.description,
    scheduledDate: LocalDate.parse(row.scheduledDate),
    scheduledTime: row.scheduledMinutes != null
        ? LocalTimeOfDay.fromMinutes(row.scheduledMinutes!)
        : null,
    durationMinutes: row.durationMinutes,
    priority: TaskPriority.fromStorage(row.priority),
    categoryId: row.categoryId,
    status: TaskStatus.fromStorage(row.status),
    completedAtEpochMs: row.completedAt,
    sourceRoutineId: row.sourceRoutineId,
    sortOrder: row.sortOrder,
    createdAtEpochMs: row.createdAt,
    updatedAtEpochMs: row.updatedAt,
  );
}

TasksCompanion taskToCompanion(Task task) {
  return TasksCompanion.insert(
    id: task.id,
    title: task.title,
    description: Value(task.description),
    scheduledDate: task.scheduledDate.iso,
    scheduledMinutes: Value(task.scheduledTime?.totalMinutes),
    durationMinutes: Value(task.durationMinutes),
    priority: Value(task.priority.name),
    categoryId: Value(task.categoryId),
    status: Value(task.status.name),
    completedAt: Value(task.completedAtEpochMs),
    sourceRoutineId: Value(task.sourceRoutineId),
    sortOrder: Value(task.sortOrder),
    createdAt: task.createdAtEpochMs,
    updatedAt: task.updatedAtEpochMs,
  );
}

ChecklistItem checklistItemFromRow(ChecklistItemRow row) {
  return ChecklistItem(
    id: row.id,
    taskId: row.taskId,
    title: row.title,
    sortOrder: row.sortOrder,
    isCompleted: row.isCompleted,
  );
}

ChecklistItemsCompanion checklistItemToCompanion(ChecklistItem item) {
  return ChecklistItemsCompanion.insert(
    id: item.id,
    taskId: item.taskId,
    title: item.title,
    sortOrder: Value(item.sortOrder),
    isCompleted: Value(item.isCompleted),
  );
}

Category categoryFromRow(CategoryRow row) {
  return Category(
    id: row.id,
    name: row.name,
    colorArgb: row.colorArgb,
    iconName: row.iconName,
    isArchived: row.isArchived,
  );
}

CategoriesCompanion categoryToCompanion(Category category) {
  return CategoriesCompanion.insert(
    id: category.id,
    name: category.name,
    colorArgb: category.colorArgb,
    iconName: category.iconName,
    isArchived: Value(category.isArchived),
  );
}
