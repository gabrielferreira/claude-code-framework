<!-- framework-tag: v2.54.0 framework-file: docs/SKILLS_GUIDE.md -->
# Skills Guide — Catálogo de skills

> Skills formam a camada de *expertise* do harness — checklists por dominio que o Claude Code consulta antes de agir.
> Tabela compacta de todas as skills distribuidas. Para dependencias e ordem de execucao, consultar `docs/SKILLS_MAP.md`.

---

## Fluxo (skills `⛔ Sempre`)

| Skill | Quando | Output |
|---|---|---|
| `spec-driven` | Antes de implementar qualquer item nao-trivial | Triagem (Trivial/Pequeno/Medio/Grande/Complexo) + fluxo determinado |
| `spec-creator` (`/spec`) | Ao formalizar item em spec | `.claude/specs/{id}-spec.md` ou pagina no Notion |
| `execution-plan` | Item Medio+ (3+ arquivos ou 1h+) | `.claude/specs/{id}-plan.md` com waves |
| `testing` | Vai escrever/modificar testes | Testes com TDD, cobertura por nivel (unitario/integracao/E2E) |
| `definition-of-done` | Vai finalizar entrega | Spec fechada, STATE resetado, verify.sh limpo |
| `docs-sync` | Vai commitar | Docs atualizados refletindo o codigo |
| `backlog-update` (`/backlog-update`) | Vai atualizar backlog | Item adicionado/movido/concluido |
| `security-review-backend` | Vai criar/modificar rota, endpoint ou service | Checklist OWASP backend aplicado |
| `security-review-frontend` | Vai criar/modificar componente, view ou fetch | Checklist input/render/timeout aplicado |
| `dba-review` | Vai mexer em tabelas, migrations ou queries | Schema/index/transaction validados |
| `resume` (`/resume`) | Sessao caiu (crash/timeout/context limit) | STATE.md lido, contexto restaurado |

## Fluxo conversacional / discovery

| Skill | Quando | Output |
|---|---|---|
| `discuss` (`/discuss`) | Feature com gray areas, dominio novo, escopo vago | Spec gerada com decisoes consolidadas |
| `research` | Item Grande/Complexo, dominio novo | `.claude/specs/{id}-research.md` com achados |
| `prd-creator` (`/prd`) | Vai definir produto/feature nova | PRD com root cause analysis (10 passos) |
| `map-codebase` (`/map-codebase`) | Projeto desconhecido ou apos longa ausencia | Mapa visual do repo |
| `onboarding` (`/onboarding`) | Dev novo no projeto | Guia contextualizado do fluxo |
| `bug-investigation` (`/bug-report`) | Investigar bug antes de escalar para eng | Bug report estruturado com root cause |

## Fluxo de implementacao / execucao

| Skill | Quando | Output |
|---|---|---|
| `context-fresh` | Item Medio+ e projeto usa sub-agents | Briefings para despacho por wave |
| `code-quality` | Vai refatorar ou criar modulo novo | Checklist de qualidade aplicado |
| `logging` | Vai adicionar log ou try/catch | Logs estruturados, sem PII |
| `mock-mode` | Vai adicionar integracao externa ou mock | Mock fiel ao contrato real |
| `api-testing` | Vai validar contratos de API | Contratos testados + edge cases |
| `golden-tests` | Vai escrever golden/snapshot tests | Goldens com serializers de dados dinamicos |
| `ux-review` | Vai criar/modificar componente visual | UX/acessibilidade validados |
| `seo-performance` | Vai mexer em pagina publica | Meta tags + Core Web Vitals OK |
| `dependency-audit` | Vai auditar dependencias | Versoes vulneraveis identificadas |

## PR e atualizacao

| Skill | Quando | Output |
|---|---|---|
| `pr` (`/pr`) | Vai abrir Pull Request | PR aberto via `gh pr create` com body preenchido |
| `update-framework` (`/update-framework`) | Atualizar instalacao do framework | Framework atualizado, customizacoes preservadas |
| `upgrade-framework` (`/upgrade-framework`) | Migrar projeto de modo light para full | Modo upgraded aditivamente |

---

> Para descricao detalhada de cada skill, abrir o arquivo correspondente em `.claude/skills/{nome}/README.md` ou `SKILL.md`.
