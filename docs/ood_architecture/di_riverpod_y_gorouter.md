---
title: DI con Riverpod y Navegación GoRouter
tags:
  - dayora
  - riverpod
  - gorouter
  - deep-links
---

# 🔌 Riverpod DI & Navegación GoRouter

## 1. Convenciones Riverpod
- **`Provider`:** Singletons e inyección de casos de uso (`appDatabaseProvider`, `clockProvider`, `toggleTaskUseCaseProvider`).
- **`StreamProvider`:** Consultas reactivas directas sobre DAOs (`todayTasksStreamProvider(date)`, `activeHabitsStreamProvider`, `dailyProgressProvider(date)`).
- **`AsyncNotifierProvider`:** Controladores de formularios y acciones con efectos secundarios (`plannerControllerProvider`, `backupControllerProvider`).
- Los widgets de presentación **nunca** invocan directamente `AppDatabase` ni `Supabase.instance`.

## 2. Rutas GoRouter (`StatefulShellRoute`)
- `/today` — Hoy (pestaña 1)
- `/planner` — Planificar (pestaña 2)
- `/habits` — Hábitos (pestaña 3)
- `/stats` — Estadísticas (pestaña 4)
- `/settings` — Ajustes y Cuenta (pestaña 5)
- `/onboarding` — Bienvenida inicial
- `/routines` — Plantillas de rutinas y ejercicio
- `/widgets-config` — Personalización y guía de widgets
- `/tasks/:taskId` — Detalle de tarea
- `/habits/:habitId` — Detalle e historial de hábito

## 3. Esquema de Deep Links (`dayora://`)
- `dayora://today` → `/today`
- `dayora://task/<taskId>` → `/tasks/<taskId>` (si no existe, redirige a `/today` con aviso informativo)
- `dayora://habit/<habitId>` → `/habits/<habitId>`
- `dayora://planner?date=yyyy-MM-dd` → `/planner` posicionado en esa fecha
- `dayora://widgets-config?instanceId=<id>` → `/widgets-config`
