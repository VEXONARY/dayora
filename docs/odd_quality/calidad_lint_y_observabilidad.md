---
title: Linting, CI y Observabilidad Local
tags:
  - dayora
  - calidad
  - ci
  - lint
---

# ✨ Calidad Estática, CI y Observabilidad

## 1. `analysis_options.yaml` Estricto
Reglas activas desde Fase 0 (`C-002`):
- `prefer_const_constructors`, `prefer_final_locals`, `avoid_print`, `always_declare_return_types`, `unawaited_futures`, `cancel_subscriptions`, `use_build_context_synchronously`.
- Exclusión de generados `**/*.g.dart`.
- **Gate bloqueante:** `flutter analyze` debe retornar **0 errores y 0 advertencias** antes de cada commit.

## 2. CI (`.github/workflows/ci.yml`)
Ejecuta en cada push/PR: `flutter pub get`, `flutter analyze` y `flutter test`.

## 3. Observabilidad Local sin PII
- `AppLogger` interno en memoria/consola debug únicamente.
- En builds release jamás se imprimen títulos de tareas, hábitos ni notas personales; solo códigos de fallo (`StorageFailure`, `BackupChecksumMismatch`, etc.) e identificadores opacos.
