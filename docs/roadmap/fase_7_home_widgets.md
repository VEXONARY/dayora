---
title: Fase 7 — Módulo Home Widgets
tags:
  - dayora
  - roadmap
  - fase-7
  - widgets
---

# 📱 Fase 7 — Módulo `home_widgets` (Flutter Bridge + Android + iOS)

## Subfase 7.1 — Snapshot y Casos de Uso Idempotentes
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-061** | `chore(widgets-fl): add home_widget dependency and domain contracts` | Actualizar `pubspec.yaml` + crear `WidgetConfig`, `WidgetSnapshot`, `WidgetActionCommand`. | `flutter pub get && flutter analyze` |
| **C-062** | `feat(widgets-fl): implement BuildWidgetSnapshot and idempotent HandleWidgetAction` | Crear `lib/features/home_widgets/application/` + `test/unit/home_widgets/widget_action_idempotency_test.dart`. | `flutter test test/unit/home_widgets/` |
| **C-063** | `feat(widgets-fl): implement HomeWidgetBridgeImpl and DomainEventBus sync listener` | Crear `lib/features/home_widgets/data/` + callback background en `main.dart`. | `flutter analyze` |

## Subfase 7.2 — Implementación Nativa Android e iOS
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-064** | `feat(widgets-android): add TodayTasks and DailyProgress AppWidgetProviders` | Crear providers Kotlin + layouts y registro en `AndroidManifest.xml`. | `flutter build apk --debug` |
| **C-065** | `feat(widgets-android): add TaskChecklist and TodayHabits widgets with interactive actions` | Añadir providers restantes + `PendingIntent` interactivo y fallback `+N más`. | `flutter build apk --debug` |
| **C-066** | `feat(widgets-ios): configure App Group and DayoraWidgets WidgetKit extension` | Crear `ios/DayoraWidgets/` (`TimelineProvider`, 4 tipos) y entitlements `App Groups`. | Revisión Swift / Xcode en macOS. |
| **C-067** | `feat(widgets-ios): add interactive AppIntents for iOS 17+ with deep link fallback` | Añadir `ToggleTaskIntent` / `ToggleHabitIntent`. | Revisión Swift / Xcode. |

## Subfase 7.3 — Pantalla de Personalización
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-068** | `feat(widgets-fl): build WidgetsConfigScreen with per-instance filters and OS guide` | Crear `widgets_config_screen.dart`, `widget_guide_sheet.dart`, `widget_preview_card.dart`. | `flutter analyze` |
| **C-069** | `test(widgets-fl): add widget tests for WidgetsConfigScreen` | Crear `test/widget/home_widgets/widgets_config_screen_test.dart`. | `flutter test test/widget/home_widgets/` |
