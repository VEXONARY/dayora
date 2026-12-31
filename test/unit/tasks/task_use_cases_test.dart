import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dayora/core/domain/clock/clock.dart';
import 'package:dayora/core/domain/result/app_failure.dart';
import 'package:dayora/core/domain/result/result.dart';
import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/domain/repositories/task_repository.dart';
import 'package:dayora/features/tasks/domain/use_cases/task_crud_use_cases.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late _MockTaskRepository repo;
  late FakeClock clock;

  setUpAll(() {
    registerFallbackValue(
      Task(
        id: 'fallback',
        title: 'Fallback',
        scheduledDate: LocalDate(2026, 12, 31),
        createdAtEpochMs: 0,
        updatedAtEpochMs: 0,
      ),
    );
  });

  setUp(() {
    repo = _MockTaskRepository();
    clock = FakeClock(DateTime.utc(2026, 12, 31, 10, 0));
  });

  group('CreateTask', () {
    test('rejects blank title with ValidationFailure', () async {
      final useCase = CreateTask(repository: repo, clock: clock);
      final result = await useCase(
        id: 't1',
        title: '   ',
        scheduledDate: LocalDate(2026, 12, 31),
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => repo.saveTask(any()));
    });

    test('rejects non-positive duration', () async {
      final useCase = CreateTask(repository: repo, clock: clock);
      final result = await useCase(
        id: 't1',
        title: 'Focus',
        scheduledDate: LocalDate(2026, 12, 31),
        durationMinutes: 0,
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('saves trimmed task with clock timestamps', () async {
      when(() => repo.saveTask(any()))
          .thenAnswer((_) async => const Success(null));

      final useCase = CreateTask(repository: repo, clock: clock);
      final result = await useCase(
        id: 't1',
        title: '  Buy milk  ',
        scheduledDate: LocalDate(2026, 12, 31),
        description: '   ',
      );

      expect(result.isSuccess, isTrue);
      final created = result.valueOrNull!;
      expect(created.title, 'Buy milk');
      expect(created.description, isNull);
      final nowMs = clock.now().toUtc().millisecondsSinceEpoch;
      expect(created.createdAtEpochMs, nowMs);
      expect(created.updatedAtEpochMs, nowMs);
      verify(() => repo.saveTask(any())).called(1);
    });
  });

  group('UpdateTask / DeleteTask / Toggles', () {
    test('UpdateTask refreshes updatedAtEpochMs', () async {
      when(() => repo.saveTask(any()))
          .thenAnswer((_) async => const Success(null));

      final existing = Task(
        id: 't1',
        title: 'Old',
        scheduledDate: LocalDate(2026, 12, 31),
        createdAtEpochMs: 100,
        updatedAtEpochMs: 100,
      );

      final useCase = UpdateTask(repository: repo, clock: clock);
      final result = await useCase(existing.copyWith(title: '  New  '));

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.title, 'New');
      expect(
        result.valueOrNull!.updatedAtEpochMs,
        clock.now().toUtc().millisecondsSinceEpoch,
      );
    });

    test('DeleteTask delegates to repository', () async {
      when(() => repo.deleteTask('t1'))
          .thenAnswer((_) async => const Success(null));

      final result = await DeleteTask(repo)('t1');
      expect(result.isSuccess, isTrue);
      verify(() => repo.deleteTask('t1')).called(1);
    });

    test('ToggleTaskCompletion passes clock timestamp', () async {
      final nowMs = clock.now().toUtc().millisecondsSinceEpoch;
      final toggled = Task(
        id: 't1',
        title: 'Read',
        scheduledDate: LocalDate(2026, 12, 31),
        status: TaskStatus.completed,
        completedAtEpochMs: nowMs,
        createdAtEpochMs: 100,
        updatedAtEpochMs: nowMs,
      );
      when(
        () => repo.toggleTaskCompletion(
          taskId: 't1',
          completed: true,
          updatedAtEpochMs: nowMs,
        ),
      ).thenAnswer((_) async => Success(toggled));

      final result = await ToggleTaskCompletion(
        repository: repo,
        clock: clock,
      )(taskId: 't1', completed: true);

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.isCompleted, isTrue);
    });

    test('ToggleChecklistItem delegates to repository', () async {
      when(
        () => repo.toggleChecklistItem(itemId: 'i1', isCompleted: true),
      ).thenAnswer((_) async => const Success(null));

      final result = await ToggleChecklistItem(repo)(
        itemId: 'i1',
        isCompleted: true,
      );
      expect(result.isSuccess, isTrue);
    });
  });
}
