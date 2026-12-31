import 'package:drift/drift.dart';

import 'package:dayora/core/database/app_database.dart';

class WidgetConfigDao {
  WidgetConfigDao(this.db);

  final AppDatabase db;

  Future<WidgetConfigRow?> getByInstanceId(String instanceId) {
    return (db.select(db.widgetConfigs)
          ..where((w) => w.instanceId.equals(instanceId)))
        .getSingleOrNull();
  }

  Stream<List<WidgetConfigRow>> watchAll() {
    return (db.select(db.widgetConfigs)
          ..orderBy([(w) => OrderingTerm.asc(w.instanceId)]))
        .watch();
  }

  Future<void> upsertConfig(WidgetConfigsCompanion entry) {
    return db.into(db.widgetConfigs).insertOnConflictUpdate(entry);
  }

  Future<int> deleteByInstanceId(String instanceId) {
    return (db.delete(db.widgetConfigs)
          ..where((w) => w.instanceId.equals(instanceId)))
        .go();
  }

  /// Claims a widget action id in the idempotency ledger.
  /// Returns `true` if newly recorded, or `false` if it was already processed.
  Future<bool> claimWidgetActionId({
    required String actionId,
    required int processedAtEpochMs,
  }) {
    return db.transaction(() async {
      await db.into(db.processedWidgetActions).insert(
            ProcessedWidgetActionsCompanion.insert(
              actionId: actionId,
              processedAt: processedAtEpochMs,
            ),
            mode: InsertMode.insertOrIgnore,
          );
      final changes = await db.customSelect('SELECT changes() AS c').getSingle();
      return changes.read<int>('c') > 0;
    });
  }
}
