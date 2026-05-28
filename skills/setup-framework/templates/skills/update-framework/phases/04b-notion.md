<!-- framework-tag: v2.55.0 framework-file: skills/update-framework/phases/04b-notion.md -->
# Fase 4b — Verificar integracao Notion


> **[Notion]** Se `## Integracao Notion` detectado: ler `NOTION_UPDATE_DETAILS.md` — contem Fase 4b completa (cenarios A-C, erros comuns, notion-fetch).

Falha de Notion NUNCA bloqueia o update. Se Notion nao esta acessivel, pular e avisar.

### Cleanup — SPECS_INDEX.md em modo Notion (depreca v2.52.0, SW8)

A partir de v2.52.0, `SPECS_INDEX.md` e `SPECS_INDEX_ARCHIVE.md` deixam de ser usados em modo **Notion puro** (database e o indice). Em **modo hibrido** (Notion para parte das specs + locais para outras), o `SPECS_INDEX.md` pode legitimamente ter conteudo — nao remover sem confirmar.

**Aplica quando:** `FRAMEWORK_MODE != light` E `## Integracao Notion (specs)` existe em algum `CLAUDE.md` do projeto (raiz ou L2+ em monorepo) E (`SPECS_INDEX.md` OU `SPECS_INDEX_ARCHIVE.md`) existe no escopo correspondente.

**Escopo (single-repo vs monorepo):**

- **Single-repo:** trabalhar sobre `SPECS_INDEX.md`/`SPECS_INDEX_ARCHIVE.md` na raiz do projeto.
- **Monorepo com `SPEC_DISTRIBUTION = "centralized"` (padrao):** mesmo que single-repo — apenas a raiz tem `SPECS_INDEX.md`.
- **Monorepo com `SPEC_DISTRIBUTION = "distributed"`:** iterar por cada sub-projeto listado em `## Monorepo` do CLAUDE.md L0. Para cada sub-projeto:
  - Verificar se `{SUB_PROJECT}/CLAUDE.md` (L2) tem `## Integracao Notion (specs)`.
  - Se sim **e** `{SUB_PROJECT}/SPECS_INDEX.md` existe → aplicar procedimento ao sub-projeto.
  - Se nao (sub-projeto e modo local) → skip silencioso desse sub-projeto.
  - Tambem aplicar a raiz se a raiz tiver `## Integracao Notion (specs)` no L0 (alguns monorepos tem specs comuns na raiz).

**Procedimento (por escopo aplicavel):**

1. **Perguntar o modo do escopo** (UMA VEZ por escopo, antes de qualquer remocao):
   > "Detectei `SPECS_INDEX.md` em `{escopo}` e `## Integracao Notion (specs)` no CLAUDE.md correspondente. Como este projeto usa o Notion?
   > 1. **Notion puro** — todas as specs vivem no Notion; `SPECS_INDEX.md` virou esqueleto e pode ser removido (SW8 v2.52.0).
   > 2. **Hibrido** — uso o Notion para parte das specs e mantenho specs tecnicas locais com `SPECS_INDEX.md` ativo. Manter o arquivo.
   > 3. **Pular** — nao mexer agora, decidir depois."
   - Se resposta = **2 (Hibrido)** ou **3 (Pular)** → registrar em `SETUP_REPORT.md` e **encerrar o cleanup deste escopo** (nao tocar SPECS_INDEX*).
   - Se resposta = **1 (Notion puro)** → seguir passos 2-4.

2. **Backup obrigatorio antes de qualquer remocao** (mitiga risco de data loss):
   ```bash
   mkdir -p .claude/.update-backup/v2.52.0/{escopo}
   [ -f {escopo}/SPECS_INDEX.md ] && cp {escopo}/SPECS_INDEX.md .claude/.update-backup/v2.52.0/{escopo}/SPECS_INDEX.md
   [ -f {escopo}/SPECS_INDEX_ARCHIVE.md ] && cp {escopo}/SPECS_INDEX_ARCHIVE.md .claude/.update-backup/v2.52.0/{escopo}/SPECS_INDEX_ARCHIVE.md
   ```
   Para single-repo, `{escopo}` = `.` (path do backup vira `.claude/.update-backup/v2.52.0/SPECS_INDEX.md`). Para sub-projeto monorepo, `{escopo}` = `{SUB_PROJECT}`.

3. **Para `SPECS_INDEX.md`:**
   - Contar entradas com dados via regex explicito — linhas de tabela com ID no formato `LETRAS-NUMEROS` (ex: `AUTH-1`, `SW8`):
     ```bash
     N=$(grep -cE "^\| [A-Z][A-Z0-9]*-?[0-9]+ " {escopo}/SPECS_INDEX.md || true)
     ```
     Esse padrao casa linhas como `| AUTH-1 | Login | ...` ou `| SW8 | ... | ...`. Ignora linhas de header (`| ID | Title |`), separadores (`|---|---|`) e linhas em branco. Se a tabela do projeto usa outro padrao de ID, ajustar o regex e registrar a contagem usada.
   - **Se N > 0:** perguntar ao usuario:
     > "`SPECS_INDEX.md` em `{escopo}` tem {N} entradas com dados. Mover para `SPECS_INDEX_ARCHIVE.md` antes de remover? [Sim/Nao]"
     - **Se Sim:** append em `{escopo}/SPECS_INDEX_ARCHIVE.md` (criar se nao existir) uma secao `## Migracao v2.52 — entradas orfas em modo Notion` com as {N} entradas preservando formato. Em seguida, remover `{escopo}/SPECS_INDEX.md`.
     - **Se Nao:** remover `{escopo}/SPECS_INDEX.md` direto (backup ja foi feito no passo 2 — recuperavel via `.claude/.update-backup/`).
   - **Se N = 0 (so cabecalhos):** remover sem perguntar (backup ja preserva o arquivo original).

4. **Para `SPECS_INDEX_ARCHIVE.md` (apos o cleanup do ativo):**
   - Se foi usado como destino da migracao no passo 3: **manter** (servira de historico das entradas orfas).
   - Se o usuario optou por remover sem migrar OU se nao havia ativo e o archive existe vazio: perguntar:
     > "`SPECS_INDEX_ARCHIVE.md` em `{escopo}` tambem nao e mais usado em modo Notion. Remover? [Sim/Nao]"
     - **Se Sim:** remover (backup ja feito).
     - **Se Nao:** manter (sera ignorado pelas skills).

5. **Registrar no `SETUP_REPORT.md`** linhas indicando o estado final por escopo:
   ```
   - {escopo}/SPECS_INDEX.md — removido (modo Notion puro, SW8 v2.52.0; {N} entradas migradas para ARCHIVE | OU: arquivo vazio removido); backup em .claude/.update-backup/v2.52.0/{escopo}/
   - {escopo}/SPECS_INDEX_ARCHIVE.md — mantido (historico de entradas orfas) | OU: removido; backup em .claude/.update-backup/v2.52.0/{escopo}/
   ```
   Se o usuario escolheu "Hibrido" ou "Pular":
   ```
   - {escopo}/SPECS_INDEX.md — mantido (modo {hibrido|pular}; SW8 cleanup nao aplicado)
   ```

**NAO aplica em:**
- Modo local (sem `## Integracao Notion (specs)` no CLAUDE.md correspondente) — `SPECS_INDEX.md` continua obrigatorio.
- Modo light — nao tem Notion por design.
- Escopo (raiz ou sub-projeto) cuja resposta foi "Hibrido" ou "Pular" no passo 1.

**Recuperacao:** se o usuario perceber depois que precisava do arquivo, restaurar de `.claude/.update-backup/v2.52.0/{escopo}/`. O backup fica no projeto por 1 versao — `/update-framework` futuro pode oferecer cleanup do backup antigo.

---
