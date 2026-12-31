import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/core/domain/result/app_failure.dart';
import 'package:dayora/core/domain/result/result.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/domain/repositories/task_repository.dart';

class WatchOverdueTasks {
  const WatchOverdueTasks({required this.repository, required this.clock});

  final TaskRepository repository;
  final Clock clock;

  Stream<List<Task>> call({LocalDate? today}) {
    return repository.watchOverdueTasks(today ?? clock.today());
  }
}

/// Explicitly reschedules selected overdue pending tasks to [targetDate].
/// Never moves tasks automatically; repository enforces `status == 'pending'`.
class RescheduleOverdueTasks {
  const RescheduleOverdueTasks({
    required this.repository,
    required this.clock,
  });

  final TaskRepository repository;
  final Clock clock;

  Future<Result<int, AppFailure>> call({
    required List<String> taskIds,
    required LocalDate targetDate,
  }) async {
    if (taskIds.isEmpty) {
      return const Success(0);
    }
    if (targetDate.isBefore(clock.today())) {
      return const FailureResult(
        ValidationFailure('Target date cannot be in the past'),
      );
    }
    return repository.rescheduleTasksBatch(
      taskIds: taskIds,
      newDate: targetDate,
      updatedAtEpochMs: clock.now().toUtc().millisecondsSinceEpoch,
    );
  }
}

/// Explicitly discards selected overdue pending tasks.
class DiscardOverdueTasks {
  const DiscardOverdueTasks({
    required this.repository,
    required this.clock,
  });

  final TaskRepository repository;
  final Clock clock;

  Future<Result<int, AppFailure>> call({
    required List<String> taskIds,
  }) async {
    if (taskIds.isEmpty) {
      return const Success(0);
    }
    return repository.discardTasksBatch(
      taskIds: taskIds,
      updatedAtEpochMs: clock.now().toUtc().millisecondsSinceEpoch,
    );
  }
}
