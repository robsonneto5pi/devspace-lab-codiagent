#!/usr/bin/env bash
# Cria a pasta de uma tarefa a partir de tasks/_templates.
# Uso: bash scripts/nova-tarefa.sh <ID> "<título curto>" [ID-do-item-pai]
# Ex.:  bash scripts/nova-tarefa.sh HIS-2026-1234567 "Validação de CPF"
#       bash scripts/nova-tarefa.sh TSK12345678 "Reprocessar lote" INC12345678
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATES="$ROOT/tasks/_templates"

if [ $# -lt 2 ]; then
  echo 'Uso: bash scripts/nova-tarefa.sh <ID> "<título curto>" [ID-do-item-pai]' >&2
  exit 1
fi

ID="$1"
TITULO="$2"
PAI="${3:-—}"

# Valida o formato do ID e define o tipo
if   [[ "$ID" =~ ^HIS-[0-9]{4}-[0-9]{7}$ ]]; then TIPO="História"
elif [[ "$ID" =~ ^BUG-[0-9]{4}-[0-9]{7}$ ]]; then TIPO="Defeito"
elif [[ "$ID" =~ ^TAR-[0-9]{4}-[0-9]{7}$ ]]; then TIPO="Tarefa"
elif [[ "$ID" =~ ^INC[0-9]{8}$ ]];          then TIPO="Incidente"
elif [[ "$ID" =~ ^TSK[0-9]{8}$ ]];          then TIPO="Tarefa de incidente"
else
  echo "ID inválido: '$ID'" >&2
  echo "Formatos: HIS-AAAA-NNNNNNN | BUG-AAAA-NNNNNNN | TAR-AAAA-NNNNNNN | INC + 8 dígitos | TSK + 8 dígitos" >&2
  exit 1
fi

# Slug: minúsculas, sem acento, kebab-case, até 5 palavras
SLUG="$(printf '%s' "$TITULO" \
  | iconv -f UTF-8 -t ASCII//TRANSLIT 2>/dev/null \
  | tr '[:upper:]' '[:lower:]' \
  | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//' \
  | cut -d- -f1-5)"
if [ -z "$SLUG" ]; then
  echo "Não foi possível gerar o slug a partir do título: '$TITULO'" >&2
  exit 1
fi

# Se o ID já tem pasta, não cria outra
EXISTENTE="$(find "$ROOT/tasks" -maxdepth 1 -type d -name "$ID-*" | head -n1 || true)"
if [ -n "$EXISTENTE" ]; then
  echo "O ID $ID já tem pasta: ${EXISTENTE#"$ROOT"/}" >&2
  exit 1
fi

DEST="$ROOT/tasks/$ID-$SLUG"
DATA="$(date +%Y-%m-%d)"

mkdir -p "$DEST/refs"
for f in "$TEMPLATES"/*.md; do
  nome="$(basename "$f")"
  conteudo="$(<"$f")"
  conteudo="${conteudo//\{\{ID\}\}/$ID}"
  conteudo="${conteudo//\{\{TITULO\}\}/$TITULO}"
  conteudo="${conteudo//\{\{TIPO\}\}/$TIPO}"
  conteudo="${conteudo//\{\{DATA\}\}/$DATA}"
  printf '%s\n' "$conteudo" > "$DEST/$nome"
done

# Preenche o item pai, se informado
if [ "$PAI" != "—" ]; then
  conteudo="$(<"$DEST/000-goal.md")"
  conteudo="${conteudo//- \*\*Item pai:\*\* — \*(ex.: INC12345678, para um TSK)\*/- **Item pai:** $PAI}"
  printf '%s\n' "$conteudo" > "$DEST/000-goal.md"
fi

touch "$DEST/refs/.gitkeep"
echo "Tarefa criada: ${DEST#"$ROOT"/}"

# Atualiza o índice de tarefas
bash "$ROOT/scripts/gerar-indices.sh" >/dev/null
echo "tasks/_INDEX.md atualizado."
