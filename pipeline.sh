#!/usr/bin/env bash
# pipeline.sh — ejecuta la cadena UX/UI (orchestrator + 5 especialistas) sobre un proyecto.
#
# Una sesión por etapa: el estado son los archivos, no la conversación. Esto evita el
# deterioro de contexto que hace que el modelo emita llamadas a herramientas como texto.
#
# Uso:
#   pipeline.sh <directorio-proyecto> "<idea de producto>"
#   pipeline.sh --dry-run <directorio-proyecto> "<idea de producto>"
#
# Requisitos: opencode en PATH (o en ~/.local/bin), python3 para servir el proyecto.

set -uo pipefail

DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then DRY_RUN=1; shift; fi

PROJECT="${1:-}"; IDEA="${2:-}"
if [ -z "$PROJECT" ] || [ -z "$IDEA" ]; then
  echo "uso: $(basename "$0") [--dry-run] <directorio-proyecto> \"<idea de producto>\"" >&2
  exit 2
fi
[ -d "$PROJECT" ] || { echo "error: no existe el directorio $PROJECT" >&2; exit 2; }
PROJECT="$(cd "$PROJECT" && pwd)"

if [ ! -s "$PROJECT/opencode.json" ] || [ ! -s "$PROJECT/.opencode/agents/orchestrator.md" ]; then
  echo "error: falta la configuración del kit en el proyecto." >&2
  echo "ejecuta primero setup-project.sh <directorio-proyecto> y revisa opencode.json." >&2
  exit 2
fi

export PATH="$HOME/.local/bin:$PATH"
if [ "$DRY_RUN" -eq 0 ]; then
  command -v opencode >/dev/null 2>&1 || { echo "error: opencode no está instalado (consulta https://opencode.ai/docs/)" >&2; exit 2; }
fi

PORT="${PORT:-4199}"
[ "$PORT" = "0" ] && PORT=4199
LOGS="$PROJECT/.pipeline"
mkdir -p "$LOGS"

# Servidor estático con el cwd correcto: si no, los revisores reciben 404.
SERVER_PID=""
cleanup() { [ -n "$SERVER_PID" ] && kill "$SERVER_PID" 2>/dev/null; }
trap cleanup EXIT

if [ "$DRY_RUN" -eq 0 ]; then
  if command -v lsof >/dev/null 2>&1 && lsof -ti "tcp:$PORT" >/dev/null 2>&1; then
    echo "error: el puerto $PORT está ocupado; exporta PORT=<otro>" >&2; exit 2
  fi
  ( cd "$PROJECT" && exec python3 -m http.server "$PORT" --bind 127.0.0.1 ) >/dev/null 2>&1 &
  SERVER_PID=$!
  sleep 1
  if ! curl -s -o /dev/null -m 5 "http://127.0.0.1:$PORT/"; then
    echo "error: el servidor local no responde en el puerto $PORT" >&2; exit 1
  fi
fi

BASE="http://127.0.0.1:$PORT"

# run_stage <n> <titulo> <prompt> <archivo-esperado> [archivo-esperado-2]
run_stage() {
  local n="$1" title="$2" prompt="$3"; shift 3
  local expected=("$@")
  echo
  echo "== Etapa $n · $title =="
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "   opencode run --agent orchestrator --format json --title \"$title\" \"$prompt\""
    for f in "${expected[@]}"; do echo "   check: test -s \"$PROJECT/$f\""; done
    return 0
  fi
  ( cd "$PROJECT" && opencode run --agent orchestrator --format json --title "$title" "$prompt" ) \
    > "$LOGS/$n-$title.log" 2> "$LOGS/$n-$title.err"
  local code=$?
  [ "$code" -ne 0 ] && echo "   aviso: opencode terminó con código $code (ver $LOGS/$n-$title.err)"
  for f in "${expected[@]}"; do
    if [ -s "$PROJECT/$f" ]; then
      echo "   ok: $f"
    else
      echo "   FALLO: falta el artefacto $f — el pipeline se detiene aquí." >&2
      echo "   revisa $LOGS/$n-$title.log" >&2
      return 1
    fi
  done
}

run_stage 1 "brief" \
  "Etapa 1. Producto: $IDEA. Proyecto vacío en $PROJECT. Delega en ux-planner el brief y verifica docs/product-brief.md con read." \
  "docs/product-brief.md" || exit 1

run_stage 2 "diseno" \
  "Etapa 2. El brief está en docs/product-brief.md. Delega en ui-designer el prototipo ejecutable y su informe; verifica prototype/index.html y docs/ui-design.md." \
  "prototype/index.html" "docs/ui-design.md" || exit 1

run_stage 3 "ux-pase-1" \
  "Etapa 3. Delega en ux-reviewer el pase 1 sobre $BASE/prototype/index.html: captura real con Playwright y escribe docs/ux-review.md con hallazgos H-n, gravedad y recomendación." \
  "docs/ux-review.md" || exit 1

run_stage 4 "implementacion" \
  "Etapa 4. Delega en frontend-developer la implementación en la raíz aplicando docs/ux-review.md. Debe crear index.html, styles.css y app.js con la herramienta de edición (el prototipo no cuenta) y escribir docs/implementation.md con la tabla hallazgo -> aplicado/no aplicado -> motivo." \
  "index.html" "styles.css" "app.js" "docs/implementation.md" || exit 1

run_stage 5 "ux-pase-2" \
  "Etapa 5. Delega en ux-reviewer el pase 2 sobre $BASE/index.html: captura, clasifica cada hallazgo del pase 1 (corregido/parcial/sin corregir/no verificable) y actualiza docs/ux-review.md sin borrar el pase 1." \
  "docs/ux-review.md" || exit 1

# Ronda de corrección: solo si el pase 2 dejó algo abierto.
if [ "$DRY_RUN" -eq 0 ] && grep -qi "sin corregir" "$PROJECT/docs/ux-review.md"; then
  echo
  echo "== Etapa 6 · correccion =="
  ( cd "$PROJECT" && opencode run --agent orchestrator --format json --title "correccion" \
    "Etapa 6. El pase 2 de docs/ux-review.md deja hallazgos sin corregir. Revisa su gravedad; delega en frontend-developer la corrección de los hallazgos abiertos de gravedad Alta y Media sobre los archivos de la raíz, con evidencia ruta:línea en docs/implementation.md. Después, delega en ux-reviewer un pase 3 sobre la implementación en ejecución para verificar esos cambios y actualizar docs/ux-review.md sin borrar los pases anteriores. No declares corregido nada que no haya comprobado." ) \
    > "$LOGS/6-correccion.log" 2> "$LOGS/6-correccion.err"
fi

run_stage 7 "qa-final" \
  "Etapa 7. Delega en qa-tester la validación de $BASE/index.html según los criterios de aceptación de docs/product-brief.md. Identifica y prueba las tareas y controles reales de este producto; no presupongas funciones. Navega, captura y escribe docs/qa-report.md con veredicto APTO o NO APTO y cada comprobación con método y evidencia." \
  "docs/qa-report.md" || exit 1

if [ "$DRY_RUN" -eq 1 ]; then
  echo
  echo "== Etapa 8 · solo si QA dice NO APTO =="
  echo "   opencode run --agent orchestrator --title \"ronda-2\" \"...frontend-developer corrige los bloqueos...\""
  echo "   opencode run --agent qa-tester --title \"qa-ronda-2\" \"...revalida...\""
  exit 0
fi

if grep -qi "NO APTO" "$PROJECT/docs/qa-report.md"; then
  echo
  echo "== QA: NO APTO · ronda 2 =="
  ( cd "$PROJECT" && opencode run --agent orchestrator --format json --title "ronda-2" \
    "Etapa 8. docs/qa-report.md dice NO APTO. Delega en frontend-developer la corrección de esos bloqueos literales y después en qa-tester la revalidación; actualiza docs/qa-report.md." ) \
    > "$LOGS/8-ronda2.log" 2> "$LOGS/8-ronda2.err"
  echo "   veredicto tras la ronda 2:"
  grep -i -m1 -E "APTO" "$PROJECT/docs/qa-report.md" | sed 's/^/   /'
  exit 0
fi

echo
echo "== Listo =="
grep -i -m1 -E "APTO" "$PROJECT/docs/qa-report.md" | sed 's/^/   veredicto: /'
echo "   artefactos: docs/product-brief.md, docs/ui-design.md, docs/ux-review.md, docs/implementation.md, docs/qa-report.md"
