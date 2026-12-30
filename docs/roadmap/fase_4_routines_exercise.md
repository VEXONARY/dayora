---
title: Fase 4 — Módulo Routines & Exercise
tags:
  - dayora
  - roadmap
  - fase-4
  - routines
---

# 🏋️ Fase 4 — Módulo `routines_exercise` (Plantillas y Ejercicio)

## Subfase 4.1 — Dominio y Casos de Uso
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-040** | `feat(routines): add Routine, RoutineItem and ExerciseEntry domain models` | Crear `lib/features/routines_exercise/domain/`. | `flutter analyze` |
| **C-041** | `feat(routines): implement RoutineRepositoryDrift and ExerciseRepositoryDrift` | Crear `lib/features/routines_exercise/data/`. | `flutter analyze` |
| **C-042** | `feat(routines): implement ApplyRoutineToDate with anti-duplication guard` | Crear `apply_routine_to_date.dart` + `test/unit/routines/apply_routine_test.dart`. | `flutter test test/unit/routines/` |
| **C-043** | `feat(exercise): implement LogExerciseEntry use case` | Crear `log_exercise_entry.dart` + tests unitarios. | `flutter test test/unit/routines/` |

## Subfase 4.2 — Presentación de Rutinas y Ejercicio
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-044** | `feat(routines): build RoutinesScreen and RoutineEditorScreen` | Crear pantallas CRUD de plantillas con ordenación accesible. | `flutter analyze` |
| **C-045** | `feat(routines): add ApplyRoutineModal and ExerciseLogSheet` | Integrar en `PlannerScreen` y `TaskDetailScreen`. | `flutter analyze` |
| **C-046** | `test(routines): add widget tests for routine application and exercise logging` | Crear `test/widget/routines/routines_flow_test.dart`. | `flutter test test/widget/routines/` |
