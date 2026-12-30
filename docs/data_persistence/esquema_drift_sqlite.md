---
title: Esquema Drift / SQLite
tags:
  - dayora
  - drift
  - erd
  - sqlite
---

# 🗄️ Esquema Completo Drift / SQLite

## 1. Diagrama Entidad-Relación (ERD)

```mermaid
erDiagram
  CATEGORIES ||--o{ TASKS : categorizes
  CATEGORIES ||--o{ HABITS : categorizes
  TASKS ||--o{ CHECKLIST_ITEMS : contains
  TASKS ||--o| EXERCISE_ENTRIES : optionally_logs
  HABITS ||--o{ HABIT_ENTRIES : tracks
  ROUTINES ||--o{ ROUTINE_ITEMS : defines
  WIDGET_CONFIGS }o--o| TASKS : optionally_pins

  CATEGORIES {
    text id PK
    text name
    int color_argb
    text icon_name
  }
  TASKS {
    text id PK
    text title
    text description
    text scheduled_date
    int scheduled_minutes
    int duration_minutes
    text priority
    text category_id FK
    text status
    int completed_at
    text source_routine_id
    int sort_order
    int created_at
    int updated_at
  }
  CHECKLIST_ITEMS {
    text id PK
    text task_id FK
    text title
    int sort_order
    bool is_completed
  }
  HABITS {
    text id PK
    text name
    text frequency_type
    text frequency_payload
    text target_type
    real target_value
    text unit
    text category_id FK
    text status
    int created_at
    int updated_at
  }
  HABIT_ENTRIES {
    text id PK
    text habit_id FK
    text date_key
    real value
    bool is_completed
    int updated_at
  }
  ROUTINES {
    text id PK
    text name
    text status
    int created_at
    int updated_at
  }
  ROUTINE_ITEMS {
    text id PK
    text routine_id FK
    text title
    int sort_order
    int optional_minutes
    text default_priority
    text category_id
    bool is_exercise
    int planned_duration_minutes
    int planned_sets
    int planned_reps
  }
  EXERCISE_ENTRIES {
    text id PK
    text task_id FK
    text title
    text date_key
    int planned_duration_minutes
    int actual_duration_minutes
    int sets
    int reps
    text notes
  }
  REMINDERS {
    text id PK
    int notification_id
    text target_type
    text target_id
    int scheduled_epoch_ms
    text timezone_id
    text status
    int updated_at
  }
  WIDGET_CONFIGS {
    text instance_id PK
    text platform
    text widget_type
    text category_filter
    bool show_completed
    text theme_mode
    text target_task_id FK
    int updated_at
  }
```

## 2. Tablas, Índices y Constraints Clave

- **`categories`:** `id` (PK), `name`, `color_argb`, `icon_name`, `is_archived`.
- **`tasks`:** `id` (PK), `title`, `description?`, `scheduled_date`, `scheduled_minutes?`, `duration_minutes?`, `priority`, `category_id` (`FK ON DELETE SET NULL`), `status` (`pending | completed | discarded`), `completed_at?`, `source_routine_id?`, `sort_order`, `created_at`, `updated_at`.
  - Índices: `idx_tasks_date_status(scheduled_date, status)`, `idx_tasks_routine_date(source_routine_id, scheduled_date)`.
- **`checklist_items`:** `id` (PK), `task_id` (`FK ON DELETE CASCADE`), `title`, `sort_order`, `is_completed`.
  - Índice: `idx_checklist_task_order(task_id, sort_order)`.
- **`habits`:** `id` (PK), `name`, `frequency_type`, `frequency_payload` (JSON), `target_type`, `target_value`, `unit?`, `category_id` (`FK ON DELETE SET NULL`), `status`, `created_at`, `updated_at`.
- **`habit_entries`:** `id` (PK), `habit_id` (`FK ON DELETE CASCADE`), `date_key`, `value`, `is_completed`, `updated_at`.
  - **Constraint único obligatorio:** `UNIQUE(habit_id, date_key)`.
- **`routines` / `routine_items`:** `routine_items.routine_id` (`FK ON DELETE CASCADE`).
- **`exercise_entries`:** `task_id` (`FK ON DELETE CASCADE`), `title`, `date_key`, `planned_duration_minutes?`, `actual_duration_minutes?`, `sets?`, `reps?`, `notes?`.
- **`reminders`:** `notification_id` (`UNIQUE`), `target_type`, `target_id`, `scheduled_epoch_ms`, `timezone_id`, `status`.
  - Índice: `idx_reminders_target(target_type, target_id)`.
- **`widget_configs`:** `instance_id` (PK), `platform`, `widget_type`, `category_filter?`, `show_completed`, `theme_mode`, `target_task_id` (`FK ON DELETE SET NULL`).
- **`processed_widget_actions`:** `action_id` (PK), `processed_at` (tabla de idempotencia; purga > 7 días).
