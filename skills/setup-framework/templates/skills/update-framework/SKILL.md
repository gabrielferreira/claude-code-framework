---
name: update-framework
description: Atualiza o claude-code-framework em um repositório que já o utiliza
trigger: Atualizar instalacao do framework no projeto
default-required: recommended
user_invocable: true
---
<!-- framework-tag: v2.55.0 framework-file: skills/update-framework/SKILL.md -->

# /update-framework — Atualização do Claude Code Framework

Detecta diferenças entre a versão instalada e o framework source, mostra o que mudou, e aplica atualizações de forma inteligente.

## Uso

```
/update-framework
/update-framework --dry-run        # Só mostra o que mudaria, sem aplicar
/update-framework --scope agents   # Atualiza só agents
/update-framework --scope skills   # Atualiza só skills
```

Executar na raiz do repositório onde o framework já está instalado.

### Instalação da skill

Mesmas opções do `/setup-framework` — copiar o diretório `skills/update-framework/` para `.claude/skills/` (por projeto), `~/.claude/skills/` (pessoal), ou via plugin.

---

## Fluxo (lazy-load por fase)

> Cada fase abaixo vive em `phases/{arquivo}.md`. **Leia APENAS a fase que está executando agora** — não pré-carregar tudo. Isso mantém o contexto enxuto.

| Fase | Arquivo | O que faz |
|---|---|---|
| 0 | `phases/00-locate-validate.md` | Localizar framework source, validar repositório, detectar versão instalada e modo (full/light/Notion) |
| 1 | `phases/01-analyze-diff.md` | Comparar versão instalada com source, classificar mudanças pelo MANIFEST, gerar plano (inclui preview 3-way intra-seção) |
| 2 | `phases/02-confirm.md` | Mostrar resumo, pedir confirmação. `--dry-run` para aqui. |
| 3 | `phases/03-apply.md` | Aplicar mudanças por estratégia (overwrite / structural / manual / skip). Inclui 3.2c (3-way intra-seção), 3.8 (cleanup placeholders) e 3.9 (portable opt-in) |
| 4 | `phases/04-monorepo.md` | Aplicar recursivamente em sub-projetos detectados (só se monorepo) |
| 4b | `phases/04b-notion.md` | Verificar/migrar integração Notion (só se projeto usa Notion) |
| 4c | `phases/04c-prd.md` | Verificar/atualizar PRDs (só se projeto usa PRDs) |
| 5 | `phases/05-report.md` | Gerar `UPDATE_REPORT.md` final + auditoria de completude (Fase 5b) |

**Como executar:** rodar Fase 0, depois Fase 1, etc. Sequencial. Pular fases condicionais (4, 4b, 4c) se não aplicam.

---

## Helpers de referência (consultados sob demanda durante as fases)

- `STRUCTURAL_MERGE_DETAILS.md` — receita de merge structural (consultado pela Fase 3)
- `NOTION_UPDATE_DETAILS.md` — conteúdo condicional de Notion (consultado pela Fase 4b)
- `AUDIT_DETAILS.md` — checklist de auditoria de completude (consultado pela Fase 5b)

---

## Regras (universais — aplicam em todas as fases)

1. **Nunca aplicar mudanças em arquivos `skip`** — são 100% do projeto
2. **Nunca aplicar `manual` sem confirmação** — mesmo se o usuário escolheu "aplicar tudo"
3. **Sempre fazer backup antes de overwrite/structural** — salvar em `.claude/.update-backup/{tag}/`
4. **Atualizar headers `framework-tag`** em cada arquivo tocado
5. **Se o framework source não tem tag** — usar hash do commit HEAD como fallback
6. **Se o projeto tem arquivos sem header** — tratar como `v0.0.0` (desatualizado)
7. **Idempotente** — rodar 2x seguidas não deve causar mudanças na segunda execução
8. **Não commitar** — o usuário decide quando commitar após revisar as mudanças
9. **Nunca resetar, limpar ou esvaziar conteudo customizado.** Ao detectar conteudo inadequado (Categoria 6 da auditoria), o fluxo obrigatorio e: (a) mostrar o conteudo atual, (b) gerar sugestao concreta de substituicao baseada em CODE_PATTERNS e dados do projeto, (c) mostrar a sugestao ao usuario, (d) aplicar somente apos confirmacao. Se nao conseguir gerar sugestao, perguntar ao usuario "O que deveria estar aqui?" e esperar resposta. NUNCA deixar um campo vazio, com placeholder generico, ou com conteudo parcial onde antes havia conteudo especifico.
10. **Perguntar especificamente, nao genericamente.** Ao detectar mismatch, nao perguntar "quer corrigir?". Mostrar o conteudo atual, o que esta errado, a sugestao concreta, e oferecer opcoes numeradas. O usuario deve conseguir responder com um numero, nao com uma explicacao.
11. **3-way em conflito: sempre perguntar, nunca auto-aplicar.** A deteccao 3-way (3.2c) so auto-aplica uma mudanca de secao quando o dev **nao** a customizou (`projeto == base`). Se framework e dev mexeram na mesma secao, e conflito → apresentar `base -> novo` + versao do dev e decidir com o usuario. Em CLAUDE.md (`manual`), sempre perguntar mesmo sem customizacao. Nunca perder mudanca silenciosamente: header sem correspondente → reportar para revisao manual.
