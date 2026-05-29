<!-- framework-tag: v2.56.0 framework-file: skills/update-framework/STRUCTURAL_MERGE_DETAILS.md -->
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
- **REMOVIDAS:**
  - **Se `THREE_WAY_AVAILABLE` (base obtida via `git show TAG_INSTALADA:{path}`):** distinguir origem. Se a secao **existe na base** -> o framework a removeu -> perguntar "Secao '{nome}' foi removida do framework. Remover do seu projeto? [Sim/Nao]". Se a secao **nao existe na base** -> foi o dev que criou -> **preservar sem perguntar** (nao e ruido do framework).
  - **Senao (sem base):** comportamento conservador atual — perguntar "Secao '{nome}' foi removida do framework. Remover do seu projeto? [Sim/Nao]".
- **EXISTENTES:**
  - **Se `THREE_WAY_AVAILABLE`:** NAO resolver aqui — encaminhar para a sub-fase **3.2c (3-way intra-secao)**, que detecta mudancas de conteudo dentro da secao comparando base x novo x projeto.
  - **Senao:** NAO TOCAR. Conteudo do projeto e sagrado. Zero analise de conteudo (fallback: mudancas intra-secao so chegam via content patches 3.2b/3.2b.CLAUDE, se declarados no migration).

### Passo 5 — Finalizar

1. Atualizar framework-tag na linha 1 para a nova versao
2. Verificar: todas as secoes que existiam no backup continuam existindo no resultado. Se alguma sumiu -> **reverter para backup** e reportar erro.
3. Registrar no relatorio: secoes adicionadas, secoes removidas (se usuario confirmou), secoes preservadas

---

## 3.2c Aplicar 3-way intra-secao (deteccao automatica de mudancas de conteudo)

> **Objetivo:** detectar e aplicar mudancas que o framework fez DENTRO de secoes existentes (regra reescrita, tabela atualizada, instrucao alterada) — o ponto cego do merge structural (Passo 4 "EXISTENTES: NAO TOCAR"). Roda apos o Passo 5 do 3.2, para cada arquivo `structural` ou `manual` modificado.

### Pre-condicao

Executar **apenas se `THREE_WAY_AVAILABLE`** (detectado na Fase 0). Se `false` (clone raso, tag instalada inacessivel, projeto sem tag), **pular** — o fluxo cai no comportamento conservador (content patches declarados em 3.2b/3.2b.CLAUDE). Registrar no relatorio: "deteccao 3-way pulada: base indisponivel ({motivo})".

### As tres fontes

| Fonte | Como obter | Papel |
|---|---|---|
| **base** | `cd ${FRAMEWORK_PATH} && git show ${TAG_INSTALADA}:{template-path}` | versao que o projeto recebeu na instalacao anterior |
| **novo** | `${FRAMEWORK_PATH}/{template-path}` (full) ou `${FRAMEWORK_PATH}/../templates-light/{template-path}` se `FRAMEWORK_MODE=light` | versao atual do framework |
| **projeto** | arquivo instalado no projeto | base + customizacoes do dev |

Se `git show` falhar para um arquivo especifico (ex: o template foi renomeado entre versoes), tratar **esse arquivo** como base indisponivel e pular (registrar no relatorio).

### Normalizacao (antes de comparar — garante idempotencia)

Ao comparar qualquer par de secoes, normalizar ambos os lados:
- Ignorar a linha `<!-- framework-tag: ... -->` (muda a cada release sem ser mudanca de conteudo)
- Remover trailing whitespace de cada linha
- Normalizar fim de linha (LF) e colapsar `\n` final unico

Sem normalizacao, a tag bumpada ou espacos sobrando gerariam falsos conflitos e quebrariam a regra de idempotencia (rodar 2x = nenhuma mudanca na 2a vez).

### Receita

1. **Segmentar por header** (mesma extracao do 3.2 Passo 2): para `base`, `novo` e `projeto`, mapear cada secao H2/H3 ao seu conteudo (do header ate o proximo header de nivel igual/superior).
2. **Conjunto de secoes a avaliar:** `EXISTENTES` (secoes presentes em `projeto` E `novo`). (NOVAS/REMOVIDAS ja foram tratadas no 3.2 Passo 4.)
3. **Para cada secao `s` em EXISTENTES**, sejam `b`, `n`, `p` as versoes normalizadas em base/novo/projeto:

   | Condicao | Significado | Acao |
   |---|---|---|
   | `b` ausente (secao nova no framework, ja era EXISTENTE no projeto por coincidencia) | sem base confiavel p/ `s` | tratar como conflito -> perguntar |
   | `b == n` | framework nao mudou `s` | **SKIP** (preserva projeto, mesmo customizado) |
   | `b != n` e `p == b` | framework mudou; dev nao customizou | **auto-aplicar** `n` (substituir secao no projeto) + registrar |
   | `b != n` e `p == n` | dev ja esta na versao nova | **SKIP** (idempotente) |
   | `b != n` e `p != b` e `p != n` | **conflito**: ambos mexeram | **PERGUNTAR** (nunca auto) |

4. **Pergunta de conflito** (`b != n` e dev customizou): mostrar
   - O que o **framework** mudou: diff `b -> n` (so a mudanca do framework, focada — nao o diff ruidoso template-vs-projeto)
   - A versao **atual do dev**: `p`
   - Opcoes: `[aplicar versao do framework / manter a minha / ver diff completo / pular]`
   - `aplicar` -> substituir `s` no projeto por `n`. `manter`/`pular` -> registrar "conflito nao resolvido — revisar manualmente". `ver diff completo` -> mostrar os tres lados e perguntar de novo.
5. **Matching falho:** se o framework mudou uma secao (`b != n`) mas nao ha header correspondente no projeto (dev renomeou o header), registrar no relatorio (categoria 👀): "framework mudou a secao '{nome}', nao encontrei correspondente no seu projeto — revise manualmente". **Nunca** descartar silenciosamente.
6. **Finalizar:** atualizar framework-tag; rodar a verificacao pos-aplicacao (3.5).

### Excecao CLAUDE.md (strategy `manual`)

O 3-way tambem cobre CLAUDE.md (L0 e cada L2+ em monorepo), substituindo o diff ruidoso do 3.3. Diferenca: como CLAUDE.md e `manual` por politica, **sempre perguntar, mesmo quando `p == b`** (nunca auto-aplicar). O ganho e a pergunta focada (mostra `b -> n`, a mudanca do framework) em vez do diff inteiro template-vs-projeto.

### Precedencia sobre content patches

Se o migration desta versao declara um **content patch** (3.2b) ou **patch CLAUDE.md** (3.2b.CLAUDE) que cobre uma secao, o patch declarado **tem precedencia** sobre o 3-way para aquela secao (o autor quis controle fino — ex: `replace-with-import`). O 3-way cobre automaticamente todas as demais secoes. Resultado: content patches deixam de ser **obrigatorios** para propagar mudancas intra-secao; viram refinamento opcional.

### Relatorio

Registrar: secoes auto-aplicadas (framework mudou, dev nao tocou), conflitos resolvidos (aplicado/mantido), conflitos nao resolvidos (revisar), matchings falhos (👀), e arquivos pulados por base indisponivel.

---

## 3.2b Aplicar content patches (mudancas intra-secao)

> **Nota (v2.56.0+):** com a sub-fase **3.2c (3-way)**, content patches deixaram de ser **obrigatorios** — o 3-way detecta e aplica mudancas intra-secao automaticamente quando `THREE_WAY_AVAILABLE`. Content patches permanecem como **override de controle fino** (ex: `replace-with-import`, matching complexo, ou quando a base nao esta disponivel) e tem **precedencia** sobre o 3-way para as secoes que cobrem.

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
