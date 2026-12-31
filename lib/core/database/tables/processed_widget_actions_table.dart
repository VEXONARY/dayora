import 'package:drift/drift.dart';

/// Idempotency ledger for widget-triggered actions (prevents double toggles).
@DataClassName('ProcessedWidgetActionRow')
class ProcessedWidgetActions extends Table {
  TextColumn get actionId => text()();

  /// Epoch ms UTC when the action was accepted.
  IntColumn get processedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {actionId};
}
