---
title: Formato de Backup JSON y Validación
tags:
  - dayora
  - backup
  - json
  - integridad
---

# 📦 Formato Versionado de Copias de Seguridad (RF-18, RF-19)

Archivo: `dayora_backup_v1_<yyyyMMdd_HHmmss>.json` (o `.dayora` si está cifrado en nube).

```json
{
  "metadata": {
    "formatVersion": 1,
    "dbSchemaVersion": 1,
    "appVersion": "1.0.0",
    "exportedAtUtc": "2026-12-29T21:15:00Z",
    "platform": "android",
    "checksumSha256": "<hex-sha256-del-bloque-data-canonico>",
    "counts": {
      "categories": 0,
      "tasks": 0,
      "checklistItems": 0,
      "habits": 0,
      "habitEntries": 0,
      "routines": 0,
      "routineItems": 0,
      "exerciseEntries": 0,
      "reminders": 0,
      "widgetConfigs": 0
    }
  },
  "data": {
    "categories": [],
    "tasks": [],
    "checklistItems": [],
    "habits": [],
    "habitEntries": [],
    "routines": [],
    "routineItems": [],
    "exerciseEntries": [],
    "reminders": [],
    "widgetConfigs": []
  }
}
```

## Validación Pre-Restauración (Obligatoria)
1. Parseo JSON válido con `metadata` y `data`.
2. `formatVersion <= kSupportedBackupFormatVersion` y `dbSchemaVersion <= currentSchemaVersion`.
3. Recalcular `checksumSha256` sobre `data` serializado canónicamente; rechazar si no coincide.
4. Validar integridad referencial en memoria antes de tocar SQLite.
5. Confirmación explícita del usuario.
6. Reemplazo completo dentro de `db.transaction(...)`; cualquier fallo hace `rollback` preservando el estado previo.
