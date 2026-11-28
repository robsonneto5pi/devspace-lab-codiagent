#!/usr/bin/env bash
# Empacota os DADOS do projeto (tasks, memory-bank, inbox) em um .tar.gz com data.
# Uso: bash scripts/backup.sh
#
# ATENÇÃO: o arquivo gerado contém dados do projeto. Baixe-o somente para um
# local APROVADO pelo cliente. Nunca envie para fora do ambiente do cliente.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$ROOT/backups"
NOME="agent-backup-$(date +%Y%m%d-%H%M%S).tar.gz"

mkdir -p "$DEST"
tar -czf "$DEST/$NOME" -C "$ROOT" tasks memory-bank inbox

# Mantém só os 10 backups mais recentes
ls -1t "$DEST"/agent-backup-*.tar.gz 2>/dev/null | tail -n +11 | while read -r antigo; do
  rm -f -- "$antigo"
done

echo "Backup criado: backups/$NOME ($(du -h "$DEST/$NOME" | cut -f1))"
echo
echo "Próximo passo: baixe esse arquivo pela IDE (clique direito > Download) e guarde"
echo "em um local aprovado pelo cliente. Dados do projeto não saem do ambiente do cliente."
