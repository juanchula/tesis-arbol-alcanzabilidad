#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NET_NAME="net_1"
OUT_DIR="$ROOT_DIR/benchmark_results/$(date +%Y%m%d_%H%M%S)"
RUN_TESTS=true
TINA_FAILURE=0

show_help() {
  cat <<'HELP'
Uso: scripts/run_reproducible.sh [--net NAME] [--output DIR] [--skip-tests]

Ejecuta tests y baseline de V2 sobre data/nets/NAME.json.
Si src/tina existe, también ejecuta TINA sobre data/nets/NAME.pnml.
HELP
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --net) NET_NAME="$2"; shift 2 ;;
    --output) OUT_DIR="$2"; shift 2 ;;
    --skip-tests) RUN_TESTS=false; shift ;;
    -h|--help) show_help; exit 0 ;;
    *) echo "Argumento desconocido: $1" >&2; show_help; exit 2 ;;
  esac
done

mkdir -p "$OUT_DIR"
JSON_NET="$ROOT_DIR/data/nets/${NET_NAME}.json"
PNML_NET="$ROOT_DIR/data/nets/${NET_NAME}.pnml"
DOT_OUT="$OUT_DIR/our_graph_${NET_NAME}.dot"
SUMMARY="$OUT_DIR/summary.md"

[[ -f "$JSON_NET" ]] || { echo "No existe $JSON_NET" >&2; exit 1; }
command -v poetry >/dev/null || { echo "poetry no encontrado" >&2; exit 1; }

(cd "$ROOT_DIR" && poetry install --no-root --no-interaction) > "$OUT_DIR/poetry_install.log" 2>&1 || {
  echo "poetry install falló; revisar $OUT_DIR/poetry_install.log" >&2
  exit 1
}

{
  echo "# V2 reproducible run"
  echo
  echo "- Fecha: $(date '+%Y-%m-%dT%H:%M:%S%z')"
  echo "- Red JSON: $JSON_NET"
  echo "- Salida: $OUT_DIR"
} > "$SUMMARY"

if [[ "$RUN_TESTS" == true ]]; then
  (cd "$ROOT_DIR" && poetry run pytest -q) > "$OUT_DIR/pytest.log" 2>&1
  echo "- Tests: OK" >> "$SUMMARY"
else
  echo "- Tests: omitidos" >> "$SUMMARY"
fi

START_NS=$(python3 - <<'PY'
import time; print(time.time_ns())
PY
)
(cd "$ROOT_DIR" && poetry run python src/baseline/baseline.py "$JSON_NET" "$DOT_OUT") > "$OUT_DIR/baseline.log" 2>&1
END_NS=$(python3 - <<'PY'
import time; print(time.time_ns())
PY
)
ELAPSED_MS=$(( (END_NS - START_NS) / 1000000 ))
NODES=$(cd "$ROOT_DIR" && poetry run python scripts/count_dot_nodes.py "$DOT_OUT")

{
  echo "- Baseline_ms: $ELAPSED_MS"
  echo "- Nodos_DOT: $NODES"
  echo "- DOT: $DOT_OUT"
} >> "$SUMMARY"

if [[ -x "$ROOT_DIR/src/tina" && -f "$PNML_NET" ]]; then
  if "$ROOT_DIR/src/tina" "$PNML_NET" > "$OUT_DIR/tina_${NET_NAME}.txt" 2>&1; then
    echo "- TINA_estado: exit 0 (salida no comparada automáticamente)" >> "$SUMMARY"
  else
    status=$?
    echo "- TINA_estado: error (exit $status; salida no comparable)" >> "$SUMMARY"
    TINA_FAILURE=1
  fi
  echo "- TINA_log: $OUT_DIR/tina_${NET_NAME}.txt" >> "$SUMMARY"
else
  echo "- TINA: no ejecutado (falta src/tina ejecutable o PNML)" >> "$SUMMARY"
fi

cat "$SUMMARY"
exit "$TINA_FAILURE"
