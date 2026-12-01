# devspace-lab-codiagent

Workspace de um **coding agent** para um Application Developer de uma squad ágil, para rodar em **Red Hat OpenShift Dev Spaces** com **StackSpot AI** e **GitHub Copilot**.

Este repositório versiona só o **kit** (rules, scripts, templates, esqueleto). Os **dados do projeto** (`tasks/`, `memory-bank/`, `inbox/`, `backups/`) existem apenas dentro do workspace e são ignorados pelo Git (ver [`.gitignore`](.gitignore)).

Plano e decisões: [`coding-agent/PLANO.md`](coding-agent/PLANO.md). Kit: [`coding-agent/coding-agent-kit/`](coding-agent/coding-agent-kit/AGENTS.md).

## 1. Criar o workspace no Dev Spaces

1. No painel do Dev Spaces, escolha **Create Workspace** (*Import from Git*).
2. Informe a URL do Git deste repositório:
   ```
   https://github.ibm.com/<org>/devspace-lab-codiagent.git
   ```
3. O Dev Spaces lê o [`devfile.yaml`](devfile.yaml) e abre o workspace com os fontes em `/projects`.
4. No início, o evento `postStart` roda `init-workspace`: cria `memory-bank/`, `inbox/` e `tasks/_INDEX.md` a partir do esqueleto e cria o marcador de persistência.
5. Instale as extensões recomendadas (Copilot e Copilot Chat) e faça login.

Se o repositório for privado, o Dev Spaces precisa de credencial para o host do Git (token pessoal ou OAuth, configurados pelo administrador). Se o cluster não alcançar o host do Git, use a seção 2.

## 2. Alternativa sem Git: devfile mínimo + pacote do kit

Use quando o cluster não consegue clonar o repositório (rede bloqueada ou sem credencial). O workspace é criado sem clonar nada e o kit é levado depois como um arquivo.

**Na sua máquina** (a partir da raiz deste repositório, depois de commitar):

```powershell
powershell -File bootstrap/empacotar-kit.ps1
```

Gera `dist/coding-agent-kit.tar.gz` (cerca de 13 KB) com **só o kit**: o `git archive` leva apenas arquivos versionados, então nenhum dado do projeto entra no pacote.

**No Dev Spaces:**

1. Crie um workspace vazio a partir de um devfile. O arquivo é [`bootstrap/devfile-minimo.yaml`](bootstrap/devfile-minimo.yaml). Use *Import from Git* com um repositório qualquer que o cluster alcance, ou a opção de criar a partir de devfile, conforme o que o painel oferecer. Se só aceitar URL, hospede o arquivo em um local que o cluster acesse. *Depende da versão do Dev Spaces.*
2. Abra o workspace e arraste `coding-agent-kit.tar.gz` para o Explorer (a pasta `/projects`). Se a IDE não aceitar upload, cole o conteúdo em base64 no terminal:
   ```bash
   # na sua máquina: [Convert]::ToBase64String([IO.File]::ReadAllBytes("dist/coding-agent-kit.tar.gz"))
   # no workspace:
   base64 -d > /projects/coding-agent-kit.tar.gz   # cole o texto, Enter, Ctrl+D
   ```
3. Extraia e inicialize:
   ```bash
   cd /projects && tar xzf coding-agent-kit.tar.gz
   bash coding-agent-kit/scripts/init-workspace.sh
   ```
4. Para atualizar o kit no futuro, repita os passos 2 e 3. Os dados (`tasks/`, `memory-bank/`, `inbox/`) não são sobrescritos, porque o pacote não os contém. Mesmo assim, rode `backup` antes.

Nessa alternativa o kit fica em `/projects/coding-agent-kit` e não há `git`. O `postStart` do devfile mínimo é omitido porque o kit ainda não existe quando o workspace sobe. Rode `init-workspace` à mão.

## 3. Teste de persistência

O ponto crítico é saber se o storage sobrevive a parar e iniciar o workspace.

1. Abra um terminal e vá para o kit (`/projects/coding-agent-kit` se usou a seção 2):
   ```bash
   cd /projects/devspace-lab-codiagent/coding-agent/coding-agent-kit
   bash scripts/init-workspace.sh
   ```
   A primeira execução mostra `Marcador de persistência criado em <data>`.
2. Crie um arquivo qualquer: `echo teste > /projects/teste-persistencia.txt`.
3. **Pare** o workspace e **inicie** de novo.
4. Rode novamente:
   ```bash
   bash scripts/init-workspace.sh
   ls /projects/teste-persistencia.txt
   git --version
   ```
5. Interprete:

   | Resultado | Significado |
   |-----------|-------------|
   | `persistência OK: marcador criado em <data anterior>` e o arquivo existe | Storage **persistente** |
   | `Marcador de persistência criado em <data nova>` e o arquivo sumiu | Storage **efêmero**: use o backup antes de parar o workspace |

## 4. Usar o kit

1. Abra [`AGENTS.md`](coding-agent/coding-agent-kit/AGENTS.md) no Copilot Chat. Para o StackSpot AI, cole o texto de [`stackspot/instrucoes-agente.md`](coding-agent/coding-agent-kit/stackspot/instrucoes-agente.md) nas instruções do agente.
2. Use os comandos de gatilho:

   | Você diz | O agente faz |
   |----------|--------------|
   | `nova tarefa <ID> <título>` | Cria `tasks/<ID>-<slug>/` a partir dos templates |
   | `começar tarefa <ID>` | Lê goal e refs, atualiza análise e plano, status `IN_PROGRESS` |
   | `registrar progresso` | Atualiza `050-execution.md` e `_CHANGELOG.md` |
   | `concluir tarefa <ID>` | Status `DONE` e proposta de promoção de conhecimento |
   | `organize o inbox` | Classifica o que você colou em `inbox/` e propõe destinos |
   | `resumo para daily` | Lista `IN_PROGRESS` e `BLOCKED` e próximos passos |
   | `fim de sessão` | Atualiza índices e lembra do backup |

Também há scripts no terminal, a partir da pasta do kit:

```bash
bash scripts/nova-tarefa.sh HIS-2026-1234567 "Título curto"
bash scripts/gerar-indices.sh
bash scripts/backup.sh
bash scripts/init-workspace.sh --bloquear-push
```

Comandos do devfile (Terminal > Run Task): `init-workspace`, `init-workspace-bloquear-push` e `backup`.

## 5. Dados e backup

- Dados do projeto ficam **só no workspace**. Nada disso vai para o Git, e não deve sair do ambiente do cliente.
- `bash scripts/backup.sh` gera `backups/agent-backup-<data>.tar.gz` com `tasks/`, `memory-bank/` e `inbox/`. Baixe-o pela IDE **somente para um local aprovado pelo cliente**.
- No workspace do cliente, rode `init-workspace-bloquear-push` para desativar o push do remoto `origin`.
- Segredos, tokens e chaves não entram em arquivos nem em prompts. Dados de clientes de incidentes são autorizados só com o endpoint corporativo configurado, e nunca em arquivos do kit (`rules/0600-seguranca.md` sempre prevalece).

## 6. Manutenção do kit

Alterações nas rules são feitas no kit, neste repositório, e depois levadas ao workspace do cliente. Antes de publicar, confira `git status` e `git add -n .` para garantir que nenhum dado do projeto será versionado.
