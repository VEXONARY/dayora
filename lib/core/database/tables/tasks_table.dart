import 'package:drift/drift.dart';

import 'package:dayora/core/database/tables/categories_table.dart';

@TableIndex(
  name: 'idx_tasks_date_status',
  columns: {#scheduledDate, #status},
)
@TableIndex(
  name: 'idx_tasks_routine_date',
  columns: {#sourceRoutineId, #scheduledDate},
)
@DataClassName('TaskRow')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 300)();
  TextColumn get description => text().nullable()();

  /// Logical local date `yyyy-MM-dd`.
  TextColumn get scheduledDate => text().withLength(min: 10, max: 10)();

  /// Minutes since midnight (0..1439), null when unscheduled time.
  IntColumn get scheduledMinutes => integer().nullable()();
  IntColumn get durationMinutes => integer().nullable()();

  /// low | medium | high
  TextColumn get priority =>
      text().withDefault(const Constant('medium'))();

  TextColumn get categoryId =>
      text().nullable().references(Categories, #id, onDelete: KeyAction.setNull)();

  /// pending | completed | discarded
  TextColumn get status =>
      text().withDefault(const Constant('pending'))();

  /// Epoch ms UTC; null when not completed.
  IntColumn get completedAt => integer().nullable()();

  /// Source routine id (no FK: routine may be deleted; history kept).
  TextColumn get sourceRoutineId => text().nullable()();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Epoch ms UTC.
  IntColumn get createdAt => integer()();

  /// Epoch ms UTC.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
