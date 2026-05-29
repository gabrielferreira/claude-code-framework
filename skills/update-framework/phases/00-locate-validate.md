<!-- framework-tag: v2.55.0 framework-file: skills/update-framework/phases/00-locate-validate.md -->
# Fase 0 — Localizar e validar


### 0.1 Localizar o framework source

1. **Verificar se existem templates embutidos** em `${CLAUDE_SKILL_DIR}/../setup-framework/templates/`
   - Se sim: usar como framework source. Ler `VERSION` de `${CLAUDE_SKILL_DIR}/../../VERSION`
   - Se não: perguntar ao usuário o path do clone do framework

2. **Ler a versão do framework source:**
   ```bash
   # Tag mais recente no source
   cd ${FRAMEWORK_PATH} && git describe --tags --abbrev=0 2>/dev/null || cat VERSION
   ```

3. **Ler o MANIFEST.md** do framework source — contém a classificação de estratégia por arquivo.

### 0.2 Detectar versão instalada

1. **Ler headers dos arquivos instalados:**
   ```bash
   grep -r 'framework-tag:' .claude/ scripts/ docs/ --include="*.md" --include="*.sh" --include="*.js" --include="*.cjs"
   ```

2. **Extrair a tag instalada** — pegar a tag mais comum (pode haver arquivos de versões diferentes se update parcial anterior).

3. **Se nenhum header encontrado:** framework foi instalado antes do sistema de versionamento. Tratar como `v0.0.0` (tudo desatualizado).

### 0.3 Comparar versões

Se a tag instalada é igual à tag do source → "Framework está atualizado. Nada a fazer."

Se diferente → prosseguir para Fase 1.

### 0.3b Verificar disponibilidade da base 3-way (`THREE_WAY_AVAILABLE`)

A Fase 3 usa um **3-way merge por seção** (sub-fase 3.2c) para detectar mudanças intra-seção. Isso exige obter a **base** — a versão dos templates que o projeto recebeu na instalação anterior — via git no clone do framework. Testar a disponibilidade aqui:

```bash
# A base existe se a tag instalada resolve no FRAMEWORK_PATH (clone git completo)
cd ${FRAMEWORK_PATH} && git cat-file -e "${TAG_INSTALADA}^{commit}" 2>/dev/null && echo OK
```

- **Resolve** (`OK`) → `THREE_WAY_AVAILABLE=true`.
- **Não resolve** — clone raso (`--depth`) sem a tag, tag inexistente, ou `TAG_INSTALADA=v0.0.0` (projeto pré-versionamento) → `THREE_WAY_AVAILABLE=false`.

Guardar `THREE_WAY_AVAILABLE`. Quando `false`, a Fase 3 pula a 3.2c e cai no comportamento conservador (content patches declarados em 3.2b/3.2b.CLAUDE) — registrar no relatório: "detecção 3-way indisponível: {motivo}; mudanças intra-seção dependem de content patches da migration".

> Mesmo com `THREE_WAY_AVAILABLE=true`, um arquivo específico pode ter base inacessível (ex: template renomeado entre versões) — nesse caso a 3.2c pula só aquele arquivo.

### 0.4 Detectar modo do framework (light/full)

Ordem de prioridade:
1. Ler `> Modo:` em `.claude/SETUP_REPORT.md` — extrair `light` ou `full` da linha que comeca com `> Modo:`
2. Grep `<!-- framework-mode: light -->` em `CLAUDE.md` (linha 2) — se encontrado, modo = `light`. Se nao encontrado, modo = `full` (CLAUDE.md full nao tem este marker)
3. Heuristica: contar arquivos instalados vs MANIFEST. Se < 50% dos arquivos tier=`full` existem → assume `light`. Senao → `full`.

Guardar como `FRAMEWORK_MODE` (`light` ou `full`).

**Filtragem por tier:**
- Se `FRAMEWORK_MODE=light` E arquivo tem tier=`full` E arquivo **nao existe** no projeto → **skip silencioso** (nao instalar, nao reportar como faltante)
- Se `FRAMEWORK_MODE=light` E arquivo tem tier=`full` E arquivo **existe** no projeto → **atualizar normalmente** (usuario instalou manualmente ou fez upgrade parcial)
- Se tier mudou de `full`→`core` entre versoes → **oferecer instalacao** ("Novo arquivo core: {path}. Instalar?")

### 0.5 Detectar contexto do projeto

Antes de propor qualquer mudanca, entender o que o projeto e e o que ja usa. Isso evita instalar arquivos irrelevantes.

1. **Ler SETUP_REPORT.md** (se existir em `.claude/SETUP_REPORT.md`):
   - Modo: light ou full
   - Tipo: single repo ou monorepo
   - Stack detectada (backend, frontend, fullstack, etc.)
   - Skills instaladas e motivo
   - Agents instalados

2. **Se nao tem SETUP_REPORT.md**, detectar pelo projeto:
   - **Stack:** presenca de `package.json` com React/Vue/Next (frontend), `go.mod`/`requirements.txt`/`Gemfile` (backend), ambos (fullstack)
   - **DB:** presenca de migrations, prisma, knex, sequelize, sqlalchemy
   - **Frontend publico:** presenca de `pages/`, `app/`, rotas com SSR/SSG, sitemap
   - **PRD ativo:** presenca de `.claude/prds/` ou CLAUDE.md menciona `/prd`
   - **Notion ativo:** presenca de `## Integracao Notion` no CLAUDE.md

3. **Construir perfil do projeto:**

```
Perfil detectado:
  Stack: backend (Go)
  DB: PostgreSQL (migrations detectadas)
  Frontend publico: nao
  PRD: nao ativo
  Notion: nao configurado
```

Este perfil e usado na Fase 1 e 3 para filtrar o que oferecer.

### 0.5 Detectar monorepo

1. **Verificar se é monorepo:** procurar `.claude/SETUP_REPORT.md` e ler campo "Tipo"
2. **Se monorepo:** verificar se CLAUDE.md raiz contém `## Monorepo`. Se ausente, a Fase 3.2 (structural merge) oferecerá automaticamente a seção do template. Se presente mas incompleta (ex: sem `### Convenções de camada`), sinalizar como content patch na Fase 3.2b.
3. **Escanear sub-diretórios:**
   - Tem `.claude/` com headers `framework-tag` → sub-projeto com framework (verificar versão)
   - Tem indicador de projeto (`package.json`, `go.mod`, etc.) mas SEM `.claude/` → sub-projeto novo
   - Nenhum dos dois → não é sub-projeto, ignorar

3. **Reportar estado:**

```
Framework source: v2.0.0

Raiz do projeto:
  Versão instalada: v1.0.0
  Arquivos desatualizados: 8

Sub-projetos:
  ✅ packages/api/     → v1.0.0 (desatualizado)
  ✅ packages/web/     → v1.0.0 (desatualizado)
  🆕 packages/mobile/  → sem framework (detectado como novo)
```

4. **Para sub-projetos novos (🆕):**
   Perguntar: "Detectei novo sub-projeto em {dir}. Quer configurar com /setup-framework?"
   Se sim → delegar para `/setup-framework` com contexto do monorepo (L2, herda L0 da raiz).

### 0.6 Detectar padroes de codigo (CODE_PATTERNS)

Alem do perfil de stack/tipo, analisar o **codigo-fonte real** para detectar padroes, libs internas e convencoes do projeto. Isso permite validar se o conteudo existente nas skills/agents/CLAUDE.md ainda faz sentido (Categoria 6 da auditoria).

**Processo:** Mesmo da Fase 1.6 do `/setup-framework` — selecionar ~10-15 arquivos representativos, extrair padroes por categoria.

**INSTRUCAO DE PERFORMANCE — PARALELO OBRIGATORIO:**
Ler TODOS os arquivos selecionados em UMA UNICA MENSAGEM (multiplas chamadas Read em paralelo, NAO sequenciais). Claude Code processa tool calls em paralelo quando emitidas na mesma mensagem. Maximo: 12 arquivos simultaneos. Para cada arquivo, ler os primeiros ~50 linhas (imports + inicializacao).

Categorias a extrair:

- **Logging:** lib usada (ex: `elogger`, `zap`, `winston`), formato de chamada, se estruturado
- **Error handling:** lib de erros (ex: lib interna `erros`, `pkg/errors`), padrao de wrap
- **HTTP client:** client customizado vs stdlib
- **Validacao:** lib (ex: `zod`, `validator`, custom)
- **ORM/DB:** lib de acesso a dados (ex: `sqlx`, `gorm`, `prisma`)
- **Config:** como carrega config (ex: `viper`, `dotenv`)

Guardar como `CODE_PATTERNS` para uso na Fase 5b (Categoria 6 — Relevancia de conteudo).

**Se o projeto tem poucos arquivos de codigo** (projeto novo ou infra-only): pular esta etapa.

**Diferenca do setup:** no update, comparar CODE_PATTERNS com o conteudo **ja existente** nas skills. No setup, usa os patterns para **gerar** conteudo customizado. Aqui, usa para **validar** o que ja esta instalado.

---
