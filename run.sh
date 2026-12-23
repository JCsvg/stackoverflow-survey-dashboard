#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
case ${1:-} in
  run) cat src/sql/0*.sql > entrega.sql ;;
  export)
    # Precisa do banco carregado (mise run tudo). PSQL pode apontar para outro psql.
    psql=${PSQL:-psql}
    $psql -Xq -v ON_ERROR_STOP=1 < src/sql/painel.sql
    $psql -XAtq -v ON_ERROR_STOP=1 -c "SELECT json_build_array(ano, pais, modalidade, experiencia, salario_usd, areas, linguagens, bancos) FROM painel.resposta ORDER BY ano, response_id" \
      | node scripts/gerar.mjs web/dados ;;
  *) echo "Uso: ./run.sh run | export" >&2; exit 1 ;;
esac
