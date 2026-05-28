<!-- framework-tag: v2.54.0 framework-file: docs/MIGRATION_GUIDE.md -->

# Guia de Migracao

Como atualizar o claude-code-framework entre versoes e resolver problemas comuns de migracao.

## Verificar versao atual

```bash
grep "framework-tag:" CLAUDE.md
# ou verificar qualquer arquivo do framework:
grep -r "framework-tag:" .claude/ docs/ scripts/ --include="*.md"
```

A tag mostra a versao instalada no formato `framework-tag: vX.Y.Z`.

## Como atualizar

Execute a skill de atualizacao na raiz do projeto:

```
/update-framework
```

O comando detecta automaticamente a versao instalada, compara com o framework source, e aplica as mudancas de acordo com a estrategia de cada arquivo.

Para ver o que mudaria sem aplicar:

```
/update-framework --dry-run
```

## Notas de migracao por versao

Notas detalhadas de cada release vivem em `migrations/v{X}-to-v{Y}.md` no repo do framework. O `/update-framework` aplica patches structural e mostra content patches do migration correspondente ao seu gap de versão.

## Estrategias de atualizacao

O `/update-framework` trata cada arquivo conforme sua estrategia no MANIFEST:

| Estratégia | O que acontece | Seus arquivos |
|---|---|---|
| **overwrite** | Substituido direto. Sem customizacao. | Plugin, migrations |
| **structural** | Compara secoes H2/H3; adiciona novas; remove obsoletas; nao modifica texto dentro de secoes existentes. Mudancas intra-secao sao listadas no `migrations/v{X}-to-v{Y}.md` como content patches — `/update-framework` mostra cada patch ao dev e aplica com aprovacao explicita. | Agents, skills, docs, templates de spec |
| **manual** | Mostra diff completo. Voce decide o que aplicar. | CLAUDE.md, PROJECT_CONTEXT.md, scripts |
| **skip** | Nunca tocado. 100% seu. | Specs, backlog, STATE.md |

## Conflitos no CLAUDE.md

O CLAUDE.md e sempre `manual` — o framework **nunca** aplica mudancas automaticamente nele. Quando o `/update-framework` detecta diferenca:

1. Mostra o diff entre o template atualizado e seu arquivo atual
2. Voce decide o que incorporar, secao por secao
3. Merge manual — copie as secoes novas que fazem sentido para o projeto

## Rollback

Se algo deu errado apos uma atualizacao:

```bash
# Ver commits recentes
git log --oneline -10

# Encontrar o commit antes do update
# Restaurar arquivos especificos
git checkout <commit-hash> -- .claude/agents/
git checkout <commit-hash> -- docs/

# Ou restaurar tudo de uma vez
git checkout <commit-hash> -- .claude/ docs/ scripts/
```

Nunca faca `git reset --hard` sem certeza — isso descarta todas as mudancas nao commitadas.
