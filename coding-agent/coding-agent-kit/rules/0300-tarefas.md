# 0300 – Tarefas

Cada item de trabalho do ServiceNow tem **uma pasta** em `tasks/`.

## Nome da pasta

`<ID>-<slug>`, onde `<ID>` segue os formatos da rule `0100` e `<slug>` é um resumo curto em `kebab-case`, sem acento (máx. ~5 palavras).

Exemplos: `HIS-2026-1234567-validacao-cpf`, `INC12345678-erro-batch`.

## Arquivos obrigatórios

| Arquivo | Finalidade |
|---------|------------|
| `000-goal.md` | Objetivo, ID, tipo, link do item, **item pai**, datas, critérios de aceite |
| `010-analysis.md` | Análise de requisitos, impactos, dúvidas |
| `020-implementation-standards.md` | Padrões aplicáveis (links para o memory-bank) |
| `030-plan.md` | Plano passo a passo, com checklist |
| `050-execution.md` | Registro do que foi feito, decisões, pendências |
| `999-status.md` | Uma única palavra de status (ver abaixo) + data |
| `_CHANGELOG.md` | Histórico datado de mudanças feitas na pasta (substitui o git, que pode não existir) |
| `refs/` | Arquivos de referência **desta** tarefa (logs, specs, e-mails, prints) |

Os templates ficam em `tasks/_templates/`. Use `scripts/nova-tarefa.sh` ou copie os templates.

## Status

`TO_DO` → `IN_PROGRESS` → `DONE`. Também: `BLOCKED` (aguardando terceiros; explique o motivo em `050-execution.md`) e `FAILED`.

## Fluxo

1. **Nova tarefa**: crie a pasta com todos os arquivos, status `TO_DO`. Preencha `000-goal.md` com o que o usuário colou. Atualize `tasks/_INDEX.md`.
2. **Começar**: leia goal e `refs/`; preencha análise e plano; status `IN_PROGRESS`.
3. **Durante**: registre em `050-execution.md` e acrescente uma linha em `_CHANGELOG.md` a cada mudança relevante.
4. **Concluir**: status `DONE`, rode o fluxo da rule `0400`.

## Regras especiais

- **Várias tarefas podem estar `IN_PROGRESS` ao mesmo tempo.** Para cada pedido, a tarefa de trabalho é definida assim, nesta ordem:
  1. o **ID citado** no pedido (ex.: `começar tarefa INC12345678`, `registrar progresso no INC12345678`);
  2. a tarefa que você já vinha tratando **na conversa atual**, se não houver ID novo;
  3. se ainda houver dúvida (nenhum ID citado e mais de uma `IN_PROGRESS`), **pergunte qual é a tarefa** antes de gravar qualquer coisa.
- Nunca grave em `050-execution.md` ou `_CHANGELOG.md` de uma tarefa sem ter certeza de qual é. Ao trocar de tarefa na mesma conversa, avise a troca em uma frase.
- Um `TSK` **só ganha pasta própria** se tiver trabalho próprio. Caso contrário, registre-o dentro da pasta do `INC` pai (em `050-execution.md`). Sempre preencha o campo **Item pai** em `000-goal.md`.
- Se o ID já tiver pasta, **não crie outra**: retome a existente.
- Material de referência de uma tarefa fica em `refs/` da própria tarefa. Conhecimento reaproveitável vai para o memory-bank, e a tarefa só o referencia por link.
- Se o usuário colar arquivos para uma tarefa, grave em `refs/` e acrescente a lista em `000-goal.md` (seção Referências).
