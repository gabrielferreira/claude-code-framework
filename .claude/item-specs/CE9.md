# CE9 — Content patches direcionados a CLAUDE.md (exceção ao `manual`)

**Contexto:**

`CLAUDE.md` tem strategy `manual` no MANIFEST: o framework nunca altera o arquivo automaticamente. Update-framework só **adiciona** seções faltantes via Fase 3.3 (diff manual) e **nunca remove** nada (`AUDIT_DETAILS.md` l.117: "O update nunca remove secoes customizadas do CLAUDE.md. Apenas adiciona as que faltam.").

Resultado: CLAUDE.md de projetos antigos só cresce. Blocos que foram extraídos do template em algum momento (Fluxo RPI, tabela Pequeno/Médio/Grande/Complexo, tabela de context budget Opus 4, scope guardrail "Está na definição da minha task", contagens sincronizadas, etc.) **continuam no CLAUDE.md do projeto** mesmo após `/update-framework`. Audit downstream em 2026-05-19 confirmou: projeto com versão antiga do framework reporta ~600 linhas de CLAUDE.md, sendo ~200 puramente boilerplate que poderia viver em skills/docs.

A Fase 3.2b (`STRUCTURAL_MERGE_DETAILS.md` l.98-112) já existe como mecanismo de **content patches** — mudanças intra-seção declaradas em `migrations/v{X}-to-v{Y}.md`. Hoje só atua sobre arquivos `structural`. Estender para tratar `CLAUDE.md` como **exceção explícita** permite migrar blocos legados sem violar a invariante "CLAUDE.md nunca é alterado silenciosamente".

CE9 é pré-requisito do CE8 (defaults via `@import`): sem mecanismo de remoção guiada, `@import` só funciona em projetos greenfield. Pré-requisito desejado do CE7 (auto-gen tables) pela mesma razão.

**Abordagem:**

### 1. Estender Fase 3.2b para incluir CLAUDE.md como target

Hoje 3.2b lê content patches do migration e aplica em arquivos `structural`. Mudança: passar a aceitar patches com `target: CLAUDE.md` como exceção. Diferenças de comportamento:

| Aspecto | Patch `structural` (hoje) | Patch `CLAUDE.md` (novo) |
|---|---|---|
| Quando aplica | Após Fase 3.2 (structural merge) | Em sub-fase nova `3.2b.CLAUDE` (executa após 3.3) |
| Default de aprovação | Pergunta `[S/n/ver diff]` | **Sempre** pergunta — nunca default-aplicar, mesmo com `--yes` |
| Matching | Por header H2/H3 + bloco literal | Por header H2 (loose) + heurística de conteúdo |
| Backup | Fase 3.2 Passo 1 já fez backup | Backup específico em `.claude/.update-backup/{tag}/CLAUDE.md.{patch-id}` |
| Em caso de não-match | Skip silencioso | Registrar no relatório "patch não aplicado — bloco não encontrado" |

Por que sub-fase separada (`3.2b.CLAUDE`): a Fase 3.2 não cria backup do CLAUDE.md (não toca o arquivo). Sub-fase nova cria backup antes do primeiro patch e aplica em sequência. Mantém Fase 3.2b atual intacta para arquivos `structural` — não há risco de regressão no mecanismo existente.

### 2. Formato de patch para CLAUDE.md no migration

Adicionar nova subseção em `migrations/MIGRATION_TEMPLATE.md`:

```markdown
## Content patches — CLAUDE.md (manual, opt-in)

Patches que o update-framework propõe ao CLAUDE.md do projeto. **Cada patch precisa de aprovação explícita** — nunca aplicar automaticamente.

### Patch P{N} — {descrição curta}

- **target**: CLAUDE.md
- **action**: remove | replace | replace-with-import
- **match**: regex multi-line ou header H2/H3 do bloco a substituir
- **replacement**: (vazio para remove; texto novo para replace; linha `@import` para replace-with-import)
- **rationale**: por que o bloco saiu (ex: "vive em `.claude/skills/spec-driven/README.md` linhas 35-40")
- **pointer**: linha curta a inserir no lugar (opcional — ex: "Ver classificação em skill spec-driven.")
```

Action types:

- `remove`: deletar o bloco. Se `pointer` definido, deixar a linha no lugar do bloco.
- `replace`: substituir por texto custom (raro — só quando o conteúdo migrou mas precisa de versão reduzida no CLAUDE.md).
- `replace-with-import`: substituir por `@.claude/framework-defaults/{name}.md` (será o modo usado pelo CE8 quando os defaults forem criados).

### 3. Fluxo de aplicação (sub-fase 3.2b.CLAUDE)

```
PARA cada patch com target=CLAUDE.md no migration:
  1. Ler CLAUDE.md do projeto
  2. Tentar match (regex/header) → se NÃO match → registrar "skip: bloco não encontrado" e continuar próximo patch
  3. SE match → mostrar diff colorido (bloco a remover + linha a inserir, se houver)
  4. Mostrar rationale: "Este bloco saiu do template porque {motivo}. Vive em {pointer}."
  5. Perguntar: "Aplicar este patch? [s/n/ver diff completo]"
  6. SE s → backup específico em .claude/.update-backup/{tag}/CLAUDE.md.{patch-id} + aplicar
  7. SE n → registrar "patch não aplicado por escolha do dev"
FIM
```

Se múltiplos patches aplicam, cada um é confirmado individualmente. Sem batch silencioso.

### 4. Verificação de segurança

Adicionar à Fase 3.5 (verificação pós-aplicação): se algum patch CLAUDE.md foi aplicado, verificar que o resultado:

- Mantém headers obrigatórios (`# CLAUDE.md`, `## Comandos`, `## Skills`, `## Agents` etc. — lista canônica em `MANIFEST.md`)
- Não introduziu trailing whitespace, linhas em branco múltiplas em cascata, etc.
- Não quebra blocos de código (`` ``` `` balanceados)

Se verificação falha → reverter do backup e reportar.

### 5. Catálogo inicial de patches (entrega da v2.52)

Declarar no `migrations/v2.51.0-to-v2.52.0.md` os patches para os blocos legados confirmados em audit downstream:

| Patch | Bloco | Ação | Pointer / replacement |
|---|---|---|---|
| P1 | Seção H2 `## Fluxo RPI` (ou variantes "Research → Plan → Implement") | remove | "Para Grande/Complexo, ver fluxo RPI em `.claude/skills/research/README.md`." |
| P2 | Tabela completa de classificação `Pequeno/Médio/Grande/Complexo` | remove | "Classificação em `.claude/skills/spec-driven/README.md` (tabela linha 35)." |
| P3 | Tabela "Context budget — Opus 4.6 (1M) → 600-700k" | remove | "Limites de contexto em `.claude/skills/spec-driven/README.md` (seção Context budget)." |
| P4 | Seção/bloco `## Scope guardrail` ou regra "Está na definição da minha task" | remove | "Scope guardrail em `.claude/skills/spec-driven/README.md` linha 177." |
| P5 | Bloco/tabela "Contagens a manter sincronizadas" (versão obrigatória antiga) | remove | "Contagens são opcionais — ver `.claude/skills/docs-sync/README.md`." |
| P6 | Seção H2 `## Verificação proativa (início de sessão)` se for cópia literal do template antigo (sem `{Adaptar}`) | replace-with-import | (placeholder até CE8 entregar `defaults/`) — por enquanto: skip se sem `{Adaptar}`, manter se tem |

Patches são best-effort: regex liberal o suficiente para pegar variantes comuns, mas nunca destrutivo (sempre confirma).

### 6. Documentação

- `STRUCTURAL_MERGE_DETAILS.md` — nova subseção 3.2b.CLAUDE
- `MIGRATION_TEMPLATE.md` — nova subseção "Content patches — CLAUDE.md"
- `AUDIT_DETAILS.md` l.117 — atualizar a frase ("update remove conteúdo só via patches declarados em migration, sempre com aprovação")
- `CLAUDE.md` raiz do framework (seção "Gerar migration") — adicionar como classificar e declarar patches CLAUDE.md

**Alternativas descartadas:**

- **Mudar strategy do CLAUDE.md para `structural`**: violaria o contrato de "CLAUDE.md é do dev, framework nunca toca". Quebra invariante de confiança.
- **Modo "limpeza" separado (skill `/cleanup-claude-md`)**: força o dev a saber que existe; update normal continua deixando CLAUDE.md grande. Pior UX.
- **Patches automáticos (sem confirmação)**: viola "CLAUDE.md nunca é alterado silenciosamente". CLAUDE.md pode ter customizações que o regex não distingue de boilerplate.
- **Migration patcher inferir blocos legados**: complexo, alto risco de falso positivo. Catálogo explícito é mais robusto.

**Critérios de aceitação:**

- [ ] `STRUCTURAL_MERGE_DETAILS.md` — nova subseção `3.2b.CLAUDE` documenta fluxo (matching → diff → confirmação → backup → aplicação)
- [ ] `MIGRATION_TEMPLATE.md` — nova subseção "Content patches — CLAUDE.md (manual, opt-in)" com formato declarado
- [ ] `skills/update-framework/SKILL.md` — referência à nova sub-fase no fluxo principal (após Fase 3.3 manual diff)
- [ ] `skills/update-framework/AUDIT_DETAILS.md` l.117 — frase atualizada: remoção via patches declarados em migration, sempre com aprovação
- [ ] `migrations/v2.51.0-to-v2.52.0.md` — declara os 5+ patches do catálogo inicial (P1-P5; P6 placeholder até CE8)
- [ ] Verificação Fase 3.5: lista de headers canônicos do CLAUDE.md preservada após patches aplicados; reversão automática se quebra estrutura
- [ ] Backup específico criado em `.claude/.update-backup/{tag}/CLAUDE.md.{patch-id}` antes de cada patch
- [ ] **Teste manual:** rodar `/update-framework` em projeto-teste com CLAUDE.md "inflado" (cópia de projeto downstream com os blocos legados) → todos os patches são apresentados com diff → dev aprova subset → CLAUDE.md fica reduzido sem perder customizações
- [ ] **Teste de não-match:** rodar em projeto que **não tem** os blocos (greenfield ou já-limpo) → skip silencioso, sem ruído
- [ ] `CLAUDE.md` do framework (seção "Gerar migration") — instrução para classificar patches CLAUDE.md ao escrever migrations futuras

**Restrições:**

- **Nunca aplicar sem aprovação explícita.** Mesmo com `--yes` no update, patches CLAUDE.md sempre param e perguntam (override de `--yes`).
- **Nunca destruir conteúdo customizado.** Match precisa ser conservador: regex baseado em headers + heurística de tamanho. Se houver ambiguidade (bloco parcialmente customizado), preferir não-match e registrar.
- **Backup individual por patch.** Cada patch faz seu próprio backup nominado, permitindo reversão granular.
- **Não introduzir regressão na Fase 3.2b atual.** A sub-fase nova é separada (`3.2b.CLAUDE`). Patches `structural` continuam usando 3.2b original sem mudança.
- **Strategy do CLAUDE.md no MANIFEST permanece `manual`.** CE9 não muda o MANIFEST — patches são exceção explícita declarada por migration, não mudança de estratégia.
- **Funcionar em monorepo.** Patches aplicam ao CLAUDE.md L0 e a cada CLAUDE.md L2+ (sub-projeto). Iterar por todos os CLAUDE.md detectados na Fase 0 do update.

**Dependências:**

- Nenhuma técnica (mecanismo de 3.2b já existe e pode ser estendido).
- **Habilitador de CE7** (auto-gen tables — content patch para introduzir marcadores em CLAUDE.md velho) e **CE8** (defaults via @import — action `replace-with-import`).
- **Bloqueia CE10** (polimento de seções específicas que dependem dos defaults estarem extraídos).
