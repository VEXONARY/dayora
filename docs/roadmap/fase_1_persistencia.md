---
title: Fase 1 — Persistencia Drift/SQLite
tags:
  - dayora
  - roadmap
  - fase-1
  - drift
---

# 💾 Fase 1 — Capa de Persistencia Local (Drift / SQLite)

## Subfase 1.1 — Definición de Tablas e Índices
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-010** | `feat(db): define categories, tasks and checklist_items Drift tables` | Crear `categories_table.dart`, `tasks_table.dart`, `checklist_items_table.dart` con índices y FKs. | `flutter analyze` |
| **C-011** | `feat(db): define habits and habit_entries Drift tables` | Crear `habits_table.dart`, `habit_entries_table.dart` con `UNIQUE(habit_id, date_key)`. | `flutter analyze` |
| **C-012** | `feat(db): define routines, routine_items and exercise_entries tables` | Crear `routines_table.dart`, `routine_items_table.dart`, `exercise_entries_table.dart`. | `flutter analyze` |
| **C-013** | `feat(db): define reminders, widget_configs and processed_widget_actions tables` | Crear `reminders_table.dart`, `widget_configs_table.dart`, `processed_widget_actions_table.dart`. | `flutter analyze` |

## Subfase 1.2 — Base de Datos, DAOs y Pruebas de Integridad
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-014** | `feat(db): configure AppDatabase with foreign keys pragma and schema v1` | Crear `lib/core/database/app_database.dart` y generar `*.g.dart`. | `dart run build_runner build --delete-conflicting-outputs && flutter analyze` |
| **C-015** | `feat(db): implement TasksDao with atomic checklist and reschedule queries` | Crear `tasks_dao.dart` + `test/data/tasks_dao_test.dart`. | `flutter test test/data/tasks_dao_test.dart` |
| **C-016** | `feat(db): implement HabitsDao with daily upsert uniqueness` | Crear `habits_dao.dart` + `test/data/habits_dao_test.dart`. | `flutter test test/data/habits_dao_test.dart` |
| **C-017** | `feat(db): implement RoutinesDao and ExerciseDao` | Crear `routines_dao.dart`, `exercise_dao.dart` + `test/data/routines_dao_test.dart`. | `flutter test test/data/routines_dao_test.dart` |
| **C-018** | `feat(db): implement RemindersDao, StatsDao, WidgetConfigDao and BackupDao` | Crear DAOs restantes + `test/data/backup_dao_test.dart`. | `flutter test test/data/` |
| **C-019** | `test(db): add Drift schema export and migration verification harness` | Exportar `test/data/schemas/drift_v1.json` + `test/data/migrations_test.dart`. | `flutter test test/data/migrations_test.dart` |
