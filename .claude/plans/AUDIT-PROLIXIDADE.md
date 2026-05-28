# Plano — Auditoria de Prolixidade (rastreamento)

> **Source:** auditoria 3-agent (general-purpose × 3, opus) rodada em 2026-05-28 sobre `CLAUDE.template + framework-defaults`, `docs distribuídos` e `skills + agents distribuídos`.
> **Total bruto:** ~75 findings. Categorias: verbosidade, ambiguidade, gap de execução, desperdício de contexto.
> **Status:** Ondas 1 e 2 concluídas (~25 findings); ~50 ainda pendentes.

## Como usar este plano

- Atacar **Onda 1.5 antes de Onda 3** — bugs reais (ambiguidade, gap) têm impacto > polish.
- Cada item: `[ID]` `[esforço P/M/G]` título → ação concreta.
- Marcar `[x]` ao concluir + commit hash entre parênteses.
- Esforço: **P** ≤30min, **M** 30min-2h, **G** 2h+.

---

## ✅ Concluído

### Onda 1 — Bugs reais (release v2.54.0)

- [x] Triagem unificada **Trivial / Pequeno / Médio / Grande / Complexo** em `spec-driven` § Triagem (`6d62f00`, `664cdf7`)
- [x] `/quick` removido — era circular (`6d62f00`)
- [x] Setup substitui `{src}/{ext}/{frontend}/{backend}/{tests}/{DB}` na instalação + update faz cleanup retroativo (`27a9540`)
- [x] Setup valida `{Adaptar:}` residuais + update detecta e reporta (`27a9540`)
- [x] DoD `verify.sh`: removida falsa garantia (`6d5b0bf`)
- [x] `spec-driven` § Execute: "Carregar APENAS X" corrigido (`6d5b0bf`)
- [x] `/resume` "Quando NÃO usar" corrigido (`6d5b0bf`)

### Onda 2 — Alavancas grandes (PR #93, será release v2.55.0)

- [x] Portable prompts → `docs/portable/` + opt-in no setup + update detecta legado (`cdbb730`)
- [x] `SPEC_DRIVEN_GUIDE` apêndices A/B consolidados (-608 linhas) (`1f86832`)
- [x] `prd-creator` split SKILL.md (299) + PROTOCOL.md lazy (`d349ee6`)
- [x] Blocos `<!-- Exemplo concreto -->` removidos de 4 skills (`d4da4cf`)
- [x] `testing/README.md` code blocks multi-stack removidos (1048 → 615) (`2b4ea14`)
- [x] Fix-up Item 5: code-quality, golden-tests, api-testing, logging exemplos language-specific (`a265a85`, `3d6685e`)

---

## ⏳ Pendente — Onda 1.5 (bugs reais que escaparam)

> 15 itens. Ambiguidades, gaps de execução e inconsistências que mudam comportamento do modelo. **Atacar antes de Onda 3.**

### Onda 1.5 — CLAUDE.template + framework-defaults

- [x] **F3-CT [P]** Regra 4 "Não assumir" conflita com Auto Mode → reformular: "surfacear ambiguidades que mudam escopo ou contrato externo; decisões internas reversíveis: escolher e seguir."
- [x] **F4-CT [M]** TDD duplicado entre CLAUDE.md regra e skill `testing` → enxugar regra do CLAUDE.md para 1 linha pointing à skill.
- [x] **F7-CT [P]** Ordem de precedência sugere rodar 9 skills sempre → adicionar condicionais inline (research só se Grande, discuss só se gray area, etc.).
- [x] **F8-FD [P]** `orchestration.md` 3 exemplos para mesma ideia "testes antes" → cortar para 1.
- [x] **F9-FD [P]** `orchestration.md` "plano mental não conta" repetido 2x → manter 1 ocorrência.
- [x] **F11-FD [M]** `proactive-verification.md` (4 linhas) "validar antes" sem como → ou fechar gap com instruções, ou remover (já implícito em spec-driven).
- [x] **F13-FD [P]** `pr-rules.md` regra "NUNCA push direto" repetida 2x → manter 1.

### Onda 1.5 — Docs distribuídos

- [x] **F6-D [P]** `SETUP_GUIDE.md` "Rodar o spec-validator" sem dizer como → adicionar exemplo de invocação ("peça ao Claude `rode o agent spec-validator em FEAT-42`").
- [x] **F17-D [M]** `SETUP_GUIDE.md` strategy `structural` mal explicada → reescrever: "Compara H2/H3, adiciona/remove seções, nunca modifica texto dentro de seções (intra-seção vira content patch no migration)."
- [x] **F18-D [P]** `SPEC_DRIVEN_GUIDE.md` lifecycle persistido com etapas duplicadas e PR draft sem dono → numerar corretamente, explicitar quem cria draft.
- [x] **F23-D [P]** `MIGRATION_GUIDE.md` "content patches intra-secao surfaced via migration" vago → reformular concreto.

### Onda 1.5 — Skills + agents

- [x] **F7-SA [P]** `spec-driven` "Safety valve: tasks inline >5 steps" sem definir "tasks inline" → reformular com critério verificável.
- [x] **F26-SA [P]** `spec-driven` "sem marcador delta → inferir do contexto" sem critério → "tratar como `[ADDED]` exceto se a spec menciona arquivo existente."
- [x] **F28-SA [P]** `agents/debugger.md` "Resolução típica" sugere ação que agent (read-only) não executa → renomear para "Indicação para dev/orquestrador" ou "Próximo passo recomendado".
- [x] **F30-SA [P]** `agents/debugger.md` critério contraditório ("heurística geral, não dado real") → eliminar ou substituir.

---

## ⏳ Pendente — Onda 2.5 (alavancas médias)

> 10 itens. Cortes de 50-300 linhas cada. Mesmo perfil de Onda 2 mas escala menor.

- [x] **F2-CT [M]** CLAUDE.template "Mindset por domínio" (6 blocos placeholder ~250 tokens recorrentes) → 1 linha + `{Adaptar: regras específicas}`.
- [x] **F5-CT [M]** CLAUDE.template "Regras de código" (18 linhas, prosa motivacional) → 4-5 bullets secos.
- [x] **F15-CT [M]** CLAUDE.template "Estrutura" (28 linhas ASCII) → reduzir comentários inline ou mover para `docs/STRUCTURE.md`.
- [x] **F16-CT [P]** CLAUDE.template "Padrões" sobrepõe com "Comandos" e "Mindset" → cortar seção.
- [x] **F18-CT [G]** CLAUDE.template seção `## Monorepo` em projetos single-repo (até 40 linhas mortas) → setup detecta e remove seção quando single-repo.
- [x] **F8-D [G]** `SETUP_GUIDE.md` 5 dos 7 cenários de wizard são redundantes → manter Node + Monorepo, remover demais (-150 linhas).
- [x] **F9-D [M]** `SETUP_GUIDE.md` FAQ inflado (14 entradas) → respostas em 1-2 linhas com link.
- [x] **F10-D [M]** Notion duplicado em 4 docs → consolidar em `NOTION_INTEGRATION.md`, outros docs referenciam.
- [x] **F12-SA [G]** `update-framework/SKILL.md` (746 linhas, slash command) → dividir em SKILL.md curto + `phases/*.md` lazy. **Deferido para PR próprio** — refactor grande, requer design cuidadoso da chained Read.
- [x] **F10-SA [M]** `spec-driven` "Padrão do backlog" (40 linhas de tabelas) → mover para `backlog-update`; spec-driven referencia.

---

## ⏳ Pendente — Onda 3 (polish)

> 25 itens. Refinamentos incrementais; valor por item menor mas ganho cumulativo relevante.

### Onda 3 — itens originalmente listados

- [x] **O3-1 [M]** Cortar "Por quê" antes da regra nos 5/6 framework-defaults (`orchestration`, `model-selection`, `output-concision`, `proactive-verification`, `pr-rules`) → ir direto à regra.
- [x] **O3-2 [M]** `WORKFLOW_DIAGRAM.md` (398 linhas ASCII art) → converter para listas numeradas; manter só diagrama de visão geral.
- [x] **O3-3 [G]** Templates `ACCESS_CONTROL`, `ARCHITECTURE`, `SECURITY_AUDIT` — **executado (esqueleto seletivo):** ACCESS_CONTROL 242→81 linhas, ARCHITECTURE 208→75 linhas (esqueletos puros sem prescrição de stack); SECURITY_AUDIT mantido na íntegra (OWASP Top 10 + API + LLM = padrão da indústria, compactar perderia valor real).
- [x] **O3-4 [P]** Consolidar `SKILLS_MAP.md` (dependências) + `SKILLS_GUIDE.md` (catálogo) com cross-reference clara → eliminar overlap.
- [x] **O3-5 [P]** Eliminar duplicação `spec-driven` § Pós-implementação vs `definition-of-done` § Validação final → DoD vira fonte única, spec-driven aponta.

### Onda 3 — adicionais da auditoria

- [x] **F6-CT [P]** Meta-instruções "NÃO editar entre marcadores" carregadas toda sessão → mover para comentário HTML.
- [x] **F10-CT [P]** `model-selection.md` tabela detalhada (decorativa, sempre cai em "sonnet") → 4 linhas secas.
- [x] **F12-FD [P]** `pre-commit-gates.md` "Na dúvida, rodar de novo" → cortar (defensive prosa).
- [x] **F17-CT [P]** Regra STATE.md "Ao iniciar sessão → ler" sem critério de "sessão real" → "Antes de implementar qualquer item → ler STATE.md".
- [x] **F19-FD [P]** `orchestration.md` "Regras de delegação" com justificativas redundantes → cortar.
- [x] **F20-CT [P]** "Regras absolutas de segurança" mistura genérico + específico, sem mencionar como verificar → adicionar pointer único para agent `security-audit`.
- [x] **F2-D [M]** `SPEC_DRIVEN_GUIDE` seções "Por que..." excessivas (cenários, parágrafos justificando regras) → colapsar em 1 frase + link.
- [x] **F7-D [P]** `SPEC_DRIVEN_GUIDE` "Impacto no consumo de tokens" (cenário inteiro de venda) → cortar; doc é referência, não pitch.
- [x] **F11-D [P]** `MIGRATION_GUIDE.md` notas 2.4-2.5 stale → esvaziar; manter só pointer para `migrations/`.
- [x] **F12-D [M]** `TROUBLESHOOTING.md` baixo sinal — **decisão confirmada de manter** (wontfix): as 7 entradas cobrem casos não-óbvios reais (templates não encontrados, conflict CLAUDE.md no update). Auditoria errou — audiência FAQ ≠ audiência troubleshooting. Reabrir só se virar dead.
- [x] **F15-D [M]** `SKILLS_GUIDE.md` estrutura repetitiva 27x → tabela `Skill | Resumo | Trigger | Output`.
- [x] **F19-D [P]** `SPEC_DRIVEN_GUIDE` 15 referências bibliográficas → manter 3 core (Lost in the Middle, Context Rot, Task Interference).
- [x] **F20-D [P]** `SPEC_DRIVEN_GUIDE` "Resumo dos componentes" tabela final duplica seções anteriores → cortar ou substituir por TOC.
- [x] **F21-D [M]** `VERIFY_HOOK.md` linha 48 JSON inline ilegível (380+ chars) → mover hook para `.claude/hooks/sensitive-warn.sh`.
- [x] **F22-D [P]** `SETUP_GUIDE.md` tabelas detectado/perguntado (20 linhas) → colapsar em 2 bullets.
- [x] **F24-D [P]** `CONCEPTUAL_MAP.md` tabela "Referência cruzada" duplica SKILLS_MAP → cortar; manter pointer.
- [x] **F25-D [G]** `PRD_PORTABLE_PROMPT` + `BUG_INVESTIGATION_PORTABLE_PROMPT` — **goal alcançado por Onda 2** (opt-in no setup + cleanup retroativo no update). Mover para repo separado seria refinamento adicional sem ganho material.
- [x] **F2-SA [P]** `spec-driven` context windows hardcoded (tabela stale) → reformular sem números concretos.
- [x] **F4-SA [P]** Duplicação `spec-driven` § Pós-implementação vs DoD (já em O3-5).
- [x] **F8-SA [P]** Mesma duplicação acima (consolidar com O3-5).
- [x] **F14-SA [P]** `agents/debugger.md` regra "stuck-detector" repetida 3x → manter 1 ocorrência.
- [x] **F16-SA [M]** `security-review` Backend+Frontend split — **executado (opção A — split):** `security-review/` (145 linhas mistas) virou `security-review-backend/` (118 linhas) + `security-review-frontend/` (66 linhas). Cada skill com trigger específico; regras universais duplicadas em vez de criar 3ª skill -common. Atualizações em cascata: MANIFEST, CLAUDE.template (+ mirror), README, agents/security-audit, SPEC_EXAMPLE, VERIFY_HOOK, context-fresh, update-framework phases, sensitive-warn.sh, templates-light/CLAUDE.md. Tabela de skills regenerada via gen-registry.sh.
- [x] **F19-SA [M]** "Quando NÃO usar" — auditado: apenas 3 skills com 4+ bullets (context-fresh, research, discuss), todos bullets úteis. Nenhuma ação necessária — os bullets óbvios criticados pela auditoria já haviam sido removidos em ondas anteriores.
- [x] **F20-SA [P]** `execution-plan` "Mapa de arquivos" sem dizer como descobrir → adicionar instrução.
- [x] **F21-SA [P]** `spec-driven` PR draft com comandos `gh` inline → mover para skill `pr`; spec-driven só referencia.
- [x] **F22-SA [P]** `agents/security-audit` output template completo com placeholders (risco de copy-paste literal) → versão enxuta (regras de estrutura).
- [x] **F27-SA [M]** `pr/SKILL.md` Passo 0 verboso (50+ linhas de validações) → tabela `Check | Comando | Falha → ação`.

---

## Estratégia de execução sugerida

1. **Mergear PR #93** (Onda 2 oficial → release v2.55.0).
2. **Atacar Onda 1.5** numa branch própria (`feat/onda1.5-bugs-residuais`). 15 itens, esforço total ~3-5h. Release v2.55.1 (patch).
3. **Atacar Onda 2.5** numa branch própria. 10 itens, esforço total ~6-10h. Release v2.56.0 (minor).
4. **Atacar Onda 3** em PRs por agrupamento temático (não tudo de uma vez). ~25 itens. Spread ao longo de algumas releases patch.

> Total estimado: ~50 findings × ~30min médio = ~25h de trabalho. Distribuído em ~3-5 PRs ao longo de algumas semanas, evita PR enorme e mantém revisão fácil.

## Notas

- Re-auditar após Onda 1.5 + Onda 2.5 (provavelmente já cobre 80% do problema percebido).
- Onda 3 vale fazer parcialmente até "fadiga marginal" — alguns itens são tão pequenos que não justificam release dedicada.
- IDs no formato `F{N}-{CT|FD|D|SA}` referenciam o finding original na auditoria de prolixidade (CT=CLAUDE.template, FD=framework-defaults, D=docs, SA=skills+agents).
