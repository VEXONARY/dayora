import 'package:drift/drift.dart';

import 'package:dayora/core/database/tables/habits_table.dart';

@TableIndex(name: 'idx_habit_entries_date', columns: {#dateKey})
@DataClassName('HabitEntryRow')
class HabitEntries extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();

  /// Logical local date `yyyy-MM-dd`.
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();

  RealColumn get value => real().withDefault(const Constant(0.0))();
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();

  /// Epoch ms UTC.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {habitId, dateKey},
      ];
}
