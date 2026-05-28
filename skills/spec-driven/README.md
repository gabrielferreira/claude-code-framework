---
name: spec-driven
description: Classificacao de complexidade e roteamento (trivial / spec / multi-spec)
trigger: Vai implementar qualquer item não-trivial?
default-required: always
user_invocable: false
---
<!-- framework-tag: v2.54.0 framework-file: skills/spec-driven/README.md -->
# Skill: Spec-Driven Development — {NOME_DO_PROJETO}

> **OBRIGATÓRIA:** Ler ANTES de implementar qualquer feature, bug fix ou refatoração.
> Esta skill define o fluxo completo de specs, TDD e gestão de backlog.

## Quando usar

- Antes de implementar qualquer feature, bugfix ou refatoração
- Ao iniciar nova sessão de desenvolvimento
- Ao receber demanda sem spec associada

## Quando NÃO usar

- Para exploração inicial ou spike técnico sem compromisso de entrega
- Para hotfix emergencial (criar spec mínima após a entrega)
- Para documentação pura sem mudança de código

## Triagem: classificar antes de iniciar

Antes de implementar, classifique a tarefa em uma das 5 categorias. A categoria determina o nível de cerimônia (spec, plan, design doc, research).

| Categoria | Critérios | O que criar | Fluxo |
|---|---|---|---|
| **Trivial** | Typo, bump de dependência, ajuste de string/config, sem regra de negócio nova | — (nada) | Implementar → testar → verify.sh → commit → PR |
| **Pequeno** | ≤3 arquivos, sem nova abstração, sem mudança de schema, sem regra de negócio nova | Spec light + entrada no backlog | Backlog → spec → implementa → testa → commit |
| **Médio** | <10 tasks, escopo claro, sem decisão arquitetural | Spec breve + execution-plan | Backlog → spec → execution-plan → implementa → commit |
| **Grande** | Multi-componente, >10 tasks, OU domínio novo, OU decisão arquitetural | Spec completa + breakdown + design doc (opcional) | Backlog → research (recomendado) → spec → design → execution-plan (waves) → implementa → commit |
| **Complexo** | Ambiguidade alta, domínio novo, >20 tasks, OU 2+ specs filhas | PRD + decomposição em specs + design + tasks com `[P]` | Fluxo RPI (research/plan/implement) → spec → design → execution-plan (waves) → implementa → commit |

**Na dúvida, classificar para cima** (Médio vira Grande > Pequeno vira Médio).

**Safety valve:** se ao começar a planejar você enumera >5 tasks distintas ou identifica dependências complexas entre arquivos, reclassifique como Grande.

**Por que Trivial não tem backlog:** typo/bump/ajuste de string não geram aprendizado nem dependência futura. O commit já é o registro.

## Fluxo (Pequeno+): da demanda ao código

> Para **Trivial**: pular esta seção e implementar direto.

1. **Localizar a spec relevante ao domínio:**
   - **Modo Notion** (`## Integracao Notion (specs)` presente no `CLAUDE.md`): `notion-search` na database "Specs" filtrando por domínio/título. `notion-fetch` para abrir.
   - **Modo local**: consultar `SPECS_INDEX.md` na raiz do projeto.
2. **Abrir APENAS a spec identificada** no índice. Não ler todas as specs.
3. **Dentro da spec, focar na seção relevante** (ex: se é endpoint novo, ler "Critérios de aceitação" e "Arquivos afetados").
4. **Verificar status da spec:**
   - `rascunho` → perguntar antes de implementar — pode estar incompleta.
   - `descontinuada` → NÃO implementar. Verificar qual spec a substituiu.
5. **Se a spec não existe ainda:** criar conforme a categoria classificada acima.

> **Execução (Médio+):** Implementar sequencialmente seguindo a ordem do execution-plan. Se o projeto usa sub-agents: delegar cada parte seguindo `.claude/skills/context-fresh/README.md` (sessão principal planeja, orquestra e integra; sub-agents executam).

> **Gate obrigatório (Médio+):** Antes de escrever a primeira linha de código, devem existir **como arquivos no disco**:
> 1. Spec com status `aprovada` (arquivo em `.claude/specs/` ou página no Notion)
> 2. Execution plan em `.claude/specs/{id}-plan.md` (skill execution-plan) — plano na conversa ou mental não conta
> 3. Se Grande/Complexo: research em `.claude/specs/{id}-research.md` (skill research)
> 4. Se o projeto usa sub-agents: decomposição em partes com briefing completo (skill context-fresh)
>
> Se qualquer arquivo estiver faltando → **PARAR e criar.** Implementar sem artefatos persistidos é violação do fluxo.

6. **Ao criar spec nova:**
   - **Modo Notion**: a spec já fica indexada na database — sem passo de indexação extra (SW8, v2.52.0).
   - **Modo local**: adicionar entrada no `SPECS_INDEX.md` no domínio correto.
7. **Dependências entre specs:** Limite: máximo 2 specs dependentes por tarefa.
   - **Modo Notion**: usar a property "Depende de" (ou equivalente) na database.
   - **Modo local**: consultar a seção "Dependências entre specs" no final do `SPECS_INDEX.md`.

## Validação pré-implementação

Após ler a spec e ANTES de escrever código:

1. **Ler a spec** do item — em `.claude/specs/` (modo repo) ou via `notion-fetch` com a URL do Notion (modo Notion). Para localizar: `SPECS_INDEX.md` no modo local; `notion-search` por ID/título no modo Notion.
2. **Verificar o código atual** — abrir os arquivos que a spec menciona e confirmar que as premissas ainda são verdadeiras.
3. **Listar divergências** — se algo mudou, atualizar a spec ANTES de implementar.
4. **Confirmar que o item ainda faz sentido** — pode ter sido resolvido por outro item.
5. **Só então implementar.**

Se a spec assume X mas o código mostra Y → PARAR e reportar a divergência. Aguardar decisão antes de prosseguir.

## TDD obrigatório — testes ANTES de implementar

{Se o projeto usa TDD (ver seção "⛔ TDD obrigatório" no CLAUDE.md). Se a seção foi removida, seguir a política de testes do projeto.}

**Esta é a regra mais importante do projeto.** Toda implementação segue TDD rigoroso:

1. **Ler a spec** — critérios de aceitação definem os cenários de teste.
2. **Escrever os testes PRIMEIRO** — baseados nos critérios. Rodar. Todos devem FALHAR (red).
3. **Implementar o MÍNIMO** para os testes passarem (green).
4. **Refatorar** se necessário (testes continuam passando).

**Nunca implementar código e depois criar testes para cobrir.** Isso é test-after, não TDD. A ordem importa: testes que falham ANTES da implementação garantem que os testes realmente testam algo.

**Exceções:**
- **Pequeno (≤3 arquivos, sem nova abstração, sem mudança de schema, sem regra de negócio nova):** teste de regressão ANTES do fix, mas spec light é suficiente (sem spec formal completa).
- **Bug urgente em produção (<30min):** implementar fix + criar teste de regressão imediatamente após. Documentar no commit por que o teste veio depois.

## Fluxo de fases — state machine (Médio+)

Toda implementação segue uma sequência de fases com critérios explícitos de entrada e saída. O tamanho do item determina quais fases percorre:

| Fase | Entry criteria | Exit criteria | Spec status |
|------|---------------|---------------|-------------|
| `research` | Item no backlog | Achados salvos, spec rascunho criada | `rascunho` |
| `plan` | Spec existe | Spec `aprovada` + execution-plan (se Médio+) | `aprovada` |
| `execute` | Plan pronto | Todas tasks completadas | `em andamento` |
| `verify` | Código funcional | verify.sh + DoD + criteria verificados | `em andamento` → `concluída` |
| `done` | Verificação completa | Spec em done/, backlog atualizado | `concluída` |

**Fases por tamanho:**
- **Pequeno:** `execute → verify → done` (spec light serve como plan)
- **Médio:** `plan → execute → verify → done`
- **Grande/Complexo:** `research (skill research) → plan → execute (waves) → verify → done`

**Regras de transição:**
- Ao iniciar qualquer item: atualizar STATE.md seção "Em andamento" com a fase correspondente.
- Ao mudar de fase: verificar exit criteria da fase atual → atualizar fase e "O que falta" no STATE.md.
- Se exit criteria não satisfeito → **PARAR e completar** antes de avançar.

### Detalhamento das fases

**Research (sessão 1 — exploratória, Grande/Complexo):**
- Seguir protocolo da skill `.claude/skills/research/README.md`
- Investigar 6 eixos: stack, código existente, patterns de reuso, dependências, riscos, gaps
- Salvar achados em `.claude/specs/{id}-research.md` (descartável, só referência)
- Output alimenta a fase Plan: spec, design doc e execution-plan são escritos a partir dos achados
- Esta sessão vai consumir muitos tokens explorando — é esperado

**Plan (mesma sessão ou nova):**
- Criar spec, design doc e breakdown de tasks a partir do research
- Salvar como arquivos permanentes (spec.md, design.md)
- Criar execution-plan e salvar em `.claude/specs/{id}-plan.md` (skill execution-plan)
- Atualizar `STATE.md` com decisões tomadas
- O plan é artefato descartável — deletado na fase done após verificação
- **Abrir PR draft** com o execution plan como primeiro commit:
  ```bash
  git add .claude/specs/{id}-plan.md .claude/specs/{id}.md
  git commit -m "plan: {id} — execution plan"
  git push -u origin {branch}
  gh pr create --draft --title "feat: {id} — {titulo}" --body "## Execution Plan\n\nVer commits para o plano de implementação."
  ```
  O PR draft serve como: (1) histórico do plano, (2) container dos commits de implementação, (3) review incremental. O `/pr` no final atualiza o body e tira do draft.

**Execute (`/clear` ou sessão nova — contexto limpo):**
- Além do contexto base (CLAUDE.md + framework-defaults + skills pré-requisito), abrir: spec + design doc + STATE.md + `{id}-research.md` (se existe) + `{id}-plan.md`
- Implementar seguindo a ordem do execution-plan, uma parte por vez
- Se o projeto usa sub-agents: seguir protocolo de despacho da skill context-fresh (`.claude/skills/context-fresh/README.md`)

**Verify:**
- Rodar verify.sh, aplicar Definition of Done, verificar cada critério da spec 1 a 1
- Se tudo passa → transicionar para `done`

### Gates de transição de status

Antes de avançar o status de uma spec, validar o gate correspondente. Se o gate não passa → **PARAR e completar** antes de avançar.

| Transição | Gate (validar ANTES de avançar) |
|-----------|--------------------------------|
| `rascunho → aprovada` | Requisitos funcionais listados, escopo definido, critérios de aceitação testáveis |
| `aprovada → em andamento` | Execution-plan salvo em `{id}-plan.md` (se Médio+), research salvo em `{id}-research.md` (se Grande/Complexo), STATE.md "Execução ativa" preenchido |
| `em andamento → concluída` | DoD completa, verify.sh passa, spec criteria verificados 1 a 1 |
| `em andamento → parcial` | O que foi feito documentado, itens pendentes criados no backlog |
| `* → descontinuada` | Motivo documentado na spec, spec substituta referenciada (se existe) |

> **Notion mode:** o status é property da page. Os gates são os mesmos — validar antes de pedir atualização via `notion-update-page`.

### Context budget

Manter sessões de implementação abaixo de **~60-70% do context window** do modelo em uso.

| Modelo | Context window | Budget seguro (~60-70%) |
|---|---|---|
| Opus 4.6 (1M) | 1M tokens | ~600-700k |
| Opus 4.6 (200k) | 200k tokens | ~120-140k |
| Sonnet 4.6 | 200k tokens | ~120-140k |
| Haiku 4.5 | 200k tokens | ~120-140k |

> **Atenção:** Os context windows mudam entre versões. Recalcular como ~60-70% do context window atual do modelo em uso.

- **Pequeno/Médio:** cabe numa sessão só
- **Grande:** considerar 1 sessão por grupo de tasks
- **Complexo:** 1 sessão por fase (research, plan, implement) + sub-sessões por grupo de tasks `[P]`
- Usar `STATE.md` para continuidade entre sessões

## Scope guardrail — não sair do escopo

Regra: **"Está na definição da minha task? Se não, não toco."**

Durante a implementação, ideias e descobertas vão surgir. Não agir sobre elas:

1. **Melhoria ou ideia** → registrar em `STATE.md` seção "Notas" + continuar task atual
2. **Bug real encontrado** → registrar em `STATE.md` seção "Notas" ou resolver como Trivial (se aplicável — ver § Triagem)
3. **Tentação de scope creep** → criar entrada no backlog como novo item. Não misturar com a task atual

O heurístico: "Se não está nos critérios de aceitação da minha task, não entra neste commit."

## Padrão do backlog

> **Modo repo:** backlog em `.claude/specs/backlog.md`. **Modo Notion:** backlog e a propria database do Notion (Status, Fase e demais properties). Nao existe `backlog.md` local.

**Modo repo** — o `backlog.md` tem **4 seções fixas**, nesta ordem:

1. **Pendentes** — tabela com coluna `Fase`. Colunas: `ID | Fase | Item | Sev. | Impacto | Tipo | Camadas | Compl. | Est. | Deps | Origem | Spec`. Ordenado por fase e prioridade.
2. **Concluídos** — tabela compacta. Colunas: `ID | Item | Concluído em`. Mais recente primeiro.
3. **Decisões futuras** — parking lot estratégico. Colunas: `ID | Decisão | Gatilho para reavaliar | Recomendação | Ref`.
4. **Notas** — contexto relevante opcional.

### Fases do roadmap

{Adaptar: fases do projeto. Exemplo:}

| Fase | Código | Período | Foco | Severidade padrão |
|---|---|---|---|---|
| **Fase 1** | `F1` | {período} | {foco — quick wins, MVP, etc.} | {emoji} |
| **Fase 2** | `F2` | {período} | {foco — diferenciação, escala, etc.} | {emoji} |
| **Fase 3** | `F3` | {período} | {foco — expansão, otimização, etc.} | {emoji} |
| **Testes** | `T` | Paralelo | Qualidade e infra de testes | {emoji} |

### Classificações do backlog

**Severidade:**
| Emoji | Nível | Quando usar |
|---|---|---|
| 🔴 | Crítico | Bloqueia uso, segurança grave, dado incorreto |
| 🟠 | Alto | Funcionalidade quebrada ou incompleta, regra de negócio errada |
| 🟡 | Médio | Melhoria necessária, gap de UX, feature nova priorizada |
| ⚪ | Baixo | Nice-to-have, refatoração, análise futura |

**Impacto:**
| Valor | Descrição |
|---|---|
| 👤 Usuário | Usuário final percebe diretamente |
| 🛡️ Segurança | Superfície de ataque, vulnerabilidade, compliance |
| 💰 Negócio | Receita, conversão, retenção, competitividade |
| 🔧 Interno | DX, manutenibilidade, testes, docs |

**Tipo:** Feature | Bug | Segurança | Regra de Negócio | Refatoração | Testes | Docs | Análise | Infra

**Camadas:** {Adaptar: tags do projeto. Ex: FE BE DB IA DOC INF MOB}

**Complexidade:** (mesma escala da tabela "Classificar complexidade" acima)
| Emoji | Nível | Referência |
|---|---|---|
| ⚪ | Pequeno | ≤3 arquivos, sem nova abstração, sem mudança de schema, sem regra de negócio nova |
| 🔵 | Médio | <10 tasks, escopo claro |
| 🟣 | Grande | Multi-componente, >10 tasks |
| ⬛ | Complexo | Ambiguidade, domínio novo, >20 tasks |

**Estimativa:** valores definidos em `.claude/conventions/estimation.md` (escala do projeto — independente de Complexidade). Se o arquivo não existir, alertar o usuário antes de estimar.

### Regras do backlog

- Item concluído = remover de Pendentes + adicionar em Concluídos com data. Nunca riscar.
- Descrição: 1 frase, máximo 2 linhas. Sem detalhes de implementação (isso vai na spec).
- Backlog NÃO é changelog.
- `Última atualização` no header sempre reflete a data real.
- **Decisões futuras ≠ Pendentes.** Item que depende de contexto externo vai para "Decisões futuras".

## Marcadores delta nos RFs

Se a spec tem RFs com marcadores `[ADDED]`/`[MODIFIED]`/`[REMOVED]`, seguir estas regras durante a implementacao:

- `[MODIFIED]` → **localizar o codigo existente primeiro** (Read o arquivo referenciado na spec). Entender o que existe antes de alterar. Nunca reescrever sem ler.
- `[REMOVED]` → **listar impactos antes de deletar** (Grep por usos do que sera removido). Remover so apos confirmar que nada depende.
- `[ADDED]` → implementar normalmente (criar novo)
- Sem marcador → tratar como `[ADDED]` (criar novo), **exceto** se a spec menciona arquivo/função existente — nesse caso, tratar como `[MODIFIED]`

Specs sem marcadores continuam funcionando — os marcadores sao aditivos.

## Pós-implementação — EXECUTAR TODOS OS PASSOS (tool calls reais)

> **REGRA:** cada passo abaixo deve ser EXECUTADO (Read, Edit, Bash), nao apenas mencionado. Se a spec nao foi aberta e editada, se o STATE.md nao foi resetado, se o verify.sh nao foi rodado — a conclusao e invalida. "Ja fiz" sem tool call = nao fez.

1. **Marcar checkboxes na spec** — abrir a spec (Read), marcar cada `- [ ]` como `- [x]` (Edit), atualizar status para `concluida`, atualizar metadata (Responsavel, Concluida em).
2. **Mover spec para done/** (apenas modo local) — `mv .claude/specs/{id}.md .claude/specs/done/` (Bash). **Mover entrada do `SPECS_INDEX.md` para `SPECS_INDEX_ARCHIVE.md`** (Edit). No **modo Notion**: atualizar a property "Status" para `concluida` via `notion-update-page` — não há arquivo a mover nem índice a atualizar (SW8, v2.52.0).
3. **Se a spec nao foi 100% coberta:** NAO mover para `done/`. Status `parcial`, criar sub-itens no backlog.
4. **Se spec descontinuada:** atualizar status. Modo local: mover entrada para `SPECS_INDEX_ARCHIVE.md` (secao Descontinuadas). Modo Notion: Status `descontinuada` na database, sem passo extra.
5. **Se adicionou regra nova:** adicionar check em `scripts/verify.sh` (secao CHECKS EVOLUTIVOS).
6. **Resetar STATE.md** — limpar "Em andamento" (nenhum item ativo), "Proximo" com proximo item do backlog (ou vazio), "Notas" limpo de contexto do item concluido. Nenhum trabalho em progresso.
7. **Rodar verify.sh** — `bash scripts/verify.sh` (Bash). Zero ❌.
8. **Deletar artefatos de trabalho** — remover `{id}-plan.md` e `{id}-research.md` de `.claude/specs/` (Bash). Commitar a remocao (fica no historico do PR mas nao polui o repo apos merge).
9. **Sugerir finalizar PR** — perguntar ao dev: "DoD completo. PR draft #{number} esta pronto para review. Quer executar `/pr` para atualizar o body e marcar como ready? [Sim/Nao]". Se sim: executar `/pr`. Se nao: informar que o PR draft continua aberto para o dev finalizar manualmente. Nunca push direto para `main`.

> **Modo local:** se `SPECS_INDEX_ARCHIVE.md` nao existe no projeto, criar com o template do framework antes de mover. **Modo Notion:** sem `SPECS_INDEX_ARCHIVE.md` — Status concluida na database e suficiente.

## Checklist

- [ ] Spec localizada (modo local: `SPECS_INDEX.md`; modo Notion: `notion-search`) ou criada com `/spec`
- [ ] Status da spec verificado: não está `descontinuada`
- [ ] Complexidade classificada (Pequeno/Médio/Grande/Complexo)
- [ ] Para Médio+: spec aprovada E execution-plan existem como arquivos no disco
- [ ] Código atual verificado contra premissas da spec
- [ ] TDD: testes escritos ANTES de implementar (se projeto usa TDD)

## Regras

1. Nenhuma implementação começa sem spec — independente da complexidade
2. Spec `rascunho` = perguntar antes de implementar. Spec `descontinuada` = NÃO implementar
3. Gate Médio+: spec aprovada + execution-plan em arquivo = requisito para começar código
4. Sub-agents: sessão principal planeja e orquestra, sub-agents executam (se o projeto usa)
