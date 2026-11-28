#!/usr/bin/env bash
# Gera tasks/_INDEX.md a partir das pastas de tasks/.
# Uso: bash scripts/gerar-indices.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/tasks/_INDEX.md"

{
  echo "# Índice de tarefas"
  echo
  echo '> Gerado por `scripts/gerar-indices.sh`. Não edite à mão.'
  echo
  echo "| ID | Título (slug) | Status | Atualizada em |"
  echo "|----|---------------|--------|---------------|"

  # Ordena por nome (ID). Ignora _templates e arquivos soltos.
  find "$ROOT/tasks" -mindepth 1 -maxdepth 1 -type d ! -name '_*' | sort | while read -r dir; do
    nome="$(basename "$dir")"
    if [[ "$nome" =~ ^((HIS|BUG|TAR)-[0-9]{4}-[0-9]{7}|(INC|TSK)[0-9]{8})-(.+)$ ]]; then
      id="${nome%"-${BASH_REMATCH[4]}"}"
      slug="${BASH_REMATCH[4]}"
    else
      id="$nome"
      slug="(nome fora do padrão)"
    fi
    status="A CONFIRMAR"
    if [ -f "$dir/999-status.md" ]; then
      status="$(head -n1 "$dir/999-status.md" | tr -d '\r' | awk '{print $1}')"
    fi
    data="$(date -r "$dir" +%Y-%m-%d)"
    # Considera a modificação mais recente de qualquer arquivo da tarefa
    mais_recente="$(find "$dir" -type f -printf '%TY-%Tm-%Td\n' 2>/dev/null | sort | tail -n1 || true)"
    [ -n "$mais_recente" ] && data="$mais_recente"
    echo "| $id | $slug | $status | $data |"
  done
} > "$OUT"

echo "Gerado: ${OUT#"$ROOT"/}"
