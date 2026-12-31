import 'package:drift/drift.dart';

import 'package:dayora/core/database/tables/tasks_table.dart';

@TableIndex(
  name: 'idx_checklist_task_order',
  columns: {#taskId, #sortOrder},
)
@DataClassName('ChecklistItemRow')
class ChecklistItems extends Table {
  TextColumn get id => text()();
  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 300)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
