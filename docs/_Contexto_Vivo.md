---
title: Contexto Vivo — Dayora
tags:
  - dayora
  - contexto
  - estado
phase: Fase 3 — Subfase 3.1
next_commit: C-032
updated: 2026-12-31
---

# 📍 Contexto Vivo del Proyecto (Memoria Continua)

> **Regla de Oro anti-pérdida de contexto:** Antes de empezar cualquier sesión (humana o con asistente IA), lee este archivo. Al finalizar cada commit o bloque de trabajo, actualiza las secciones **Estado Actual**, **Últimos Commits** y **Siguiente Paso Exacto**.

---

## 1. Resumen Ejecutivo Instantáneo
- **Producto:** Dayora — App móvil multiplataforma (Android/iOS), **local-first**, sin backend propio.
- **Stack:** Flutter + Dart (`^3.14.4`) + Riverpod + Drift/SQLite + GoRouter + Notificaciones Locales + Widgets Nativos (`AppWidget`/`WidgetKit`) + Supabase opcional (`Auth` + `Storage` privado).
- **Fuera de alcance:** Redes sociales, pagos, IA, GPS, prescripción médica, API backend propia o sync en tiempo real.

---

## 2. Estado Actual de Implementación
- **Fase activa:** `Fase 3 — Módulo Hábitos y Rachas` (Fases 0, 1 y 2 completadas)
- **Subfase activa:** `3.1 — Dominio y Rachas`
- **Siguiente commit por ejecutar:** `C-032`
- **Estado del código base:** Fase 2 cerrada (`C-020`..`C-031`): módulo `tasks` completo (dominio puro, repositorio Drift, Riverpod providers, `TodayScreen`, `PlannerScreen`, `TaskFormSheet` con aviso de conflictos, `RescheduleSheet`, `TaskDetailScreen` con checklist editable) cableado en GoRouter. Primera versión usable de la app lista para probar.

---

## 3. Reglas Activas de Trabajo
1. **Un cambio = un commit individual:** Ver [roadmap/README.md](roadmap/README.md).
2. **Validación obligatoria antes de commitear:** `flutter analyze` + `flutter test` sobre el ámbito tocado.
3. **Aislamiento de dominio:** `features/*/domain/` no importa Flutter, Drift ni Supabase.
4. **Actualizar este archivo** al terminar cada subfase o cambio de decisión arquitectónica (registrándola también en [obsidian/adr_log.md](obsidian/adr_log.md)).

---

## 4. Bitácora Reciente de Sesiones y Commits

| Fecha | Commit / Hito | Qué se hizo | Siguiente acción |
|---|---|---|---|
| 2026-12-29 | `C-001` (modular) | Documentación modular (`sdd_ddd`, `ood_architecture`, `data_persistence`, `functions/*`, `roles_security`, `odd_quality`, `roadmap/*`, `obsidian`) + conector Obsidian confirmados en commits individuales. | Ejecutar `C-002` (`analysis_options.yaml`) y `C-003` (`pubspec.yaml`). |
| 2026-12-30 | `C-002` | `analysis_options.yaml` endurecido (const/final/avoid_print/unawaited_futures/cancel_subscriptions/use_build_context_synchronously + exclusión `**/*.g.dart`); `flutter analyze` sin issues. | Ejecutar `C-003` (dependencias core en `pubspec.yaml`). |
| 2026-12-30 | `C-003` | Dependencias core agregadas (`flutter_riverpod`/`riverpod_annotation`, `go_router`, `drift`/`sqlite3_flutter_libs`, `path_provider`/`path`, `uuid`, `shared_preferences`, `intl`) y dev_deps (`build_runner`, `drift_dev`, `riverpod_generator`, `mocktail`); `flutter analyze` en verde. Plugins nativos regenerados (linux/macos/windows). | Ejecutar `C-004` (CI GitHub Actions). |
| 2026-12-30 | `C-004` | Workflow CI agregado (`.github/workflows/ci.yml`): `flutter pub get` + `flutter analyze` + `flutter test` en Ubuntu (Flutter stable 3.50.4). YAML validado. | Ejecutar `C-005` (Result/AppFailure + test). |
| 2026-12-30 | `C-005` | `Result<T,E>` sellado + jerarquía `AppFailure` (`core/domain/result/`) con tests unitarios (`test/unit/core/result_test.dart`) en verde. | Ejecutar `C-006` (LocalDate/LocalTimeOfDay/Clock). |
| 2026-12-30 | `C-006` | `LocalDate` (ISO `yyyy-MM-dd`), `LocalTimeOfDay` (minutos 0..1439) y `Clock`/`SystemClock`/`FakeClock` (`core/domain/`) con tests unitarios. | Ejecutar `C-007` (DomainEventBus). |
| 2026-12-30 | `C-007` | `DomainEventBus` in-memory broadcast + `DomainEvent`/`DayChanged` (`core/domain/events/`) con tests unitarios; `flutter analyze` + `flutter test test/unit/core/` en verde. | Ejecutar `C-008` (tema Material 3 + widgets compartidos). |
| 2026-12-30 | `C-008` | Tema Material 3 light/dark (`core/theme/app_theme.dart`, `app_spacing.dart`) y widgets compartidos (`EmptyStateView`, `ConfirmActionDialog`); `flutter analyze` en verde. | Ejecutar `C-009` (GoRouter shell + Riverpod bootstrap). |
| 2026-12-30 | `C-009` | Shell GoRouter (`StatefulShellRoute` 5 tabs) + rutas base (`AppRoutes`), bootstrap Riverpod (`ProviderScope`/`DayoraApp`/`app_providers` con `Clock` y `DomainEventBus`), `main.dart` migrado; test de shell en `test/widget/app_shell_test.dart`. `flutter analyze` + `flutter test` en verde. | Iniciar Fase 1: `C-010` (tablas Drift categorías/tareas/checklist). |
| 2026-12-31 | `C-010` | Tablas Drift `categories`, `tasks`, `checklist_items` con FKs e índices (`idx_tasks_date_status`, `idx_tasks_routine_date`, `idx_checklist_task_order`). | Ejecutar `C-011` (habits/habit_entries). |
| 2026-12-31 | `C-011` | Tablas Drift `habits` y `habit_entries` con `UNIQUE(habit_id,date_key)` e índice por fecha. | Ejecutar `C-012` (routines/routine_items/exercise_entries). |
| 2026-12-31 | `C-012` | Tablas Drift `routines`, `routine_items`, `exercise_entries` (FKs cascade, índice por fecha). | Ejecutar `C-013` (reminders/widget_configs/processed_widget_actions). |
| 2026-12-31 | `C-013` | Tablas Drift `reminders` (notification_id unique, índice target), `widget_configs` (PK instance_id, FK opcional a task) y `processed_widget_actions` (ledger de idempotencia). | Ejecutar `C-014` (AppDatabase v1). |
| 2026-12-31 | `C-014` | `AppDatabase` (Drift) schema v1 con `PRAGMA foreign_keys=ON` y generación `app_database.g.dart` (`dart run build_runner build`). | Ejecutar `C-015` (TasksDao + test). |
| 2026-12-31 | `C-015` | `TasksDao` (watch por fecha/vencidas, toggle atómico tarea/checklist, reprogramación/descartar lote pendiente) + `test/data/tasks_dao_test.dart` en verde. | Ejecutar `C-016` (HabitsDao). |
| 2026-12-31 | `C-016` | `HabitsDao` (upsert diario único por `(habit_id, date_key)`, historial y activos) + `test/data/habits_dao_test.dart` en verde. | Ejecutar `C-017` (RoutinesDao y ExerciseDao). |
| 2026-12-31 | `C-017` | `RoutinesDao` (`applyRoutineTransaction`, `existsRoutineForDate`, items ordenados) y `ExerciseDao` (`upsertExerciseEntry`, `watchSummaryByRange`) + `test/data/routines_dao_test.dart` en verde. | Ejecutar `C-018` (DAOs restantes). |
| 2026-12-31 | `C-018` | `RemindersDao`, `StatsDao` (métricas separadas), `WidgetConfigDao` (CRUD + idempotencia con `SELECT changes()`) y `BackupDao` (exportación/reemplazo transaccional con rollback) + `test/data/backup_dao_test.dart` en verde (`test/data/` 21/21). | Ejecutar `C-019` (export schema y test migración). |
| 2026-12-31 | `C-019` | Snapshot `test/data/schemas/drift_v1.json` exportado con `drift_dev schema dump` + `test/data/migrations_test.dart` en verde. **Fase 1 completada.** | Iniciar Fase 2: `C-020`. |
| 2026-12-31 | `C-020` | Entidades puras `Task`, `ChecklistItem`, `Category` e interfaz `TaskRepository` (`features/tasks/domain/`). | Ejecutar `C-021`. |
| 2026-12-31 | `C-021` | `TimeConflictDetector` + `test/unit/tasks/time_conflict_detector_test.dart` (5/5 en verde). | Ejecutar `C-022`. |
| 2026-12-31 | `C-022` | `task_mappers.dart` y `TaskRepositoryDrift` (`features/tasks/data/`); `test/data/` 23/23 en verde. | Ejecutar `C-023`. |
| 2026-12-31 | `C-023` | Casos de uso `CreateTask`, `UpdateTask`, `DeleteTask`, `ToggleTaskCompletion`, `ToggleChecklistItem` + `test/unit/tasks/task_use_cases_test.dart`. | Ejecutar `C-024`. |
| 2026-12-31 | `C-024` | `WatchOverdueTasks`, `RescheduleOverdueTasks`, `DiscardOverdueTasks` + `test/unit/tasks/overdue_use_cases_test.dart` (`test/unit/tasks/` 17/17). **Subfase 2.1 completada.** | Ejecutar `C-025` (Riverpod controllers y UI Hoy/Planificar). |
| 2027-01-01 | `C-025`..`C-030` | Providers Riverpod 3 (`appDatabaseProvider`, `tasks_providers`), `TaskTile`, `TodayScreen`, `OverdueTasksSection`/`RescheduleSheet`, `TaskFormSheet` (warning no bloqueante), `ChecklistEditor`/`TaskDetailScreen`, `PlannerScreen` (scrollable `ListView`) y rutas cableadas en `app_router.dart`. | Ejecutar `C-031` (widget tests). |
| 2027-01-01 | `C-031` | `FakeTaskRepository` puro Dart en memoria + `today_screen_test.dart`, `planner_screen_test.dart` y `app_shell_test.dart` actualizados (`test/widget/` 5/5 en 1s). **Fase 2 completada.** | Iniciar Fase 3: `C-032` (hábitos y rachas). |

---

## 5. Bloqueos / Notas de Entorno Abiertas
- Entorno principal de desarrollo: Fedora Linux (Android SDK/Emulador; iOS requiere compilación/pruebas finales en macOS + Xcode).
- Verificar `flutter --version` y `flutter doctor` antes de iniciar `C-003`.
