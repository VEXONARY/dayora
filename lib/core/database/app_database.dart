import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:dayora/core/database/tables/categories_table.dart';
import 'package:dayora/core/database/tables/checklist_items_table.dart';
import 'package:dayora/core/database/tables/exercise_entries_table.dart';
import 'package:dayora/core/database/tables/habit_entries_table.dart';
import 'package:dayora/core/database/tables/habits_table.dart';
import 'package:dayora/core/database/tables/processed_widget_actions_table.dart';
import 'package:dayora/core/database/tables/reminders_table.dart';
import 'package:dayora/core/database/tables/routine_items_table.dart';
import 'package:dayora/core/database/tables/routines_table.dart';
import 'package:dayora/core/database/tables/tasks_table.dart';
import 'package:dayora/core/database/tables/widget_configs_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    Tasks,
    ChecklistItems,
    Habits,
    HabitEntries,
    Routines,
    RoutineItems,
    ExerciseEntries,
    Reminders,
    WidgetConfigs,
    ProcessedWidgetActions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For tests (in-memory or custom executor).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        beforeOpen: (details) async {
          // Enforce FK constraints (off by default in SQLite).
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'dayora.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
