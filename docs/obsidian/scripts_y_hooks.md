---
title: Scripts y Automatización de Contexto en Obsidian
tags:
  - dayora
  - obsidian
  - scripts
  - git
---

# ⚙️ Scripts y Hooks para Mantener Contexto en Obsidian

## 1. Enlazar `docs/` a un Vault externo de Obsidian
Ejecuta desde la raíz del repositorio:

```bash
./scripts/connect_obsidian.sh /ruta/a/tu/ObsidianVault
```

El script:
1. Verifica que exista la carpeta destino del Vault.
2. Crea el symlink `<ObsidianVault>/Dayora -> <repo>/docs` (con nombre personalizable como segundo argumento).
3. Opcionalmente instala un hook local `post-commit` si pasas `--with-hook` para registrar automáticamente cada commit en un archivo local de bitácora (`docs/obsidian/.commit_stream.md`, ignorado por Git para no ensuciar el working tree tras hacer commit).

## 2. Uso sin Vault externo (Vault directo)
Si no pasas ruta externa, abre directamente `<repo>/docs` desde Obsidian (**Open folder as vault**).

## 3. Regla para mantener `_Contexto_Vivo.md` limpio en Git
- `docs/obsidian/.commit_stream.md` (generado por el hook opcional) está excluido de Git mediante `.gitignore` local para evitar commits sucios automáticos.
- Al cerrar una subfase o sesión, actualiza manualmente (o pide al asistente actualizar) [../_Contexto_Vivo.md](../_Contexto_Vivo.md) como parte del cierre de la subfase.
