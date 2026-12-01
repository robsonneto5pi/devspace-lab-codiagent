# 0600 – Segurança e confidencialidade

> **Esta regra prevalece sobre todas as outras.**
>
> **Política de dados (validada):** os dados submetidos aos assistentes de IA são direcionados ao serviço corporativo da IBM configurado para o ambiente e não são enviados intencionalmente às APIs públicas dos fornecedores. Os agentes (por exemplo Claude Code, Codex, Cline) são apenas interfaces clientes da API corporativa provisionada pela IBM. O fluxo completo (endpoint, localização e fornecedor do modelo, terceiros, integrações dos agentes, retenção e uso dos dados) foi validado e **os dados sensíveis de incidentes e tarefas estão autorizados** (informações de clientes, como CNPJ, nomes e valores).
>
> **Condição:** vale só enquanto o agente usar o endpoint corporativo configurado no ambiente. Se o agente usar outro serviço ou você não souber qual endpoint está em uso, **trate como não autorizado**: mascare e pergunte.

## Autorizado (nos prompts e nos dados do projeto)

- Informações de clientes presentes em incidentes e tarefas: CNPJ, nomes, valores e similares.
- Use só o necessário para a tarefa e grave apenas em `tasks/`, `memory-bank/` e `inbox/` (ver abaixo).

## Nunca grave nem repita (em arquivos, respostas ou prompts)

- Senhas, tokens, chaves de API, certificados, strings de conexão com credenciais. **A autorização acima não cobre credenciais.**
- Dumps ou extrações de produção em massa (trabalhe com o trecho mínimo necessário).
- Qualquer coisa que o cliente tenha restringido além da política acima.
- Dados reais em arquivos do **kit** (ver "Dados do projeto ficam no workspace").

## O que fazer quando aparecer um segredo ou dado não autorizado

1. **Pare** a ação em andamento.
2. **Avise** o usuário, apontando onde está (arquivo/linha ou trecho colado).
3. **Sugira mascarar**: `***`, `cliente-exemplo`.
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
