import 'package:drift/drift.dart';

import 'package:dayora/core/database/tables/tasks_table.dart';

@TableIndex(name: 'idx_exercise_entries_date', columns: {#dateKey})
@DataClassName('ExerciseEntryRow')
class ExerciseEntries extends Table {
  TextColumn get id => text()();
  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 300)();

  /// Logical local date `yyyy-MM-dd`.
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();

  IntColumn get plannedDurationMinutes => integer().nullable()();
  IntColumn get actualDurationMinutes => integer().nullable()();
  IntColumn get sets => integer().nullable()();
  IntColumn get reps => integer().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
