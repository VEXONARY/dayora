---
title: Función — Estadísticas y Progreso
tags:
  - dayora
  - functions
  - stats
rf_ids:
  - RF-14
---

# 📊 Módulo `stats` (Estadísticas y Progreso Diario)

- **Carpeta de código:** `lib/features/stats/`
- **Casos de uso:** `WatchDailyProgress`, `GetPeriodStats`.
- **Servicio de dominio:** `DailyProgressCalculator` (puro en Dart).
- **Pantalla:** `StatsScreen` (`/stats`).
- **Métricas y Reglas:**
  - Progreso separado para **Tareas** (`completadas / programadas no descartadas`) y **Hábitos** (`cumplidos / programados ese día`) para evitar dobles conteos (§8).
  - Filtros por periodo (**7 días**, **Mes**, **Rango personalizado**) y por **Categoría**.
  - Resumen adicional de sesiones/minutos de ejercicio registrados.
  - Cada gráfico declara explícitamente qué mide y su unidad, y muestra un estado vacío claro cuando no hay datos.
