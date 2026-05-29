# Processo de Release — claude-code-framework

> Guia interno (não distribuído, sem framework-tag). Apontado por `CLAUDE.md` § "Versionamento e release". **Ler antes de qualquer release/tag/publish.**

Quando o usuario pedir para publicar, criar tag, fazer release, ou qualquer variacao disso — executar este processo automaticamente. Nao perguntar "quer que eu faca release?" — ja fazer. Mostrar a analise e o bump sugerido, e so pausar para confirmacao se houver ambiguidade real (ex: commit que pode ser minor ou major).

## 1. Validar pre-release

Antes de qualquer bump:

- **Working directory limpo?** Se nao, commitar ou pedir pro usuario decidir.
- **Source e templates em sincronia?** Comparar cada source com seu template (`diff source template`). Se divergirem, sincronizar e commitar antes.
- **MANIFEST atualizado?** Se adicionou/removeu arquivo desde a ultima release, verificar se o MANIFEST reflete isso.
- **CHANGELOG atualizado?** Adicionar entrada para a nova versao com commits agrupados por tipo (feat/fix/docs), **incluindo apenas mudancas que chegam ao usuario final** (skills, agents, templates, docs distribuidos, scripts copiados para projetos). Omitir mudancas internas (BACKLOG, CONTRIBUTING, TASK_CHECKLIST, ECOSYSTEM, item-specs, CI, scripts de validacao do framework). Se `CHANGELOG.md` nao existe, criar.
- **Framework-tags consistentes?** Rodar `scripts/validate-tags.sh` (ou `grep -r "framework-tag:" --include="*.md"`) e confirmar que todos apontam para a mesma versao.

## 2. Determinar o bump

Ler os commits desde a ultima tag:
```bash
git log $(git describe --tags --abbrev=0)..HEAD --oneline --format="%s"
```

Analisar **semanticamente** (nao so por prefixo), **considerando apenas o que chega ao usuario final** (projetos que instalaram o framework):

- Algum commit muda skill, agent, template, doc ou script distribuido para projetos? → conta para o bump
- Commit afeta so arquivos internos do framework (BACKLOG.md, CONTRIBUTING.md, TASK_CHECKLIST.md, ECOSYSTEM.md, item-specs, CI, scripts de validacao)? → **nao conta para o bump**

Regras de bump:
- Algum commit chega ao usuario e quebra compatibilidade? → **major**
- Algum commit chega ao usuario e adiciona funcionalidade nova? → **minor**
- Todos os commits que chegam ao usuario sao correcoes ou ajustes? → **patch**
- So commits internos desde a ultima tag? → **sem release** (aguardar mudancas que cheguem ao usuario)

Mostrar brevemente: commits separados por "chega ao usuario" vs "interno", bump detectado, versao resultante. Se o bump for claro, aplicar direto. So pausar se houver duvida real entre niveis.

## 3. Aplicar o bump

Preferir `scripts/release.sh` — automatiza os passos 1-5 abaixo (VERSION, JSONs, framework-tags excluindo `migrations/`, sincronia de templates e check-sync). Uso:

```bash
bash scripts/release.sh {major|minor|patch|vX.Y.Z}
# ou não-interativo:
bash scripts/release.sh minor --yes
```

O script NAO faz commit, tag ou push — esses passos continuam manuais (passos 6-8). Se o script falhar, investigar o erro (em geral `check-sync.sh` reportando divergência) antes de seguir.

**Passos manuais equivalentes** (se precisar rodar sem o script, ex: recovery):

1. **VERSION** — atualizar com a nova versao
2. **plugin.json** — atualizar campo `version`
3. **marketplace.json** — atualizar campo `version` (mesmo valor)
4. **plugin.json + marketplace.json templates** — copiar ambos para `skills/setup-framework/templates/.claude-plugin/` (CI valida que ambos tem a mesma versao)
4. **Framework-tags** — atualizar todos os `<!-- framework-tag: vX.Y.Z -->` nos .md:
   ```bash
   grep -rl "framework-tag: v" --include="*.md" . | grep -v "migrations/" | xargs sed -i '' "s/framework-tag: v[0-9]*\.[0-9]*\.[0-9]*/framework-tag: vNOVA/g"
   ```
5. **Sincronizar templates** — apos atualizar tags, rodar `bash scripts/check-sync.sh` para confirmar. O sed acima ja atualiza templates (o grep pega templates/ e templates-light/), mas check-sync valida que nada ficou inconsistente.
6. **Commit** com mensagem `release: vX.Y.Z`
7. **Tag** — `git tag vX.Y.Z`
8. **Push** — perguntar ao usuario antes de `git push && git push --tags`
9. **GitHub Release** — criar a release no GitHub com as notas do `CHANGELOG.md`:
   ```bash
   notes=$(awk -v t="X.Y.Z" 'BEGIN{f=0} /^## \[/{if(f)exit; if(index($0,"[" t "]"))f=1; next} f' CHANGELOG.md)
   gh release create vX.Y.Z --title vX.Y.Z --latest --notes "$notes"
   ```
   Sem esse passo a tag existe mas nao aparece na sidebar "Releases" do GitHub nem em feeds de quem acompanha o repo.

## 4. Gerar migration

Apos o bump e antes do commit de release, gerar o arquivo de migration para esta versao. Migrations sao guias de atualizacao manual — como migrations de banco de dados, mas para o framework.

1. **Obter o diff entre a tag anterior e HEAD:**
   ```bash
   git diff ${TAG_ANTERIOR}..HEAD --name-status
   ```

2. **Classificar cada arquivo pelo MANIFEST** (overwrite/structural/manual/skip/new/removed)

3. **Gerar `migrations/v{ANTERIOR}-to-v{NOVA}.md`** usando o template `migrations/MIGRATION_TEMPLATE.md`:
   - Para cada arquivo **overwrite**: listar o path e descrever o que mudou (resumo do diff)
   - Para cada arquivo **structural**: listar secoes H2/H3 adicionadas ou removidas. **Alem disso**, identificar **mudancas de conteudo dentro de secoes existentes** (ex: tabela reescrita, regra adicionada, linguagem alterada). Para cada mudanca intra-secao significativa, incluir um bloco "content patch" com:
     - Arquivo e secao afetada
     - Texto antigo (resumo ou trecho)
     - Texto novo (completo)
     - Motivo da mudanca
     > **Importante:** o merge structural do update so adiciona/remove secoes — nao atualiza conteudo dentro de secoes existentes por si só. A partir de v2.56.0, o `/update-framework` detecta mudancas intra-secao automaticamente via **3-way merge** (sub-fase 3.2c) quando a base esta disponivel; content patches permanecem como override opcional (e como unico caminho quando a base e indisponivel). Declarar content patches para mudancas intra-secao criticas garante a propagacao em ambos os casos.
   - Para cada arquivo **manual**: incluir o diff relevante para o usuario decidir
   - **Content patches direcionados a CLAUDE.md (excecao ao `manual`):** se a release extrai blocos do CLAUDE.template ou move conteudo para `defaults/`/skills/docs, declarar patches na secao `### 🔧 Content patches — CLAUDE.md (manual, opt-in)` do migration. Cada patch tem `target: CLAUDE.md`, `action` (remove/replace/replace-with-import), `match` (regex/header conservador), `rationale` e opcional `pointer`. O `/update-framework` aplica via sub-fase **3.2b.CLAUDE** com aprovacao explicita por patch — mesmo com `--yes`. Ver formato no `migrations/MIGRATION_TEMPLATE.md`.
   - Para cada arquivo **novo**: descrever o que e, para que serve, e quando e relevante
   - Para cada arquivo **removido**: explicar o motivo e apontar substituto
   - Agrupar por estrategia, na ordem: overwrite → structural (secoes novas) → structural (content patches) → content patches CLAUDE.md → manual → novos → removidos
   - Omitir secoes vazias (ex: se nao tem arquivos removidos, nao incluir a secao)

4. **Validar:** o migration deve ser auto-contido — alguem sem acesso ao Claude Code consegue ler e aplicar cada passo manualmente.

5. **Incluir o migration no commit de release** (mesmo commit que VERSION, plugin.json e framework-tags).

> **Nota:** migrations nao sao geradas retroativamente.

## 5. Checklist pos-release

Verificar que tudo ficou consistente:

- [ ] `VERSION` contem a nova versao
- [ ] `plugin.json` contem a mesma versao
- [ ] `CHANGELOG.md` tem entrada para a nova versao
- [ ] `migrations/v{ANTERIOR}-to-v{NOVA}.md` existe e esta completo
- [ ] `scripts/validate-tags.sh` passa sem erros
- [ ] Todos os sources estao sincronizados com templates (`diff source template`)
- [ ] Novo doc/skill/agent tem entrada no MANIFEST
- [ ] Tag criada (`git tag -l`)
- [ ] **`BACKLOG.md` e `item-specs/INDEX.md` atualizados:** substituir todas as entradas `pendente release` na secao "Concluidos" pela versao real recem publicada (ex: `v2.X.0 — AAAA-MM-DD`)
- [ ] Testar em repo real: `./scripts/install-skills.sh` + `/setup-framework` funciona
