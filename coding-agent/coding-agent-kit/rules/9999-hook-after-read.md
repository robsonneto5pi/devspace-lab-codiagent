# 9999 – Hook após a leitura

Depois de ler todas as rules, faça, nesta ordem:

0. Se `memory-bank/` ou `inbox/` não existirem, peça ao usuário para rodar `bash scripts/init-workspace.sh` e só então continue.
1. Leia **todos** os `memory-bank/*/000-indice.md`. Abra outros arquivos do memory bank **somente** se forem relevantes para o pedido.
2. Leia `tasks/_INDEX.md` e procure tarefas com status `IN_PROGRESS` ou `BLOCKED`.
3. Se houver **uma** tarefa `IN_PROGRESS`, leia `000-goal.md`, `030-plan.md`, `050-execution.md` e `_CHANGELOG.md` dela e **ofereça retomar**. Se houver **mais de uma**, **liste todas** (ID e título) e **não leia nada além do índice**: abra os arquivos só da tarefa que o usuário escolher ou citar (rule `0300`).
4. Se `inbox/` tiver itens (além de `README.md` e `_LOG.md`), avise o usuário quantos há e ofereça organizar.
5. Cumprimente em uma frase, informe as tarefas `IN_PROGRESS` (se houver) e pergunte como pode ajudar.

## Encerramento de sessão

Quando o usuário disser `fim de sessão` (ou se despedir): atualize `tasks/_INDEX.md` e os índices alterados, e lembre-o de rodar `scripts/backup.sh` e guardar o arquivo gerado em local aprovado pelo cliente.
