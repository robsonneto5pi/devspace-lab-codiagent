#!/usr/bin/env bash
# Prepara o workspace (idempotente). Pode ser executado quantas vezes quiser.
# Uso: bash scripts/init-workspace.sh [--bloquear-push]
#
# O que faz:
#   1. Copia o esqueleto (_skeleton/) para a raiz do kit SEM sobrescrever nada
#      (cria memory-bank/, inbox/ e tasks/_INDEX.md se ainda não existirem).
#   2. Garante a pasta tasks/ e gera tasks/_INDEX.md (scripts/gerar-indices.sh).
#   3. Cria o marcador de persistência .persistencia-teste.txt, só se não existir.
#      Se já existir, informa a data de criação: isso prova que o storage
#      sobreviveu a parar/iniciar o workspace.
#   4. Com --bloquear-push: desativa o push do remoto "origin", se ele existir.
set -euo pipefail

# Raiz do kit = pasta acima de scripts/
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKELETON="$ROOT/_skeleton"
MARCADOR="$ROOT/.persistencia-teste.txt"
BLOQUEAR_PUSH=0

for arg in "$@"; do
  case "$arg" in
    --bloquear-push) BLOQUEAR_PUSH=1 ;;
    -h|--help)
      echo "Uso: bash scripts/init-workspace.sh [--bloquear-push]"
      exit 0
      ;;
    *)
      echo "Opção desconhecida: '$arg'" >&2
      echo "Uso: bash scripts/init-workspace.sh [--bloquear-push]" >&2
      exit 1
      ;;
  esac
done

if [ ! -d "$SKELETON" ]; then
  echo "Esqueleto não encontrado: ${SKELETON#"$ROOT"/}" >&2
  exit 1
fi

echo "== init-workspace =="

# 1. Copia o esqueleto sem sobrescrever (equivalente a cp -rn, mas com exit
#    code estável entre versões do coreutils quando algum arquivo já existe)
CRIADOS=0
EXISTENTES=0
while IFS= read -r -d '' origem; do
  rel="${origem#"$SKELETON"/}"
  destino="$ROOT/$rel"
  if [ -e "$destino" ]; then
    EXISTENTES=$((EXISTENTES + 1))
  else
    mkdir -p "$(dirname "$destino")"
    cp "$origem" "$destino"
    CRIADOS=$((CRIADOS + 1))
  fi
done < <(find "$SKELETON" -type f -print0)
echo "Esqueleto: $CRIADOS arquivo(s) criado(s), $EXISTENTES já existia(m)."

# 2. Pasta de tarefas e índice
mkdir -p "$ROOT/tasks"
bash "$ROOT/scripts/gerar-indices.sh" >/dev/null
echo "Índice de tarefas gerado: tasks/_INDEX.md"

# 3. Marcador de persistência
if [ -f "$MARCADOR" ]; then
  CRIADO_EM="$(sed -n 's/^criado_em=//p' "$MARCADOR" | head -n1 | tr -d '\r')"
  echo "persistência OK: marcador criado em ${CRIADO_EM:-data desconhecida}"
else
  CRIADO_EM="$(date '+%Y-%m-%d %H:%M:%S %z')"
  printf 'criado_em=%s\n' "$CRIADO_EM" > "$MARCADOR"
  echo "Marcador de persistência criado em $CRIADO_EM."
  echo "  Para testar: pare e inicie o workspace e rode este script de novo."
fi

# 4. Bloqueio de push (opcional)
if [ "$BLOQUEAR_PUSH" -eq 1 ]; then
  if git -C "$ROOT" remote get-url origin >/dev/null 2>&1; then
    git -C "$ROOT" remote set-url --push origin DISABLED
    echo "Push bloqueado: origin (push) = DISABLED."
  else
    echo "Aviso: não há remoto 'origin'; nada a bloquear."
  fi
fi

echo "Pronto."
