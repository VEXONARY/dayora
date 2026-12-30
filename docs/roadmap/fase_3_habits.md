---
title: Fase 3 — Módulo Habits
tags:
  - dayora
  - roadmap
  - fase-3
  - habits
---

# 🔁 Fase 3 — Módulo `habits` (Hábitos Recurrentes, Rachas e Historial)

## Subfase 3.1 — Dominio y Motor de Rachas
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-032** | `feat(habits): add Habit, HabitEntry, HabitFrequency and repository interface` | Crear `lib/features/habits/domain/`. | `flutter analyze` |
| **C-033** | `feat(habits): implement StreakCalculator domain service` | Crear `streak_calculator.dart` + `test/unit/habits/streak_calculator_test.dart`. | `flutter test test/unit/habits/streak_calculator_test.dart` |
| **C-034** | `feat(habits): implement HabitRepositoryDrift and mappers` | Crear `habit_mappers.dart`, `habit_repository_drift.dart`. | `flutter analyze` |
| **C-035** | `feat(habits): implement habit CRUD, RecordHabitEntry and CorrectHabitHistory use cases` | Crear casos de uso + `test/unit/habits/habit_use_cases_test.dart`. | `flutter test test/unit/habits/` |

## Subfase 3.2 — Presentación de Hábitos
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-036** | `feat(habits): add Riverpod providers and HabitsScreen` | Crear `habits_providers.dart`, `habits_screen.dart`, `habit_card.dart`. | `flutter analyze` |
| **C-037** | `feat(habits): build HabitFormSheet with frequency and target configuration` | Crear `habit_form_sheet.dart`. | `flutter analyze` |
| **C-038** | `feat(habits): build HabitDetailScreen with editable history calendar` | Crear `habit_detail_screen.dart`. | `flutter analyze` |
| **C-039** | `test(habits): add widget tests for habit creation, logging and history correction` | Crear `test/widget/habits/habits_screen_test.dart`. | `flutter test test/widget/habits/` |
