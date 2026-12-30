---
title: Función — Tasks, Hoy y Planificar
tags:
  - dayora
  - functions
  - tasks
rf_ids:
  - RF-01
  - RF-02
  - RF-03
  - RF-04
  - RF-15
---

# ✅ Módulo `tasks` (Hoy, Planificar, Checklists y Vencidas)

- **Carpeta de código:** `lib/features/tasks/`
- **Casos de uso:**
  - `CreateTask`, `UpdateTask`, `DeleteTask`, `WatchTasksByDate`
  - `ToggleTaskCompletion`, `ToggleChecklistItem`
  - `WatchOverdueTasks`, `RescheduleOverdueTasks`, `DiscardOverdueTasks`
  - `DetectTimeConflicts` (`TimeConflictDetector`)
- **Pantallas:**
  - `TodayScreen` (`/today`): Muestra fecha, tarjetas separadas de progreso (tareas vs hábitos), sección aparte **"Pendientes de días anteriores"**, lista con hora ordenada cronológicamente, lista sin hora ordenada por prioridad y estado vacío con CTA.
  - `PlannerScreen` (`/planner`): Calendario mensual/semanal, botón rápido **Mañana**, acceso a **Aplicar rutina** y vista previa de conflictos horarios.
  - `TaskFormSheet` / `TaskDetailScreen` (`/tasks/:taskId`): Gestión de título, fecha, hora opcional, duración, prioridad, categoría, checklist ordenable y recordatorio.
- **Reglas clave:**
  - Desmarcar una tarea limpia `completedAt` sin duplicar fila.
  - Conflictos horarios generan advertencia (`TimeOverlapWarning`) no bloqueante.
  - Las tareas vencidas nunca se mueven automáticamente; las completadas jamás se trasladan.
