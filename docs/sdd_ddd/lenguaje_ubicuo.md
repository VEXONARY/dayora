---
title: Lenguaje Ubicuo — SDD & DDD
tags:
  - dayora
  - ddd
  - lenguaje-ubicuo
---

# 📖 Lenguaje Ubicuo (Ubiquitous Language)

Todos los archivos, clases, tablas SQLite, rutas y pruebas unitarias deben usar consistentemente estos nombres:

| Término en Especificación | Símbolo en Código | Significado Exacto |
|---|---|---|
| **Fecha lógica** | `LocalDate` (`yyyy-MM-dd`) | Día calendario local sin desplazamiento por zona horaria UTC. |
| **Hora opcional** | `LocalTimeOfDay` (`0..1439` min) | Hora local del día para ordenar agenda y detectar solapamientos. |
| **Tarea** | `Task` | Actividad puntual con título, fecha, prioridad, estado y hora/descripción opcionales. |
| **Elemento de Checklist** | `ChecklistItem` | Sub-ítem marcable y ordenable dentro de una `Task`. |
| **Hábito** | `Habit` | Actividad recurrente con frecuencia y objetivo diario (binario o cuantitativo). |
| **Registro de Hábito** | `HabitEntry` | Cumplimiento de un `Habit` en un `LocalDate`; único por `(habitId, date)`. |
| **Rutina** | `Routine` + `RoutineItem` | Plantilla ordenada reutilizable para instanciar actividades en una fecha. |
| **Ejercicio** | `ExerciseEntry` | Registro de actividad física con duración, series y repeticiones opcionales. |
| **Recordatorio** | `Reminder` | Notificación local vinculada a una actividad y momento específico. |
| **Widget** | `WidgetConfig` + `WidgetSnapshot` | Configuración por instancia de widget nativo y datos serializados. |
| **Copia de Seguridad** | `BackupArchive` / `BackupMetadata` | Exportación JSON versionada con checksum SHA-256. |
