---
title: Integración con Obsidian — Dayora
tags:
  - dayora
  - obsidian
  - contexto
---

# 🔗 Conexión de Dayora con Obsidian (Memoria Continua)

Para que **nunca pierdas contexto** entre sesiones de programación, cambios de rama o conversaciones con asistentes IA, `docs/` está configurado como un **Vault modular compatible con Obsidian**.

---

## 1. Dos formas de conectarlo con Obsidian

### Opción A — Abrir `docs/` directamente como Vault (0 configuración)
1. Abre **Obsidian** → **Open folder as vault**.
2. Selecciona `/home/elpajarowtf/Documentos/VEXONARY/dayora/docs`.
3. Ya incluye `.obsidian/app.json`, `.obsidian/core-plugins.json` y `.obsidian/graph.json` con colores por módulo (`functions/`, `sdd_ddd/`, `ood_architecture/`, `data_persistence/`, `roles_security/`, `odd_quality/`, `roadmap/`).
4. Abre [_MOC_Dayora.md](../_MOC_Dayora.md) y [_Contexto_Vivo.md](../_Contexto_Vivo.md).

### Opción B — Conectar dentro de tu Vault principal de Obsidian (Symlink)
Si ya tienes un Vault personal/de trabajo (ej. `~/Obsidian/MiVault`), puedes montar `dayora/docs` dentro de ese Vault sin duplicar archivos ni romper Git:

```bash
./scripts/connect_obsidian.sh ~/Obsidian/MiVault
```

Esto crea un enlace simbólico `~/Obsidian/MiVault/Dayora -> .../dayora/docs`. Todo lo que edites en Obsidian actualiza directamente los `.md` del repositorio y viceversa.

> **Nota:** Si usas el symlink dentro de otro Vault, Obsidian leerá la configuración del Vault padre; la carpeta `.obsidian/` interna se ignora automáticamente si es subcarpeta.

---

## 2. Protocolo Anti-Pérdida de Contexto

1. **Al iniciar una sesión:**
   - Leer [_Contexto_Vivo.md](../_Contexto_Vivo.md) (muestra fase actual, próximo commit `C-XXX` y bloqueos).
   - Consultar el archivo del módulo correspondiente (ej. `functions/habits.md` o `roadmap/fase_3_habits.md`).
2. **Al tomar una decisión técnica importante:**
   - Registrar un nuevo ADR en [adr_log.md](adr_log.md) usando la plantilla [_templates/tpl_adr.md](../_templates/tpl_adr.md).
3. **Al realizar cada commit individual:**
   - Actualizar la tabla de bitácora y `next_commit` en [_Contexto_Vivo.md](../_Contexto_Vivo.md) o usar el helper descrito en [scripts_y_hooks.md](scripts_y_hooks.md).
4. **Con asistentes IA (CLI / IDE):**
   - Siempre referenciar `@docs/_Contexto_Vivo.md` y el documento del módulo activo al iniciar un nuevo chat para restaurar el 100% del contexto al instante.
