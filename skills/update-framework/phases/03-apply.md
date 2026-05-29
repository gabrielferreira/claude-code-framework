<!-- framework-tag: v2.55.0 framework-file: skills/update-framework/phases/03-apply.md -->
# Fase 3 — Aplicação


> **REGRA ABSOLUTA DA FASE 3:** Arquivos `structural` NUNCA sao substituidos por cp/copia direta do source. O merge structural e um algoritmo de ADICAO de secoes novas, nao de substituicao de conteudo. Se o arquivo do projeto tem conteudo customizado (libs reais, patterns reais, branches reais, exemplos adaptados), esse conteudo e INTOCAVEL. Copiar o source por cima de um arquivo structural customizado e um bug critico — equivale a destruir trabalho do usuario.

### 3.0 Filtros pre-aplicacao (ANTES de aplicar qualquer arquivo)

**Esta fase e OBRIGATORIA e deve ser executada ANTES de qualquer outra sub-fase (3.1, 3.2, etc.).**

#### Passo 0 — Resolucao de templates por modo framework

Se `FRAMEWORK_MODE=light` (detectado na Fase 0.4):
- Para cada arquivo `structural` que precisa de merge: buscar template em `${FRAMEWORK_PATH}/../templates-light/{path}` primeiro. Se nao existe, usar `${FRAMEWORK_PATH}/{path}`.
- Isso garante que o merge usa o template correto (ex: CLAUDE.md light, spec-driven light) em vez de adicionar secoes full-only ao projeto light.
- Arquivos tier=`full` que nao existem no projeto: **skip silencioso** (ja filtrado na Fase 0.4).
- Arquivos tier=`full` que existem no projeto: atualizar normalmente usando template full (`${FRAMEWORK_PATH}/{path}`).

Se `FRAMEWORK_MODE=full`: usar apenas `${FRAMEWORK_PATH}/{path}` (comportamento atual).

> **[Notion]** Se `## Integracao Notion` detectado no CLAUDE.md: ler `NOTION_UPDATE_DETAILS.md` — contem Passos 1-4 (detectar modo spec, remover arquivos locais, limpar CLAUDE.md refs, excluir da lista de aplicacao).

### 3.1 Aplicar overwrite

```bash
# Copiar arquivo do framework source para o projeto
cp ${FRAMEWORK_PATH}/agents/security-audit.md .claude/agents/security-audit.md
```

O header `framework-tag` é atualizado automaticamente (já vem no arquivo source).

**Tratamento especial: migrations**

Para arquivos `migrations/v{X}-to-v{Y}.md`, o comportamento é diferente do overwrite padrão:

1. **Copiar** apenas migrations cujo intervalo começa na versão atual do projeto ou posterior (o "gap" sendo cruzado). Usar `INSTALLED_VERSION` (detectado na Fase 0) como piso.
   - `v{X}-to-v{Y}.md` é relevante se `X >= INSTALLED_VERSION`
   - Ignorar migrations anteriores — já foram aplicadas ou nunca serão necessárias

2. **Deletar** do projeto migrations de versões já ultrapassadas (com `X < INSTALLED_VERSION`) — são dead-weight acumulado de updates anteriores.
   ```bash
   # Exemplo: projeto em v2.25, atualizando para v2.29
   # Copiar: v2.25→v2.26, v2.26→v2.27, v2.27→v2.28, v2.28→v2.29
   # Deletar: v2.4→v2.5, ..., v2.24→v2.25 (se existirem no projeto)
   ```

3. **Manter sempre:** `migrations/README.md` — é overwrite normal, sem filtro.

4. **NAO copiar:** `migrations/MIGRATION_TEMPLATE.md` — só é útil para devs do framework, não para projetos.

Informar ao usuário: "Migrations aplicadas: {lista de copiadas}. Migrations removidas: {lista de deletadas}."

> **[Structural]** Para arquivos structural/renames: ler `STRUCTURAL_MERGE_DETAILS.md` — contem receita mecanica de merge (3.1b renames, 3.2 structural, **3.2c 3-way intra-secao**, 3.2b content patches, 3.2b.CLAUDE content patches direcionados a CLAUDE.md), filtros pre-aplicacao, verificacao pos-aplicacao (3.5) e remocao de obsoletos (3.6).

> **[3-way intra-secao]** Apos o merge structural (3.2) de cada arquivo `structural`, se `THREE_WAY_AVAILABLE` (Fase 0.3b), executar a sub-fase **3.2c** (ver `STRUCTURAL_MERGE_DETAILS.md`): detecta mudancas que o framework fez DENTRO de secoes existentes, auto-aplica onde o dev nao customizou e pergunta em conflito. Se `false`, pular — mudancas intra-secao dependem dos content patches (3.2b). A 3.2c roda antes da verificacao 3.5.

### 3.3 Aplicar manual

**Se `THREE_WAY_AVAILABLE` (Fase 0.3b):** usar o **3-way** (sub-fase 3.2c) tambem para arquivos `manual` (CLAUDE.md L0 e cada L2+ em monorepo). Isso substitui o diff bruto template-vs-projeto por perguntas focadas (mostra so a mudanca do framework, `base -> novo`). Excecao da politica `manual`: **sempre perguntar por secao, mesmo quando o dev nao customizou** (nunca auto-aplicar em CLAUDE.md). Atualizar `framework-tag` ao final.

**Se `THREE_WAY_AVAILABLE=false`** (fallback — base indisponivel), seguir o fluxo de diff manual:

1. Mostrar diff completo entre o template source e o arquivo instalado
2. Destacar as linhas que mudaram no source
3. Sugerir as edições específicas
4. Aguardar confirmação do usuário para cada edição
5. Atualizar o header `framework-tag` após aplicar

> **[CLAUDE.md cleanup opt-in]** Apos 3.3, se o migration desta versao tem secao `### 🔧 Content patches — CLAUDE.md (manual, opt-in)`, executar sub-fase **3.2b.CLAUDE** (ver `STRUCTURAL_MERGE_DETAILS.md`). Cada patch e apresentado individualmente com diff + rationale; aprovacao explicita por patch, mesmo com `--yes`. Aplica a CLAUDE.md L0 e cada CLAUDE.md L2+ em monorepo. Patches declarados tem **precedencia** sobre o 3-way (3.2c) para as secoes que cobrem — uteis para `replace-with-import` e remocao de blocos legados que o 3-way nao trata. Se o migration nao tem essa secao → skip silencioso.

### 3.4 Instalar novos

**Nunca instalar arquivos novos sem verificar relevancia para o projeto.** Usar o perfil detectado na Fase 0.4 para filtrar e perguntar.

1. **Classificar cada arquivo novo por relevancia:**

   | Arquivo novo | Relevante se | Acao |
   |---|---|---|
   | Agent core (security-audit, code-review, spec-validator, coverage-check, backlog-report) | Sempre | Instalar automaticamente |
   | Agent condicional (seo-audit, component-audit) | Frontend publico detectado / Frontend detectado | Perguntar: "O framework adicionou {agent}. Seu projeto parece ser {perfil}. Quer instalar?" |
   | Agent de produto (product-review) | PRD ativo | Perguntar: "O framework adicionou {agent} para revisao de PRDs. Quer ativar PRDs neste projeto?" |
   | Agent de acao (refactor-agent, test-generator) | Sempre | Instalar automaticamente |
   | Skill core (testing, code-quality, etc.) | Sempre | Instalar automaticamente |
   | Skill condicional (dba-review) | DB detectado | Perguntar se nao detectou DB |
   | Skill condicional (ux-review, seo-performance) | Frontend detectado | Perguntar se nao detectou frontend |
   | Skill de produto (prd-creator) | PRD ativo ou usuario aceitar | Perguntar: "Quer ativar PRDs?" |
   | Doc novo | Sempre | Instalar automaticamente (docs sao informativos) |
   | PRD artefatos (template, index) | PRD ativo | So instalar se PRD ativo ou usuario aceitar |
   | Convencao do projeto (`.claude/conventions/*.md`) | Sempre (skills dependem) | Tratamento especial: **NAO copiar source diretamente** — rodar o wizard de presets do `setup-framework` (sub-fase 3.4c) para gerar com a escala escolhida pelo time. Se usuario pular, instalar template vazio. Apos criado: marca como `skip` no fluxo — nunca sobrescreve em updates futuros. |

2. **Para cada arquivo classificado como "perguntar":**
   - Informar o que e, para que serve, e por que pode nao ser relevante
   - Perguntar: "Instalar? [Sim/Nao]"
   - Se nao: pular e registrar no relatorio como "Pulado — nao relevante para o projeto"

3. **Para cada arquivo aceito ou automatico:**
   - Copiar arquivo do source para o path correto no projeto
   - Header já vem com a tag correta
   - **Substituir `{NOME_DO_PROJETO}`** pelo nome real do projeto (extrair do titulo do CLAUDE.md: `# CLAUDE.md — {nome}`) antes de gravar o arquivo
   - Se apos substituicao ainda restam placeholders `{Adaptar:...}` → avisar: "Arquivo instalado com placeholders `{Adaptar:}`. Customize conforme o projeto."
   - **Se instalou agent/skill novo:** avisar que precisa ser adicionado ao CLAUDE.md (a auditoria na Fase 5b vai detectar e oferecer corrigir)
   - **Se instalou slash command novo (SKILL.md):** avisar que so fica disponivel apos iniciar **nova sessao** (ou `/clear`)

### 3.5 Verificacao pos-aplicacao (OBRIGATORIA)

> Detalhes completos (indicadores de regressao, procedimento de rollback) em `STRUCTURAL_MERGE_DETAILS.md` secao 3.5.

Apos aplicar TODOS os merges structural, comparar cada arquivo resultante com seu backup em `.claude/.update-backup/{tag}/{path}`. Se conteudo customizado (libs reais, paths reais) foi substituido por generico — restaurar backup imediatamente e tentar merge conservador.

### 3.5b Verificacao e correcao de frontmatter em skills

Para cada arquivo em `.claude/skills/` (tanto `README.md` quanto `SKILL.md`):

1. **Verificar se o arquivo comeca com bloco YAML** (`---` na linha 1)
2. **Se frontmatter ausente ou incompleto** (falta `name`, `description` ou `user_invocable`):
   - Obter `name` e `description` do template correspondente em `skills/{nome}/README.md` (ou `SKILL.md`) do framework source
   - `user_invocable`: `false` para `README.md`, `true` para `SKILL.md`
   - **Se frontmatter ausente:** inserir bloco completo no topo do arquivo, antes do conteudo existente (o framework-tag existente passa a ser a primeira linha apos o `---` de fechamento)
   - **Se frontmatter incompleto:** adicionar apenas os campos faltantes dentro do bloco existente
3. **Aplicar automaticamente** (sem pedir confirmacao — e correcao de infra, nao de conteudo do usuario)
4. Ao final, reportar: "Adicionado/corrigido frontmatter em {F} skills: {lista}" (⚪ info se F=0)

### 3.6 Remover obsoletos

1. Confirmar com o usuario antes de cada remocao
2. Se o arquivo foi customizado pelo projeto (tem conteudo alem do template), avisar
3. Deletar o arquivo

### 3.7 Migrações de gitignore

Se a Fase 1.2b detectou entradas faltantes em `.gitignore`, append-las (sem sobrescrever):

**Entradas obrigatorias (todos os modos):**

```bash
for entry in \
  ".claude/specs/STATE.md" \
  ".claude/specs/*-plan.md" \
  ".claude/specs/*-research.md"
do
  grep -qxF "$entry" .gitignore || echo "$entry" >> .gitignore
done
```

**Entrada adicional para modo Notion/externo PURO** (so se Fase 1.2b detectou o cenario — `## Integracao Notion` no CLAUDE.md E `.claude/specs/backlog.md` NAO existe):

```bash
grep -qxF ".claude/specs/" .gitignore || echo ".claude/specs/" >> .gitignore
```

**NAO aplicar em modo hibrido** (Repo + integracao Notion com `backlog.md` local). A heuristica da Fase 1.2b ja filtra; aqui apenas append as entradas marcadas.

Se algum arquivo estava trackeado no git (STATE.md, `*-plan.md`, `*-research.md`, ou `.claude/specs/*` em modo Notion puro):
- **NÃO executar `git rm --cached` automaticamente.** Os arquivos seguem trackeados até o usuário rodar o comando manualmente — `git rm --cached` afeta a working tree de outros devs e precisa de coordenação.
- Apenas confirmar: ".gitignore atualizado com {N} entradas. Para remover arquivos do tracking, execute os comandos da seção 🔧 do relatório quando estiver coordenado com o time."

### 3.8 Cleanup de placeholders legados (auto + report)

Projetos instalados antes de v2.54.0 podem ter placeholders crus (`{src}`, `{ext}`, `{Adaptar: ...}`) em agents/skills/CLAUDE.md que nunca foram substituidos pelo setup. Esta sub-fase faz duas passagens:

**3.8a — Substituicao automatica de `{src}/{ext}/{frontend}/{backend}/{tests}/{DB}`**

Reusar a Fase 1 (deteccao de stack/estrutura) para obter os valores. Escanear `.claude/agents/*.md`, `.claude/skills/*/*.md` (e ate L2 em monorepo) procurando os placeholders. Substituir em-place com os valores detectados.

| Placeholder | Mapeamento |
|---|---|
| `{src}` | path do diretorio de codigo principal |
| `{ext}` | extensoes ativas separadas por virgula |
| `{frontend}` / `{backend}` | paths dos sub-projetos (monorepo) ou vazio |
| `{tests}` | path do diretorio de testes |
| `{DB}` | nome do banco (se detectavel) |

Se um placeholder nao tem mapeamento confiavel, deixar como esta — proxima sub-fase reporta.

**Report no UPDATE_REPORT.md:** `✅ Substitui N placeholders em M arquivos` ou `⚠️ K placeholders sem mapeamento — listados abaixo`.

**3.8b — Deteccao e report de `{Adaptar: ...}` residuais**

Escanear os mesmos diretorios + CLAUDE.md (raiz e L2) procurando blocos `{Adaptar: ...}`. **Nao substituir** — substituicao precisa de input humano sobre o conteudo. Apenas reportar.

**Report no UPDATE_REPORT.md:**
```
⚠️ {N} blocos {Adaptar:} residuais detectados:
- .claude/agents/security-audit.md:42 — {Adaptar: regras especificas do dominio}
- CLAUDE.md:38 — {Adaptar: regras inviolaveis do projeto}
...

Acoes sugeridas:
- Preencher manualmente com conteudo especifico do projeto, ou
- Converter em comentario HTML <!-- {Adaptar: ...} --> para o modelo ignorar
```

### 3.9 Prompts portaveis — migracao + cleanup (v2.55.0+)

A partir de v2.55.0, os prompts portaveis (`PRD_PORTABLE_PROMPT.md` e `BUG_INVESTIGATION_PORTABLE_PROMPT.md`) saem da distribuicao default e ficam como **opt-in** em `docs/portable/`. Esta sub-fase trata os 3 cenarios possiveis:

**Cenario A — Projeto NAO tem os arquivos (caminho antigo nem novo):** projeto ja era clean. Nao fazer nada.

**Cenario B — Projeto tem os arquivos no caminho antigo (`docs/PRD_PORTABLE_PROMPT.md` ou `docs/BUG_INVESTIGATION_PORTABLE_PROMPT.md`):** sao ~700 linhas que podem ser lixo ou ferramenta util. Perguntar ao dev:

```
Detectei prompts portaveis instalados (~700 linhas):
- docs/PRD_PORTABLE_PROMPT.md (415 linhas)
- docs/BUG_INVESTIGATION_PORTABLE_PROMPT.md (286 linhas)

Esses sao prompts para copiar+colar em OUTRAS LLMs (ChatGPT Custom GPTs, Claude.ai Projects, Gemini Gems) — nao sao lidos pelo Claude Code no projeto.

Voce usa para isso? [Y/n]
- Y: migrar para o novo caminho `docs/portable/` (mantem instalados)
- n: remover (libera ~700 linhas, sempre podem ser reinstalados via /upgrade-framework)
```

- **Y** → criar `docs/portable/`, mover os 2 arquivos, atualizar framework-tag interno (`framework-file: docs/portable/...`). Aplicar structural merge normal.
- **n** → remover os 2 arquivos. Reportar no UPDATE_REPORT: `🗑️ Removidos 2 prompts portaveis a pedido do dev`.

**Cenario C — Projeto ja tem em `docs/portable/`:** ja migrou. Aplicar structural merge normal nos 2 arquivos.

---
