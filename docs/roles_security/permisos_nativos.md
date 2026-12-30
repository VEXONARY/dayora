---
title: Permisos Nativos Android e iOS
tags:
  - dayora
  - permisos
  - android
  - ios
---

# 📱 Permisos Nativos y Degradación Elegante

| Permiso | Plataforma | Solicitud Contextual | Fallback si se Deniega |
|---|---|---|---|
| `POST_NOTIFICATIONS` | Android 13+ | Al activar el primer recordatorio. | Guarda la actividad; estado `permission_denied` y acceso directo a Ajustes del SO. |
| `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` | Android 12+ / 14+ | Solo si se habilita puntualidad estricta y aplica. | Fallback a alarma inexacta informando posible demora por ahorro de batería. |
| `RECEIVE_BOOT_COMPLETED` | Android | Automático de manifiesto. | Restaura alarmas activas tras reiniciar el teléfono. |
| `UNUserNotificationCenter` | iOS | Al activar el primer recordatorio. | La app funciona normal sin notificaciones. |
| `App Groups` (`group.com.dayora.shared`) | iOS | Configurado en entitlements (`Runner` + `DayoraWidgets`). | Comparte `WidgetSnapshot` y cola de acciones entre app y WidgetKit. |
