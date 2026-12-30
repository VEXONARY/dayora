---
title: Bounded Contexts — SDD & DDD
tags:
  - dayora
  - ddd
  - bounded-contexts
---

# 🧭 Contextos Delimitados (Bounded Contexts)

Dayora se divide en **3 Contextos Core** y **4 Contextos de Soporte**:

```mermaid
flowchart LR
  subgraph Core["Core Domain"]
    PLAN["1. Planning & Tasks\n(Task, ChecklistItem, Conflictos)"]
    HAB["2. Habits & Streaks\n(Habit, HabitEntry, Rachas)"]
    ROUT["3. Routines & Exercise\n(Routine, RoutineItem, ExerciseEntry)"]
  end

  subgraph Supporting["Supporting Domain"]
    REM["4. Reminders & Scheduling\n(Reminder, OS Alarm Bridge)"]
    STAT["5. Progress & Analytics\n(DailyProgress, PeriodSummary)"]
    WID["6. Home Widgets\n(WidgetConfig, Snapshot)"]
    BKP["7. Identity & Backup\n(AuthSession, BackupArchive)"]
  end

  PLAN -->|"Eventos: TaskScheduled/Updated/Deleted"| REM
  PLAN -->|"Lectura"| STAT
  HAB -->|"Lectura"| STAT
  PLAN -->|"Snapshot"| WID
  HAB -->|"Snapshot"| WID
  ROUT -->|"ApplyRoutine -> instancia Tasks/Exercise"| PLAN
  BKP -->|"Exporta / Restaura estado local"| PLAN
```

## Reglas de Frontera entre Contextos
1. **Routines → Planning:** Aplicar una rutina crea nuevas `Task` (y `ExerciseEntry` si aplica) independientes para esa fecha. Editar una plantilla jamás altera días anteriores.
2. **Planning → Reminders:** Crear, reprogramar, completar o eliminar una `Task` actualiza o cancela su `Reminder` asociado.
3. **Planning + Habits → Analytics:** El progreso de tareas y el de hábitos se calculan por separado para evitar doble conteo.
4. **Core → Home Widgets:** Mutaciones en `Task`, `ChecklistItem` o `HabitEntry` regeneran el `WidgetSnapshot` de forma asíncrona.
