import 'package:drift/drift.dart';

import 'package:dayora/core/database/tables/tasks_table.dart';

@DataClassName('WidgetConfigRow')
class WidgetConfigs extends Table {
  /// Platform widget instance id.
  TextColumn get instanceId => text()();

  /// android | ios
  TextColumn get platform => text()();

  /// today_tasks | habits_today | day_progress | task_checklist
  TextColumn get widgetType => text()();

  TextColumn get categoryFilter => text().nullable()();
  BoolColumn get showCompleted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get themeMode =>
      text().withDefault(const Constant('system'))();

  /// Optional pinned task for task_checklist widget type.
  TextColumn get targetTaskId => text()
      .nullable()
      .references(Tasks, #id, onDelete: KeyAction.setNull)();

  /// Epoch ms UTC.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {instanceId};
}
