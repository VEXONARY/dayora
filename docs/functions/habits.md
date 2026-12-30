---
title: Función — Hábitos y Rachas
tags:
  - dayora
  - functions
  - habits
rf_ids:
  - RF-05
  - RF-06
---

# 🔁 Módulo `habits` (Hábitos Recurrentes y Rachas)

- **Carpeta de código:** `lib/features/habits/`
- **Casos de uso:** `CreateHabit`, `UpdateHabitStatus` (active/paused/archived), `RecordHabitEntry`, `CorrectHabitHistory`, `WatchHabitsWithStreak`.
- **Servicio de dominio:** `StreakCalculator` (puro en Dart).
- **Pantallas:**
  - `HabitsScreen` (`/habits`): Filtros por estado, cumplimiento rápido del día (binario o incremento cuantitativo ej. `4/8 vasos`), racha actual y mejor racha.
  - `HabitFormSheet`: Nombre, tipo de frecuencia (`diario`, `días de semana`, `cada N días`), objetivo binario o cuantitativo con unidad y categoría.
  - `HabitDetailScreen` (`/habits/:habitId`): Historial editable por fecha para corregir registros pasados con recálculo inmediato de racha.
- **Reglas clave:**
  - `UNIQUE(habit_id, date_key)` en Drift evita duplicados diarios.
  - Días no programados y días en pausa no rompen la racha.
