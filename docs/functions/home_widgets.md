---
title: Función — Widgets de Pantalla de Inicio
tags:
  - dayora
  - functions
  - home-widgets
rf_ids:
  - RF-11
  - RF-12
  - RF-13
---

# 📱 Módulo `home_widgets` (Personalización y Sincronización)

- **Carpeta de código:** `lib/features/home_widgets/`
- **Casos de uso:** `BuildWidgetSnapshot`, `RefreshAllWidgets`, `HandleWidgetAction`, `SaveWidgetConfig`, `GetWidgetConfigs`.
- **Pantalla:** `WidgetsConfigScreen` (`/widgets-config`).
- **Tipos de Widget (RF-11):**
  1. `today_tasks` — Pendientes de hoy (filtro por categoría y mostrar/ocultar completadas).
  2. `task_checklist` — Checklist de una tarea fijada.
  3. `today_habits` — Hábitos del día con marcado rápido.
  4. `daily_progress` — Resumen visual separado de tareas y hábitos.
- **Comportamiento clave:**
  - Explica al usuario cómo añadir el widget desde el selector nativo de Android o iOS (la app no puede insertarlos sin intervención del usuario).
  - Si el contenido excede el espacio del widget, muestra indicador `+N más` con enlace directo a la app.
  - Ver detalles de implementación nativa en [../odd_quality/widgets_nativos_android_ios.md](../odd_quality/widgets_nativos_android_ios.md).
