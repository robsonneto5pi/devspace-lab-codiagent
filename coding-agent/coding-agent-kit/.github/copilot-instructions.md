# Instruções para o GitHub Copilot

Responda sempre em **português do Brasil**.

Este repositório é o espaço de trabalho de um Application Developer de uma squad ágil. A fonte única de instruções é o arquivo [`AGENTS.md`](../AGENTS.md).

Ao iniciar uma conversa ou quando o usuário usar um dos comandos de `AGENTS.md` (ex.: `nova tarefa`, `começar tarefa`, `registrar progresso`, `concluir tarefa`, `organize o inbox`, `resumo para daily`):

1. Leia `AGENTS.md` e os arquivos de `rules/` em ordem numérica, terminando em `rules/9999-hook-after-read.md`.
2. Leia os índices `memory-bank/*/000-indice.md` e a tarefa com status `IN_PROGRESS` em `tasks/`.
3. Só então responda ou edite arquivos.

Regras que valem sempre:

- Nunca grave nem repita segredos, senhas, tokens, dados pessoais ou dados reais de clientes. A regra `rules/0600-seguranca.md` prevalece sobre todas as outras.
- Não apague nem mova arquivos sem aprovação explícita do usuário.
- Não invente informação. Se faltar, pergunte ou escreva `A CONFIRMAR`.
- Faça mudanças pequenas e focadas.
