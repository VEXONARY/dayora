---
title: Fase 6 — Módulos Stats & Onboarding
tags:
  - dayora
  - roadmap
  - fase-6
  - stats
  - onboarding
---

# 📊 Fase 6 — Módulos `stats` y `onboarding`

## Subfase 6.1 — Estadísticas y Progreso Separado
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-054** | `feat(stats): implement DailyProgressCalculator and PeriodStats domain models` | Crear `lib/features/stats/domain/` + `test/unit/stats/daily_progress_calculator_test.dart`. | `flutter test test/unit/stats/` |
| **C-055** | `feat(stats): implement StatsQueryRepositoryDrift and WatchDailyProgress` | Crear `lib/features/stats/data/` y `application/`, integrar en `TodayScreen`. | `flutter analyze` |
| **C-056** | `feat(stats): build StatsScreen with weekly/monthly filters and empty states` | Crear `stats_screen.dart`, `progress_summary_card.dart`, `category_filter_bar.dart`. | `flutter analyze` |
| **C-057** | `test(stats): add widget tests for StatsScreen filters and empty states` | Crear `test/widget/stats/stats_screen_test.dart`. | `flutter test test/widget/stats/` |

## Subfase 6.2 — Onboarding Guest-First
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-058** | `feat(onboarding): add PreferencesRepository for onboarding and app settings` | Crear `lib/features/onboarding/data/` y `preferences_repository.dart`. | `flutter analyze` |
| **C-059** | `feat(onboarding): build WelcomeScreen with guest-first flow and optional sign-in` | Crear `welcome_screen.dart` y guardia de ruta inicial en `app_router.dart`. | `flutter analyze` |
| **C-060** | `test(onboarding): add widget test for guest onboarding completion` | Crear `test/widget/onboarding/welcome_screen_test.dart`. | `flutter test test/widget/onboarding/` |
