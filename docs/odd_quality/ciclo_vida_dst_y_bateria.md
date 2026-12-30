---
title: Ciclo de Vida, Zonas Horarias y Batería
tags:
  - dayora
  - odd
  - dst
  - bateria
---

# 🔋 Zonas Horarias, Reinicio y Eficiencia Energética

1. **Zonas horarias y DST:** `tz.initializeTimeZones()` + `flutter_timezone` al arranque. Los recordatorios usan `TZDateTime` local recalculado con la zona vigente del dispositivo.
2. **Cambio de día (medianoche / reanudación):** `WidgetsBindingObserver.didChangeAppLifecycleState` compara el `LocalDate` vigente con el último activo; al cambiar de día actualiza `Hoy` y `Widgets` sin mover tareas vencidas automáticamente.
3. **Reinicio del dispositivo (Android):** `BootCompletedReceiver` (`BOOT_COMPLETED` / `MY_PACKAGE_REPLACED`) consulta `RemindersDao.listPendingScheduledAfter(now)` y reprograma las alarmas pendientes.
4. **Eficiencia energética:** Prohibido *polling* o timers periódicos en background. Toda actualización es reactiva por eventos; en iOS, `TimelineProvider` solo agenda la transición de medianoche.
