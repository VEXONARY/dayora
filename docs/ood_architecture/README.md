---
title: OOD y Arquitectura Modular — Índice
tags:
  - dayora
  - ood
  - arquitectura
---

# 🏗️ Módulo OOD & Arquitectura Modular

Arquitectura **Feature-First + Clean Architecture** en Flutter/Dart con separación estricta entre dominio puro, aplicación, datos/plataforma y presentación.

## Documentos del Módulo
- [principios_ood_y_errores.md](principios_ood_y_errores.md) — SOLID, tipos sellados `Result<T, AppFailure>` y servicios puros.
- [estructura_carpetas.md](estructura_carpetas.md) — Árbol completo de `lib/`, `android/`, `ios/`, `test/` y `docs/`.
- [di_riverpod_y_gorouter.md](di_riverpod_y_gorouter.md) — Inyección de dependencias con Riverpod y navegación/deep links con GoRouter.

## Regla de Dependencias
- `presentation` → `application` + `domain`
- `application` → `domain` + `core/domain/result`
- `data` (infrastructure) → `domain` + `core/`
- `domain` → **únicamente `dart:core` y `core/domain/`** (cero imports de Flutter, Drift, Riverpod o Supabase).
