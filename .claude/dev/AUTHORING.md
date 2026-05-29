# Autoria e diretrizes de implementação — claude-code-framework

> Guia interno (não distribuído, sem framework-tag). Apontado por `CLAUDE.md` §§ "Posicao do framework-tag" e "Autoria e diretrizes de implementacao". **Ler antes de criar/editar agent, skill, ou implementar feature que toca artefatos distribuidos.**

## Posicao do framework-tag

Todo arquivo distribuido pro projeto deve ter um header `<!-- framework-tag: vX.Y.Z framework-file: {path} -->`. A posicao depende do tipo de arquivo:

| Tipo | Posicao | Motivo |
|---|---|---|
| Docs, templates de spec, indexes (sem frontmatter YAML) | **Linha 1** | Nada precede |
| Skills e agents (com frontmatter YAML `---`...`---`) | **Primeira linha apos o fechamento `---`** | Frontmatter precisa ficar no topo para ser parseado |

Arquivos **nao distribuidos** nao levam framework-tag. A regra geral: se o arquivo nao aparece no MANIFEST.md (ou aparece como `skip`), nao leva tag. Exemplos:

- Arquivos skip do projeto: `STATE.md`, `backlog.md`
- Arquivos internos do framework (repo-fonte): `CLAUDE.md`, `MANIFEST.md`, `CHANGELOG.md`, `README.md`, `VERSION`, `CONTRIBUTING.md`, `references/ECOSYSTEM.md`, `.claude/TASK_CHECKLIST.md`, `.claude/item-specs/*.md`, `.claude/dev/*.md`

Quando o `framework-tag` aparece dentro de blocos de codigo (exemplos, instrucoes), nao e considerado tag real — o `validate-tags.sh` ignora conteudo dentro de code fences.

## Diretrizes de implementacao

Diretrizes que se aplicam a **toda** implementacao no framework. Diferente das "Regras" (checks pontuais), estas sao principios de design que guiam decisoes.

### 3 cenarios obrigatorios

Toda feature que cria ou modifica artefatos distribuidos deve funcionar em **3 cenarios**:

1. **Projeto novo** (setup greenfield) — cenario mais simples, tudo e criado do zero
2. **Re-run do setup** em projeto existente — "complementar o que falta" sem quebrar o que existe. Cenario muito comum em monorepo: sub-repos que ja passaram pelo setup sao incluidos num monorepo novo
3. **Update-framework** em projeto com versao anterior — detectar ausencia do artefato novo e oferecer criacao/migracao

Para cada artefato novo, perguntar:
- "E se este arquivo ja existe no projeto? O setup re-run vai pular ou atualizar?"
- "E se o projeto tem versao antiga sem este artefato? O update oferece?"
- Se o artefato e `skip` no MANIFEST: nem setup re-run nem update tocam — a migracao precisa ser via skill ou oferta explicita

### Dual-mode obrigatorio (repo + Notion)

Skills que operam em specs ou backlog (`spec-creator`, `backlog-update`, `spec-driven`) existem em dois modos:

- **Repo mode:** arquivos locais (`.claude/specs/`, `backlog.md`, `SPECS_INDEX.md`)
- **Notion mode:** MCP Notion (database de specs, properties de pagina)

Toda mudanca nessas skills deve funcionar nos dois modos. Se a mudanca cria ou busca artefatos, verificar o comportamento em cada modo. Notion mode usa properties em vez de colunas/headers markdown.

### Monorepo: sub-niveis e submodules

- **Scan de sub-projetos:** ate 2 niveis de profundidade (`apps/web/`, `services/auth/`). Excluir `node_modules/`, `vendor/`, `.git/`, `dist/`, `build/`
- **Git submodules:** detectar `.gitmodules`, marcar submodules no mapa, **nunca configurar framework automaticamente dentro de submodule** — perguntar ao dev incluir ou ignorar
- **L3+ (sub-dominios):** setup nao cria automaticamente. Informar no SETUP_REPORT como criar manualmente quando justificado (compliance, seguranca, integracao com terceiros)
- **Docs por sub-projeto:** cada sub-projeto deve ter seus docs relevantes (`backend/docs/`). CLAUDE.md L0 referencia "para saber sobre X, consulte `X/docs/`" — evita carregar contexto de tudo na raiz

### Backward compatibility

- **Single-repo:** zero mudanca visivel quando features de monorepo sao adicionadas. Se `## Monorepo` nao existe no CLAUDE.md, todas as skills operam como antes
- **Specs sem marcadores delta:** continuam funcionando — marcadores sao aditivos, nunca obrigatorios
- **SPECS_INDEX sem archive:** skills criam o archive sob demanda se nao existe. Nenhuma skill falha por ausencia do archive

### Releases via PR

Nunca commitar diretamente na main — incluindo releases. O commit de release (`release: vX.Y.Z`) vai em branch propria e entra via PR, mesmo sendo fast-forward. Isso garante CI e rastreabilidade.

### Migrations nao corrompem code fences

Ao atualizar framework-tags com `sed`, **excluir o diretorio `migrations/`** do grep. Migrations contem exemplos de framework-tags dentro de code fences que nao devem ser alterados:

```bash
grep -rl "framework-tag: vANTIGA" --include="*.md" . | grep -v "migrations/" | xargs sed -i '' "s/framework-tag: vANTIGA/framework-tag: vNOVA/g"
```

O `validate-tags.sh` ignora tags dentro de code fences automaticamente (usa awk para detectar blocos ``` e so valida tags `<!-- framework-tag: -->` fora deles). Nao e necessario corrigir tags stale em migrations antigas — o script nao as detecta.

## Padrao para criar agents

Ao criar um novo agent, seguir este checklist:

1. **Frontmatter obrigatorio:** `description`, `model`, `worktree`, `model-rationale`
2. **Secoes obrigatorias:** "Quando usar", "Input", "O que verificar", "Output", "Regras"
3. **Severidade padrao no output:** 🔴 critico, 🟠 alto, 🟡 medio, ⚪ info
4. **Secao "Proximos passos"** linkando para skills relacionadas (ex: security-audit → security-review-backend/-frontend skill para correcao)
5. **Sincronizar** source + template (regra 1)
6. **MANIFEST** com entrada completa (regra 2)
7. **CLAUDE.template.md** — adicionar o agent ao mapeamento na secao "Agents"
8. **Tools restritas por tier:**
   - **Read-only sem MCP** (`worktree: false`, sem dependencia de tools MCP dinamicas): `tools: [Read, Grep, Glob, Bash]` no frontmatter. Garante mecanicamente que o agent nao edita arquivos e reduz contexto de schemas no dispatch.
   - **Read-only com MCP** (ex: agents que consomem Notion via `notion-fetch`/`notion-search` quando o projeto esta em modo Notion): **omitir** o campo `tools:`. Whitelist com nomes fixos quebraria o dual-mode — tools MCP tem nomes dinamicos por projeto. O contrato read-only fica no prompt + `worktree: false`.
   - **Write/execucao** (`worktree: true`, ex: task-runner, refactor-agent): **omitir** o campo `tools:` — precisam acesso completo.

## Padrao para criar skills

Ao criar uma nova skill, seguir este checklist:

1. **Arquivo:** `README.md` dentro do diretorio da skill (`skills/{nome}/README.md`)
2. **Frontmatter obrigatorio:** skills `README.md` devem comecar com frontmatter YAML para que o Claude Code indexe e saiba quando invocar automaticamente:
   ```yaml
   ---
   name: nome-da-skill
   description: O que a skill faz e quando e relevante (1-2 frases).
   user_invocable: false
   ---
   ```
   - `user_invocable: false` — skill consultada pelo Claude por contexto, nao pelo usuario via comando
   - `user_invocable: true` — reservado para `SKILL.md` (slash commands invocados pelo usuario)
   - O framework-tag fica na **primeira linha apos o `---` de fechamento** (nao linha 1)
3. **Header:** logo apos o frontmatter, incluir `<!-- framework-tag: vX.Y.Z framework-file: skills/{nome}/README.md -->`
4. **Secoes obrigatorias:** "Quando usar", "Quando NAO usar", "Checklist" (com checkboxes), "Regras"
5. **Exemplos concretos** antes dos placeholders (regra 9)
6. **Dependencias:** se a skill depende de outra, documentar no topo (ex: "Rodar apos code-quality")
7. **Sincronizar** source + template (regra 1)
8. **MANIFEST** com entrada completa (regra 2)
9. **CLAUDE.template.md** — adicionar a skill ao mapeamento na secao "Skills"
