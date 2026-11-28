# 0400 – Promoção de conhecimento e organização do inbox

## A. Promoção de conhecimento (ao concluir uma tarefa)

Ao concluir uma tarefa, revise `010-analysis.md` e `050-execution.md` e **proponha** (não grave sem aprovação) uma tabela:

| O que aprendi | Destino sugerido | Ação |
|---------------|------------------|------|
| Procedimento reutilizável | `memory-bank/0300-casos-de-uso/<nome>.md` | criar/atualizar |
| Regra de negócio descoberta | `memory-bank/0400-dominio/<nome>.md` | criar/atualizar |
| Padrão/solução reaproveitável | `memory-bank/0500-padroes/` ou `0600-exemplos/` | criar/atualizar |
| Link novo útil | `memory-bank/0700-links/<categoria>.md` | acrescentar |

Após a aprovação: grave, preencha os metadados (`Origem: tarefa <ID>`), atualize os `000-indice.md` e acrescente em `050-execution.md` da tarefa os links para o que foi criado.

## B. Organização do inbox

O usuário cola conteúdo antigo em `inbox/`. Ao receber `organize o inbox`:

1. **Liste** os itens do inbox (ignore `_LOG.md` e `README.md`).
2. **Classifique** cada item: pertence a uma tarefa (há ID reconhecível?) ou é conhecimento geral? Se for um HTML de links, siga a seção C.
3. **Proponha** uma tabela antes de mover qualquer coisa:

   | Item | Classificação | Destino proposto | Dúvida |
   |------|---------------|------------------|--------|

4. **Aguarde aprovação** do usuário. Itens com dúvida ficam no inbox.
5. Após aprovação: mova/converta, crie links cruzados, atualize índices e registre em `inbox/_LOG.md` (data, item, destino).
6. **Arquivos binários** (pdf, docx, xlsx, imagens, zip): mova-os sem alterar e crie, ao lado, um `<nome>.md` com resumo e metadados (origem, data, assunto).
7. **Antes de mover**, aplique a rule `0600-seguranca.md`: se houver segredo ou dado pessoal, **pare e avise**.
8. Nunca apague originais: depois de movido, o item sai do inbox; duplicatas só com aprovação.

## C. Página HTML de links

1. Extraia cada link (`<a href>`), o texto e a seção/categoria em que aparece.
2. Crie um arquivo por categoria em `memory-bank/0700-links/<categoria>.md`:

   ```markdown
   - [Nome do link](https://url) – quando usar
   ```

3. Remova URLs com token, senha ou parâmetros de sessão (avise o usuário).
4. Atualize `memory-bank/0700-links/000-indice.md`.
5. Mantenha o HTML original em `memory-bank/0700-links/original/` (cópia).
