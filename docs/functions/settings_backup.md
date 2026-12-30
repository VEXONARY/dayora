---
title: Función — Ajustes, Cuenta y Backup
tags:
  - dayora
  - functions
  - settings
  - backup
rf_ids:
  - RF-17
  - RF-18
  - RF-19
  - RF-20
---

# ⚙️ Módulo `settings_backup` (Ajustes, Cuenta y Copias)

- **Carpeta de código:** `lib/features/settings_backup/`
- **Casos de uso:** `UpdatePreferences`, `ExportLocalBackup`, `RestoreLocalBackup`, `SignIn`, `SignOut`, `UploadCloudBackup`, `ListCloudBackups`, `RestoreCloudBackup`, `WipeLocalData`.
- **Pantalla:** `SettingsScreen` (`/settings`).
- **Capacidades:**
  - **Preferencias locales:** Tema (Sistema/Claro/Oscuro), inicio de semana (Lunes/Domingo), preferencias de notificaciones, gestión de categorías.
  - **Backup local (RF-19):** Exportación e importación JSON validada (checksum SHA-256 + compatibilidad de versión) mediante selector de archivos del sistema.
  - **Cuenta y copia en nube opcionales (RF-17, RF-18):** Supabase Auth + Storage privado. Explica antes de subir que la copia contiene datos personales y ofrece cifrado cliente opcional. Cerrar sesión **no** borra los datos locales.
  - **Operaciones destructivas:** Restaurar copia y borrar datos locales requieren confirmación explícita (doble confirmación en borrado total).
