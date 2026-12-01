# Plano: Coding Agent – Application Developer

> Status: v0.6 – **Fase 1 concluída** (kit montado em [`coding-agent-kit/`](coding-agent-kit/AGENTS.md)). O repositório se chama `devspace-lab-codiagent` e o workspace do Dev Spaces também; o kit está em `coding-agent/coding-agent-kit/` (ver §3.4). Decisões: ServiceNow, formatos de ID, github.ibm.com, agentes do cliente = StackSpot AI e Copilot, sem push para remoto no ambiente do cliente, pt-BR. Referência: [readme.md](readme.md) (padrão rules + memory-bank + tasks).

## 0. Decisões já tomadas

| Tema | Decisão |
|------|---------|
| Backlog | ServiceNow do cliente – *suposição a confirmar*. O agente não acessa o ServiceNow; você cola o conteúdo do item |
| Formato dos IDs | `TAR-2026-1234567`, `BUG-2026-1234567`, `HIS-2026-1234567` (ano + 7 dígitos), `INC12345678` (incidente) e `TSK12345678` (tarefa de incidente) |
| Hospedagem do kit | `github.ibm.com`, repositório privado (confirmado) |
| Agentes no **ambiente do cliente** | **StackSpot AI** e **GitHub Copilot** (confirmado). Os agentes do lab (claude, codex, opencode, cline, Roo, Bob) valem só para montar e testar o kit aqui |
| Onde o agente roda | Rules agnósticas em `AGENTS.md`, com arquivos finos de ponte para cada ferramenta (§3.3) |
| Idioma | Arquivos e conversa em **pt-BR** |
| Git no ambiente do cliente | **Sem push/commit para remoto** no ambiente do cliente → ver §3.1 (arquitetura em duas camadas) |
| Neutralidade | Nenhum arquivo do repositório cita o nome do cliente, o da squad ou o setor do cliente. Usa-se apenas "cliente" e "squad" |

## 1. Objetivo

Um agente que atue como **assistente de Application Developer** em uma squad ágil que presta serviço a um cliente, capaz de:

1. Manter **uma pasta por item de trabalho** (história, bug, task) com todo o contexto dele.
2. Guardar **arquivos de referência** de cada item junto do próprio item.
3. Manter uma **base de conhecimento** única e relacionada (hoje espalhada em pastas sem relação).
4. Dar acesso rápido aos **links/URLs do dia a dia** (hoje em uma página HTML).
5. Retomar o trabalho em qualquer sessão sem eu reexplicar o contexto.

## 2. Problemas atuais → como o agente resolve

| Hoje | Solução |
|------|---------|
| Pastas de tarefas, referências e conhecimento sem relação | Um único repositório com `tasks/` e `memory-bank/` ligados por links relativos e IDs |
| Conhecimento reaproveitável fica preso dentro da pasta de uma tarefa | Ao concluir a tarefa, o agente **promove** o aprendizado para o memory-bank |
| URLs em HTML solto | Convertidas para Markdown em `memory-bank/` (o agente consegue ler); HTML original mantido como cópia |
| Cada sessão do agente começa do zero | Rules + hook de leitura carregam memory-bank e tarefa IN_PROGRESS |

## 3. Restrições do ambiente (importantes)

- **Storage efêmero** no Dev Spaces: tudo que não estiver persistido **some ao parar o workspace**. O `devfile.yaml` do `devspace-lab-codiagent` já pede `per-workspace`, mas a política do cluster do cliente pode não permitir. Isso precisa ser verificado (§3.2).
- **Dois ambientes, agentes diferentes**: no lab há vários agentes via gateway ICA; no ambiente do cliente há **StackSpot AI e Copilot**. → Rules **agnósticas de ferramenta**: um `AGENTS.md` como ponto de entrada, e arquivos finos (`.github/copilot-instructions.md`, `CLAUDE.md`, `.clinerules`, etc.) apontando para ele. O gateway ICA **não** deve ser assumido no ambiente do cliente.
- **Confidencialidade (cliente)**: não gravar segredos nem tokens, nem dumps de produção. Dados de clientes de incidentes e tarefas são autorizados pela política de dados (§9, item 3), só com o endpoint corporativo configurado. Dados do projeto **não saem do ambiente do cliente** (§3.1). Isso vira regra explícita (`0600-seguranca`).
- **Chaves de API** ficam em Secret do cluster, nunca no repositório. O `.gitignore` da raiz também bloqueia `.env`, `.secrets/`, `*.key`, `*.pem` e `*.crt`.

### 3.1 Arquitetura em duas camadas (resposta ao "onde guardar?")

Como o ambiente do cliente só é acessível pelo Dev Spaces e não permite push para fora, e os repositórios do cliente são privados, **conteúdo do projeto não deve sair do ambiente do cliente**. Por isso separo *o agente* dos *dados*:

| Camada | Conteúdo | Onde fica | Sai do ambiente do cliente? |
|--------|----------|-----------|-----------------------------|
| **A – Kit do agente** (genérico) | `AGENTS.md`, `rules/`, templates de tarefa, scripts (backup, índice, init), esqueleto vazio (`_skeleton/`) | Repositório **privado** fora do ambiente do cliente | Pode, pois não tem nada do cliente |
| **B – Dados do projeto** | `tasks/` (exceto `_templates/`), `memory-bank/` preenchido, `inbox/`, `backups/`, links | **Só dentro do workspace do cliente**, em volume persistente | **Não** |

**Onde sugiro hospedar a camada A** (em ordem de preferência):
1. **GitHub Enterprise da IBM** (`github.ibm.com`), repositório privado – é o ambiente corporativo IBM, mais adequado que conta pessoal.
2. Conta pessoal privada no GitHub/GitLab – só se (1) não for possível.
3. Sem remoto: levar o kit para o ambiente do cliente por copiar e colar – funciona, mas perde o versionamento.

Nome neutro, **sem citar o cliente nem a squad**: `coding-agent-kit`.

Regra de ouro: tudo que for específico do cliente (nomes de sistemas, URLs internas, regras de negócio, números de itens) vive **só na camada B**. O kit usa placeholders.

### 3.2 Persistência dos dados dentro do ambiente do cliente (sem remoto)

Contexto confirmado: o storage que você acessa no ambiente do cliente **é o próprio Dev Spaces**, e o workspace é criado a partir de um repositório (devfile). Ou seja, não há outro lugar para guardar além do workspace. Consequência: o kit vem **no próprio repositório/devfile do workspace**, e os dados (camada B) precisam de um volume persistente. *Ainda não sei se o storage é persistente ou efêmero; isso é o ponto crítico a descobrir.*

Precisa ser validado no workspace do cliente, em ordem:
1. **Storage persistente** no devfile (`controller.devfile.io/storage-type: per-user` ou `per-workspace`) em vez de `ephemeral`. Depende da política do cluster.
2. **Git local** (commits locais, sem remoto) para histórico e desfazer. *A validar se commit local é permitido*; se não for, o agente mantém `_CHANGELOG.md` em cada tarefa.
3. **Backup periódico** por script (`scripts/backup.sh` → `agent-backup-<data>.tar.gz`), baixando o arquivo pela IDE para um local **aprovado pelo cliente**. *Nunca* para fora do ambiente do cliente.
4. Se o storage for efêmero e nada disso for possível: o agente trata **cada sessão como descartável** e exige exportar o backup antes de encerrar. Este é o pior caso e deve ser descoberto cedo.

**Teste de 2 minutos para você fazer no workspace do cliente**: `bash scripts/init-workspace.sh` (roda também no `postStart`) cria o marcador `.persistencia-teste.txt` com a data de criação. Crie também um arquivo qualquer em `/projects`. Pare e reinicie o workspace e rode o script de novo: se a mensagem for `persistência OK: marcador criado em <data>`, o storage é persistente. Rode também `git --version`. Passo a passo no [README da raiz](../README.md). Com isso respondemos §9.1.

### 3.3 Como cada ferramenta lê as regras (a validar no ambiente do cliente)

| Ferramenta | Como carregar as rules | Observação |
|------------|------------------------|------------|
| GitHub Copilot | `.github/copilot-instructions.md` (e/ou `AGENTS.md`, conforme a versão) apontando para `rules/` | Copilot não tem memória própria; as instruções precisam mandar **explicitamente** ler `memory-bank/` e a tarefa IN_PROGRESS |
| StackSpot AI | Configurado na plataforma (agente/instruções e fontes de conhecimento), não só por arquivos no repo | Parte do kit vira um texto de instruções para colar no StackSpot; a base de conhecimento pode vir do `memory-bank/` |
| Agentes do lab | `AGENTS.md`, `CLAUDE.md`, `.clinerules` | Só para desenvolver e testar o kit |

*Esta tabela é um ponto de partida e precisa ser conferida com as versões instaladas no ambiente do cliente.*

### 3.4 Repositório e workspace `devspace-lab-codiagent`

Repositório único que o Dev Spaces clona para criar o workspace. Remoto previsto: `github.ibm.com/<org>/devspace-lab-codiagent` (privado). **Só o kit é versionado**; os dados são ignorados pelo Git.

| Arquivo (raiz) | Função |
|----------------|--------|
| `devfile.yaml` | Workspace `devspace-lab-codiagent`: componente `udi` (imagem `universal-developer-image:ubi8-latest`), fontes em `/projects`, storage `per-workspace`, variável `AGENT_KIT_DIR`, sem LLM local. Comandos `init-workspace`, `init-workspace-bloquear-push`, `backup`; `postStart` = `init-workspace` |
| `.che/che-editor.yaml` | Editor Che-Code |
| `.vscode/` | Extensões Copilot e Copilot Chat |
| `.gitignore` | Versiona o kit; ignora dados (`tasks/*` exceto `_templates/`, `memory-bank/`, `inbox/`, `backups/`), o marcador `.persistencia-teste.txt` e segredos |
| `.gitattributes` | `*.sh` com `eol=lf` |
| `README.md` | Criar workspace, alternativa sem Git, teste de persistência, uso do kit |
| `bootstrap/devfile-minimo.yaml` | Devfile sem clone de repositório, para quando o cluster não alcança o Git. O kit fica em `/projects/coding-agent-kit` |
| `bootstrap/empacotar-kit.ps1` | Gera `dist/coding-agent-kit.tar.gz` com `git archive` (só arquivos versionados, sem dados). `dist/` é ignorado pelo Git |

Dentro do kit:

| Caminho | Função |
|---------|--------|
| `scripts/init-workspace.sh` | Idempotente. Copia `_skeleton/` sem sobrescrever (cria `memory-bank/`, `inbox/` e `tasks/_INDEX.md` se faltarem), gera o índice e cria o marcador de persistência. `--bloquear-push` desativa o push do `origin` |
| `_skeleton/` | Esqueleto vazio versionado (índices do memory-bank, `inbox/README.md`, `inbox/_LOG.md`, `tasks/_INDEX.md`). Existe porque `memory-bank/`, `inbox/` e `tasks/` são ignorados pelo Git |
| `tasks/_templates/` | Templates de tarefa (versionados) |

## 4. Estrutura proposta do repositório

Nome neutro (ver §3.1): o kit fica em `coding-agent/coding-agent-kit/` dentro do repositório `devspace-lab-codiagent` (§3.4). No workspace, o Dev Spaces o expõe em `/projects/devspace-lab-codiagent/coding-agent/coding-agent-kit/`. A árvore abaixo mostra o conteúdo do kit depois de `init-workspace.sh`.

```
coding-agent-kit/
├── AGENTS.md                     # ponto de entrada (agnóstico de ferramenta)
├── CLAUDE.md / .clinerules       # ponteiros para AGENTS.md
├── rules/
│   ├── 0100-contexto-papel.md        # quem sou, squad, cliente, idioma (pt-BR)
│   ├── 0200-memory-bank.md
│   ├── 0300-tarefas.md
│   ├── 0400-promocao-conhecimento.md # tarefa concluída → memory-bank
│   ├── 0500-codigo.md                # padrões de código/commit
│   ├── 0600-seguranca.md             # o que NUNCA gravar
│   └── 9999-hook-after-read.md
├── _skeleton/                    # esqueleto vazio (versionado); copiado por init-workspace.sh
├── memory-bank/                  # DADOS (ignorado pelo Git)
│   ├── 0100-contexto/        # projeto, squad, pessoas/papéis, cerimônias ágeis
│   ├── 0200-arquitetura/     # sistemas do cliente, integrações, ambientes
│   ├── 0300-casos-de-uso/    # procedimentos: deploy, abrir PR, rodar testes, etc.
│   ├── 0400-dominio/         # regras de negócio (glossário)
│   ├── 0500-padroes/         # padrões de código, convenções, DoD
│   ├── 0600-exemplos/        # snippets/templates reutilizáveis
│   └── 0700-links/           # URLs do dia a dia (ver §6)
├── scripts/
│   ├── backup.sh                 # empacota tasks/, memory-bank/ e inbox/ com data
│   ├── gerar-indices.sh          # gera tasks/_INDEX.md
│   ├── nova-tarefa.sh            # cria a pasta de uma tarefa a partir dos templates
│   └── init-workspace.sh         # prepara o workspace; marcador de persistência; --bloquear-push
├── tasks/
│   ├── _templates/               # versionado
│   └── <ID-SERVICENOW>-<slug>/   # DADOS (ignorado). Ex.: HIS-2026-1234567-validacao-cpf, INC12345678-timeout
│       ├── 000-goal.md
│       ├── 010-analysis.md
│       ├── 020-implementation-standards.md
│       ├── 030-plan.md
│       ├── 050-execution.md
│       ├── 999-status.md     # TO_DO | IN_PROGRESS | DONE | FAILED | BLOCKED
│       └── refs/             # arquivos de referência DESTA tarefa
├── inbox/                    # DADOS (ignorado): área de “colar e organizar” (ver §5)
└── backups/                  # DADOS (ignorado): gerado por backup.sh
```

### Decisões de adaptação ao readme

- **Nome da pasta da tarefa**: o readme usa `yyyy-mm-dd-sequence`. Proponho usar o **ID do item no ServiceNow** + slug curto, pois é a chave que você já usa no dia a dia. O prefixo já indica o tipo:

  | Prefixo | Tipo | Exemplo de pasta |
  |---------|------|------------------|
  | `HIS-` | História | `HIS-2026-1234567-validacao-cpf` |
  | `BUG-` | Defeito | `BUG-2026-1234567-timeout-consulta` |
  | `TAR-` | Tarefa | `TAR-2026-1234567-ajuste-log` |
  | `INC` | Incidente | `INC12345678-erro-batch` |
  | `TSK` | Tarefa de incidente | `TSK12345678-reprocessar-lote` |

  Link do item, datas e o campo **Pai** (ex.: um `TSK` aponta para o seu `INC`) ficam em `000-goal.md`. Regra: a pasta é criada para o item em que você realmente atua; `TSK` só ganha pasta própria se tiver trabalho próprio, senão fica registrado dentro da pasta do `INC`.
- **`refs/` por tarefa**: material específico da tarefa (prints, logs, e-mails, specs) fica junto dela.
- **Conhecimento transversal** vai para `memory-bank/`, e a tarefa só o referencia por link.
- Acrescentar `BLOCKED` ao status (comum em cenários com dependência de outros times).
- Acrescentar `tasks/_INDEX.md` gerado por `scripts/gerar-indices.sh` (tabela ID, título, status, data) para visão rápida. Ele é gerado no workspace e **não** é versionado; o que é versionado é o esqueleto vazio em `_skeleton/tasks/`.

## 5. Estratégia de migração (copiar e colar → organizar)

Como você pode colar conteúdo no workspace, o fluxo será via `inbox/`:

1. Você cola arquivos/pastas antigas em `inbox/<nome-livre>/` (sem se preocupar com organização).
2. Você pede: *“organize o inbox”*.
3. O agente, para cada item:
   - **Classifica**: é de uma tarefa (ID identificável) ou conhecimento geral?
   - **Propõe** o destino (`tasks/<ID>/refs/` ou `memory-bank/<seção>/`) em uma tabela **antes de mover**.
   - Após sua aprovação, move/converte para Markdown, adiciona links cruzados e remove do inbox.
   - Registra o que fez em `inbox/_LOG.md`.
4. Arquivos binários (PDF, docx, xlsx, imagens) são mantidos como estão; o agente cria um `.md` ao lado com resumo + metadados.

Ordem sugerida de migração: **(1)** links HTML → **(2)** tarefas em andamento → **(3)** base de conhecimento → **(4)** tarefas antigas concluídas (opcional, em lote).

## 6. Página HTML de URLs

- Colar o HTML em `inbox/links/` e pedir conversão.
- Saída: `memory-bank/0700-links/` com arquivos por categoria (ex.: ambientes, ferramentas de gestão, repositórios, documentação, monitoramento), cada link como `- [Nome](url) – quando usar`.
- O HTML original é mantido (cópia) para continuar usando no navegador; opcionalmente o agente **gera o HTML a partir do Markdown**, tornando o `.md` a fonte única da verdade.
- Regra: o agente nunca grava URLs com tokens/credenciais embutidas.

## 7. Fluxos de trabalho do agente

| Gatilho (você diz) | O agente faz |
|--------------------|--------------|
| “nova tarefa <número ServiceNow> …” (você cola descrição/critérios) | Cria `tasks/<NUMERO>-slug/` com os arquivos-modelo, status TO_DO |
| “começar tarefa 1234” | Lê goal + refs, atualiza análise e plano, status IN_PROGRESS |
| “registrar progresso” | Atualiza `050-execution.md` (o que foi feito, decisões, pendências) |
| “concluir tarefa 1234” | Status DONE + **proposta de promoção** de aprendizados ao memory-bank |
| “organize o inbox” | Fluxo da §5 |
| “update memory bank” | Revisa/atualiza seções afetadas |
| “resumo para daily” | Lista tarefas IN_PROGRESS/BLOCKED, feito ontem, próximos passos |
| “qual o link de X?” | Busca em `0700-links/` |

Fim de sessão: o agente lembra de rodar `scripts/backup.sh` (e commit local, se permitido). **Nunca** de `git push` para fora do ambiente do cliente.

## 8. Fases de implementação

| Fase | Entrega | Critério de pronto |
|------|---------|--------------------|
| 0 | Decisões abertas (§9) respondidas | Teste de persistência feito no ambiente do cliente (§3.2), política de dados confirmada, forma de carregar rules no Copilot/StackSpot validada (§3.3) |
| 1 | **CONCLUÍDA.** **Kit (camada A)** em `coding-agent-kit/`: `AGENTS.md`, `rules/` (0100–0600, 9999), templates de tarefa, `nova-tarefa.sh`, `gerar-indices.sh`, `backup.sh`, pontes para Copilot/Claude/Cline e texto para StackSpot. Sem dado do cliente | Scripts testados em cópia temporária (WSL/bash): criação de tarefas HIS/INC/TSK, validação de ID, bloqueio de duplicado, índice e backup. **Ainda não testado**: um agente real carregando as rules (ver §11) |
| 1a | Repositório/workspace `devspace-lab-codiagent`: `devfile.yaml`, `.che/`, `.vscode/`, `.gitignore`, `.gitattributes`, `README.md`, `init-workspace.sh`, `_skeleton/` (§3.4). Git local inicializado, sem remoto e sem commit | `devfile.yaml` válido; `init-workspace.sh` testado em cópia temporária (idempotência e marcador); `git check-ignore` confirma que os dados são ignorados e o kit não. **Ainda não testado**: criar o workspace de fato no Dev Spaces |
| 1b | Criar o workspace no Dev Spaces do cliente a partir da URL do Git (ou levar o kit por copiar e colar) e testar lá. **Ensaio no Dev Spaces do lab (28/11/2026):** kit levado com `oc cp` para `/projects/coding-agent-kit`, `init-workspace.sh` rodou e o marcador **sobreviveu a parar/iniciar** (storage `per-user`, PVC de 10 Gi). Falta repetir no ambiente do cliente | Workspace sobe, `postStart` roda, teste de persistência passa, backup funciona |
| 2 | Migração dos **links HTML** | Links navegáveis por categoria no memory-bank |
| 3 | Migração das **tarefas ativas** | Cada tarefa ativa com pasta, status e refs |
| 4 | Migração da **base de conhecimento** | Seções 0100–0600 preenchidas com o essencial, com links cruzados |
| 5 | Rotinas: `_INDEX.md`, resumo de daily, promoção de conhecimento | Usadas em 1 sprint real |
| 6 | Revisão e ajuste das rules com base no uso | Retrospectiva curta, rules v1.0 |

## 9. Decisões em aberto (preciso de você)

Respondidas: backlog (ServiceNow), formatos de ID, hospedagem do kit (`github.ibm.com`), agentes no ambiente do cliente (StackSpot AI e Copilot), idioma (pt-BR), sem push para remoto no ambiente do cliente. Restam:

1. **Persistência do workspace do cliente**: faça o teste da §3.2 (criar arquivo, reiniciar, rodar `init-workspace.sh`; `git --version`). Dá para baixar arquivos pela IDE? Quem controla o `devfile.yaml` de lá? *No Dev Spaces do lab o teste já passou (marcador mantido após parar/iniciar, storage `per-user`), mas isso **não vale para o cliente**, que pode ter outra política.*
2. **Como o repositório chega ao Dev Spaces do cliente?** O Dev Spaces consegue clonar `github.ibm.com` (rede e credencial)? Se não, o kit vai por copiar e colar e o `devfile.yaml` é colado/importado manualmente.
3. **Política de dados** (**validada**, informada pelo usuário): os dados submetidos aos assistentes vão ao serviço corporativo da IBM configurado para o ambiente, e não são enviados intencionalmente às APIs públicas dos fornecedores; os agentes (Claude Code, Codex, Cline) são só interfaces clientes da API corporativa provisionada pela IBM. O fluxo completo (endpoint, localização e fornecedor do modelo, terceiros, integrações, retenção e uso) foi validado e os **dados sensíveis de incidentes e tarefas estão autorizados**. A `0600-seguranca` foi atualizada: autoriza dados de clientes (CNPJ, nomes, valores) **só com o endpoint corporativo configurado**, mantém a proibição de credenciais e de dados reais em arquivos do kit. *Registrar fonte e data da confirmação. Confirmar se vale também para Copilot e StackSpot AI, caso usem outro endpoint.*
4. **Versões e recursos**: o Copilot do cliente é Chat no VS Code/IntelliJ ou também tem modo agente? O StackSpot AI é usado por plugin ou pelo portal? Isso define §3.3.
5. **Volume e tipo** do material atual: quantas tarefas ativas e quais formatos (md, docx, pdf, e-mails, prints)?
6. **Stack técnica** da squad (linguagens, frameworks, pipelines) para `0200-arquitetura` e `0500-padroes`.

## 10. Riscos

| Risco | Mitigação |
|-------|-----------|
| Perda de dados por storage efêmero no ambiente do cliente | Storage persistente (§3.2), `backup.sh` no fim de cada sessão, backup em local aprovado pelo cliente |
| Vazamento de dado do cliente para o repositório externo (camada A) | Separação A/B (§3.1), `.gitignore` de dados, nome neutro, placeholders no kit, varredura de termos do cliente e `git add -n .` antes de qualquer push do kit |
| Dado do cliente enviado a LLM não aprovado | Política validada (§9.3) para o endpoint corporativo; `0600-seguranca` exige esse endpoint, bloqueia credenciais e dados reais no kit |
| Copilot/StackSpot não seguem as rules como os agentes do lab | Instruções curtas e explícitas (§3.3), fluxos por comando simples, testar no ambiente do cliente na Fase 1b antes de migrar dados |
| Sem commit local no ambiente do cliente (sem histórico) | `_CHANGELOG.md` por tarefa mantido pelo agente |
| Kit diverge entre lab e ambiente do cliente | Alterações nas rules sempre no kit (A), e depois copiadas para o ambiente do cliente; versão no `AGENTS.md` |
| Memory bank cresce e estoura o contexto do LLM | Arquivos curtos, `_INDEX.md` por seção; a regra de leitura carrega índices e só abre o que for relevante (em vez de “ler tudo”, como no readme) |
| Modelo local pequeno (qwen2.5-coder:3b) classifica mal | Só afeta o lab. No ambiente do cliente a organização usa Copilot/StackSpot |
| Rules divergentes entre agentes | Fonte única em `AGENTS.md` + `rules/`, demais arquivos só apontam |

## 11. Próximo passo imediato

0. **Feito:** repositório Git local `devspace-lab-codiagent` inicializado (sem remoto e sem commit), com kit, devfile, README e `.gitignore` de dados (§3.4). Falta: revisar, fazer o primeiro commit, criar o repositório privado em `github.ibm.com`, `git remote add origin <url>` e `git push -u origin main`. Antes do push, conferir `git status`, `git add -n .` e a varredura de termos do cliente.
1. Você: criar o workspace no ambiente do cliente e fazer o teste de persistência (§3.2, [README](../README.md)); responder §9.1, §9.2 e §9.4.
2. Você: revisar o kit em `coding-agent-kit/` (comece por `AGENTS.md` e `rules/0600-seguranca.md`).
3. Teste com agente real (fecha o critério da Fase 1): abrir o kit em um agente do lab, pedir `nova tarefa HIS-2026-0000001 teste` e conferir se ele segue as rules.
4. Fase 1b: levar o kit ao ambiente do cliente e repetir o teste com Copilot e StackSpot.
