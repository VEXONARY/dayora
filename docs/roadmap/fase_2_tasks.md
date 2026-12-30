---
title: Fase 2 — Módulo Tasks (Hoy y Planificar)
tags:
  - dayora
  - roadmap
  - fase-2
  - tasks
---

# ✅ Fase 2 — Módulo `tasks` (Hoy, Planificar, Checklists y Vencidas)

## Subfase 2.1 — Dominio, Repositorio y Casos de Uso
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-020** | `feat(tasks): add Task, ChecklistItem, Category entities and repository interface` | Crear `lib/features/tasks/domain/`. | `flutter analyze` |
| **C-021** | `feat(tasks): implement TimeConflictDetector domain service` | Crear `time_conflict_detector.dart` + `test/unit/tasks/time_conflict_detector_test.dart`. | `flutter test test/unit/tasks/time_conflict_detector_test.dart` |
| **C-022** | `feat(tasks): implement TaskRepositoryDrift and mappers` | Crear `task_mappers.dart`, `task_repository_drift.dart`. | `flutter analyze && flutter test test/data/` |
| **C-023** | `feat(tasks): implement CRUD and ToggleTaskCompletion use cases` | Crear `CreateTask`, `UpdateTask`, `DeleteTask`, `ToggleTaskCompletion`, `ToggleChecklistItem` + `test/unit/tasks/task_use_cases_test.dart`. | `flutter test test/unit/tasks/` |
| **C-024** | `feat(tasks): implement explicit RescheduleOverdueTasks use case` | Crear `WatchOverdueTasks`, `RescheduleOverdueTasks`, `DiscardOverdueTasks` + tests unitarios. | `flutter test test/unit/tasks/` |

## Subfase 2.2 — Presentación de `Hoy` y `Planificar`
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-025** | `feat(tasks): add Riverpod controllers for Today and Planner` | Crear `lib/features/tasks/presentation/providers/tasks_providers.dart`. | `flutter analyze` |
| **C-026** | `feat(tasks): build TodayScreen with timed/untimed separation and empty state` | Crear `today_screen.dart` y `task_tile.dart`. | `flutter analyze` |
| **C-027** | `feat(tasks): add overdue tasks banner and explicit reschedule sheet` | Crear `overdue_tasks_section.dart` y `reschedule_sheet.dart`. | `flutter analyze` |
| **C-028** | `feat(tasks): build TaskFormSheet with date, time, priority, category and conflict warning` | Crear `task_form_sheet.dart`. | `flutter analyze` |
| **C-029** | `feat(tasks): build TaskDetailScreen with editable checklist items` | Crear `task_detail_screen.dart` y `checklist_editor.dart`. | `flutter analyze` |
| **C-030** | `feat(tasks): build PlannerScreen with calendar and quick tomorrow action` | Crear `planner_screen.dart`. | `flutter analyze` |
| **C-031** | `test(tasks): add widget tests for Today and Planner flows` | Crear `test/widget/tasks/today_screen_test.dart` y `planner_screen_test.dart`. | `flutter test test/widget/tasks/` |
