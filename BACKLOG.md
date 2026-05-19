# Backlog — claude-code-framework

> Última atualização: 2026-05-19 (audit projeto downstream → CE7/CE8/CE9/CE10 adicionados para reduzir boilerplate do CLAUDE.md)

## Pendentes

### Fase 1 — Context Engineering & Orquestração (inspirado GSD)

| ID | Item | Sev. | Impacto | Superfície | Destino | Compat. | Tipo | Est. | Deps | Origem |
|----|------|------|---------|-----------|---------|---------|------|------|------|--------|
| CE7 | **Auto-geração das tabelas de Skills e Agents no CLAUDE.md**: marcadores `<!-- skills-table:start/end -->` envolvem região auto-gerada a partir do frontmatter de cada SKILL.md/agent.md. Frontmatter ganha `default-required:` e `trigger:`. `scripts/gen-registry.sh` (overwrite) gera as tabelas; setup chama in-place; update Fase 5b detecta divergência e oferece aplicar. Override via seção opcional `## Skills — overrides do projeto`. Elimina drift estrutural (CLAUDE.md hoje mostra 20 skills enquanto system-reminder lista 50+). Detalhes em `.claude/item-specs/CE7.md`. | 🟠 | 👤 Usuário | 🔺 Fluxo | 📦 Projeto | ⚠️ Migravel | Feature | 12h | — | Audit projeto downstream 2026-05-19 |
| CE8 | **Framework defaults via `@import`**: blocos boilerplate do CLAUDE.template (Output/concisão, scope guardrail, PR rules, skills-as-prerequisite, modelos para sub-agents, orquestração de agents) movidos para `defaults/{nome}.md` (novo diretório, strategy `overwrite`). CLAUDE.template referencia via `@.claude/framework-defaults/{nome}.md`. Setup copia os defaults; update mantém sincronizados (overwrite). Reduz CLAUDE.template de 435→~200 linhas (alvo do `Simplify.md` 2d-residuo) e propaga atualização de estilo central via `/update-framework`. Cobre sugestões 1, 5, 7, 8, 10, 13 do audit. | 🟠 | 👤 Usuário | 🔺 Fluxo | 📦 Projeto | ⚠️ Migravel | Refactor | 10h | CE9 (para projetos antigos) | Audit projeto downstream 2026-05-19 |
| CE9 | **Content patches direcionados a CLAUDE.md (exceção ao `manual`)**: hoje a Fase 3.2b aplica content patches apenas em arquivos `structural` — CLAUDE.md (strategy `manual`) fica de fora e só recebe adições, nunca remoções (AUDIT_DETAILS l.117). Resultado: CLAUDE.md velhos só crescem. Estender a Fase 3.2b para tratar CLAUDE.md como **exceção explícita**: quando o migration declara um content patch com `target: CLAUDE.md`, o update mostra diff ("este bloco foi extraído para `defaults/X.md` — remover daqui e adicionar a linha `@.claude/framework-defaults/X.md`?") e aplica só com aprovação do dev. Mantém a invariante "CLAUDE.md nunca é alterado silenciosamente" mas habilita migração guiada de blocos. **Cobre dois grupos de blocos:** (a) blocos extraídos para `defaults/` por CE8 (novos `@import`); (b) **blocos legados que já saíram do `CLAUDE.template.md` mas ainda estão presentes em projetos antigos** — confirmado em audit downstream: RPI, classificação Pequeno/Médio/Grande/Complexo, context budget table, scope guardrail, contagens, etc. (sintomas 2/3/4/5 do audit). Migration declara `target: CLAUDE.md` + bloco + ação (remover / substituir / referenciar skill). Pré-requisito do CE8 para projetos antigos. | 🟠 | 👤 Usuário | 🔺 Fluxo | 📦 Projeto | ⚠️ Migravel | Feature | 8h | — | Audit projeto downstream 2026-05-19 |
| CE10 | **Polimento CLAUDE.template — worktrees, verificação proativa, antes de commitar**: (1) seção "Worktrees e subagents" separar regras (framework) de comandos shell (operacional); (2) "Verificação proativa (início de sessão)" reduzir parte universal para `defaults/` e manter `{Adaptar}` só para regras de domínio; (3) "Antes de commitar" consolidar como pointer puro para skill `definition-of-done` (remover duplicação de checklist). Cobre sugestões 9, 11, 12. | 🟡 | 👤 Usuário | 🔺 Fluxo | 📦 Projeto | ✅ Aditivo | Refactor | 3h | CE8 | Audit projeto downstream 2026-05-19 |

### Fase 2 — Autonomia & Automação

| ID | Item | Sev. | Impacto | Superfície | Destino | Compat. | Tipo | Est. | Deps | Origem |
|----|------|------|---------|-----------|---------|---------|------|------|------|--------|
| AU5 | **Skill `/babysit-pr`**: após abrir o PR, entra em loop de monitoramento via `gh`: detecta falhas de CI (lê logs, analisa causa, propõe fix com commit), quality gates reprovados, comentários de reviewer (responde com raciocínio ou aplica sugestão diretamente) e status de aprovação. Para quando PR for aprovado+merged ou dev interromper. Configurável por projeto via bloco `## PR Babysitting` no CLAUDE.md: quais checks observar, o que corrigir automaticamente vs escalar para o dev, política de merge automático. | 🟠 | 👤 Usuário | 🔺 Fluxo | 📦 Projeto | ✅ Aditivo | Feature | 16h | — | Sessão 2026-05-04 |

### Fase 3 — Skills & Agents novos

| ID | Item | Sev. | Impacto | Superfície | Destino | Compat. | Tipo | Est. | Deps | Origem |
|----|------|------|---------|-----------|---------|---------|------|------|------|--------|
| DX01 | **Skill `code-documentation` (agnóstica a linguagem e idioma)**: princípios universais (por quê > o quê) + tabela de configuração por projeto (idioma, formato, áreas) + biblioteca `EXAMPLES/<lang>.md` (JSDoc, TSDoc, docstrings Google/NumPy, rustdoc, godoc, Javadoc, PHPDoc). Setup detecta stack/idioma e injeta exemplos relevantes. Cobertura multi-nível (arquivo, classe, função, variável, tipo, bloco, TODO) com políticas ajustáveis. | 🟡 | 👤 Usuário | 🔺 Fluxo | 📦 Projeto | ✅ Aditivo | Feature | 8h | — | Revisão 2026-04-16 |

### Fase 3b — Spec Workflow Avançado (inspirado OpenSpec, cc-sdd, Spec Kit)

| ID | Item | Sev. | Impacto | Superfície | Destino | Compat. | Tipo | Est. | Deps | Origem |
|----|------|------|---------|-----------|---------|---------|------|------|------|--------|

### Fase 4 — Melhorias orgânicas

| ID | Item | Sev. | Impacto | Superfície | Destino | Compat. | Tipo | Est. | Deps | Origem |
|----|------|------|---------|-----------|---------|---------|------|------|------|--------|
| MO8 | **NPX installer**: `npx claude-code-framework@latest` como alternativa ao `install-skills.sh` | 🟠 | 👤 Usuário | ⬜ Bastidor | 📦 Projeto | ✅ Aditivo | Feature | 6h | — | GSD + cc-sdd + OpenSpec + Spec Kit |


### Fase 5 — Performance do setup/update

| ID | Item | Sev. | Impacto | Superfície | Destino | Compat. | Tipo | Est. | Deps | Origem |
|----|------|------|---------|-----------|---------|---------|------|------|------|--------|

### Operações do framework

| ID | Item | Sev. | Impacto | Superfície | Destino | Compat. | Tipo | Est. | Deps | Origem |
|----|------|------|---------|-----------|---------|---------|------|------|------|--------|

### Testes e qualidade

| ID | Item | Sev. | Impacto | Superfície | Destino | Compat. | Tipo | Est. | Deps | Origem |
|----|------|------|---------|-----------|---------|---------|------|------|------|--------|
| TQ6 | **Revisão ortográfica e de acentuação**: varrer todos os arquivos distribuídos (skills, agents, docs, templates) corrigindo erros ortográficos, acentuação faltante e inconsistências de idioma (pt-BR) | 🟡 | 👤 Usuário | ⬜ Bastidor | 🏠 Framework + 📦 Projeto | ✅ Aditivo | Docs | 2h | — | Sessão 2026-04-15 |
| OP3 | **Unificar templates-light em versão condicional**: 4 skills (spec-driven, spec-creator, backlog-update, definition-of-done) existem em versão light (templates-light/) e full (templates/) separadas. Avaliar migrar para arquivo único com lógica condicional por modo, eliminando risco de divergência silenciosa | 🟡 | 🔧 Interno | ⬜ Bastidor | 🏠 Framework | ✅ Aditivo | Refactor | 4h | MO9 | Sessão 2026-04-15 |

---

## Concluídos

| ID | Item | Concluído em |
|----|------|-------------|
| OP5 | **STATE.md gitignored por padrão (isolamento multi-dev)**: setup adiciona `.claude/specs/STATE.md` ao `.gitignore` distribuído; update detecta versões antigas com STATE.md trackeado e mostra `git rm --cached` sem executar; regra #6 do CLAUDE.template.md explicita que STATE.md e `.claude/plans/` são pessoais por dev. | v2.50.0 — 2026-05-13 |
| OP4 | **`scripts/release.sh`**: automatiza bump (VERSION + plugin.json + marketplace.json), sed de framework-tags excluindo `migrations/`, sincronia de templates, scaffold de migration e `check-sync.sh`. Commit/tag/push continuam manuais. | v2.50.0 — 2026-05-13 |
| TQ10 | **Item-specs retroativas DF13 e TQ5**: recriar os 2 orphans em `.claude/item-specs/done/` com base em CHANGELOG + git log + estado atual dos artefatos; atualizar `INDEX.md` com os links. | v2.50.0 — 2026-05-13 |
| PF7 | **Instrução compacta**: setup SKILL.md -50% (2495→1238), update -55% (1257→564), auxiliares condicionais (monorepo, Notion, auditoria, exemplos) | v2.49.0 — 2026-04-16 |
| PF1 | **Defaults inteligentes**: DETECTION_SUMMARY + confirmação rápida, pula Fase 2 se "Sim" | v2.47.0 — 2026-04-16 |
| PF2 | **Perguntas agrupadas**: 5 AskUserQuestion com options/multiSelect em vez de 20-30 texto livre | v2.47.0 — 2026-04-16 |
| PF3 | **CODE_PATTERNS paralelo**: leitura de 10-15 arquivos em paralelo | v2.47.0 — 2026-04-16 |
| PF4 | **Geração batch**: copiar templates + sed global + skills em paralelo | v2.47.0 — 2026-04-16 |
| PF5 | **Structural merge otimizado**: receita mecânica com short-circuit | v2.47.0 — 2026-04-16 |
| PF6 | **Auditoria seletiva**: guards nas categorias 6-8 | v2.47.0 — 2026-04-16 |
| MO9 | **Framework Light Edition**: modo light (~31 arquivos) vs full (~86), setup rápido (3-4 perguntas), MANIFEST com coluna Tier, templates-light/, /upgrade-framework, check-sync.sh estendido | v2.46.0 — 2026-04-15 |
| MO4 | **Git isolation por task**: branch `task/{spec-id}-t{index}` no task-runner, opt-in via briefing, merge com confirmação humana | v2.45.0 — 2026-04-15 |
| MR6 | **Promoção de artefatos duplicados entre camadas (monorepo)**: deduplicação no setup (cenário B passo E) e update (Categoria 8), interseção inteligente, promoção multi-nível | v2.44.0 — 2026-04-15 |
| MR5 | **Docs por sub-projeto em monorepo**: subsection `### Documentação por sub-projeto` no template, setup cria docs por sub-projeto, update detecta ausência | v2.43.0 — 2026-04-15 |
| SW1 | **Delta markers para brownfield**: marcadores `[ADDED/MODIFIED/REMOVED]` por RF, Passo 4c no spec-creator, instrução delta no spec-driven | v2.43.0 — 2026-04-15 |
| SW9 | **SPECS_INDEX ativo + archive**: SPECS_INDEX só ativas, SPECS_INDEX_ARCHIVE para concluídas/descontinuadas, migração automática no update | v2.43.0 — 2026-04-15 |
| MR4 | **Backlog-update com awareness monorepo (dual-mode)**: Passo 0a detecta sub-projeto, subsecções em centralizado, backlog por sub-projeto em distribuído, property Notion, submodule aviso | v2.42.0 — 2026-04-15 |
| MR3 | **Spec-creator com escopo monorepo (dual-mode)**: Passo 0d detecta sub-projeto, respeita distribuição, coluna Sub-projeto no SPECS_INDEX, property Notion, variante monorepo no template | v2.42.0 — 2026-04-15 |
| MR2 | **Setup-framework detecta monorepo**: bullet Fase 3.2, auditoria, scan 2 níveis, git submodules — gap-closing sobre MR1 | v2.42.0 — 2026-04-15 |
| MR1 | **Seção `## Monorepo` no CLAUDE.template.md**: fonte de verdade declarativa para monorepos (Estrutura, Distribuição, Convenções de camada L0/L2/L3+) | v2.39.0 — 2026-04-15 |
| DL1 | **Skill `/pr`**: preenche PR template com spec + diff e abre via `gh pr create`; distribui `.github/pull_request_template.md` via setup-framework | v2.38.0 — 2026-04-10 |
| SA4 | **Skill `/discuss`**: scout + gray areas + spec gerada ao final — passo anterior ao `/spec` | v2.37.0 — 2026-04-10 |
| DF13 | **Discovery Routing + `/quick`**: triagem pré-spec (quick task / spec única / multi-spec) + slash command `/quick` para fast-path sem spec | v2.36.0 — 2026-04-10 |
| AU4 | **Crash recovery / skill `/resume`**: retomada estruturada após crash/timeout via STATE.md + slash command + lógica de rename no update | v2.34.0 — 2026-04-10 |
| TQ5 | **Seções obrigatórias nas 16 skills distribuídas** (hard fail no validate-structure.sh) | v2.31.0 — 2026-04-10 |
| SW7 | **Seção `## Restrições inegociáveis` no PROJECT_CONTEXT.md** | v2.31.0 — 2026-04-10 |
| TQ4 | **Validação estrutural de skills e agents**: `validate-structure.sh` com checks de frontmatter, seções obrigatórias e MANIFEST — integrado ao CI | v2.30.0 — 2026-04-09 |
| OP2 | **Remover arquivos dead-weight da distribuição**: `CLAUDE.template.md`, `SPECS_INDEX.template.md`, `MIGRATION_TEMPLATE.md` e migrations históricas removidos dos templates; update distribui só migrations do gap atual | v2.30.0 — 2026-04-09 |
| AU1 | **Stuck detection**: loop detection no task-runner com diagnóstico estruturado | v2.29.0 — 2026-04-09 |
| SA2 | **Agent `plan-checker`**: valida cobertura do execution-plan contra RFs e critérios da spec | v2.29.0 — 2026-04-09 |
| SA3 | **Agent `debugger`**: coleta contexto de falha e produz diagnóstico estruturado com hipóteses ranqueadas | v2.33.0 — 2026-04-10 |
| SA1 | **Skill `/map-codebase`**: análise paralela de stack, arquitetura, convenções e concerns — 4 dimensões, confidence level, alimenta PROJECT_CONTEXT.md | v2.28.0 — 2026-04-09 |
| CE5 | **Refinar critérios de classificação "Pequeno"**: substituir `<30min` por critérios estruturais (`sem nova abstração, sem mudança de schema`) em spec-creator, spec-driven, execution-plan, prd-creator, CLAUDE.template.md e docs | v2.25.0 — 2026-04-09 |
| TQ1 | **Repo de teste automatizado**: `scripts/test-setup.sh` simula setup em repo fake (39 checks) + CI job | v2.25.0 — 2026-04-09 |
| TQ2 | **Validate-tags em CI**: já rodava em PRs via `ci.yml` — confirmado e documentado | v2.25.0 — 2026-04-09 |
| TQ3 | **Testes de sincronia source↔template**: `check-sync.sh` ampliado com checks non-md + MANIFEST completeness (68+6+70 verificações) | v2.25.0 — 2026-04-09 |
| CE2 | **Waves paralelas**: terminologia unificada Fase→Wave, wave derivation explícito no execution-plan, conexão direta com context-fresh | v2.25.0 — 2026-04-09 |
| CE4 | **Research phase**: skill `research/README.md` com protocolo de 6 eixos, formato de saída estruturado, integração com execution-plan e spec-driven | v2.25.0 — 2026-04-09 |
| CE1 | **Context-fresh execution**: agent `task-runner.md` + skill `context-fresh/README.md` com protocolo de orquestração, waves e briefing template | v2.24.0 — 2026-04-09 |
| CE3 | **Resume/state machine**: STATE.md com seção "Execução ativa" (fase, entry/exit criteria, log de transições) + gates em spec-driven e definition-of-done | v2.24.0 — 2026-04-09 |
| SW2 | **Spec state machine**: gates de transição de status (rascunho→aprovada→em andamento→concluída) com critérios explícitos em spec-driven | v2.24.0 — 2026-04-09 |
| SW5 | **Task graph com dependências**: seção "Grafo de dependências" no TEMPLATE.md (Task/Depende de/Arquivos/Tipo/Paralelizável) | v2.24.0 — 2026-04-09 |
| — | (framework nasceu em 2026-03-31, backlog criado em 2026-04-03) | — |

---

## Descartados

Itens que foram avaliados e descartados conscientemente — mantidos aqui para evitar reabrir a mesma discussão no futuro.

| ID | ~~Item~~ | Descartado em | Motivo |
|----|----------|--------------|--------|
| AU3 | ~~**Auto-advance**: avançar automaticamente para a próxima task após completar~~ | 2026-04-09 | Conflita com a filosofia de revisão humana entre tasks — automação cega remove o controle do dev sobre o fluxo. O framework prioriza disciplina e revisão, não execução autônoma sem intervenção. |
| MO2 | ~~**Web dashboard**: visualização de progresso via interface web~~ | 2026-04-09 | Contra a filosofia markdown-first do framework. `backlog.md` e `STATE.md` já são o dashboard. Adicionar uma camada web cria dependência de infra sem benefício claro. |
| MO5 | ~~**Slack/Discord integration**: rotear perguntas do agent para o dev via chat~~ | 2026-04-09 | Fora do escopo do framework — é feature de produto diferente. O framework não é um agente autônomo que precisa escalar dúvidas; é um conjunto de skills e specs para uso interativo. |
| MO7 | ~~**i18n das skills**: suporte a múltiplos idiomas nas skills~~ | 2026-04-09 | Skills são instruções para o Claude (LLM), não UI para usuário final. O Claude processa qualquer idioma sem tradução de skill — a i18n não gera valor real aqui. |
| CE6 | ~~**Auto-commit atômico por task**: hook ou skill que commita automaticamente após cada task completar + rodar verify~~ | 2026-04-09 | Mesma filosofia de AU3 — automação cega remove o controle do dev sobre o que vai para o histórico do git. O dev deve decidir o que commita e como agrupa as mudanças. |
| SW3 | ~~**EARS format para requirements**: formato Event-Action-Result-State para RFs mecanicamente verificáveis~~ | 2026-04-10 | Overhead acadêmico. Claude entende linguagem natural — formato EARS não agrega valor mensurável. |
| OP1 | ~~**Monitoramento do ecossistema**: GitHub Action semanal que detecta novos releases e registra `🔔` no ECOSYSTEM.md~~ | 2026-04-10 | Framework-internal sem valor para usuários. GitHub Action para detectar releases de concorrentes é overhead de manutenção sem retorno. |
| DF4 | ~~**Decisão sobre adotar EARS para requirements**~~ | 2026-04-10 | Decisão sobre adotar EARS — descartada junto com SW3. |
| SW6 | ~~**Arquivar specs concluídas em subdiretório separado** (`.claude/specs/archive/`)~~ | 2026-04-16 | Já implementado — `.claude/specs/done/` (setup) + `SPECS_INDEX_ARCHIVE.md` (SW9 v2.43.0) cobrem 100% do escopo. |
| DF5 | ~~**Spec state machine rígida (OpenSpec) ou flexível (atual)**~~ | 2026-04-16 | Decisão tomada no SW2 (v2.24.0) — gates rígidos por instrução (PARAR e completar) sem enforcement de CI. Meio-termo já implementado. |

---

## Sugestão de execução

Ordem recomendada para os itens pendentes, agrupada por impacto e interdependências.

### Wave 1 — Redução de boilerplate no CLAUDE.md (audit downstream 2026-05-19)

| Ordem | ID | Motivo |
|-------|-----|--------|
| 1 | **CE9** | Content patches direcionados a CLAUDE.md — pré-requisito de CE8 para projetos antigos não ficarem com defaults duplicados. Mexe em update-framework (mecânica core). |
| 2 | **CE7** | Auto-gen das tabelas de Skills/Agents — maior alavanca (elimina drift estrutural). Independente de CE8/CE9 tecnicamente, mas ganho real só com CE9 disponível para projetos antigos. Spec em `.claude/item-specs/CE7.md`. |
| 3 | **CE8** | Framework defaults via `@import` — depois que CE9 existe, mover blocos boilerplate para `defaults/` e reduzir CLAUDE.template para ~200 linhas. |
| 4 | **CE10** | Polimento worktrees/verificação proativa/antes de commitar — encadeia após CE8 (mesmos arquivos). |

### Wave 2 — Qualidade e manutenção

| Ordem | ID | Motivo |
|-------|-----|--------|
| 1 | **TQ6** | Revisão ortográfica — sem deps, qualidade geral. |
| 2 | **OP3** | Unificar templates-light em condicional — elimina divergência. Deps: MO9 ✅. |

### Wave 3 — Autonomia de fluxo

| Ordem | ID | Motivo |
|-------|-----|--------|
| 1 | **AU5** | Skill `/babysit-pr` — muda significativamente o fluxo pós-PR do dev; independente, sem deps. |

### Wave 4 — Distribuição e escala (quando houver demanda)

| ID | Nota |
|----|------|
| **DX01** | Skill `code-documentation` agnóstica — aditivo, roda em paralelo. Spec completa em `.claude/item-specs/DX01.md`. |
| **MO8** | NPX installer (maior impacto em adoção) |

> **Princípio:** Wave 1 primeiro porque muda artefatos que tudo consome. Waves 3-4 podem rodar em paralelo conforme demanda.

---

## Decisões futuras

| ID | Decisão | Gatilho para reavaliar | Recomendação | Ref |
|----|---------|----------------------|--------------|-----|
| DF1 | Adotar Pi SDK como runtime (como GSD v2) ou manter pure-markdown | ⚠️ Gatilho atingido (CE1-CE3 ✅) — avaliar limitações em uso real agora | Começar pure-markdown; migrar para SDK só se necessário | Análise GSD |
| DF2 | Manter compatibilidade apenas com Claude Code ou expandir multi-runtime | Quando houver demanda real de usuários usando OpenCode/Gemini | Focar em Claude Code; abstrair só se demanda justificar | MO1 |
| DF3 | Integrar com GSD como layer complementar ou competir | ⚠️ Gatilho atingido (CE1-CE3 ✅) — medir se orquestração própria é suficiente em uso real agora | Evoluir independente; documentar como coexistir | Análise GSD |
| AU2 | Implementar cost tracking (tokens/custo por task) — e se sim, via mecanismo manual ou hook, e onde armazenar | Quando Claude Code expor metadados de uso nativamente (token count por chamada via hook ou API) | Não implementar agora: log persistente cresce indefinidamente sem política de rotação; escrita manual pelo Claude é imprecisa; aguardar suporte nativo | Análise GSD |
| SW4 | Substituir diagrama ASCII no DESIGN_TEMPLATE.md por Mermaid (sequence, component, ER) | Quando renderers Mermaid forem ubíquos (Notion nativo, editores locais) ou quando projetos reportarem ASCII insuficiente para comunicar designs complexos | Não implementar agora: ASCII já funciona e o Claude produz correto; Mermaid cria dependência de renderer e o Claude às vezes gera sintaxe inválida; DESIGN_TEMPLATE.md já tem "Diagrama de fluxo" | cc-sdd |
| SW8 | Automatizar geração de task graph a partir de PRD aprovado — dado um PRD, gerar automaticamente specs decompostas com estimativas de complexidade e grafo de dependências (similar ao Taskmaster AI com tasks.json) | Quando o fluxo PRD → spec → execution-plan manual se mostrar lento em projetos com PRDs grandes (5+ specs) ou quando houver demanda explícita de times que usam PRD como artefato central | Fluxo atual (PRD → spec manual → execution-plan) é suficiente — a decomposição manual força o dev a pensar nas dependências, o que tem valor. Automação faz sentido só se a escala justificar | Taskmaster AI |
| DF7 | **Drift Detection (spec↔código)**: detectar quando o código divergiu da spec após a implementação — similar ao `/speckit.sync` do GitHub Spec Kit (bidirecional: code changes atualizam spec e vice-versa) | Quando spec-validator reportar falsos negativos frequentes (spec aprovada mas código já evoluiu além dela) ou quando projetos reportarem specs desatualizadas como dor | Avaliar primeiro como extensão do agent `spec-validator` existente: adicionar check de drift baseado em `git log` e diff do código relevante vs spec, com aprovação humana para qualquer sync | GitHub Spec Kit + AWS Kiro |
| DF8 | **Steering Files com MCP Pointers (antes de implementar SW7)**: em vez de constitution estático, steering files apontam para fontes externas via MCP (ADRs, READMEs, wikis) — agents seguem os pointers e sempre leem a versão atual da fonte | Avaliar antes de implementar SW7 — se pointers MCP forem adotados, a implementação de SW7 muda significativamente | Se MCP estiver bem integrado no projeto (ex: Notion), pointers fazem sentido. Se não, constitution estático (SW7 atual) é suficiente. Decidir por projeto, não framework | AWS Kiro + GitHub Spec Kit |
| DF9 | **Spec Syntax Validation em CI**: comando/check que valida estrutura obrigatória das specs (seções, delta markers bem formados) antes de merge — similar ao `openspec validate --strict` | Quando times reportarem specs mal estruturadas chegando em review ou quando SW1 (delta markers) for implementado e precisar de enforcement | Implementar como extensão do `verify.sh` ou job de CI separado. Custo baixo se specs já seguem template — valor alto em times distribuídos | OpenSpec + cc-sdd |
| DF10 | **Cross-Spec Contradiction Detection**: detectar automaticamente quando duas specs paralelas têm requirements conflitantes, responsabilidades duplicadas ou interface mismatches — crítico para monorepo (MR1-MR4) | Quando monorepo support (MR1-MR4) estiver implementado e times reportarem conflitos entre specs de sub-projetos | Implementar como extensão do agent `spec-validator` — ao validar uma spec, cruzar com specs ativas de outros sub-projetos. Custo de LLM por validação | GitHub Spec Kit (MAQA extension) |
| DF11 | **Community Marketplace de skills e extensions**: catálogo formal (`catalog.json`) de skills/agents contribuídos pela comunidade, com versionamento, descoberta e governance — similar ao catálogo do GitHub Spec Kit com 50+ extensões | Quando houver base de usuários ativa contribuindo customizações e quando o NPX installer (MO8) estiver implementado | Arquitetura já suporta (skills são markdown isolados); falta registry, versionamento e processo de submissão. Começar simples: repositório `claude-code-framework-community` com README de submissão | GitHub Spec Kit |
| DF12 | **Custom Schema / Artifacts Mandatórios por Domínio**: definir que certos tipos de change exigem artifacts extras antes de implementar — ex: mudança em auth exige `threat-model.md`, mudança em schema exige `migration-plan.md` | Quando domínios como security ou DBA reportarem que suas skills são ignoradas ou executadas after-the-fact em vez de before | Integrar com skills de domínio existentes (security, DBA): skill define quais artifacts são mandatórios; spec-driven verifica presença antes de avançar para implementation | cc-sdd |
| DF14 | **Tagged Task Lists (parallel feature tracks)**: sistema de tags que organiza tasks em contextos isolados por feature/branch/milestone, com IDs independentes por tag — permite trabalho paralelo em múltiplas tracks sem conflito de state | Quando times reportarem dificuldade de gerenciar múltiplas specs em andamento simultâneo ou quando STATE.md ficar confuso com múltiplos trabalhos paralelos | Implementar como extensão do STATE.md: seção "Tracks ativos" com tag + spec ativa + task atual por track. Cada wave do execution-plan pode ser uma track | Taskmaster AI |
| MO3 | **Skill `/milestone`**: agrupar specs em milestones com tracking de progresso e release notes automáticas | Quando projetos reportarem dificuldade de rastrear o que vai pra uma entrega específica (10+ specs no ciclo) | Não implementar agora: backlog.md já serve para agrupamento informal; precisa definir como milestones funcionam em Notion mode (propriedade? database separada?) antes de implementar | Análise GSD |
| SW10 | **Campos customizados por projeto em specs**: tabela `### Campos customizados` no CLAUDE.md onde o projeto declara campos extras — `/spec` e `/backlog-update` preenchem automaticamente | Quando projetos reportarem que `{Adaptar:}` é insuficiente | `{Adaptar:}` no setup já cobre a maioria dos casos. Campos customizados adicionam superfície de configuração. | worktree pensive-colden |
| DF15 | **Fallback de centralização para specs em submodules**: quando specs são distribuídas e o sub-projeto é git submodule, oferecer criar spec na raiz em vez de dentro do submodule (evita commit em repo separado). Hoje o Passo 0d avisa mas não oferece alternativa — o dev pode escolher "root" manualmente | Quando times reportarem friction com specs em submodules ou quando MR4 for implementado e o mesmo pattern se aplicar ao backlog | Oferecer choice: "dentro do submodule" vs "na raiz (fora do padrão distribuído)" — não implementar antes de ter feedback real | MR3 |
| MO6 | **Distribuição em outros editores (Cursor, Copilot, Windsurf)**: adaptar instalação e ativação do framework para editores que não são Claude Code — cada editor tem seu mecanismo próprio (`.cursorrules`, `.github/copilot-instructions.md`, `.windsurfrules`) e não suporta features específicas do Claude Code (`@` imports, frontmatter de agents, CLAUDE.md automático no contexto) | Quando houver demanda real de usuários nesses editores — hoje o framework foi projetado especificamente para Claude Code | Antes de implementar: (1) mapear quais features do framework dependem exclusivamente do Claude Code vs quais são portáveis; (2) definir o que seria "suporte parcial" (só skills markdown) vs "suporte completo" (agents, setup, update); (3) avaliar se vale manter dois modos ou criar um fork separado — risco de diluir o foco e aumentar a superfície de manutenção | cc-sdd + OpenSpec |

---

## Detalhes por item

Ver [`.claude/item-specs/INDEX.md`](.claude/item-specs/INDEX.md) — índice completo com pendentes e concluídos.

---

## Legenda

Referência para classificar itens ao adicionar ou revisar o backlog.

| Coluna | Valor | Significado |
|--------|-------|-------------|
| **Sev.** | 🔴 | Crítico — bloqueia uso real |
| | 🟠 | Alto — impacto significativo |
| | 🟡 | Médio — melhoria relevante |
| | ⚪ | Info — baixo impacto |
| **Impacto** | 👤 Usuário | Beneficia quem usa o framework no dia a dia |
| | 🔧 Interno | Beneficia o processo/tooling sem ser visível ao usuário |
| | 💰 Negócio | Impacto em custo, adoção ou escala |
| **Superfície** | 🔺 Fluxo | Muda artefato, template ou fluxo que o dev toca — fazer antes de itens que dependem desses artefatos |
| | ⬜ Bastidor | Roda por baixo sem mudar como o dev trabalha (automação, CI, agent novo independente) |
| **Destino** | 📦 Projeto | Beneficia quem instala o framework num projeto real |
| | 🏠 Framework | Beneficia o desenvolvimento/manutenção do próprio framework |
| **Compat.** | ✅ Aditivo | Só adiciona — projeto desatualizado continua funcionando, zero interferência entre branches |
| | ⚠️ Migrável | Muda artefatos existentes, mas update-framework guia a migração; projeto antigo fica funcional porém divergente |
| | ❌ Breaking | Quebra sem intervenção manual — exige migration guide explícito no release |

**Fase** = agrupamento temático (por área de feature). Não define ordem de execução.
**Wave** (seção "Sugestão de execução") = ordem de prioridade de implementação. Wave 1 primeiro porque muda artefatos que outros itens consomem.
