---
title: Fase 8 — Backup, Seguridad Supabase, Ajustes y QA Final
tags:
  - dayora
  - roadmap
  - fase-8
  - backup
  - qa
---

# 🔐 Fase 8 — Ajustes, Backup Local/Nube Supabase, Seguridad y QA Final

## Subfase 8.1 — Exportación y Restauración Local JSON (`RF-19`)
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-070** | `chore(backup): add crypto and file_picker/share_plus dependencies` | Actualizar `pubspec.yaml`. | `flutter pub get && flutter analyze` |
| **C-071** | `feat(backup): implement JsonBackupSerializer and strict BackupValidator` | Serializador v1 con SHA-256 + `test/unit/backup/backup_validator_test.dart`. | `flutter test test/unit/backup/` |
| **C-072** | `feat(backup): implement ExportLocalBackup and RestoreLocalBackup use cases` | Casos de uso + `test/data/backup_restore_roundtrip_test.dart`. | `flutter test test/data/backup_restore_roundtrip_test.dart` |

## Subfase 8.2 — Integración Opcional Supabase Auth & Storage (`RF-17`, `RF-18`)
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-073** | `chore(auth): add supabase_flutter and SQL RLS policy script` | Añadir `supabase_flutter` + `docs/roles_security/supabase_rls.sql`. | `flutter pub get && flutter analyze` |
| **C-074** | `feat(auth): implement optional SupabaseAuthAdapter without blocking offline mode` | Crear `AuthPort` y `SupabaseAuthAdapter` inicializado solo con `--dart-define` válidos. | `flutter analyze` |
| **C-075** | `feat(backup): implement optional AES client encryption and SupabaseStorageAdapter` | Crear `BackupCipher` + `SupabaseStorageAdapter` + tests unitarios. | `flutter test test/unit/backup/` |

## Subfase 8.3 — Pantalla de Ajustes y Cuenta (`RF-20`)
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-076** | `feat(settings): build SettingsScreen with theme, week start and categories` | Crear `settings_screen.dart` y `categories_manager_sheet.dart`. | `flutter analyze` |
| **C-077** | `feat(settings): add AccountSection, CloudBackupDialog and double-confirm local wipe` | Añadir UI de sesión opcional, aviso de privacidad y doble confirmación para borrado local. | `flutter analyze` |
| **C-078** | `test(settings): add widget tests for SettingsScreen and destructive confirmations` | Crear `test/widget/settings_backup/settings_screen_test.dart`. | `flutter test test/widget/settings_backup/` |

## Subfase 8.4 — Pruebas E2E, Accesibilidad y Cierre §16
| Commit | Mensaje Conventional Commit | Alcance / Archivos Exactos | Verificación Pre-Commit |
|---|---|---|---|
| **C-079** | `feat(core): add AppLifecycle day-change observer for midnight rollover` | Observer en `main.dart`/`app.dart` para actualizar `Hoy` y `Widgets` al cambiar de día. | `flutter analyze && flutter test` |
| **C-080** | `test(qa): add end-to-end integration test for planning, habits and backup` | Crear `test/integration/dayora_core_flows_test.dart`. | `flutter test test/integration/` |
| **C-081** | `fix(qa): accessibility audit for semantics, contrast and 48dp touch targets` | Ajustes de accesibilidad tras revisión completa. | `flutter analyze && flutter test` |
| **C-082** | `docs(qa): record release verification checklist for Android and iOS` | Crear `docs/odd_quality/checklist_qa_lanzamiento.md` (widgets, reboot, permisos y prueba RLS multi-cuenta). | `flutter analyze && flutter test` |
