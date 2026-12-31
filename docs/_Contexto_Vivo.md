---
title: Contexto Vivo — Dayora
tags:
  - dayora
  - contexto
  - estado
phase: Fase 0 — Subfase 0.1
next_commit: C-002
updated: 2026-12-29
---

# 📍 Contexto Vivo del Proyecto (Memoria Continua)

> **Regla de Oro anti-pérdida de contexto:** Antes de empezar cualquier sesión (humana o con asistente IA), lee este archivo. Al finalizar cada commit o bloque de trabajo, actualiza las secciones **Estado Actual**, **Últimos Commits** y **Siguiente Paso Exacto**.

---

## 1. Resumen Ejecutivo Instantáneo
- **Producto:** Dayora — App móvil multiplataforma (Android/iOS), **local-first**, sin backend propio.
- **Stack:** Flutter + Dart (`^3.14.4`) + Riverpod + Drift/SQLite + GoRouter + Notificaciones Locales + Widgets Nativos (`AppWidget`/`WidgetKit`) + Supabase opcional (`Auth` + `Storage` privado).
- **Fuera de alcance:** Redes sociales, pagos, IA, GPS, prescripción médica, API backend propia o sync en tiempo real.

---

## 2. Estado Actual de Implementación
- **Fase activa:** `Fase 0 — Cimientos, Entorno, Core y Arquitectura Base`
- **Subfase activa:** `0.1 — Configuración de Proyecto, Linting y Dependencias`
- **Siguiente commit por ejecutar:** `C-003` (`chore(setup): add core dependencies to pubspec`)
- **Estado del código base:** `C-002` aplicado (lint estricto en `analysis_options.yaml`, `flutter analyze` en verde). Código Flutter aún en plantilla inicial (`lib/main.dart`); faltan dependencias core de Fase 0.

---

## 3. Reglas Activas de Trabajo
1. **Un cambio = un commit individual:** Ver [roadmap/README.md](roadmap/README.md).
2. **Validación obligatoria antes de commitear:** `flutter analyze` + `flutter test` sobre el ámbito tocado.
3. **Aislamiento de dominio:** `features/*/domain/` no importa Flutter, Drift ni Supabase.
4. **Actualizar este archivo** al terminar cada subfase o cambio de decisión arquitectónica (registrándola también en [obsidian/adr_log.md](obsidian/adr_log.md)).

---

## 4. Bitácora Reciente de Sesiones y Commits

| Fecha | Commit / Hito | Qué se hizo | Siguiente acción |
|---|---|---|---|
| 2026-12-29 | `C-001` (modular) | Documentación modular (`sdd_ddd`, `ood_architecture`, `data_persistence`, `functions/*`, `roles_security`, `odd_quality`, `roadmap/*`, `obsidian`) + conector Obsidian confirmados en commits individuales. | Ejecutar `C-002` (`analysis_options.yaml`) y `C-003` (`pubspec.yaml`). |
| 2026-12-30 | `C-002` | `analysis_options.yaml` endurecido (const/final/avoid_print/unawaited_futures/cancel_subscriptions/use_build_context_synchronously + exclusión `**/*.g.dart`); `flutter analyze` sin issues. | Ejecutar `C-003` (dependencias core en `pubspec.yaml`). |

---

## 5. Bloqueos / Notas de Entorno Abiertas
- Entorno principal de desarrollo: Fedora Linux (Android SDK/Emulador; iOS requiere compilación/pruebas finales en macOS + Xcode).
- Verificar `flutter --version` y `flutter doctor` antes de iniciar `C-003`.
