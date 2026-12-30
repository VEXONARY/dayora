---
title: Estructura Modular de Carpetas
tags:
  - dayora
  - arquitectura
  - carpetas
---

# 📂 Estructura Exacta del Código Fuente

```text
dayora/
├── docs/                                  # Vault Obsidian modularizado
├── scripts/
│   └── connect_obsidian.sh                # Conector symlink + hook opcional a Obsidian
├── lib/
│   ├── main.dart                          # Init timezone, Drift DB, ProviderScope, lifecycle observer
│   ├── app/
│   │   ├── app.dart                       # MaterialApp.router, tema, l10n
│   │   ├── router/
│   │   │   ├── app_router.dart            # GoRouter + StatefulShellRoute + Deep Links
│   │   │   └── app_routes.dart            # Constantes de rutas
│   │   └── di/
│   │       └── app_providers.dart         # Providers globales (DB, Clock, EventBus, Logger)
│   ├── core/
│   │   ├── domain/
│   │   │   ├── value_objects/             # LocalDate, LocalTimeOfDay, UniqueId
│   │   │   ├── result/                    # Result<T, E>, AppFailure
│   │   │   ├── clock/                     # Clock / SystemClock / FakeClock
│   │   │   └── events/                    # DomainEventBus
│   │   ├── database/
│   │   │   ├── app_database.dart          # @DriftDatabase + schemaVersion + Migrator
│   │   │   ├── tables/                    # Tablas Drift
│   │   │   └── daos/                      # DAOs por contexto
│   │   ├── theme/                         # Material 3 Light/Dark + tokens >= 48dp
│   │   ├── widgets/                       # EmptyStateView, ConfirmActionDialog, Badges
│   │   └── utils/                         # SHA-256, validators, formatters
│   └── features/
│       ├── onboarding/                    # domain/, data/, presentation/
│       ├── tasks/                         # domain/, application/, data/, presentation/
│       ├── habits/                        # domain/, application/, data/, presentation/
│       ├── routines_exercise/             # domain/, application/, data/, presentation/
│       ├── reminders/                     # domain/, application/, data/, presentation/
│       ├── stats/                         # domain/, application/, data/, presentation/
│       ├── home_widgets/                  # domain/, application/, data/, presentation/
│       └── settings_backup/               # domain/, application/, data/, presentation/
├── android/app/src/main/
│   ├── AndroidManifest.xml
│   └── kotlin/.../widgets/                # AppWidgetProviders / Glance + ActionReceiver
├── ios/
│   ├── Runner/
│   └── DayoraWidgets/                     # WidgetKit Extension (TimelineProvider + AppIntents)
└── test/
    ├── unit/                              # Dominio puro + casos de uso
    ├── data/                              # Drift in-memory + migraciones
    ├── widget/                            # Pantallas y flujos UI
    └── integration/                       # Flujos E2E + criterios §16
```
