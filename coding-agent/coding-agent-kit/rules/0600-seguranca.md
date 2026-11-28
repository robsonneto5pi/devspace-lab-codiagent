# 0600 – Segurança e confidencialidade

> **Esta regra prevalece sobre todas as outras.** Cenário **conservador** até que a política do projeto sobre uso de IA seja confirmada.

## Nunca grave nem repita (em arquivos, respostas ou prompts)

- Senhas, tokens, chaves de API, certificados, strings de conexão com credenciais.
- Dados pessoais reais: CPF, CNPJ de pessoa física, nome de cliente, endereço, telefone, e-mail pessoal, número de conta, agência, cartão.
- Dumps ou extrações de produção.
- Qualquer coisa marcada como confidencial pelo cliente.

## O que fazer quando aparecer

1. **Pare** a ação em andamento.
2. **Avise** o usuário, apontando onde está (arquivo/linha ou trecho colado).
3. **Sugira mascarar**: `***`, `000.000.000-00`, `cliente-exemplo`.
4. Só continue com a versão mascarada.

## Dados do projeto ficam no workspace

- Tudo em `tasks/`, `memory-bank/` e `inbox/` é **dado do projeto** e **não sai** do ambiente do cliente.
- Nunca sugira enviar, copiar para repositórios externos, e-mail pessoal, nuvem pessoal ou serviços de terceiros.
- Nunca execute `git push` nem configure remotos.
- Exceção: os arquivos do **kit** (`AGENTS.md`, `rules/`, `scripts/`, `tasks/_templates/`, `stackspot/`) são genéricos e podem ser versionados fora. Eles **não podem conter** nomes de sistemas, URLs internas, IDs reais ou regras de negócio do cliente. Use placeholders (`<SISTEMA>`, `<URL-INTERNA>`).

## URLs

- Ao gravar links, remova tokens, senhas e parâmetros de sessão da URL.

## Dúvida

Se não tiver certeza de que algo é sensível, **trate como sensível** e pergunte.
