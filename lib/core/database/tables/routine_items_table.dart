import 'package:drift/drift.dart';

import 'package:dayora/core/database/tables/routines_table.dart';

@TableIndex(
  name: 'idx_routine_items_order',
  columns: {#routineId, #sortOrder},
)
@DataClassName('RoutineItemRow')
class RoutineItems extends Table {
  TextColumn get id => text()();
  TextColumn get routineId =>
      text().references(Routines, #id, onDelete: KeyAction.cascade)();

  TextColumn get title => text().withLength(min: 1, max: 300)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Optional suggested time as minutes since midnight (0..1439).
  IntColumn get optionalMinutes => integer().nullable()();

  /// low | medium | high
  TextColumn get defaultPriority =>
      text().withDefault(const Constant('medium'))();

  /// Optional category reference (text to avoid hard FK on template copy).
  TextColumn get categoryId => text().nullable()();

  BoolColumn get isExercise => boolean().withDefault(const Constant(false))();
  IntColumn get plannedDurationMinutes => integer().nullable()();
  IntColumn get plannedSets => integer().nullable()();
  IntColumn get plannedReps => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
