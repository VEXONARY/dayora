---
title: Agregados, Entidades e Invariantes — SDD & DDD
tags:
  - dayora
  - ddd
  - agregados
  - reglas-negocio
---

# 🧱 Agregados, Value Objects e Invariantes

## 1. `TaskAggregate` (`Task` + `List<ChecklistItem>`)
- **Atributos de `Task`:** `id` (UUID v4), `title` (`1..140` chars), `description?`, `scheduledDate` (`LocalDate`), `scheduledTime` (`LocalTimeOfDay?`), `durationMinutes?`, `priority` (`low | medium | high`), `categoryId?`, `status` (`pending | completed | discarded`), `completedAt` (`DateTime?`), `sourceRoutineId?`, `sortOrder`, `createdAt`, `updatedAt`.
- **Invariantes:**
  1. Al completar (`status == completed`), `completedAt` es obligatorio; al desmarcar (`pending`), `completedAt = null` sin duplicar registros.
  2. Una tarea completada conserva su fecha de cumplimiento (`completedAt`) y **no** se traslada al cambiar de día.
  3. Las tareas vencidas (`scheduledDate < today && status == pending`) requieren acción explícita del usuario (mover, mantener o descartar).
  4. `TimeConflictDetector` genera `TimeOverlapWarning` si dos tareas con hora se solapan, **sin impedir guardar**.

## 2. `Habit` y `HabitEntry`
- **`Habit`:** `id`, `name`, `frequency` (`DailyFrequency | WeeklyDaysFrequency | IntervalFrequency`), `targetType` (`binary | quantitative`), `targetValue` (`>= 1`), `unit?`, `categoryId?`, `status` (`active | paused | archived`).
- **`HabitEntry`:** `id`, `habitId`, `date` (`LocalDate`), `value` (`>= 0`), `isCompleted`, `updatedAt`.
- **Invariantes:**
  1. Clave única estricta `(habitId, date)`: nunca dos registros para el mismo hábito el mismo día.
  2. En hábitos cuantitativos, `isCompleted = value >= habit.targetValue`.
  3. **Rachas (`StreakCalculator`):** Solo cuentan días programados según `HabitFrequency` mientras el hábito estuvo activo; días no programados o en pausa **no rompen la racha**.

## 3. `Routine` y `ExerciseEntry`
- **`Routine`:** `id`, `name`, `status`, `items` (`List<RoutineItem>`).
- **`ExerciseEntry`:** `id`, `taskId?`, `title`, `date`, `plannedDurationMinutes?`, `actualDurationMinutes?`, `sets?`, `reps?`, `notes?`.
- **Invariantes:**
  1. Aplicar rutina crea instancias independientes; modificar la plantilla no afecta días pasados.
  2. Anti-duplicación accidental (RF-07): detecta si `sourceRoutineId == routine.id && scheduledDate == targetDate` antes de insertar y exige confirmación.

## 4. `Reminder`, `DailyProgress`, `WidgetConfig` y `BackupMetadata`
- **`Reminder`:** Cancelar o reprogramar en cascada cuando cambia o se borra la tarea asociada.
- **`DailyProgress`:** `TaskProgress` y `HabitProgress` calculados por separado (excluyendo tareas `discarded`).
- **`WidgetActionCommand`:** `actionId` único para ejecución idempotente desde pantalla de inicio.
- **`BackupMetadata`:** Validación de `formatVersion`, `dbSchemaVersion` y `checksumSha256` previa a reemplazo transaccional.
