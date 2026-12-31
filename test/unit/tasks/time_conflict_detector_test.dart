import 'package:flutter_test/flutter_test.dart';

import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/core/domain/value_objects/local_time_of_day.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/domain/services/time_conflict_detector.dart';

void main() {
  const detector = TimeConflictDetector();
  final today = LocalDate(2026, 12, 31);
  final tomorrow = LocalDate(2027, 1, 1);

  Task makeTask({
    required String id,
    required String title,
    LocalDate? date,
    LocalTimeOfDay? time,
    int? durationMinutes,
    TaskStatus status = TaskStatus.pending,
  }) {
    return Task(
      id: id,
      title: title,
      scheduledDate: date ?? today,
      scheduledTime: time,
      durationMinutes: durationMinutes,
      status: status,
      createdAtEpochMs: 1000,
      updatedAtEpochMs: 1000,
    );
  }

  group('TimeConflictDetector', () {
    test('returns empty list for untimed candidate', () {
      final candidate = makeTask(id: 'c', title: 'Untimed');
      final existing = [
        makeTask(
          id: 'e1',
          title: 'Meeting',
          time: LocalTimeOfDay(9, 0),
          durationMinutes: 60,
        ),
      ];

      expect(
        detector.detectConflicts(candidate: candidate, existingTasks: existing),
        isEmpty,
      );
    });

    test('detects overlapping interval on the same date', () {
      final candidate = makeTask(
        id: 'c',
        title: 'Focus',
        time: LocalTimeOfDay(9, 30),
        durationMinutes: 60,
      );
      final existing = [
        makeTask(
          id: 'e1',
          title: 'Standup',
          time: LocalTimeOfDay(9, 0),
          durationMinutes: 60,
        ),
        makeTask(
          id: 'e2',
          title: 'Tomorrow meeting',
          date: tomorrow,
          time: LocalTimeOfDay(9, 30),
          durationMinutes: 60,
        ),
      ];

      final warnings = detector.detectConflicts(
        candidate: candidate,
        existingTasks: existing,
      );

      expect(warnings.length, 1);
      expect(warnings.first.otherTaskId, 'e1');
      expect(warnings.first.overlapStartMinutes, 9 * 60 + 30);
      expect(warnings.first.overlapEndMinutes, 10 * 60);
    });

    test('does not flag back-to-back tasks as conflicts', () {
      final candidate = makeTask(
        id: 'c',
        title: 'Second',
        time: LocalTimeOfDay(10, 0),
        durationMinutes: 30,
      );
      final existing = [
        makeTask(
          id: 'e1',
          title: 'First',
          time: LocalTimeOfDay(9, 0),
          durationMinutes: 60,
        ),
      ];

      expect(
        detector.detectConflicts(candidate: candidate, existingTasks: existing),
        isEmpty,
      );
    });

    test('ignores self and discarded tasks', () {
      final candidate = makeTask(
        id: 'same',
        title: 'Self',
        time: LocalTimeOfDay(14, 0),
        durationMinutes: 30,
      );
      final existing = [
        candidate,
        makeTask(
          id: 'disc',
          title: 'Discarded',
          time: LocalTimeOfDay(14, 0),
          durationMinutes: 30,
          status: TaskStatus.discarded,
        ),
      ];

      expect(
        detector.detectConflicts(candidate: candidate, existingTasks: existing),
        isEmpty,
      );
    });

    test('uses default 30-minute duration when omitted', () {
      final candidate = makeTask(
        id: 'c',
        title: 'Call',
        time: LocalTimeOfDay(11, 15),
      );
      final existing = [
        makeTask(
          id: 'e1',
          title: 'Brief',
          time: LocalTimeOfDay(11, 0),
        ),
      ];

      final warnings = detector.detectConflicts(
        candidate: candidate,
        existingTasks: existing,
      );

      expect(warnings.length, 1);
      expect(warnings.first.overlapStartMinutes, 11 * 60 + 15);
      expect(warnings.first.overlapEndMinutes, 11 * 60 + 30);
    });
  });
}
