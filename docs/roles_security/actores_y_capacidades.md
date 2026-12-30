---
title: Actores y Roles de Ingeniería
tags:
  - dayora
  - roles
  - actores
---

# 👥 Actores del Sistema y Roles de Ingeniería

## 1. Matriz de Actores del Sistema

| Actor | Capacidades | Restricciones |
|---|---|---|
| **Usuario Invitado (Local)** | 100% de funciones locales: tareas, checklists, hábitos, rutinas, ejercicio, stats, recordatorios, widgets y backup local JSON. | Sin acceso a Supabase Storage remoto. |
| **Usuario Autenticado (Supabase)** | Todo lo del Usuario Invitado + subida, listado, restauración y borrado de sus propios backups en Supabase Storage. | Aislado por `auth.uid()` vía RLS; sin acceso a archivos ajenos ni funciones privilegiadas en cliente. |
| **Sistema OS / Widget Extension** | Leer `WidgetSnapshot`, ejecutar acciones acotadas de marcado por ID y reprogramar alarmas tras reinicio. | Sin acceso a credenciales Supabase ni borrado masivo. |

## 2. Roles de Ingeniería y Propiedad Modular
- **Arquitecto / Domain Lead:** `core/domain/`, `features/*/domain/`, `docs/sdd_ddd/`, ADRs.
- **Data & Persistence Engineer:** `core/database/`, `features/*/data/`, `test/data/`, `docs/data_persistence/`.
- **Flutter UI & Accessibility Engineer:** `features/*/presentation/`, `core/theme/`, `core/widgets/`, `test/widget/`.
- **Native Platform Engineer:** `android/`, `ios/`, `features/home_widgets/`, `features/reminders/`.
- **Security & Cloud Engineer:** `features/settings_backup/`, RLS Supabase, cifrado de backup.
- **QA & Release Engineer:** `test/`, CI/CD, verificación de criterios §16 en dispositivo/emulador.
