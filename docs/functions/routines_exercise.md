---
title: Función — Rutinas y Ejercicio
tags:
  - dayora
  - functions
  - routines
  - exercise
rf_ids:
  - RF-07
  - RF-08
---

# 🏋️ Módulo `routines_exercise` (Plantillas y Ejercicio)

- **Carpeta de código:** `lib/features/routines_exercise/`
- **Casos de uso:** `CreateRoutine`, `UpdateRoutine`, `ArchiveRoutine`, `ApplyRoutineToDate`, `LogExerciseEntry`.
- **Pantallas:**
  - `RoutinesScreen` (`/routines`), `RoutineEditorScreen`, `ApplyRoutineModal`, `ExerciseLogSheet`.
- **Reglas clave:**
  - Aplicar una rutina crea `Task` independientes (y `ExerciseEntry` iniciales si el ítem es de ejercicio) en una sola transacción SQLite.
  - Editar o archivar una plantilla nunca altera tareas generadas en fechas previas.
  - **Anti-duplicación accidental (RF-07):** Antes de aplicar, verifica si `sourceRoutineId == routine.id && scheduledDate == targetDate`; si ya existe, solicita confirmación explícita.
  - **Ejercicio:** Permite registrar nombre, duración prevista/real, series y repeticiones opcionales. Muestra aviso claro de que no sustituye orientación médica ni prescribe entrenamientos.
