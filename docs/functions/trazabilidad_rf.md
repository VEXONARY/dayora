---
title: Trazabilidad RF-01..RF-20 y Casos Borde
tags:
  - dayora
  - functions
  - trazabilidad
  - requisitos
---

# 📋 Trazabilidad de Requisitos (`RF-01`..`RF-20`)

| ID | Requisito | Módulo (`functions/`) | Casos de Uso |
|---|---|---|---|
| **RF-01** | Crear, consultar, editar y eliminar tareas | [tasks_today_planner.md](tasks_today_planner.md) | `CreateTask`, `UpdateTask`, `DeleteTask`, `WatchTasksByDate` |
| **RF-02** | Asignar fecha, hora opcional, prioridad y categoría | [tasks_today_planner.md](tasks_today_planner.md) | `CreateTask`, `UpdateTask` |
| **RF-03** | Marcar y desmarcar tareas y checklist | [tasks_today_planner.md](tasks_today_planner.md) | `ToggleTaskCompletion`, `ToggleChecklistItem` |
| **RF-04** | Planificar fecha futura y calendario | [tasks_today_planner.md](tasks_today_planner.md) | `WatchTasksByDate`, `DetectTimeConflicts` |
| **RF-05** | Crear hábitos recurrentes y registrar cumplimiento | [habits.md](habits.md) | `CreateHabit`, `RecordHabitEntry`, `CorrectHabitHistory` |
| **RF-06** | Calcular rachas respetando frecuencia | [habits.md](habits.md) | `StreakCalculator`, `WatchHabitsWithStreak` |
| **RF-07** | Crear y aplicar rutinas sin duplicarlas | [routines_exercise.md](routines_exercise.md) | `CreateRoutine`, `ApplyRoutineToDate` |
| **RF-08** | Registrar ejercicio y datos opcionales | [routines_exercise.md](routines_exercise.md) | `LogExerciseEntry`, `UpdateExerciseLog` |
| **RF-09** | Programar, editar y cancelar recordatorios | [reminders.md](reminders.md) | `SyncTaskReminder`, `CancelReminder` |
| **RF-10** | Mostrar notificaciones y abrir actividad | [reminders.md](reminders.md) | `HandleNotificationTap` + GoRouter |
| **RF-11** | Mostrar widgets de pendientes, hábitos y progreso | [home_widgets.md](home_widgets.md) | `BuildWidgetSnapshot`, `RefreshAllWidgets` |
| **RF-12** | Completar elementos desde widgets compatibles | [home_widgets.md](home_widgets.md) | `HandleWidgetAction` (idempotente) |
| **RF-13** | Configurar filtros y apariencia por widget | [home_widgets.md](home_widgets.md) | `SaveWidgetConfig`, `GetWidgetConfigs` |
| **RF-14** | Estadísticas por periodo y categoría | [stats.md](stats.md) | `WatchDailyProgress`, `GetPeriodStats` |
| **RF-15** | Gestionar tareas vencidas y reprogramarlas | [tasks_today_planner.md](tasks_today_planner.md) | `WatchOverdueTasks`, `RescheduleOverdueTasks` |
| **RF-16** | Guardar datos localmente y operar offline | Todos | Drift/SQLite local-first |
| **RF-17** | Autenticación opcional con Supabase | [settings_backup.md](settings_backup.md) | `SignInWithEmail`, `SignOut`, `WatchAuthSession` |
| **RF-18** | Subir y recuperar copias en Supabase Storage | [settings_backup.md](settings_backup.md) | `UploadCloudBackup`, `RestoreCloudBackup` |
| **RF-19** | Exportar datos localmente en formato documentado | [settings_backup.md](settings_backup.md) | `ExportLocalBackup`, `RestoreLocalBackup` |
| **RF-20** | Configurar tema, notificaciones y preferencias | [settings_backup.md](settings_backup.md) | `UpdatePreferences`, `CompleteOnboarding` |

## Manejo Sistemático de Casos Alternativos (§15)
- **Sin internet:** 100% de funciones locales activas; nube muestra estado offline sin bloquear.
- **Permiso denegado:** Se explica la limitación y la app sigue operando sin notificaciones.
- **Tarea borrada antes de tocar widget:** Retorna `NotFoundFailure` controlado y refresca el widget.
- **Copia dañada/incompatible:** Se rechaza antes de abrir transacción SQLite; datos locales intactos.
- **Sesión caducada:** Solicita re-autenticación solo para acciones remotas.
- **Cambio de fecha:** Refresca `Hoy` y widgets al detectar cambio de `LocalDate` conservando historial.
