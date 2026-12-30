---
title: Datos y Persistencia — Índice
tags:
  - dayora
  - drift
  - sqlite
  - persistencia
---

# 💾 Módulo Datos y Persistencia (`Drift + SQLite`)

La base local SQLite administrada con **Drift** es la única fuente de verdad operativa de Dayora.

## Documentos del Módulo
- [esquema_drift_sqlite.md](esquema_drift_sqlite.md) — Diagrama ERD, tablas, columnas, índices y constraints.
- [daos_y_migraciones.md](daos_y_migraciones.md) — DAOs transaccionales y estrategia de migraciones sin pérdida de datos.
- [formato_backup_json.md](formato_backup_json.md) — Esquema documentado JSON v1, validación y checksum SHA-256.

## Reglas Fundamentales
1. **Fechas lógicas:** `TEXT` ISO `yyyy-MM-dd` (`date_key`) sin desplazamiento por UTC.
2. **Horas opcionales:** `INTEGER` minutos desde medianoche (`0..1439`).
3. **Instantes de auditoría:** Epoch UTC en milisegundos (`INTEGER`).
4. **Integridad referencial:** `PRAGMA foreign_keys = ON;` activo en `beforeOpen`.
5. **Identificadores estables:** UUID v4 (`TEXT`).
