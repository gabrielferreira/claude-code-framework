# CLAUDE.md — claude-code-framework (desenvolvimento)

Este arquivo e para quem **desenvolve o framework**. NAO e copiado para projetos — projetos recebem o `CLAUDE.template.md` customizado pelo setup.

@.claude/TASK_CHECKLIST.md

## O que e este projeto

Framework de harness engineering para desenvolvimento assistido por AI. Configura o harness — CLAUDE.md, skills, agents, verificacoes e contexto — que governa como o Claude Code opera num projeto. Gera estrutura completa via `/setup-framework` e mantém atualizado via `/update-framework`. Suporta Notion nativo via MCP.

## Estrutura do repo

```
claude-code-framework/
├── CLAUDE.md                  ← ESTE ARQUIVO (dev do framework)
├── CLAUDE.template.md         ← Fonte do CLAUDE.md distribuido (templates/CLAUDE.md e o mirror)
├── PROJECT_CONTEXT.md         ← Template de contexto
├── SPECS_INDEX.template.md    ← Fonte do SPECS_INDEX.md distribuido (templates/SPECS_INDEX.md e o mirror)
├── MANIFEST.md                ← Fonte de verdade: o que vai pro projeto e como
├── VERSION                    ← Versao atual (semver)
├── .claude-plugin/
│   └── plugin.json            ← Manifesto para instalacao via plugin
├── agents/                    ← Agents source (copiados como overwrite)
├── skills/
│   ├── setup-framework/       ← Skill de setup (inclui templates/)
│   │   └── templates/         ← Copia de todos os arquivos que vao pro projeto
│   ├── update-framework/      ← Skill de update
│   ├── spec-creator/          ← Skill /spec (dual-mode: repo + Notion)
│   ├── backlog-update/        ← Skill /backlog-update (dual-mode)
│   └── {outras}/              ← Skills de dominio (testing, code-quality, etc.)
├── .claude/
│   ├── plans/                 ← Planos aprovados (persistidos apos aprovacao)
│   ├── item-specs/            ← Specs detalhadas de itens do backlog
│   ├── dev/                   ← Guias internos de processo (RELEASE, BACKLOG_GUIDE, AUTHORING)
│   └── TASK_CHECKLIST.md      ← Checklist de verificacao por tarefa
├── docs/                      ← Docs source
├── specs/                     ← Templates de spec (TEMPLATE.md, DESIGN_TEMPLATE.md)
└── scripts/
    ├── verify.sh              ← Copiado pro projeto (manual)
    ├── reports.sh             ← Copiado pro projeto (manual)
    └── install-skills.sh      ← NAO copiado — instalacao pessoal
```

## Posicao do framework-tag

Arquivos distribuidos levam `<!-- framework-tag: vX.Y.Z framework-file: {path} -->`: **linha 1** (sem frontmatter) ou **primeira linha apos o `---`** (skills/agents com frontmatter YAML). Arquivos **nao distribuidos** (fora do MANIFEST, `skip`, ou internos como `CLAUDE.md`/`MANIFEST.md`/`.claude/dev/*`/`.claude/item-specs/*`) **nao levam tag**.

> Detalhes (tabela completa, lista de internos, code fences) em [`.claude/dev/AUTHORING.md`](.claude/dev/AUTHORING.md).

## MANIFEST.md

E a fonte de verdade sobre o que vai pro projeto e com qual estrategia:
- **overwrite** — substitui direto (agents, templates de spec, plugin.json)
- **structural** — preserva conteudo customizado, adiciona/remove secoes (skills, docs)
- **manual** — mostra diff, nunca aplica sozinho (scripts, CLAUDE.md, PROJECT_CONTEXT.md)
- **skip** — nunca toca (backlog, specs do projeto, STATE.md)

Consultar o MANIFEST antes de adicionar qualquer arquivo novo ao framework.

## Arquivos que NAO vao pro projeto

| Arquivo | Proposito |
|---|---|
| `CLAUDE.md` (este) | Dev do framework |
| `README.md` | Documentacao do repo |
| `scripts/install-skills.sh` | Instalacao pessoal |
| `.claude-plugin/plugin.json` | Vai como overwrite (e do framework, nao do projeto) |
| `.claude/plans/` | Planos aprovados — referencia de decisoes de design, interno do framework |
| `.claude/dev/` | Guias internos de processo (release, backlog, autoria) |

Documentados no MANIFEST na secao "Scripts do framework (nao copiados)".

## Conventional Commits (obrigatorio)

Todos os commits seguem Conventional Commits. O processo de release depende disso para detectar o bump correto. **Idioma:** prefixos em inglês (`feat:`, `fix:`, etc.), mensagem em português do Brasil (pt-BR). Branches e PR titles também em pt-BR.

| Prefixo | Quando | Bump |
|---|---|---|
| `feat:` | Funcionalidade nova (skill, agent, campo, secao) | minor |
| `fix:` | Correcao de bug ou instrucao errada | patch |
| `docs:` | Documentacao (README, SETUP_GUIDE, etc.) | patch |
| `refactor:` | Reestruturacao sem mudar comportamento | patch |
| `release:` | Commit gerado pelo processo de release | — |
| `feat!:` ou `BREAKING CHANGE` | Mudanca incompativel | major |

## Versionamento e release

Quando o usuario pedir para publicar, criar tag, fazer release (ou qualquer variacao) — executar o processo automaticamente, sem perguntar "quer que eu faca?". Mostrar a analise + bump sugerido; pausar so em ambiguidade real. O **bump conta apenas o que chega ao usuario final** (skills, agents, templates, docs/scripts distribuidos); mudancas internas (BACKLOG, item-specs, CI, `.claude/dev/`, TASK_CHECKLIST) nao disparam release. Bump semantico: `feat`→minor, `fix`/`docs`/`refactor`→patch, breaking→major.

> **Processo completo (validacao pre-release, `scripts/release.sh`, geracao de migration, checklist pos-release) em [`.claude/dev/RELEASE.md`](.claude/dev/RELEASE.md). SEMPRE ler esse arquivo antes de qualquer release/tag/publish — nao executar de memoria.**

## Fluxo de desenvolvimento

**Regra de branch:** nunca commitar diretamente na main. Todo trabalho acontece em branch separada e entra via Pull Request revisado.

1. Criar branch a partir da main: `git checkout -b feat/nome-da-feature` (ou `fix/`, `docs/`, etc.)
2. **Sub-agents que editam arquivos SEMPRE rodam em worktree isolada** — nunca editar direto no working directory compartilhado. Usar `isolation: "worktree"` ao chamar agents com escrita, ou criar worktree manual: `git worktree add ../worktree-nome branch`. Agents que editam na worktree principal contaminam a branch errada se outra sessao estiver ativa.
3. Fazer as mudancas nos sources (sources + templates em sincronia — ver TASK_CHECKLIST.md item 1)
4. Atualizar MANIFEST se adicionou/removeu arquivo (ver TASK_CHECKLIST.md item 2)
5. Antes do PR, perguntar ao usuario se quer rodar as validacoes localmente:
   ```bash
   bash scripts/validate-tags.sh && bash scripts/check-sync.sh && bash scripts/test-setup.sh
   ```
   Os tres scripts rodam automaticamente no CI (GitHub Actions) em todo push/PR na main, mas rodar antes localmente evita feedback loop lento.
6. Commitar com Conventional Commits e abrir Pull Request para main
7. Aguardar CI passar e revisao antes de mergear
8. Release (processo acima) — feito na main apos merge

## Planos aprovados

Apos um plano ser aprovado (ExitPlanMode aceito), salvar em `.claude/plans/{ID}-{descricao}.md` no repo. Exemplo: `.claude/plans/MO9-light-edition.md`.

Planos sao referencia de decisoes de design — nao sao distribuidos para projetos (nao estao no MANIFEST). Servem para que sessoes futuras entendam o raciocinio por tras de implementacoes complexas.

## Auditorias

Ao rodar auditoria de "problemas nao mapeados" no framework (especialmente com agents Explore), ler `.claude/AUDIT_ANTIPATTERNS.md` antes de reportar achados. O arquivo lista falsos positivos ja investigados, com o segundo arquivo que os invalidou — evita repetir as mesmas especulacoes. Se um achado novo sobreviver a revisao, registrar ali o "segundo arquivo" que confirmou.

## Regras

> Para a checklist completa de verificação durante execução de tarefas, ver `@.claude/TASK_CHECKLIST.md` (carregado automaticamente).

1. **Testar mudancas num repo real** antes de publicar. Instalar via `install-skills.sh` e rodar `/setup-framework` ou `/update-framework` num repo de teste.
2. **Agents sao read-only.** Todos tem `worktree: false`. Se criar agent que edita codigo, marcar `worktree: true`.
3. **O framework nao configura MCP.** Setup/update apenas usam o MCP Notion se ja estiver configurado. Nunca pedir token ou configurar autenticacao.
4. **CLAUDE.md do projeto e intocavel por overwrite.** Sempre `manual` — mostrar diff, nunca aplicar sozinho.
5. **Agents definem `model:` no frontmatter.** Ao criar ou editar agent, escolher modelo pela complexidade:
   - `opus` — raciocinio profundo, consequencia real de erro (ex: security). Usar com parcimonia.
   - `sonnet` — checklists estruturados, analise com heuristicas claras. Default recomendado para novos agents.
   - `haiku` — leitura e formatacao sem julgamento complexo.
   Regra pratica: se o agent tem checklist com thresholds numericos → sonnet. Se precisa correlacionar findings ou julgar severidade → opus. Se so le e formata → haiku.
   Incluir `model-rationale:` no frontmatter com 1 frase justificando a escolha (ex: `model-rationale: checklist com thresholds numericos, sem julgamento subjetivo`). Isso garante rastreabilidade e facilita revisao.
6. **Skills devem ter exemplos concretos.** Toda skill deve conter pelo menos 1 exemplo concreto por bloco de codigo, alem dos placeholders `{Adaptar:...}`. Placeholders sozinhos nao sao suficientes — o exemplo concreto serve de referencia para quem customiza no projeto.
7. **Docs portaveis sincronizados com skills.** Quando editar `skills/prd-creator/SKILL.md` ou `prds/PRD_TEMPLATE.md`, verificar se `docs/portable/PRD_PORTABLE_PROMPT.md` precisa da mesma mudanca. Mesmo padrao para `docs/portable/BUG_INVESTIGATION_PORTABLE_PROMPT.md` ↔ `skills/bug-investigation/SKILL.md`. Os portaveis sao **opt-in a partir de v2.55.0** (instalados so se o dev confirmar no setup), mas ficam no repo do framework como source of truth para quem opta.

## Autoria e diretrizes de implementacao

Principios que guiam toda implementacao no framework, mais os checklists de autoria de artefatos:

- **3 cenarios obrigatorios** — toda feature que toca artefatos distribuidos deve funcionar em projeto novo, re-run do setup e update-framework.
- **Dual-mode** — skills de spec/backlog (`spec-creator`, `backlog-update`, `spec-driven`) operam em repo e Notion.
- **Monorepo** — scan ate 2 niveis, submodules nunca configurados automaticamente, docs por sub-projeto.
- **Backward compatibility** — single-repo nao ve mudancas de monorepo; marcadores delta sempre aditivos.
- **Releases via PR** e **migrations nao corrompem code fences** (excluir `migrations/` do sed de tags).
- **Padrao para criar agents** (frontmatter, secoes, severidade, tools por tier) e **criar skills** (frontmatter, secoes obrigatorias, exemplos concretos).

> **Detalhes completos em [`.claude/dev/AUTHORING.md`](.claude/dev/AUTHORING.md). Ler antes de criar/editar agent, skill, ou implementar feature que toca artefatos distribuidos.**

## Gestao do BACKLOG.md

O `BACKLOG.md` e o roadmap do framework — auto-contido, com **7 secoes fixas** (Pendentes, Concluidos, Descartados, Sugestao de execucao, Decisoes futuras, Detalhes por item, Legenda). Specs detalhadas vivem em `.claude/item-specs/` (indice em `INDEX.md`); o BACKLOG so aponta pro INDEX.

> **Processo completo (estrutura das 7 secoes, classificacao de colunas Sev/Impacto/Superficie/Destino/Compat., Fase vs Wave, como adicionar/concluir/descartar item, formato de item-spec) em [`.claude/dev/BACKLOG_GUIDE.md`](.claude/dev/BACKLOG_GUIDE.md). Ler antes de mexer no backlog ou nas item-specs.**

### Ao iniciar sessao de desenvolvimento do framework

Ler o BACKLOG.md — especialmente a secao "Sugestao de execucao" — para saber o proximo item a implementar. Para itens com spec, ler `.claude/item-specs/{ID}.md` (indice em `.claude/item-specs/INDEX.md`). Nao perguntar "o que fazer?" se o backlog ja tem a resposta.

## Notion (integracao nativa)

Skills `/spec` e `/backlog-update` suportam Notion via MCP. O setup detecta templates da database e gera a secao `## Integracao Notion (specs)` no CLAUDE.md do projeto.

Para testar: precisa de MCP Notion configurado no Claude Code com acesso a uma database de teste.

## Como testar

1. Clonar um repo de teste (ou criar um vazio)
2. Instalar skills: `./scripts/install-skills.sh`
3. No repo de teste: `/setup-framework` → verificar que tudo foi gerado
4. Fazer uma mudanca no framework, bumpar versao
5. No repo de teste: `/update-framework` → verificar que detecta diferenças e aplica corretamente
