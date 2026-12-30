#!/usr/bin/env bash
set -euo pipefail

# Conecta la documentación modular de Dayora (`docs/`) con un Vault de Obsidian existente
# y opcionalmente instala un hook local post-commit para registrar contexto continuo.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOCS_DIR="$REPO_ROOT/docs"

usage() {
  cat <<EOF
Uso:
  $0 <RUTA_VAULT_OBSIDIAN> [NOMBRE_CARPETA_EN_VAULT] [--with-hook]
  $0 --with-hook

Ejemplos:
  $0 ~/Documentos/Obsidian/Principal Dayora
  $0 ~/Documentos/Obsidian/Principal Dayora --with-hook
  $0 --with-hook
EOF
}

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

VAULT_PATH=""
FOLDER_NAME="Dayora"
INSTALL_HOOK=false

for arg in "$@"; do
  case "$arg" in
    --with-hook)
      INSTALL_HOOK=true
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      if [[ -z "$VAULT_PATH" ]]; then
        VAULT_PATH="$arg"
      else
        FOLDER_NAME="$arg"
      fi
      ;;
  esac
done

if [[ -n "$VAULT_PATH" ]]; then
  if [[ ! -d "$VAULT_PATH" ]]; then
    echo "Error: No existe el directorio del Vault: $VAULT_PATH" >&2
    exit 1
  fi
  TARGET_LINK="$VAULT_PATH/$FOLDER_NAME"
  if [[ -L "$TARGET_LINK" ]]; then
    echo "Actualizando enlace existente: $TARGET_LINK -> $DOCS_DIR"
    ln -sfn "$DOCS_DIR" "$TARGET_LINK"
  elif [[ -e "$TARGET_LINK" ]]; then
    echo "Error: Ya existe un archivo/carpeta no simbólica en $TARGET_LINK" >&2
    exit 1
  else
    ln -s "$DOCS_DIR" "$TARGET_LINK"
    echo "Conectado: $TARGET_LINK -> $DOCS_DIR"
  fi
fi

if [[ "$INSTALL_HOOK" == true ]]; then
  HOOK_FILE="$REPO_ROOT/.git/hooks/post-commit"
  cat <<'HOOK' > "$HOOK_FILE"
#!/usr/bin/env bash
REPO_TOP="$(git rev-parse --show-toplevel)"
STREAM_FILE="$REPO_TOP/docs/obsidian/.commit_stream.md"
COMMIT_HASH="$(git log -1 --format=%h)"
COMMIT_DATE="$(git log -1 --format=%ci)"
COMMIT_MSG="$(git log -1 --format=%s)"

if [[ ! -f "$STREAM_FILE" ]]; then
  cat <<'HEADER' > "$STREAM_FILE"
# Stream Automático de Commits (Local)

> Generado localmente por `.git/hooks/post-commit` para consulta inmediata en Obsidian.

| Fecha | Hash | Mensaje |
|---|---|---|
HEADER
fi

printf '| %s | `%s` | %s |\n' "$COMMIT_DATE" "$COMMIT_HASH" "$COMMIT_MSG" >> "$STREAM_FILE"
HOOK
  chmod +x "$HOOK_FILE"
  echo "Hook post-commit instalado en: $HOOK_FILE"
fi
