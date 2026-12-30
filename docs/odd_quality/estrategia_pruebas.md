---
title: Estrategia de Pruebas
tags:
  - dayora
  - qa
  - testing
---

# 🧪 Pirámide de Pruebas y Criterios de Calidad

| Capa | Ruta | Alcance Principal |
|---|---|---|
| **1. Unit Tests** | `test/unit/` | `StreakCalculator`, `DailyProgressCalculator`, `TimeConflictDetector`, `ApplyRoutineToDate` (anti-duplicación), `BackupValidator` (checksum/corrupción), `HandleWidgetAction` (idempotencia). |
| **2. Data & Migration Tests** | `test/data/` | Drift `NativeDatabase.memory()`, `UNIQUE(habit_id, date_key)`, `ON DELETE CASCADE/SET NULL`, rollback de restore y migraciones `v1 -> vN` con `drift_dev`. |
| **3. Widget / UI Tests** | `test/widget/` | `TodayScreen`, `PlannerScreen`, `HabitsScreen`, `StatsScreen`, `WidgetsConfigScreen`, `SettingsScreen` (confirmaciones destructivas, estados vacíos, `Semantics`). |
| **4. Integration & Device Tests** | `test/integration/` | Flujos completos §16: planificar mañana → reinicio lógico → completar → stats; validación en emulador/dispositivo real para widgets, permisos denegados y `BOOT_COMPLETED`. |
| **5. Security Tests** | `test/security/` | Prueba multi-cuenta RLS: Usuario B recibe rechazo al leer/borrar backup de Usuario A en `dayora-backups`. |
