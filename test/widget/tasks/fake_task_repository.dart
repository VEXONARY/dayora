import 'dart:async';

import 'package:dayora/core/domain/result/app_failure.dart';
import 'package:dayora/core/domain/result/result.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/features/tasks/domain/entities/category.dart';
import 'package:dayora/features/tasks/domain/entities/checklist_item.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/domain/repositories/task_repository.dart';

/// Pure-Dart in-memory [TaskRepository] for fast, deterministic widget tests
/// (avoids running SQLite FFI inside Flutter's FakeAsync test zone).
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({
    List<Task>? initialTasks,
    List<Category>? initialCategories,
  })  : _tasks = List<Task>.from(initialTasks ?? const []),
        _categories = List<Category>.from(initialCategories ?? const []);

  final List<Task> _tasks;
  final List<Category> _categories;
  final List<ChecklistItem> _checklist = [];

  final _tasksController = StreamController<List<Task>>.broadcast();
  final _categoriesController = StreamController<List<Category>>.broadcast();
  final _checklistController =
      StreamController<List<ChecklistItem>>.broadcast();

  void _emitTasks() {
    if (!_tasksController.isClosed) {
      _tasksController.add(List<Task>.unmodifiable(_tasks));
    }
  }

  void _emitChecklist() {
    if (!_checklistController.isClosed) {
      _checklistController.add(List<ChecklistItem>.unmodifiable(_checklist));
    }
  }

  void dispose() {
    _tasksController.close();
    _categoriesController.close();
    _checklistController.close();
  }

  @override
  Stream<List<Task>> watchTasksByDate(LocalDate date) async* {
    yield _tasks.where((t) => t.scheduledDate.isSameDay(date)).toList();
    yield* _tasksController.stream.map(
      (all) => all.where((t) => t.scheduledDate.isSameDay(date)).toList(),
    );
  }

  @override
  Stream<List<Task>> watchOverdueTasks(LocalDate today) async* {
    yield _tasks
        .where((t) => t.isPending && t.scheduledDate.isBefore(today))
        .toList();
    yield* _tasksController.stream.map(
      (all) => all
          .where((t) => t.isPending && t.scheduledDate.isBefore(today))
          .toList(),
    );
  }

  @override
  Future<Result<Task?, AppFailure>> getById(String id) async {
    for (final task in _tasks) {
      if (task.id == id) return Success(task);
    }
    return const Success(null);
  }

  @override
  Future<Result<void, AppFailure>> saveTask(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      _tasks[index] = task;
    } else {
      _tasks.add(task);
    }
    _emitTasks();
    return const Success(null);
  }

  @override
  Future<Result<void, AppFailure>> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    _checklist.removeWhere((i) => i.taskId == id);
    _emitTasks();
    _emitChecklist();
    return const Success(null);
  }

  @override
  Future<Result<Task, AppFailure>> toggleTaskCompletion({
    required String taskId,
    required bool completed,
    required int updatedAtEpochMs,
  }) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index < 0) {
      return FailureResult(NotFoundFailure('Task $taskId not found'));
    }
    final updated = _tasks[index].copyWith(
      status: completed ? TaskStatus.completed : TaskStatus.pending,
      completedAtEpochMs: completed ? updatedAtEpochMs : null,
      updatedAtEpochMs: updatedAtEpochMs,
    );
    _tasks[index] = updated;
    _emitTasks();
    return Success(updated);
  }

  @override
  Stream<List<ChecklistItem>> watchChecklistForTask(String taskId) async* {
    yield _checklist.where((i) => i.taskId == taskId).toList();
    yield* _checklistController.stream.map(
      (all) => all.where((i) => i.taskId == taskId).toList(),
    );
  }

  @override
  Future<Result<void, AppFailure>> saveChecklistItem(ChecklistItem item) async {
    final index = _checklist.indexWhere((i) => i.id == item.id);
    if (index >= 0) {
      _checklist[index] = item;
    } else {
      _checklist.add(item);
    }
    _emitChecklist();
    return const Success(null);
  }

  @override
  Future<Result<void, AppFailure>> toggleChecklistItem({
    required String itemId,
    required bool isCompleted,
  }) async {
    final index = _checklist.indexWhere((i) => i.id == itemId);
    if (index >= 0) {
      _checklist[index] = _checklist[index].copyWith(isCompleted: isCompleted);
      _emitChecklist();
    }
    return const Success(null);
  }

  @override
  Future<Result<int, AppFailure>> rescheduleTasksBatch({
    required List<String> taskIds,
    required LocalDate newDate,
    required int updatedAtEpochMs,
  }) async {
    var count = 0;
    for (var i = 0; i < _tasks.length; i++) {
      final task = _tasks[i];
      if (taskIds.contains(task.id) && task.isPending) {
        _tasks[i] = task.copyWith(
          scheduledDate: newDate,
          updatedAtEpochMs: updatedAtEpochMs,
        );
        count++;
      }
    }
    _emitTasks();
    return Success(count);
  }

  @override
  Future<Result<int, AppFailure>> discardTasksBatch({
    required List<String> taskIds,
    required int updatedAtEpochMs,
  }) async {
    var count = 0;
    for (var i = 0; i < _tasks.length; i++) {
      final task = _tasks[i];
      if (taskIds.contains(task.id) && task.isPending) {
        _tasks[i] = task.copyWith(
          status: TaskStatus.discarded,
          updatedAtEpochMs: updatedAtEpochMs,
        );
        count++;
      }
    }
    _emitTasks();
    return Success(count);
  }

  @override
  Stream<List<Category>> watchCategories() async* {
    yield List<Category>.unmodifiable(_categories);
    yield* _categoriesController.stream;
  }

  @override
  Future<Result<void, AppFailure>> saveCategory(Category category) async {
    _categories.add(category);
    if (!_categoriesController.isClosed) {
      _categoriesController.add(List<Category>.unmodifiable(_categories));
    }
    return const Success(null);
  }
}
