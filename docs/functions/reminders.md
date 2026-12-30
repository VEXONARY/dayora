---
title: Función — Recordatorios y Notificaciones
tags:
  - dayora
  - functions
  - reminders
rf_ids:
  - RF-09
  - RF-10
---

# ⏰ Módulo `reminders` (Recordatorios Locales)

- **Carpeta de código:** `lib/features/reminders/`
- **Casos de uso:** `SyncTaskReminder`, `CancelReminder`, `RescheduleAllOnBoot`, `HandleNotificationTap`.
- **Adaptador:** `LocalNotificationsAdapter` (`flutter_local_notifications` + `timezone`).
- **Comportamiento:**
  - Solicita permiso solo al activar un recordatorio (nunca sin contexto).
  - Si se deniega el permiso, la actividad se guarda y muestra aviso con enlace a Ajustes del SO.
  - Actualiza o cancela automáticamente el recordatorio si la tarea cambia de hora, se completa o se elimina (usando `notificationId` int32 estable).
  - Tocar la notificación navega mediante GoRouter (`dayora://task/<id>`); si la tarea ya fue borrada, abre `/today` con mensaje informativo.
