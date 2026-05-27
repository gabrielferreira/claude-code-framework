<!-- framework-tag: v2.53.0 framework-file: skills/update-framework/STRUCTURAL_MERGE_DETAILS.md -->
# Structural Merge Details — update-framework

> Receita mecanica de merge structural + filtros pre-aplicacao + verificacao pos-aplicacao.
> Carregado pelo SKILL.md quando ha arquivos com estrategia structural ou renames na lista de mudancas.

---

## 3.0 Filtros pre-aplicacao (ANTES de aplicar qualquer arquivo)

**Esta fase e OBRIGATORIA e deve ser executada ANTES de qualquer outra sub-fase (3.1, 3.2, etc.).**

### Passo 0 — Resolucao de templates por modo framework

Se `FRAMEWORK_MODE=light` (detectado na Fase 0.4):
- Para cada arquivo `structural` que precisa de merge: buscar template em `${FRAMEWORK_PATH}/../templates-light/{path}` primeiro. Se nao existe, usar `${FRAMEWORK_PATH}/{path}`.
- Isso garante que o merge usa o template correto (ex: CLAUDE.md light, spec-driven light) em vez de adicionar secoes full-only ao projeto light.
- Arquivos tier=`full` que nao existem no projeto: **skip silencioso** (ja filtrado na Fase 0.4).
- Arquivos tier=`full` que existem no projeto: atualizar normalmente usando template full (`${FRAMEWORK_PATH}/{path}`).

Se `FRAMEWORK_MODE=full`: usar apenas `${FRAMEWORK_PATH}/{path}` (comportamento atual).

> **Se Notion detectado:** ver `NOTION_UPDATE_DETAILS.md` para Passos 1-4 (detectar modo spec, remover arquivos locais, limpar CLAUDE.md refs, excluir da lista de aplicacao).

---

## 3.1b Aplicar renames

Antes do merge structural, aplicar renames declarados na secao "Renames" do MANIFEST. Renames sao arquivos que mudaram de path entre versoes (ex: `README.md` -> `SKILL.md` ao converter skill passiva em slash command).

Para cada rename cuja versao "Desde" > versao instalada no projeto:

1. **Se projeto tem o path antigo:**
   a. **Backup:** copiar arquivo antigo para `.claude/.update-backup/{tag}/{path-antigo}`
   b. **Ler** conteudo customizado do arquivo antigo
   c. **Merge structural** com o template do path novo:
      - Frontmatter YAML: usar do template (novo — nao existia no arquivo antigo)
      - Framework-tag: usar do template (atualizado)
      - Secoes H2/H3: mesmo algoritmo do 3.2 (preservar customizacoes do projeto, adicionar secoes novas do framework)
   d. **Salvar** resultado no path novo
   e. **Deletar** arquivo antigo
   f. **Informar** ao dev: "Renomeado: {antigo} -> {novo} (customizacoes preservadas)"

2. **Se projeto ja tem o path novo:** skip (ja migrado)
3. **Se nenhum dos dois existe:** tratar como arquivo novo (copiar template na Fase 3.4)

---

## 3.2 Aplicar structural — receita mecanica

> **REGRA CRITICA:** O merge structural NUNCA substitui conteudo customizado. Secoes existentes no projeto sao INTOCAVEIS. O merge so ADICIONA secoes novas e PERGUNTA sobre removidas.

Para cada arquivo `structural`, seguir esta receita:

### Passo 0 — Short-circuit

Comparar framework-tag do projeto com framework-tag do source:
- Se **iguais** -> SKIP (nada mudou neste arquivo). Atualizar tag e seguir pro proximo.
- Se **diferentes** -> continuar com merge.

**Economia:** em update tipico, ~80% dos arquivos structural nao mudaram entre versoes — short-circuit evita analise desnecessaria.

### Passo 1 — Backup

Copiar arquivo atual para `.claude/.update-backup/{tag}/{path}` ANTES de qualquer alteracao.

### Passo 2 — Extrair headers

```
Usar Grep no source: grep -n "^## \|^### " source.md -> lista_source[]
Usar Grep no projeto: grep -n "^## \|^### " projeto.md -> lista_projeto[]
```

Emitir ambos os Greps em paralelo (mesma mensagem).

### Passo 3 — Calcular diff de secoes

```
NOVAS     = headers em lista_source que NAO estao em lista_projeto
REMOVIDAS = headers em lista_projeto que NAO estao em lista_source
EXISTENTES = headers em ambas as listas
```

### Passo 4 — Aplicar

- **NOVAS:** extrair conteudo da secao do source (desde header ate proximo header de mesmo nivel ou superior) -> APPEND ao final do arquivo do projeto, na posicao equivalente. Se a secao nova e H3, inserir dentro do H2 correspondente.
- **REMOVIDAS:** perguntar ao usuario: "Secao '{nome}' foi removida do framework. Remover do seu projeto? [Sim/Nao]"
- **EXISTENTES:** NAO TOCAR. Conteudo do projeto e sagrado. Zero analise de conteudo, zero heuristica de customizacao.

### Passo 5 — Finalizar

1. Atualizar framework-tag na linha 1 para a nova versao
2. Verificar: todas as secoes que existiam no backup continuam existindo no resultado. Se alguma sumiu -> **reverter para backup** e reportar erro.
3. Registrar no relatorio: secoes adicionadas, secoes removidas (se usuario confirmou), secoes preservadas

---

## 3.2b Aplicar content patches (mudancas intra-secao)

Apos o merge structural, verificar se o migration desta versao contem **content patches** — mudancas de conteudo dentro de secoes existentes que o merge structural nao aplica automaticamente.

1. **Ler o migration** (`migrations/v{ANTERIOR}-to-v{NOVA}.md`) e localizar a secao "Content patches" (se existir)
2. **Para cada content patch:**
   - Identificar o arquivo e secao afetada
   - Verificar se o arquivo esta no projeto
   - Mostrar ao usuario: texto antigo -> texto novo + motivo da mudanca
   - Perguntar: "Aplicar esta mudanca? [S/n/ver diff]"
   - Se sim: aplicar a substituicao no arquivo do projeto
   - Se nao: registrar no relatorio como "patch nao aplicado — revisar manualmente"
3. **Se o migration nao tem content patches:** pular esta fase

> **Por que content patches existem:** o merge structural preserva conteudo customizado — isso e correto. Mas quando o framework muda uma regra, tabela ou instrucao DENTRO de uma secao existente (ex: reescreve a tabela de classificacao, torna TDD condicional), essa mudanca precisa ser surfaced manualmente. Content patches sao o mecanismo para isso.

---

## 3.2b.CLAUDE Aplicar content patches direcionados a CLAUDE.md (excecao ao `manual`)

CLAUDE.md tem strategy `manual` no MANIFEST: o framework nunca altera o arquivo automaticamente. Mas blocos extraidos para skills/docs/defaults seguem em CLAUDE.md de projetos antigos — `/update-framework` so adiciona secoes faltantes, nunca remove conteudo legado. Esta sub-fase e a unica excecao ao `manual`: permite remover blocos via patches **declarados explicitamente em migration** e **sempre com aprovacao do dev** (mesmo com `--yes`).

### Pre-condicao

Executar esta sub-fase **apenas se** o migration desta versao tem secao `### 🔧 Content patches — CLAUDE.md (manual, opt-in)`. Se nao tem, skip silencioso.

### Diferencas do 3.2b normal

| Aspecto | 3.2b (structural) | 3.2b.CLAUDE (CLAUDE.md) |
|---|---|---|
| Quando aplica | Apos Fase 3.2 (structural merge) | Apos Fase 3.3 (diff manual de CLAUDE.md) |
| Default de aprovacao | Pergunta `[S/n/ver diff]` | **Sempre** pergunta, mesmo com `--yes` |
| Matching | Por header H2/H3 + texto literal | Por header H2/H3 (loose) + heuristica de tamanho |
| Backup | Fase 3.2 Passo 1 ja fez | Backup individual por patch |
| Em caso de nao-match | Skip silencioso | Registrar "patch nao aplicado — bloco nao encontrado" |
| Iteracao | 1 arquivo por patch | Iterar por todos os CLAUDE.md (L0 e L2+ se monorepo) |

### Receita

Para cada patch com `target: CLAUDE.md` declarado no migration:

1. **Identificar arquivos-alvo:**
   - CLAUDE.md L0 (raiz do projeto) — sempre
   - Se monorepo (detectado na Fase 0): cada `{sub}/CLAUDE.md` listado em `## Monorepo` do CLAUDE.md L0
2. **Para cada CLAUDE.md identificado:**
   a. **Tentar match:** aplicar o `match` declarado (regex multi-line ou header H2/H3). Se NAO match → registrar `skip: bloco nao encontrado em {path}` e continuar para proximo patch.
   b. **Backup individual:** copiar `{path}` para `.claude/.update-backup/{tag}/CLAUDE.md.{patch-id}` ANTES de qualquer alteracao.
   c. **Mostrar ao dev:**
      - Bloco encontrado (com linhas no arquivo)
      - Acao proposta (remover / substituir / inserir `@import`)
      - Rationale do patch ("este bloco saiu porque vive em `.claude/skills/X/README.md`")
      - Pointer a inserir no lugar (se declarado)
   d. **Perguntar:** `Aplicar este patch? [s/n/ver diff completo]`
      - `s` → aplicar substituicao
      - `n` → registrar "patch nao aplicado por escolha do dev" e seguir
      - `ver diff completo` → mostrar diff colorido full (texto antes + depois) e perguntar novamente
   e. **Se aplicar:** validar resultado (ver Verificacao abaixo). Se passar → seguir. Se falhar → restaurar do backup e registrar como erro.

### Actions suportadas

| Action | Comportamento |
|---|---|
| `remove` | Remover o bloco. Se `pointer` declarado, inserir essa linha no lugar. |
| `replace` | Substituir o bloco por `replacement` (texto custom). |
| `replace-with-import` | Substituir o bloco pela linha `@.claude/framework-defaults/{name}.md`. Modo usado quando CE8 disponibiliza defaults. |

### Verificacao pos-patch (por arquivo tocado)

Apos aplicar TODOS os patches em um CLAUDE.md, validar:

1. **Headers obrigatorios preservados:** confirmar que o arquivo ainda tem `# CLAUDE.md`, `## Comandos`, `## Skills` (ou variantes), `## Agents` (ou variantes). Lista canonica em MANIFEST.md.
2. **Estrutura intacta:** code fences balanceados (`` ``` `` em pares), sem linhas em branco multiplas em cascata (>3 consecutivas), sem trailing whitespace nas linhas tocadas.
3. **Tamanho razoavel:** arquivo nao reduziu mais que 50% — se reduziu, alertar dev ("Aplicacao dos patches reduziu CLAUDE.md em X%. Verifique se nao perdeu conteudo importante. Continuar? [s/n]").

Se qualquer verificacao falha → restaurar de TODOS os backups daquele arquivo (ordem reversa) e reportar.

### Relatorio

Registrar no relatorio final do update:
- Patches aplicados (com path e patch-id)
- Patches nao aplicados (com motivo: nao-match / dev escolheu nao / erro)
- Tamanho antes/depois de cada CLAUDE.md tocado

> **Por que existe:** projetos antigos acumulam blocos boilerplate (RPI, classificacao, context budget, scope guardrail, contagens) que ja vivem em skills/docs canonicas. Sem este mecanismo, CLAUDE.md so cresce — `/update-framework` adiciona mas nunca remove. Esta sub-fase e a unica via segura para limpar blocos legados sem violar a invariante "CLAUDE.md nunca e alterado silenciosamente".

---

## 3.5 Verificacao pos-aplicacao (OBRIGATORIA)

Apos aplicar TODOS os merges structural (Fase 3.2), rodar esta verificacao automatica antes de qualquer outra fase:

1. **Para cada arquivo structural que foi tocado:**
   - Ler o arquivo resultante
   - Ler o backup em `.claude/.update-backup/{tag}/{path}`
   - **Comparar secao por secao:**
     - Se uma secao no backup tinha conteudo customizado (libs reais, paths reais, exemplos adaptados) e a secao no resultado tem conteudo generico/placeholder -> **REGRESSAO DETECTADA**
   - **Indicadores de regressao:**
     - Backup tinha `elogger` -> resultado tem `console.log` ou `log.Printf`
     - Backup tinha `erros.Wrap` -> resultado tem `fmt.Errorf`
     - Backup tinha branches reais (main, release, sandbox) -> resultado tem `develop`, `feature/*`
     - Backup tinha framework de teste real (Vitest, Pytest) -> resultado tem `{Jest / Vitest}`
     - Backup tinha exemplos Go -> resultado tem exemplos JS/TS
     - Qualquer troca de linguagem de exemplos de codigo

2. **Se detectou regressao:**
   - **Restaurar o arquivo do backup** imediatamente: `cp backup resultado`
   - Avisar: "REGRESSAO DETECTADA em {arquivo}: secao {secao} teve conteudo customizado substituido por generico. Arquivo restaurado do backup. Secoes novas do framework NAO foram adicionadas."
   - Registrar no relatorio como "FALHA — merge revertido"
   - **Tentar novamente com merge mais conservador:** adicionar APENAS as secoes novas (que nao existiam no backup) sem tocar nas existentes

3. **Se nao detectou regressao:**
   - Registrar no relatorio como "OK — conteudo customizado preservado"

> **Por que isso existe:** em execucoes anteriores o update substituiu conteudo customizado (ex: elogger -> console.log, branches reais -> genericas). Esta verificacao e a ultima barreira de seguranca contra esse tipo de regressao.

---

## 3.6 Remover obsoletos

1. Confirmar com o usuario antes de cada remocao
2. Se o arquivo foi customizado pelo projeto (tem conteudo alem do template), avisar
3. Deletar o arquivo
