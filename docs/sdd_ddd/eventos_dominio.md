---
title: Eventos de Dominio — SDD & DDD
tags:
  - dayora
  - ddd
  - eventos
---

# 📡 Eventos de Dominio (`DomainEventBus`)

Los casos de uso emiten eventos tras confirmar la escritura local en Drift para desacoplar recordatorios, widgets y recálculos de UI:

| Evento | Emisor | Suscriptores / Efecto |
|---|---|---|
| `TaskCreated` / `TaskUpdated` | `tasks/application` | Reprograma `Reminder` + refresca `WidgetSnapshot`. |
| `TaskCompletionToggled` | `tasks` / `home_widgets` | Cancela o restaura `Reminder` + refresca `WidgetSnapshot`. |
| `TaskDeleted` / `TasksRescheduled` | `tasks/application` | Cancela/reprograma `Reminder` + refresca `WidgetSnapshot`. |
| `HabitEntryRecorded` | `habits` / `home_widgets` | Refresca `WidgetSnapshot` y streams de racha/estadísticas. |
| `RoutineApplied` | `routines_exercise` | Refresca `WidgetSnapshot` del día destino. |
| `DayChanged` | `AppLifecycleObserver` | Recalcula `Hoy`, expone pendientes vencidas sin moverlas y actualiza widgets. |
| `BackupRestored` | `settings_backup` | Reprograma todos los `Reminder` vigentes y reconstruye todos los widgets. |
