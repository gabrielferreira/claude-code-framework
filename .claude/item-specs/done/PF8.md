# PF8 — Update-framework: 3-way merge intra-seção

**Plano:** [.claude/plans/glowing-puzzling-lighthouse.md](../../plans/glowing-puzzling-lighthouse.md)

**Contexto:** o `/update-framework` detectava mudanças em dois níveis — arquivo (`git diff --name-status`) e header de seção (H2/H3 no merge structural) — mas **nunca dentro de uma seção existente** (regra literal "EXISTENTES: NÃO TOCAR"). A única rede para mudanças intra-seção eram os **content patches** (3.2b / 3.2b.CLAUDE), que dependem de o autor da migration declarar cada patch à mão. Se esquecesse, a mudança não chegava ao projeto nem era reportada — passava batido silenciosamente. Isso torna a propagação de qualquer ajuste fino (regra reescrita, tabela atualizada) frágil e dependente de disciplina manual.

**Abordagem:** **3-way merge por seção**, viável porque o update roda num clone git (`FRAMEWORK_PATH`) e conhece `TAG_INSTALADA`. Três fontes: **base** (`git show TAG_INSTALADA:{template}`), **novo** (template atual) e **projeto** (arquivo instalado). Comparação normalizada (ignora linha `framework-tag`, trailing whitespace) por seção:
- framework não mudou (`base==novo`) → SKIP
- framework mudou + dev não customizou (`proj==base`) → auto-aplica
- dev já na versão nova (`proj==novo`) → SKIP (idempotente)
- ambos mexeram → **conflito: sempre perguntar, nunca auto-aplicar** (decisão do usuário)

Cobre `structural` + `manual`. Em CLAUDE.md (`manual`) sempre pergunta por seção (mesmo sem customização), mas com diff focado (`base→novo`) em vez do diff bruto. Melhora também o tratamento de seções removidas: com a base, distingue "framework removeu" (perguntar) de "dev criou" (preservar sem perguntar). Content patches deixam de ser obrigatórios e viram override de controle fino, com precedência sobre o 3-way.

**Alternativas descartadas:** merge automático de conflito (estilo git merge) — descartado por risco de merge errado em markdown; o usuário optou por sempre perguntar.

**Critérios de aceitação:**
- [x] Fase 0 detecta `THREE_WAY_AVAILABLE` (clone com a tag instalada); `false` → fallback ao fluxo atual
- [x] Sub-fase 3.2c (em `STRUCTURAL_MERGE_DETAILS.md`) com matriz de decisão, normalização, matching fallback (header sem correspondente → reporta, nunca perde)
- [x] `03-apply.md`: 3.2c após 3.2; 3.3 usa 3-way para CLAUDE.md quando disponível; content patches com precedência
- [x] `01-analyze-diff.md`: preview de mudanças intra-seção (auto-aplicáveis vs conflitos) no relatório
- [x] Regra universal no SKILL.md: conflito sempre pergunta, nunca auto-aplica
- [x] Idempotente (normalização cobre tag/whitespace)
- [x] Templates sincronizados (`check-sync.sh` 0 erros); `validate-tags.sh` e `test-setup.sh` passam

**Restrições:** não bumpar versão nem criar migration/CHANGELOG aqui — isso é parte do fluxo de release (via PR próprio). A skill update-framework não é distribuída para projetos (roda do clone), então a melhoria entra com `git pull` no clone, sem chicken-and-egg. Fallback obrigatório quando a base é indisponível — nunca quebrar o update.
