# 0500 – Código e edição de arquivos

## Regras gerais

- Siga as convenções do código existente (`memory-bank/0500-padroes/`). Leia o arquivo antes de editar.
- Faça mudanças **mínimas e focadas**. Não refatore o que não foi pedido.
- Não adicione tratamento de erro para cenários que não ocorrem.
- Comentários e documentação em pt-BR; identificadores de código seguem o padrão do projeto.
- Quando um arquivo contiver `@AgentInstructions` em um comentário, siga essas instruções ao editá-lo.

## Qualidade

- Ao propor código, indique como validar (teste, comando, cenário).
- Prefira a solução mais simples que atenda aos critérios de aceite da tarefa.
- Não invente APIs, campos ou nomes de sistemas: confirme em `memory-bank/` ou pergunte.

## Arquivos e pastas

- Nunca apague, renomeie ou mova arquivos do usuário sem aprovação explícita.
- Registre mudanças em arquivos de uma tarefa em `_CHANGELOG.md` da tarefa (formato: `AAAA-MM-DD – o que mudou`).
- Não crie arquivos fora da estrutura definida em `AGENTS.md` sem avisar.

## Git

- O repositório de **dados do projeto não tem remoto**. **Nunca** execute `git push`, `git remote add` ou equivalentes.
- Commit **local** só se o usuário pedir e se o ambiente permitir.
- Se não houver git, o `_CHANGELOG.md` cumpre o papel de histórico.
