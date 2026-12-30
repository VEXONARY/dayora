---
title: Fase 5 — Módulo Reminders
tags:
  - dayora
  - roadmap
  - fase-5
  - reminders
---

# ⏰ Fase 5 — Módulo `reminders` (Notificaciones, Permisos y Reboot)

## Subfase 5.1 — Infraestructura Nativa y Zonas Horarias
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-047** | `chore(reminders): add flutter_local_notifications and timezone dependencies` | Actualizar `pubspec.yaml` + inicialización `tz` en `main.dart`. | `flutter pub get && flutter analyze` |
| **C-048** | `feat(reminders): configure AndroidManifest permissions and BootCompletedReceiver` | Actualizar `AndroidManifest.xml` e `Info.plist`. | `flutter analyze` |
| **C-049** | `feat(reminders): implement Reminder domain port and LocalNotificationsAdapter` | Crear `lib/features/reminders/domain/` y `data/local_notifications_adapter.dart`. | `flutter analyze` |

## Subfase 5.2 — Casos de Uso, Deep Link y UI Contextual
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-050** | `feat(reminders): implement SyncTaskReminder, CancelReminder and RescheduleOnBoot` | Crear `lib/features/reminders/application/` + `test/unit/reminders/reminder_sync_test.dart`. | `flutter test test/unit/reminders/` |
| **C-051** | `feat(reminders): wire notification tap deep link to GoRouter` | Conectar payload `dayora://task/<id>` en `app_router.dart`. | `flutter analyze` |
| **C-052** | `feat(reminders): add contextual permission prompt and ReminderPickerWidget` | Solicitud de permiso solo al activar recordatorio en UI. | `flutter analyze` |
| **C-053** | `test(reminders): add widget tests for permission denied graceful fallback` | Crear `test/widget/reminders/reminder_picker_test.dart`. | `flutter test test/widget/reminders/` |
