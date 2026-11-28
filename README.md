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

Se o repositório for privado, o Dev Spaces precisa de credencial para o host do Git. *Depende da configuração do cluster.*

## 2. Teste de persistência

O ponto crítico é saber se o storage sobrevive a parar e iniciar o workspace.

1. Abra um terminal e vá para o kit:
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

## 3. Usar o kit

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

## 4. Dados e backup

- Dados do projeto ficam **só no workspace**. Nada disso vai para o Git, e não deve sair do ambiente do cliente.
- `bash scripts/backup.sh` gera `backups/agent-backup-<data>.tar.gz` com `tasks/`, `memory-bank/` e `inbox/`. Baixe-o pela IDE **somente para um local aprovado pelo cliente**.
- No workspace do cliente, rode `init-workspace-bloquear-push` para desativar o push do remoto `origin`.
- Segredos, tokens, dados pessoais e dados reais de clientes não entram em arquivos nem em prompts (`rules/0600-seguranca.md` sempre prevalece).

## 5. Manutenção do kit

Alterações nas rules são feitas no kit, neste repositório, e depois levadas ao workspace do cliente. Antes de publicar, confira `git status` e `git add -n .` para garantir que nenhum dado do projeto será versionado.
