# 0200 – Memory Bank

O memory bank é a base de conhecimento persistente do agente. Fica em `memory-bank/` (na raiz do repositório).

## Estrutura

| Pasta | Conteúdo |
|-------|----------|
| `0100-contexto/` | Projeto, squad, papéis, cerimônias ágeis, ambientes |
| `0200-arquitetura/` | Sistemas, integrações, componentes, stack |
| `0300-casos-de-uso/` | Procedimentos operacionais (deploy, abrir PR, rodar testes, reprocessar lote etc.) |
| `0400-dominio/` | Regras de negócio e glossário |
| `0500-padroes/` | Padrões de código, convenções, Definition of Done |
| `0600-exemplos/` | Snippets e templates reutilizáveis (sem dados reais) |
| `0700-links/` | URLs usadas no dia a dia, por categoria |

## Convenções

- Cada pasta tem um `000-indice.md` com uma linha por arquivo (nome, resumo de uma frase). **O índice é o que o agente lê primeiro.**
- Arquivos em Markdown, nomes em `kebab-case` (ex.: `reprocessar-lote.md`).
- Arquivos **curtos** e focados em um assunto. Se passar de ~200 linhas, divida.
- Cada arquivo começa com um cabeçalho de metadados:

```markdown
# Título

- Atualizado em: AAAA-MM-DD
- Origem: tarefa <ID> | inbox | usuário
- Status: ATUAL | A CONFIRMAR | OBSOLETO
```

- Referencie tarefas por link relativo: `[HIS-2026-1234567](../../tasks/HIS-2026-1234567-validacao-cpf/000-goal.md)`.

## Como ler (importante)

Não carregue o memory bank inteiro. Leia **todos os `000-indice.md`** e abra apenas os arquivos relevantes para o pedido atual.

## Quando atualizar

1. Quando o usuário disser `update memory bank`.
2. Ao concluir uma tarefa (ver `0400-promocao-conhecimento.md`).
3. Ao organizar o inbox.

Sempre atualize o `000-indice.md` da pasta afetada.
