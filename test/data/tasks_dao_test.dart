import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayora/core/database/app_database.dart';
import 'package:dayora/core/database/daos/tasks_dao.dart';

void main() {
  late AppDatabase db;
  late TasksDao dao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = TasksDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  TasksCompanion task({
    required String id,
    required String title,
    required String date,
    int? minutes,
    String status = 'pending',
    int sortOrder = 0,
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return TasksCompanion.insert(
      id: id,
      title: title,
      scheduledDate: date,
      scheduledMinutes: Value(minutes),
      status: Value(status),
      sortOrder: Value(sortOrder),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  group('TasksDao', () {
    test('watchByDate emits tasks for date ordered by time/sort/created', () async {
      await dao.upsertTask(task(id: 't2', title: 'B', date: '2026-12-31', minutes: 600, sortOrder: 1));
      await dao.upsertTask(task(id: 't1', title: 'A', date: '2026-12-31', minutes: 540, sortOrder: 0));
      await dao.upsertTask(task(id: 't3', title: 'C', date: '2026-12-31', minutes: null, sortOrder: 0));
      await dao.upsertTask(task(id: 'other', title: 'Other day', date: '2027-01-01', minutes: 100));

      final rows = await dao.watchByDate('2026-12-31').first;

      expect(rows.map((r) => r.id), ['t3', 't1', 't2']); // null minutes sorts first in SQLite ASC
      expect(rows.every((r) => r.scheduledDate == '2026-12-31'), isTrue);
    });

    test('toggleTaskCompletionAtomic marks complete then pending', () async {
      await dao.upsertTask(task(id: 't1', title: 'Task', date: '2026-12-31'));

      final completed = await dao.toggleTaskCompletionAtomic(
        taskId: 't1',
        completed: true,
        updatedAtEpochMs: 2000,
        completedAtEpochMs: 2000,
      );

      expect(completed, isNotNull);
      expect(completed!.status, 'completed');
      expect(completed.completedAt, 2000);
      expect(completed.updatedAt, 2000);

      final pending = await dao.toggleTaskCompletionAtomic(
        taskId: 't1',
        completed: false,
        updatedAtEpochMs: 3000,
      );

      expect(pending, isNotNull);
      expect(pending!.status, 'pending');
      expect(pending.completedAt, isNull);
      expect(pending.updatedAt, 3000);
    });

    test('toggleTaskCompletionAtomic returns null for missing task', () async {
      final result = await dao.toggleTaskCompletionAtomic(
        taskId: 'missing',
        completed: true,
        updatedAtEpochMs: 1000,
      );
      expect(result, isNull);
    });

    test('watchOverdueBefore returns only pending tasks before today', () async {
      await dao.upsertTask(task(id: 'old-pending', title: 'Old', date: '2026-12-30'));
      await dao.upsertTask(task(id: 'old-done', title: 'Done', date: '2026-12-29', status: 'completed'));
      await dao.upsertTask(task(id: 'today', title: 'Today', date: '2026-12-31'));
      await dao.upsertTask(task(id: 'future', title: 'Future', date: '2027-01-01'));

      final rows = await dao.watchOverdueBefore('2026-12-31').first;
      expect(rows.map((r) => r.id), ['old-pending']);
    });

    test('reprogramTasksBatch moves only pending tasks', () async {
      await dao.upsertTask(task(id: 'p1', title: 'P1', date: '2026-12-30'));
      await dao.upsertTask(task(id: 'p2', title: 'P2', date: '2026-12-30'));
      await dao.upsertTask(task(id: 'done', title: 'Done', date: '2026-12-30', status: 'completed'));

      final changed = await dao.reprogramTasksBatch(
        taskIds: ['p1', 'p2', 'done'],
        newDateKey: '2026-12-31',
        updatedAtEpochMs: 5000,
      );

      expect(changed, 2);

      final p1 = await dao.getById('p1');
      final p2 = await dao.getById('p2');
      final done = await dao.getById('done');
      expect(p1!.scheduledDate, '2026-12-31');
      expect(p2!.scheduledDate, '2026-12-31');
      expect(p1.updatedAt, 5000);
      expect(done!.scheduledDate, '2026-12-30'); // completed not moved
      expect(done.status, 'completed');
    });

    test('toggleChecklistItemAtomic updates completion flag', () async {
      await dao.upsertTask(task(id: 't1', title: 'Task', date: '2026-12-31'));
      await db.into(db.checklistItems).insert(
            ChecklistItemsCompanion.insert(
              id: 'c1',
              taskId: 't1',
              title: 'Item 1',
              sortOrder: const Value(0),
            ),
          );

      await dao.toggleChecklistItemAtomic(itemId: 'c1', isCompleted: true);
      final items = await dao.watchChecklistForTask('t1').first;
      expect(items.single.isCompleted, isTrue);

      await dao.toggleChecklistItemAtomic(itemId: 'c1', isCompleted: false);
      final items2 = await dao.watchChecklistForTask('t1').first;
      expect(items2.single.isCompleted, isFalse);
    });

    test('discardTasksBatch only discards pending overdue tasks', () async {
      await dao.upsertTask(task(id: 'p1', title: 'P1', date: '2026-12-30'));
      await dao.upsertTask(task(id: 'done', title: 'Done', date: '2026-12-30', status: 'completed'));

      final changed = await dao.discardTasksBatch(taskIds: ['p1', 'done'], updatedAtEpochMs: 9000);
      expect(changed, 1);
      expect((await dao.getById('p1'))!.status, 'discarded');
      expect((await dao.getById('done'))!.status, 'completed');
    });
  });
}
