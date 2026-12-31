import 'package:drift/drift.dart';

import 'package:dayora/core/database/tables/categories_table.dart';

@DataClassName('HabitRow')
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// daily | weekdays | weekly_days | every_n_days
  TextColumn get frequencyType => text()();

  /// JSON payload describing frequency details (e.g. weekdays list / n).
  TextColumn get frequencyPayload => text().withDefault(const Constant('{}'))();

  /// boolean | quantitative
  TextColumn get targetType => text().withDefault(const Constant('boolean'))();
  RealColumn get targetValue => real().withDefault(const Constant(1.0))();
  TextColumn get unit => text().nullable()();

  TextColumn get categoryId =>
      text().nullable().references(Categories, #id, onDelete: KeyAction.setNull)();

  /// active | paused | archived
  TextColumn get status => text().withDefault(const Constant('active'))();

  /// Epoch ms UTC.
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
