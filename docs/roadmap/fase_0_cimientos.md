---
title: Fase 0 — Cimientos, Entorno y Core
tags:
  - dayora
  - roadmap
  - fase-0
---

# 🧱 Fase 0 — Cimientos, Entorno, Core y Arquitectura Base

## Subfase 0.1 — Configuración de Proyecto, Linting y Dependencias
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-001** | `docs(setup): add modular documentation vault and obsidian integration` | Añadir estructura modular `docs/` (`README.md`, `_MOC_Dayora.md`, `_Contexto_Vivo.md`, módulos) y `scripts/connect_obsidian.sh`. | Revisión de enlaces markdown. |
| **C-002** | `chore(setup): enforce strict lint rules in analysis_options` | Endurecer `analysis_options.yaml` (`prefer_const_constructors`, `avoid_print`, `unawaited_futures`, exclusión `**/*.g.dart`). | `flutter analyze` |
| **C-003** | `chore(setup): add core dependencies to pubspec` | Añadir `flutter_riverpod`, `riverpod_annotation`, `go_router`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `uuid`, `shared_preferences`, `intl` y dev_deps (`build_runner`, `drift_dev`, `riverpod_generator`, `mocktail`). | `flutter pub get && flutter analyze` |
| **C-004** | `ci(setup): add github actions workflow for analyze and tests` | Crear `.github/workflows/ci.yml` ejecutando `flutter analyze` y `flutter test`. | Validación YAML. |

## Subfase 0.2 — Núcleo de Dominio Puro (`core/domain`)
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-005** | `feat(core): add Result and AppFailure sealed types` | Crear `lib/core/domain/result/result.dart`, `app_failure.dart` + `test/unit/core/result_test.dart`. | `flutter analyze && flutter test test/unit/core/result_test.dart` |
| **C-006** | `feat(core): add LocalDate, LocalTimeOfDay and Clock abstractions` | Crear `local_date.dart`, `local_time_of_day.dart`, `clock.dart` + tests unitarios. | `flutter analyze && flutter test test/unit/core/` |
| **C-007** | `feat(core): add in-memory DomainEventBus` | Crear `domain_event.dart`, `domain_event_bus.dart` + test unitario. | `flutter analyze && flutter test test/unit/core/` |

## Subfase 0.3 — Tema Material 3, Shell de Navegación y Bootstrap
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-008** | `feat(theme): configure Material 3 light/dark themes and shared widgets` | Crear `app_theme.dart`, `app_spacing.dart`, `EmptyStateView`, `ConfirmActionDialog`. | `flutter analyze` |
| **C-009** | `feat(router): setup GoRouter shell navigation and Riverpod bootstrap` | Crear `app_routes.dart`, `app_router.dart`, `app_providers.dart`, `app.dart`, actualizar `main.dart` + `test/widget/app_shell_test.dart`. | `flutter analyze && flutter test test/widget/app_shell_test.dart` |
