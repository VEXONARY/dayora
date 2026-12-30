---
title: Widgets Nativos Android e iOS
tags:
  - dayora
  - odd
  - widgets
  - android
  - ios
---

# 📲 Integración Nativa de Widgets (Android & iOS)

## 1. Flujo Snapshot + Acciones Idempotentes

```text
Flutter + Drift ──(escribe JSON)──► Shared Storage (SharedPrefs Android / App Group iOS)
       ▲                                                │
       │ (actionId UUID + targetId)                     ▼ (lee snapshot)
HandleWidgetActionUseCase ◄────────────────── Widget Nativo (AppWidget / WidgetKit)
```

## 2. Contrato `WidgetSnapshot`
- `generatedAtEpochMs`, `dateKey` (`yyyy-MM-dd`)
- `progress`: `{ tasksCompleted, tasksTotal, habitsCompleted, habitsTotal }`
- `todayTasks`: máx. 10 elementos ordenados (`id`, `title`, `timeFormatted`, `priority`, `isCompleted`, `categoryColor`)
- `todayHabits`: hábitos del día (`id`, `name`, `isCompleted`, `progressLabel`, `streak`)
- `taskChecklists`: `{ taskId: [{ id, title, isCompleted }] }`

## 3. Especificidades de Plataforma
- **Android (`home_widget` + Kotlin `AppWidgetProvider` / Glance):**
  - Providers: `TodayTasksWidgetProvider`, `TaskChecklistWidgetProvider`, `TodayHabitsWidgetProvider`, `DailyProgressWidgetProvider`.
  - Interactividad por `PendingIntent` + isolate mínimo ejecutando `HandleWidgetActionUseCase`.
  - Overflow: muestra `+N pendientes — Tocar para abrir` enlazando a `dayora://today`.
- **iOS (`WidgetKit`):**
  - Target recomendado iOS 16.0+ (visualización) e **iOS 17.0+** para acciones interactivas con `AppIntents` (`ToggleTaskIntent`, `ToggleHabitIntent`).
  - Fallback en iOS < 17: abrir `dayora://task/<id>` o `dayora://today`.

## 4. Concurrencia e Idempotencia
1. Cada toque lleva `actionId` (UUID); `claimWidgetActionId(actionId)` en `processed_widget_actions` descarta duplicados.
2. Si la tarea fue borrada previamente en la app, retorna `NotFoundFailure` controlado y dispara `RefreshAllWidgets`.
3. En hábitos, `UNIQUE(habit_id, date_key)` impide duplicados ante doble tap rápido.
