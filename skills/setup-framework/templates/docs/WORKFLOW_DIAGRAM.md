<!-- framework-tag: v2.55.0 framework-file: docs/WORKFLOW_DIAGRAM.md -->
# Workflow do Claude Code Framework

Como o framework funciona — do setup inicial ao uso diário e atualizações. Resumo conciso; para detalhes, ver as skills e docs específicas referenciadas.

---

## Visão geral

```
claude-code-framework (repo)
    │
    │  /setup-framework  (primeira vez)
    │  /update-framework (atualizações posteriores)
    ▼
PROJETO DO USUÁRIO
├── CLAUDE.md, PROJECT_CONTEXT.md, SPECS_INDEX.md
├── .claude/{agents, skills, specs, prds}/
├── docs/
└── scripts/
```

---

## 1. Setup (`/setup-framework`)

Wizard interativo que implanta o framework num repositório existente.

1. **Fase 0** — verifica pré-requisitos (templates acessíveis, working dir limpo).
2. **Fase 1** — analisa o repositório: detecta stack/linguagem, monorepo, ferramentas de teste, CI/CD, DB, comandos. **Não pergunta** o que consegue inferir do filesystem.
3. **Fase 2** — questionário condicional (só roda se Fase 1.8 confirmou "ajustar"). Pergunta nome, domínio, modelo de specs, fases do roadmap, skills, opt-in de PRD/prompts portáveis.
4. **Fase 3** — geração de arquivos: CLAUDE.md, SPECS_INDEX, conventions, skills, agents, scripts, docs, hooks pré-commit.
5. **Fase 4** — sugestões de skills customizadas (esqueleto opcional).
6. **Fase 5** — relatório final com pendências (placeholders não resolvidos, hooks pendentes, etc.).

Detalhes em `skills/setup-framework/SKILL.md`.

---

## 2. Uso diário (fluxo spec-driven)

O fluxo padrão para qualquer demanda não-trivial:

1. **Receber demanda** do usuário.
2. **Triagem** (`spec-driven` § Triagem) — classificar em **Trivial / Pequeno / Médio / Grande / Complexo**.
   - **Trivial** → commit direto, sem spec.
   - **Pequeno** → spec light + entrada no backlog.
   - **Médio+** → spec completa + execution-plan + (se Grande/Complexo) design doc + research.
3. **Localizar/criar spec** via `SPECS_INDEX.md` (modo repo) ou `notion-search` (modo Notion). Se não existe, `/spec` cria.
4. **Validação pré-implementação** — abrir arquivos mencionados na spec, confirmar premissas, listar divergências. Spec desatualizada = corrigir spec primeiro.
5. **TDD** — escrever testes que validam cada critério de aceitação (red).
6. **Implementar** — código mínimo para passar (green), seguindo as skills de domínio pertinentes.
7. **Verify** — `bash scripts/verify.sh` + Definition of Done.
8. **Fechar spec** — checkboxes marcados, status `concluída`, mover para `done/`, atualizar índice.
9. **PR** — `/pr` abre Pull Request com descrição preenchida.

Para **Médio+ com sub-agents**: dispatch via `context-fresh` (uma task por sub-sessão, briefing completo, sessão principal integra).

Detalhes em `skills/spec-driven/README.md`.

---

## 3. Agents (auditoria sob demanda)

Agents são sub-sessões autônomas read-only que retornam relatórios. **Nunca aplicam fix direto** — quem decide o que fazer com o achado é a sessão principal.

| Quando | Agent |
|---|---|
| 3+ arquivos modificados, refator | `code-review` |
| Auth/payments/middleware tocados | `security-audit` (sempre) |
| Antes de mover spec para `done/` | `spec-validator` (sempre) |
| Falha durante implementação | `debugger` |
| Queries pesadas, pré-release | `performance-audit` |
| Páginas públicas, meta tags | `seo-audit` |
| 2+ componentes visuais modificados | `component-audit` |
| Mudanças em deploy/CI/Docker | `infra-audit` |
| Início de sessão, scripts/configs | `dx-audit` |
| Após testes, antes de commit | `coverage-check` |
| Gaps de coverage identificados | `test-generator` |
| Refatoração a partir de findings | `refactor-agent` |
| Sub-agent em loop de retry | `stuck-detector` |
| Despachado por context-fresh | `task-runner` |
| Ao concluir feature, cobertura PRD→specs | `product-review` |
| Sob demanda, status do backlog | `backlog-report` |

Detalhes em `CLAUDE.md` § "Agents" (tabela auto-gerada).

---

## 4. Update (`/update-framework`)

Atualiza o framework de uma versão para outra, respeitando customizações do projeto.

1. **Fase 0** — localizar source do framework, validar repositório, detectar versão instalada e modo (full/light/Notion).
2. **Fase 1** — comparar versão instalada com source, classificar mudanças via MANIFEST (overwrite / structural / manual / skip).
3. **Fase 2** — mostrar resumo, pedir confirmação. `--dry-run` para aqui.
4. **Fase 3** — aplicar por estratégia. Sub-fases especiais: 3.8 (cleanup de placeholders legados), 3.9 (portable opt-in).
5. **Fase 4/4b/4c** — condicionais: monorepo, Notion, PRDs.
6. **Fase 5** — gerar `UPDATE_REPORT.md` + auditoria de completude (5b).

Cada fase carrega-se sob demanda (`phases/*.md`) — SKILL.md é só orchestrator curto.

Detalhes em `skills/update-framework/SKILL.md`.

---

## 5. Ciclo completo

```
[Framework dev (repo)] ─push tag→ [Marketplace/clone] ─/setup→ [Projeto]
                                                                    │
                                                              dia-a-dia
                                                                    │
                                                       (Specs, código, PRs)
                                                                    │
                                              [Nova versão lançada] ◄┤
                                                       │
                                                /update-framework
                                                       │
                                                  Projeto atualizado
```

Specs e código viram fonte de feedback para o framework dev — auditorias regulares, item-specs, e mudanças (Onda 1/2/3) refletem aprendizados do uso real.

---

## 6. Estratégias de atualização (resumo MANIFEST)

| Estratégia | Comportamento | Aplicada em |
|---|---|---|
| **overwrite** | Substitui direto, sem perguntar | Plugin, migrations, scripts internos |
| **structural** | Compara H2/H3; adiciona novas, remove obsoletas, não toca conteúdo intra-seção | Agents, skills, docs, templates de spec |
| **manual** | Mostra diff, dev decide | CLAUDE.md, PROJECT_CONTEXT.md, scripts adaptados |
| **skip** | Nunca toca | Specs, backlog, STATE.md, customizações 100% do projeto |

Mudanças intra-seção em arquivos `structural` viram **content patches** no `migrations/v{X}-to-v{Y}.md`, aprovados patch-a-patch durante o update.

---

## 7. Notion (integração opcional)

Quando o projeto opta por specs no Notion (via MCP):

1. Setup detecta MCP configurado, pergunta pela URL da database.
2. Gera seção `## Integracao Notion (specs)` no CLAUDE.md (URL, data source ID, templates por complexidade).
3. `/spec` cria página no Notion via `notion-create-pages`.
4. `/backlog-update done` atualiza status via `notion-update-page`.
5. Para ler spec: `notion-fetch` com Page ID do `SPECS_INDEX.md`.

Detalhes em `docs/NOTION_INTEGRATION.md`.
