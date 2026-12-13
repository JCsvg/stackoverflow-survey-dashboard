#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
case ${1:-} in
  run) cat src/sql/0*.sql > entrega.sql ;;
  export)
    tmp=$(mktemp web/dados.XXXXXX)
    trap 'rm -f "$tmp"' EXIT
    psql -XAtq -v ON_ERROR_STOP=1 -f src/sql/painel.sql > "$tmp"
    python3 -c 'import json,sys; assert json.load(open(sys.argv[1]))' "$tmp"
    chmod 644 "$tmp"
    mv "$tmp" web/dados.json ;;
  *) echo "Uso: ./run.sh run | export" >&2; exit 1 ;;
esac
