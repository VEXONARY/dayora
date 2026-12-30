---
title: Documentación Técnica Modular — Dayora
tags:
  - dayora
  - readme
  - arquitectura
---

# 📚 Documentación Técnica Modular — Dayora

> **Fuente funcional:** [Especificacion_Planificador_Movil.md](Especificacion_Planificador_Movil.md)  
> **Navegación Obsidian:** [_MOC_Dayora.md](_MOC_Dayora.md) · **Estado actual:** [_Contexto_Vivo.md](_Contexto_Vivo.md)

Toda la documentación de ingeniería de **Dayora** está organizada en **carpetas modulares** dentro de `docs/`, listas para consultarse tanto desde el editor como directamente como un **Vault de Obsidian**.

---

## 1. Mapa de Módulos en `docs/`

| Carpeta / Archivo | Enfoque | Qué contiene |
|---|---|---|
| [_MOC_Dayora.md](_MOC_Dayora.md) | **Índice Obsidian** | Map of Content para explorar todo el grafo del proyecto. |
| [_Contexto_Vivo.md](_Contexto_Vivo.md) | **Memoria Viva** | Fase actual, próximo commit (`C-XXX`), bitácora y bloqueos de entorno. |
| [Especificacion_Planificador_Movil.md](Especificacion_Planificador_Movil.md) | **Spec Producto** | Requisitos funcionales (`RF-01`..`RF-20`), flujos, reglas de negocio y criterios §16. |
| [sdd_ddd/README.md](sdd_ddd/README.md) | **SDD + DDD** | Bounded Contexts, Lenguaje Ubicuo, Agregados, Value Objects, Eventos de Dominio. |
| [ood_architecture/README.md](ood_architecture/README.md) | **OOD + Arquitectura** | SOLID, `Result`/`AppFailure`, árbol `lib/`, Riverpod DI, GoRouter y Deep Links. |
| [data_persistence/README.md](data_persistence/README.md) | **Datos + Drift** | Esquema SQLite/Drift, ERD, DAOs, migraciones y formato JSON de backup. |
| [functions/README.md](functions/README.md) | **Funcionalidades** | Un `.md` por módulo funcional (`tasks`, `habits`, `routines_exercise`, `reminders`, `stats`, `home_widgets`, `settings_backup`, `onboarding`) + trazabilidad `RF-01`..`RF-20`. |
| [roles_security/README.md](roles_security/README.md) | **Roles + Seguridad** | Actores, matriz de capacidades, Supabase Storage RLS, cifrado y permisos nativos. |
| [odd_quality/README.md](odd_quality/README.md) | **ODD + Calidad** | Integración nativa Android/iOS, idempotencia, DST/batería, pruebas, linting y CI. |
| [roadmap/README.md](roadmap/README.md) | **Plan + Commits** | Fases 0–8 y Subfases con 82 commits atómicos individuales (`C-001`..`C-082`). |
| [obsidian/README.md](obsidian/README.md) | **Obsidian Sync** | Conexión directa o symlink (`scripts/connect_obsidian.sh`), ADRs y plantillas. |

---

## 2. Conectar con Obsidian en 10 segundos

- **Abrir directo:** En Obsidian → *Open folder as vault* → `dayora/docs`.
- **Montar en tu Vault principal:**
  ```bash
  ./scripts/connect_obsidian.sh /ruta/a/tu/VaultPrincipal Dayora --with-hook
  ```
