import 'package:drift/drift.dart';

@TableIndex(name: 'idx_reminders_target', columns: {#targetType, #targetId})
@DataClassName('ReminderRow')
class Reminders extends Table {
  TextColumn get id => text()();

  /// OS-level notification id (must be stable per reminder).
  IntColumn get notificationId => integer().unique()();

  /// task | habit
  TextColumn get targetType => text()();
  TextColumn get targetId => text()();

  /// Scheduled instant as epoch ms UTC (computed from local time + tz).
  IntColumn get scheduledEpochMs => integer()();

  /// IANA timezone id used when scheduling (for DST-safe reschedule).
  TextColumn get timezoneId => text()();

  /// scheduled | fired | cancelled
  TextColumn get status => text().withDefault(const Constant('scheduled'))();

  /// Epoch ms UTC.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
