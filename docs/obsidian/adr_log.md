---
title: Registro de Decisiones de Arquitectura (ADRs)
tags:
  - dayora
  - adr
  - arquitectura
---

# 🏛️ Architecture Decision Records (ADRs)

Registro histórico de decisiones clave para que cualquier colaborador o sesión futura entienda **por qué** el sistema está diseñado así.

---

## ADR-001: Arquitectura Local-First con Flutter + Drift/SQLite y Supabase Opcional
- **Estado:** `accepted` (2026-12-29)
- **Contexto:** Dayora debe operar sin internet ni cuenta obligatoria, con lógica de negocio en el dispositivo y sin servidor propio.
- **Decisión:** Usar Flutter/Dart + Drift/SQLite como única fuente de verdad operativa; Supabase limitado exclusivamente a Auth y Storage privado opcional.
- **Consecuencias:** Cero dependencia de red en flujos diarios; sincronización automática en tiempo real queda fuera de alcance (se maneja backup/restauración manual versionada).

## ADR-002: Fechas Lógicas como `LocalDate` (`yyyy-MM-dd`) en SQLite
- **Estado:** `accepted` (2026-12-29)
- **Contexto:** Guardar fechas de tareas/hábitos como timestamps UTC provoca desplazamientos de día al cambiar de zona horaria o en horario de verano (DST).
- **Decisión:** Persistir fechas calendario como `TEXT` ISO (`yyyy-MM-dd`) y horas opcionales como minutos desde medianoche (`0..1439`), reservando epoch UTC solo para `created_at`/`updated_at`/`completed_at`.

## ADR-003: Progreso Diario Separado para Tareas y Hábitos
- **Estado:** `accepted` (2026-12-29)
- **Contexto:** Mezclar tareas y hábitos en un único porcentaje distorsiona la constancia y genera doble conteo.
- **Decisión:** `DailyProgress` calcula y expone `TaskProgress` y `HabitProgress` de manera independiente.

## ADR-004: Widgets Nativos por Snapshot JSON + Cola de Acciones Idempotentes
- **Estado:** `accepted` (2026-12-29)
- **Contexto:** Android AppWidgets y iOS WidgetKit corren fuera del motor principal de UI de Flutter y tienen restricciones estrictas de memoria y concurrencia.
- **Decisión:** Flutter publica un `WidgetSnapshot` JSON tras cada mutación y procesa toques interactivos mediante `WidgetActionCommand` con `actionId` único deduplicado en `processed_widget_actions`.

## ADR-005: Un Cambio Lógico = Un Commit Atómico Individual
- **Estado:** `accepted` (2026-12-29)
- **Contexto:** Mantener trazabilidad precisa, facilidad de rollback y revisión limpia durante toda la construcción.
- **Decisión:** Cada unidad de cambio (`C-001`..`C-082`) en `roadmap/` se implementa, verifica (`flutter analyze` + `flutter test`) y commitea individualmente con Conventional Commits.
