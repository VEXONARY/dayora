import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/core/domain/result/app_failure.dart';
import 'package:dayora/core/domain/result/result.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/domain/repositories/task_repository.dart';
import 'package:dayora/features/tasks/domain/use_cases/overdue_tasks_use_cases.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late _MockTaskRepository repo;
  late FakeClock clock;

  setUpAll(() {
    registerFallbackValue(LocalDate(2026, 12, 31));
  });

  setUp(() {
    repo = _MockTaskRepository();
    clock = FakeClock(DateTime.utc(2026, 12, 31, 9, 0));
  });

  group('WatchOverdueTasks', () {
    test('uses clock today by default', () async {
      final overdue = Task(
        id: 't1',
        title: 'Old task',
        scheduledDate: LocalDate(2026, 12, 29),
        createdAtEpochMs: 100,
        updatedAtEpochMs: 100,
      );
      when(() => repo.watchOverdueTasks(LocalDate(2026, 12, 31)))
          .thenAnswer((_) => Stream.value([overdue]));

      final useCase = WatchOverdueTasks(repository: repo, clock: clock);
      final rows = await useCase().first;

      expect(rows.map((t) => t.id), ['t1']);
    });
  });

  group('RescheduleOverdueTasks', () {
    test('returns 0 immediately for empty list', () async {
      final useCase = RescheduleOverdueTasks(repository: repo, clock: clock);
      final result = await useCase(
        taskIds: const [],
        targetDate: LocalDate(2026, 12, 31),
      );

      expect(result.valueOrNull, 0);
      verifyNever(
        () => repo.rescheduleTasksBatch(
          taskIds: any(named: 'taskIds'),
          newDate: any(named: 'newDate'),
          updatedAtEpochMs: any(named: 'updatedAtEpochMs'),
        ),
      );
    });

    test('rejects rescheduling to a past date', () async {
      final useCase = RescheduleOverdueTasks(repository: repo, clock: clock);
      final result = await useCase(
        taskIds: const ['t1'],
        targetDate: LocalDate(2026, 12, 30),
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('reschedules pending tasks to today or future date', () async {
      final nowMs = clock.now().toUtc().millisecondsSinceEpoch;
      when(
        () => repo.rescheduleTasksBatch(
          taskIds: const ['t1', 't2'],
          newDate: LocalDate(2027, 1, 1),
          updatedAtEpochMs: nowMs,
        ),
      ).thenAnswer((_) async => const Success(2));

      final useCase = RescheduleOverdueTasks(repository: repo, clock: clock);
      final result = await useCase(
        taskIds: const ['t1', 't2'],
        targetDate: LocalDate(2027, 1, 1),
      );

      expect(result.valueOrNull, 2);
    });
  });

  group('DiscardOverdueTasks', () {
    test('returns 0 for empty list and delegates non-empty batch', () async {
      final useCase = DiscardOverdueTasks(repository: repo, clock: clock);
      final emptyResult = await useCase(taskIds: const []);
      expect(emptyResult.valueOrNull, 0);

      final nowMs = clock.now().toUtc().millisecondsSinceEpoch;
      when(
        () => repo.discardTasksBatch(
          taskIds: const ['t1'],
          updatedAtEpochMs: nowMs,
        ),
      ).thenAnswer((_) async => const Success(1));

      final result = await useCase(taskIds: const ['t1']);
      expect(result.valueOrNull, 1);
    });
  });
}
