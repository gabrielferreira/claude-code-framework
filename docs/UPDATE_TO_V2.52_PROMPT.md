# Prompt portátil — atualizar projeto para v2.52.0 e limpar boilerplate do CLAUDE.md

> Doc framework-internal — não distribuído para projetos (é o que devs do framework compartilham com usuários para guiar a transição). Não tem `framework-tag`.

Cole o bloco abaixo no Claude Code rodando dentro do seu projeto. Ele puxa a atualização do framework, aplica os patches direcionados ao CLAUDE.md (com aprovação por patch) e valida o estado final.

> Pré-requisitos:
> - O framework já está instalado neste projeto (existe `.claude/skills/` e `CLAUDE.md` na raiz).
> - As skills `setup-framework` e `update-framework` já estão atualizadas localmente. Se não estão, rodar antes em outro terminal: `bash /caminho/para/claude-code-framework/scripts/install-skills.sh`.
> - Working directory limpo (`git status` sem mudanças pendentes) — o update vai criar branch própria.

---

## Prompt

```
Vou atualizar o framework deste projeto para a v2.52.0 e limpar o CLAUDE.md.
Siga este roteiro, parando em qualquer passo que peça minha decisão.

## Passo 1 — Diagnóstico inicial

1. Verificar a versão atual do framework no projeto:
   - Ler `framework-tag` de qualquer arquivo (ex: `head -1 CLAUDE.md` ou `head -1 .claude/skills/spec-driven/README.md`)
   - Reportar qual versão está instalada
2. Listar quantas linhas tem o CLAUDE.md atual (`wc -l CLAUDE.md`) e quais blocos boilerplate estão presentes:
   - "Output — concisão obrigatória"
   - "Execução por agents — orquestração"
   - "Modelos para sub-agents"
   - "Entrega via Pull Request"
   - "Verificação proativa"
   - "Antes de commitar"
   - "Fluxo RPI"
   - Tabela "Pequeno/Médio/Grande/Complexo"
   - Tabela "Context budget" (Opus 4.x)
   - Regra "Está na definição da minha task"
   - Bloco "Contagens" (versão obrigatória antiga, sem `{Adaptar:`)

## Passo 2 — Branch isolada para a atualização

Antes de qualquer mudança, criar branch dedicada (não trabalhar na main):
- `git checkout -b chore/update-framework-v2.52`

## Passo 3 — Rodar /update-framework

Invocar `/update-framework`. Esperar que ele:
1. Detecte a versão atual (Passo 1 deveria bater)
2. Aplique a migration `v2.51.0-to-v2.52.0.md` que traz:
   - 4 arquivos overwrite atualizados (SKILL.md, STRUCTURAL_MERGE_DETAILS.md, AUDIT_DETAILS.md, scripts/gen-registry.sh)
   - Novo diretório `.claude/framework-defaults/` com 6 arquivos
   - Frontmatter atualizado em skills/agents
3. **Pause na sub-fase 3.2b.CLAUDE** para apresentar 12 content patches direcionados ao CLAUDE.md (P1-P12). Cada um precisa de aprovação minha.

## Passo 4 — Patches CLAUDE.md (decisão por patch)

Para cada patch, mostrar:
- Bloco que será afetado (com linhas)
- Ação (remover / substituir / inserir `@import`)
- Rationale (onde o conteúdo vive agora)

Recomendação por patch (eu confirmo individual):

- **P1 (Fluxo RPI):** aceitar — vive em `.claude/skills/research/README.md`
- **P2 (tabela Pequeno/Médio/Grande/Complexo):** aceitar — vive em `.claude/skills/spec-driven/README.md` linha 35
- **P3 (Context budget Opus 4.x):** aceitar — vive em `.claude/skills/spec-driven/README.md`
- **P4 (Scope guardrail):** aceitar — vive em `.claude/skills/spec-driven/README.md` linha 177
- **P5 (Contagens obrigatórias antigas):** aceitar **só se** meu bloco não tem `{Adaptar:`. Se tem, pular.
- **P6 (marcadores skills-table/agents-table):** **modo conservador (b)** — só inserir marcadores envolvendo a tabela atual. Não regenerar agora; vou revisar depois.
- **P7-P10 (Output, Orquestração, Modelos sub-agents, PR rules → @import):** aceitar todos
- **P11 (Verificação proativa → @import):** aceitar — preserva linhas `{Adaptar}` específicas do projeto
- **P12 (Antes de commitar → @import):** aceitar — pointer puro para DoD skill

Pular qualquer patch onde o bloco do meu CLAUDE.md tenha customização significativa que não cabe em `@import` ou em override. Listar essas no final como "patches pulados — revisar manualmente".

## Passo 5 — Regenerar tabelas de Skills e Agents

Após P6 aplicado (marcadores presentes), rodar:
- `bash scripts/gen-registry.sh --inplace CLAUDE.md`

Validar:
- Output deve dizer `OK: CLAUDE.md atualizado (skills=2 marcador(es), agents=2 marcador(es))`.
- Se aparecer "(sem trigger declarado)" em alguma linha → significa skill/agent local sem frontmatter padronizado. Listar quais e me perguntar se quero popular agora ou deixar para depois.

Em monorepo, rodar também para cada CLAUDE.md L2+:
- `(cd {sub-projeto} && bash ../scripts/gen-registry.sh --inplace CLAUDE.md)` se o sub-projeto tem CLAUDE.md L2

## Passo 6 — Validação pós-update

1. Tamanho do CLAUDE.md antes/depois (esperar redução significativa — algo entre 30-50% se o CLAUDE.md velho tinha todos os blocos boilerplate)
2. Conferir que existem 6 arquivos em `.claude/framework-defaults/`
3. Conferir que `scripts/gen-registry.sh` existe e é executável (`ls -l scripts/gen-registry.sh`)
4. Rodar `bash scripts/verify.sh` — deve passar sem erros
5. Rodar testes do projeto (comando definido em `## Comandos` do CLAUDE.md)
6. Abrir o CLAUDE.md e ler — confirmar visualmente que não ficou inconsistente

## Passo 7 — Commit + PR

1. `git add -A`
2. Commit:
   ```
   chore: atualizar framework para v2.52.0 + limpar boilerplate do CLAUDE.md

   - Aplicada migration v2.51.0→v2.52.0 com 12 content patches no CLAUDE.md
   - Novo diretório .claude/framework-defaults/ (6 arquivos)
   - Tabelas de Skills/Agents agora auto-geradas via marcadores
   - CLAUDE.md reduzido de N → M linhas
   ```
3. Abrir PR para revisão antes de mergear

## Restrições

- **Nunca aplicar patches automaticamente sem mostrar diff e perguntar** — mesmo se aparecer opção `--yes` em algum lugar
- **Não mexer no CLAUDE.md fora dos patches** — mudanças surprise viram conflito de merge
- **Backup automático:** todos os patches criam backup em `.claude/.update-backup/v2.52.0/CLAUDE.md.{patch-id}` — se algo der errado, posso reverter manualmente
- **Patches pulados:** listar no final do relatório para eu revisar manualmente

Reporte cada passo conforme avança. Pare se encontrar algo inesperado.
```

---

## O que esperar

- **Tempo:** ~5-15 minutos dependendo de quantos patches aplicam e quanto de boilerplate o CLAUDE.md tinha.
- **Aprovações:** ~12 perguntas (uma por patch CLAUDE.md). Mais 1-3 perguntas se o update detectar gaps de completude (Categoria 4 e 5 da auditoria).
- **Tamanho do CLAUDE.md depois:** projetos com CLAUDE.md inflado (~600 linhas) devem cair para ~300-400 linhas. Projetos já enxutos (~400 linhas) caem menos.
- **Rollback:** se algo der errado, todos os arquivos modificados têm backup em `.claude/.update-backup/v2.52.0/`. Restaurar com `cp .claude/.update-backup/v2.52.0/{arquivo} {destino-original}`.

## Quando não usar este prompt

- O framework ainda não foi instalado no projeto → rodar `/setup-framework` em vez disso
- O projeto está em modo light (`<!-- framework-mode: light -->` no CLAUDE.md) → patches CE8/CE10 não se aplicam; rodar `/update-framework` normal sem este prompt
- Existem mudanças pendentes no working directory → commitar/stashear antes
