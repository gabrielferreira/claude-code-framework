<!-- framework-tag: v2.56.0 framework-file: docs/REGISTRY_AUTOGEN.md -->
# Auto-geração das tabelas de Skills e Agents no CLAUDE.md

As tabelas de Skills e Agents no CLAUDE.md são **auto-geradas** por `scripts/gen-registry.sh` a partir do frontmatter de cada skill (`.claude/skills/*/SKILL.md` ou `README.md`) e agent (`.claude/agents/*.md`).

## Por que auto-gerar

Antes, as tabelas eram hardcoded no CLAUDE.template. Quando uma skill ou agent era adicionado ao framework (ou local ao projeto), a tabela ficava desatualizada — drift silencioso garantido. Auto-gen elimina a categoria de erro: a fonte de verdade é o frontmatter da própria skill/agent.

## Marcadores

O CLAUDE.md tem regiões delimitadas por marcadores:

```markdown
<!-- skills-table:start -->
| # | Trigger | Skill | Obrigatório? |
|---|---------|-------|--------------|
| 1 | ... | ... | ... |
<!-- skills-table:end -->

<!-- agents-table:start -->
| # | Agent | Quando invocar | Obrigatório? |
|---|-------|---------------|--------------|
| 1 | ... | ... | ... |
<!-- agents-table:end -->
```

**Conteúdo fora dos marcadores é preservado.** Conteúdo entre os marcadores é substituído na próxima execução do script.

## Frontmatter esperado

Skills (em `.claude/skills/{nome}/SKILL.md` ou `README.md`):

```yaml
---
name: skill-name
description: O que a skill faz (1 frase)
trigger: Pergunta legível para a coluna "Trigger" (ex: "Vai commitar?")
default-required: always | recommended | if-subagents | if-trivial | if-large
user_invocable: true  # opcional, para slash commands
---
```

Agents (em `.claude/agents/{nome}.md`):

```yaml
---
description: O que o agent faz
model: opus | sonnet | haiku
model-rationale: 1 frase justificando o modelo
worktree: true | false
trigger: Texto da coluna "Quando invocar" (ex: "Antes de mover spec para done/")
default-required: always | recommended | if-subagents
---
```

### Valores de `default-required`

| Alias | Display string |
|---|---|
| `always` | `⛔ Sempre` |
| `recommended` (ou ausente) | `Recomendado` |
| `if-subagents` | `⛔ Sim (se sub-agents)` |
| `if-trivial` | `⛔ Sempre (se trivial)` |
| `if-large` | `⛔ Sempre (Grande/Complexo)` |
| qualquer outro texto | passthrough literal |

Use aliases quando possível — facilita refatoração futura. Passthrough é útil para casos específicos do projeto.

## Como rodar

### No setup do projeto

`/setup-framework` chama `scripts/gen-registry.sh --inplace CLAUDE.md` automaticamente após copiar skills e agents para `.claude/`. As tabelas nascem populadas com o frontmatter das skills/agents instalados.

### Após adicionar skill/agent local

Quando você criar uma skill ou agent **local** ao seu projeto, regenerar:

```bash
bash scripts/gen-registry.sh --inplace CLAUDE.md
```

A skill/agent aparece na tabela automaticamente — sem editar CLAUDE.md manualmente.

### Apenas inspeção

```bash
bash scripts/gen-registry.sh --output
```

Imprime as tabelas no stdout sem modificar nenhum arquivo. Útil para validar frontmatter antes de aplicar.

## Overrides do projeto

Defaults do framework valem na maioria dos casos. Para sobrescrever **sem editar o frontmatter da skill** (que viria de update do framework), adicione seções de override no CLAUDE.md:

```markdown
## Skills — overrides do projeto

| Skill | Obrigatório? | Trigger custom |
|-------|--------------|----------------|
| security-review-backend | ⛔ Sempre | Toda mudança em endpoint que toca dados sensíveis? |
| security-review-frontend | ⛔ Sempre | Toda mudança em componente que renderiza input dinâmico? |
| logging | ⛔ Sempre | Esta stack exige log estruturado em toda função |

## Agents — overrides do projeto

| Agent | Obrigatório? | Quando invocar custom |
|-------|--------------|----------------------|
| performance-audit | ⛔ Sempre | Mudanças em endpoints da API pública |
```

O `gen-registry.sh` lê esses blocos antes de gerar as tabelas. Para skills/agents listados nos overrides, o valor do override substitui o default do frontmatter.

## Como o update lida com isso

`/update-framework` na Fase 5b (Auditoria de completude, Categoria 4.1):

1. **Tem marcadores e em sincronia:** nada a fazer.
2. **Tem marcadores e divergente:** mostra diff e oferece aplicar via content patch (sub-fase 3.2b.CLAUDE).
3. **Não tem marcadores (CLAUDE.md velho):** oferece migração via Patch P6 do migration. Dois modos:
   - **(a) auto-gen agora:** substitui tabela atual pela região auto-gerada.
   - **(b) só inserir marcadores:** preserva conteúdo atual entre marcadores; dev regenera depois.

Default: modo (b) — mais conservador.

## Monorepo

Em monorepo, cada nível pode ter seu próprio CLAUDE.md (L0 = raiz, L2+ = sub-projetos) com tabelas próprias. Rodar `gen-registry.sh` por nível:

```bash
# L0 (raiz)
bash scripts/gen-registry.sh --inplace CLAUDE.md

# L2 (cada sub-projeto)
cd backend && bash ../scripts/gen-registry.sh --inplace CLAUDE.md
cd ../frontend && bash ../scripts/gen-registry.sh --inplace CLAUDE.md
```

O script detecta `.claude/skills/` localmente (sub-projeto) automaticamente. Skills/agents L0 podem ser herdados via override `## Skills — overrides do projeto` ou via referência em prosa fora dos marcadores.

`/update-framework` itera por todos os CLAUDE.md detectados na Fase 0 e aplica o check da Categoria 4.1 em cada um.

## Limitações conhecidas

- **Frontmatter inválido**: skill/agent sem `description` aparece com `(sem trigger declarado)`. Não quebra o script.
- **Tabela fora de marcadores**: gen-registry só substitui conteúdo entre marcadores. Tabelas legacy permanecem onde estão até serem migradas explicitamente.
- **Skills com dois arquivos**: se uma skill tem `SKILL.md` E `README.md`, o script lê `SKILL.md` (prioridade). README.md vira documentação suplementar.
- **Markdown dentro do trigger**: backticks (\`) e pipes (|) no trigger não são escapados — evite usá-los para não quebrar a tabela.

## Quando NÃO usar

- Você quer total controle sobre a ordem da tabela: o script ordena alfabeticamente pelo nome da skill/agent. Para reorganizar, use overrides ou crie uma seção separada `## Skills — fluxo customizado` fora dos marcadores.
- Sua skill é uma referência conceitual sem frontmatter padronizado: documente como link no CLAUDE.md, fora dos marcadores.
