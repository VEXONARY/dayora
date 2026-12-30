---
title: DAOs y Estrategia de Migraciones
tags:
  - dayora
  - drift
  - daos
  - migraciones
---

# 🔄 DAOs Transaccionales y Migraciones

## 1. Catálogo de DAOs
| DAO | Operaciones Críticas |
|---|---|
| `TasksDao` | `toggleTaskAtomic`, `reprogramTasksBatch`, `watchByDate`, `watchOverdueBefore(today)` |
| `HabitsDao` | `upsertHabitEntry` (`ON CONFLICT(habit_id, date_key) DO UPDATE`), `watchHistory(habitId)` |
| `RoutinesDao` | `applyRoutineTransaction` (inserta tareas + `exercise_entries` atómicamente), `existsRoutineForDate` |
| `ExerciseDao` | `upsertExerciseEntry`, `watchSummaryByRange` |
| `RemindersDao` | `upsertReminder`, `cancelByTarget`, `listPendingScheduledAfter(now)` |
| `StatsDao` | Agregaciones de solo lectura (`COUNT`/`SUM`) por fecha y categoría |
| `WidgetConfigDao` | CRUD por `instance_id` + `claimWidgetActionId(actionId)` |
| `BackupDao` | Exportación consistente y `replaceAllDataInTransaction(BackupPayload)` |

## 2. Política de Migraciones
- `schemaVersion` inicia en `1`.
- Cada cambio de esquema incrementa `schemaVersion` y agrega bloque incremental en `onUpgrade(Migrator m, int from, int to)`.
- Obligatorio exportar snapshot de esquema (`test/data/schemas/drift_vN.json`) y añadir test en `test/data/migrations_test.dart` validando migración sin pérdida de registros.
