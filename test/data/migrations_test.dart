import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayora/core/database/app_database.dart';

void main() {
  const expectedTables = <String>{
    'categories',
    'tasks',
    'checklist_items',
    'habits',
    'habit_entries',
    'routines',
    'routine_items',
    'exercise_entries',
    'reminders',
    'widget_configs',
    'processed_widget_actions',
  };

  const expectedIndexes = <String>{
    'idx_tasks_date_status',
    'idx_tasks_routine_date',
    'idx_checklist_task_order',
    'idx_habit_entries_date',
    'idx_routine_items_order',
    'idx_exercise_entries_date',
    'idx_reminders_target',
  };

  group('Drift schema v1 & migration harness', () {
    test('exported drift_v1.json matches current tables and indexes', () {
      final file = File('test/data/schemas/drift_v1.json');
      expect(file.existsSync(), isTrue);

      final decoded =
          jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      expect(decoded['_meta'], isA<Map<String, Object?>>());

      final entities = (decoded['entities'] as List<Object?>)
          .cast<Map<String, Object?>>();

      final tableNames = entities
          .where((e) => e['type'] == 'table')
          .map((e) => (e['data'] as Map<String, Object?>)['name']! as String)
          .toSet();
      final indexNames = entities
          .where((e) => e['type'] == 'index')
          .map((e) => (e['data'] as Map<String, Object?>)['name']! as String)
          .toSet();

      expect(tableNames, containsAll(expectedTables));
      expect(indexNames, containsAll(expectedIndexes));
    });

    test('AppDatabase v1 creates all tables with foreign_keys pragma ON',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      expect(db.schemaVersion, 1);

      final fkRow = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fkRow.read<int>('foreign_keys'), 1);

      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      final actualTables = tables.map((r) => r.read<String>('name')).toSet();

      expect(actualTables, containsAll(expectedTables));
    });
  });
}
