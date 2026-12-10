#!/usr/bin/env bash
# Instala la configuración del kit en un proyecto OpenCode existente.
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Uso: ./setup-project.sh <directorio-del-proyecto>" >&2
  exit 2
fi

SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$1"
[ -d "$TARGET" ] || { echo "Error: no existe el directorio: $TARGET" >&2; exit 2; }
TARGET="$(cd "$TARGET" && pwd)"

if [ -e "$TARGET/.opencode" ] || [ -e "$TARGET/opencode.json" ] || [ -e "$TARGET/opencode.jsonc" ]; then
  echo "No se ha copiado nada: el proyecto ya contiene .opencode/ u opencode.json(c)." >&2
  echo "Integra manualmente los agentes/skills y combina la configuración para no sobrescribir ajustes existentes." >&2
  exit 3
fi

mkdir -p "$TARGET"
cp -R "$SOURCE_DIR/.opencode" "$TARGET/.opencode"
cp "$SOURCE_DIR/opencode.json" "$TARGET/opencode.json"
echo "Kit instalado en: $TARGET"
echo "Siguiente paso: revisa los modelos en opencode.json y en .opencode/agents/*.md."
echo "Después, desde el directorio del kit, ejecuta: ./pipeline.sh \"$TARGET\" \"Descripción de tu idea\""
