<!-- framework-tag: v2.55.0 framework-file: skills/update-framework/phases/01-analyze-diff.md -->
# Fase 1 — Análise de diferenças


### 1.1 Obter lista de mudanças do framework

```bash
# O que mudou entre a tag instalada e a tag atual no framework source
cd ${FRAMEWORK_PATH}
git diff ${TAG_INSTALADA}..${TAG_ATUAL} --name-status
```

Isso dá a lista de arquivos: **A** (added), **M** (modified), **D** (deleted).

### 1.2 Classificar cada mudança pela estratégia do MANIFEST

Para cada arquivo alterado no framework source:

1. **Mapear para o path no projeto** (ex: `agents/security-audit.md` → `.claude/agents/security-audit.md`)
2. **Buscar estratégia no MANIFEST:**
   - `overwrite` → atualização direta
   - `structural` → análise de seções
   - `manual` → mostrar diff para decisão humana
   - `skip` → ignorar
3. **Verificar renames:** antes de classificar como "novo" ou "removido", consultar a seção "Renames" do MANIFEST:
   - Para cada rename cuja versão "Desde" > versão instalada no projeto:
     - Projeto tem o path antigo → classificar como `rename` (não como "novo" + "removido")
     - Projeto já tem o path novo → skip (já migrado)
     - Nenhum dos dois → tratar path novo como "novo" normalmente
4. **Verificar se o arquivo existe no projeto:**
   - Existe → atualizar conforme estratégia
   - Não existe (arquivo novo no framework) → oferecer instalação
5. **Verificar se o arquivo foi removido do framework:**
   - Arquivo existe no projeto mas não no framework → sugerir remoção

### 1.2b Verificações de migração de gitignore

Algumas versões antigas commitavam arquivos que hoje são pessoais por dev. Detectar e reportar:

```bash
# STATE.md trackeado no git (versão antiga — hoje é pessoal, gitignored)
git ls-files .claude/specs/STATE.md
```

Se retornar a path, marcar STATE.md como **migração de gitignore pendente**. O update **não executa** `git rm --cached` — isso afeta a working tree de outros devs e precisa de coordenação. Apenas mostra o procedimento na Fase 1.3 (categoria 🔧).

Adicionalmente: verificar se `.gitignore` do projeto contém as entradas a seguir. Para cada uma ausente, marcar como entrada a ser appendada na Fase 3.7 (mesmo passo de append do setup):

**Entradas obrigatorias (todos os modos):**
- `.claude/specs/STATE.md` — pessoal por dev (versao antiga commitava)
- `.claude/specs/*-plan.md` — artefatos transientes da skill `execution-plan` (descartaveis apos done)
- `.claude/specs/*-research.md` — artefatos transientes da skill `research` (descartaveis apos done)

**Entradas adicionais para modo Notion/externo PURO**:
- **Detectar:** o projeto tem `## Integracao Notion` (ou referencia a ferramenta externa) no CLAUDE.md **E** `.claude/specs/backlog.md` NAO existe (sinal de que o setup nao instalou artefatos locais).
- **Acao:** `.claude/specs/` — em modo Notion/externo puro, `.claude/specs/` so recebe artefatos transientes; `done/` e sempre vazio por design (`/backlog-update done` em modo Notion/externo atualiza status na ferramenta externa, sem mover arquivo local). Gitignorar a pasta inteira.
- **NAO aplicar em modo hibrido:** se `.claude/specs/backlog.md` existe, o projeto tem specs locais commitaveis (caso comum: Repo + integracao Notion adicional para PRDs ou specs de produto). Bastam as entradas obrigatorias de transientes — nao gitignorar `.claude/specs/` inteira.

Para cada entrada ausente, **adicionalmente** rodar `git ls-files` para detectar se ja existem arquivos trackeados que matcham o padrao (ex: `git ls-files '.claude/specs/*-plan.md'`). Se sim: reportar na categoria 🔧 do relatorio (`Migrações de gitignore`) com instrucoes de `git rm --cached` — mesma logica do STATE.md, nao executar automaticamente.

### 1.2c Pré-visualizar mudanças intra-seção (3-way)

Se `THREE_WAY_AVAILABLE` (Fase 0.3b), para cada arquivo `structural` ou `manual` **modificado** (M na lista 1.1), computar um preview das mudanças que o framework fez **dentro** de seções existentes — não só headers novos/removidos. Isso dá ao dev visibilidade antes de aplicar (Fase 3.2c).

Para cada arquivo:
1. Obter `base` (`git show ${TAG_INSTALADA}:{template-path}`), `novo` (template atual) e `projeto`.
2. Para cada seção H2/H3 presente em projeto **e** novo, comparar normalizado (ignorar linha `framework-tag`, trailing whitespace):
   - `base == novo` → sem mudança (não listar)
   - `base != novo` e `projeto == base` → **auto-aplicável** (framework mudou, dev não customizou)
   - `base != novo` e `projeto` diverge de ambos → **conflito** (decisão na Fase 3.2c)
3. Contar auto-aplicáveis e conflitos por arquivo.

Se `THREE_WAY_AVAILABLE=false`: pular este preview (registrar que mudanças intra-seção dependerão de content patches).

### 1.3 Gerar relatório de mudanças

Agrupar por ação necessária:

```markdown
## Atualizações disponíveis (v1.0.0 → v2.0.0)

### 🔀 Arquivos renomeados
Estes arquivos mudaram de path. Customizações serão preservadas via merge structural:
- .claude/skills/resume/README.md → .claude/skills/resume/SKILL.md (slash command)

### 🔄 Atualização automática (overwrite)
Estes arquivos são genéricos e serão substituídos diretamente:
- .claude/agents/security-audit.md (modificado)
- .claude/agents/code-review.md (modificado)

### 📝 Atualização estrutural (structural)
Estes arquivos têm seções novas ou removidas. Conteúdo customizado será preservado:
- .claude/skills/definition-of-done/README.md
  + Seção nova: "Checklist para CLI commands"
  ~ Seção alterada pelo framework: "Gates mínimos" — auto-aplicável (você não customizou)
  - Referência removida: security-review (antiga) → security-review-backend/-frontend
- .claude/skills/code-quality/README.md
  + Seção nova: "Verificação de sintaxe" (merge de syntax-check)
  ~ Seção alterada pelo framework: "Regras de código" — ⚠️ conflito (você customizou; decidir na aplicação)

> Linhas `~` (intra-seção) só aparecem com `THREE_WAY_AVAILABLE` (Fase 0.3b). Sem a base, mudanças dentro de seções existentes não são pré-visualizadas aqui.

### 👀 Revisão manual necessária (manual)
Estes arquivos precisam de decisão humana:
- scripts/verify.sh — 12 linhas adicionadas (novos checks OWASP)
- CLAUDE.md — template mudou (seção "Agents" adicionada)

### 🆕 Arquivos novos
Estes arquivos foram adicionados ao framework e não existem no projeto:
- .claude/agents/component-audit.md
- .claude/skills/spec-driven/README.md

### 🗑️ Arquivos removidos do framework
Estes arquivos não existem mais no framework:
- .claude/skills/security-review/README.md → split em security-review-backend/ + security-review-frontend/
- .claude/skills/syntax-check/README.md → absorvido por code-quality

### ⏭️ Ignorados (skip)
- SPECS_INDEX.md, backlog.md, STATE.md, PROJECT_CONTEXT.md (conteúdo do projeto)

### 🔧 Migrações de gitignore
Detectadas {N} entradas trackeadas que hoje deveriam ser gitignored.
A entrada no .gitignore será appendada automaticamente pelo update; o `git rm --cached`
exige coordenação com o time (afeta a working tree de outros devs).

**STATE.md** (versão antiga commitava — hoje é pessoal por dev):

  git rm --cached .claude/specs/STATE.md
  git add .gitignore
  git commit -m "chore: untrack STATE.md (agora pessoal por dev)"

**Artefatos transientes de execution-plan e research** (descartáveis após done):

  git ls-files '.claude/specs/*-plan.md' '.claude/specs/*-research.md'
  git rm --cached '.claude/specs/*-plan.md' '.claude/specs/*-research.md'
  git add .gitignore
  git commit -m "chore: untrack transient execution-plan/research artifacts"

**Modo Notion/externo PURO** (`.claude/specs/backlog.md` não existe; backlog vive na ferramenta externa):

  # Listar tudo que está trackeado em .claude/specs/
  git ls-files '.claude/specs/'
  # Remover do tracking
  git ls-files '.claude/specs/' | xargs git rm --cached
  git add .gitignore
  git commit -m "chore: untrack .claude/specs/ in Notion mode"

> **Em modo híbrido** (Repo + integração Notion adicional, com `backlog.md` local): este bloco NÃO é gerado — só as duas seções acima.

Cada dev fará pull, recriará os arquivos locais conforme necessário, e seguirá normalmente.
```

---
