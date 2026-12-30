---
title: Plan de Desarrollo y Protocolo de Commits
tags:
  - dayora
  - roadmap
  - git
  - commits
---

# 🚀 Plan de Desarrollo por Fases, Subfases y Commits Individuales

> **Regla Obligatoria:** **Cada cambio individual realizado en el código o documentación debe confirmarse en su propio commit atómico.** Prohibido agrupar cambios de distintas capas, módulos o propósitos en un solo commit.

## 1. Flujo Git Obligatorio por cada Ítem `C-XXX`

```bash
# 1. Implementar únicamente el alcance del ítem C-XXX
# 2. Verificar análisis estático y pruebas correspondientes
flutter analyze && flutter test <ruta_test>
# 3. Inspeccionar exactamente los archivos tocados
git status && git diff
# 4. Hacer stage selectivo y commit individual
git add <archivos_exactos>
git commit -m "<mensaje_exacto_del_plan>"
```

- **Formato:** Conventional Commits (`chore`, `build`, `docs`, `feat`, `fix`, `refactor`, `test`, `ci`) + ámbito (`setup`, `core`, `theme`, `router`, `db`, `tasks`, `habits`, `routines`, `exercise`, `reminders`, `stats`, `onboarding`, `widgets-fl`, `widgets-android`, `widgets-ios`, `backup`, `auth`, `qa`).
- **Contexto Obsidian:** Al completar cada subfase, actualizar [../_Contexto_Vivo.md](../_Contexto_Vivo.md).

---

## 2. Índice Modular de Fases

| Fase | Documento | Subfases | Commits |
|---|---|---|---|
| **Fase 0** | [fase_0_cimientos.md](fase_0_cimientos.md) | 0.1 Entorno/CI, 0.2 Core Domain, 0.3 Tema/Router | `C-001`..`C-009` |
| **Fase 1** | [fase_1_persistencia.md](fase_1_persistencia.md) | 1.1 Tablas Drift, 1.2 DAOs y Migraciones | `C-010`..`C-019` |
| **Fase 2** | [fase_2_tasks.md](fase_2_tasks.md) | 2.1 Dominio/Casos de Uso, 2.2 UI Hoy y Planificar | `C-020`..`C-031` |
| **Fase 3** | [fase_3_habits.md](fase_3_habits.md) | 3.1 Dominio/Rachas, 3.2 UI Hábitos e Historial | `C-032`..`C-039` |
| **Fase 4** | [fase_4_routines_exercise.md](fase_4_routines_exercise.md) | 4.1 Dominio/Anti-duplicados, 4.2 UI Rutinas y Ejercicio | `C-040`..`C-046` |
| **Fase 5** | [fase_5_reminders.md](fase_5_reminders.md) | 5.1 Notificaciones/Boot, 5.2 Casos de Uso y Deep Link | `C-047`..`C-053` |
| **Fase 6** | [fase_6_stats_onboarding.md](fase_6_stats_onboarding.md) | 6.1 Estadísticas Separadas, 6.2 Onboarding Guest-First | `C-054`..`C-060` |
| **Fase 7** | [fase_7_home_widgets.md](fase_7_home_widgets.md) | 7.1 Bridge Dart, 7.2 Nativo Android/iOS, 7.3 Config UI | `C-061`..`C-069` |
| **Fase 8** | [fase_8_backup_seguridad_qa.md](fase_8_backup_seguridad_qa.md) | 8.1 Backup Local, 8.2 Supabase RLS, 8.3 Ajustes, 8.4 QA §16 | `C-070`..`C-082` |
