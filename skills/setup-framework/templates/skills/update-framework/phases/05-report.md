<!-- framework-tag: v2.56.0 framework-file: skills/update-framework/phases/05-report.md -->
# Fase 5 — Relatório final


Salvar em `.claude/UPDATE_REPORT.md` (append, não overwrite):

```markdown
## Update v1.0.0 → v2.0.0 — {YYYY-MM-DD}

### Aplicados
| Arquivo | Estratégia | Ação |
|---|---|---|
| .claude/agents/security-audit.md | structural | Atualizado (customização preservada) |
| .claude/skills/definition-of-done/README.md | structural | 1 seção nova, 3 referências atualizadas |
| .claude/agents/component-audit.md | new | Instalado |

### Revisão manual pendente
| Arquivo | O que mudou |
|---|---|
| scripts/verify.sh | 12 linhas novas (checks OWASP) |
| CLAUDE.md | Seção "Agents" no template |

### Removidos
| Arquivo | Motivo |
|---|---|
| .claude/skills/security-review/ | Split em security-review-backend + security-review-frontend |

### Ignorados
- backlog.md, STATE.md, PROJECT_CONTEXT.md (conteúdo do projeto)

### Ignorados (modo light)
{Se FRAMEWORK_MODE=light e houve arquivos full-tier ignorados:}
- .claude/agents/seo-audit.md — disponível no modo full
- .claude/skills/prd-creator/SKILL.md — disponível no modo full
- ... (listar todos os tier=full ignorados)

Para o conjunto completo: `/upgrade-framework`
```

Após salvar:
- Informar o que foi feito
- Listar pendências de revisão manual
- Sugerir: "Revise os arquivos `manual` listados acima e ajuste conforme seu projeto."
- **Se instalou skills novas com SKILL.md (slash commands):** avisar: "Skills novas instaladas so ficam disponiveis como slash commands apos iniciar uma **nova sessao** (ou `/clear`)."

### Check: Hooks pré-commit e PR

Se `scripts/verify.sh` ou `scripts/check.sh` existir no projeto:

```bash
HOOK_NEW=$(jq -e '.hooks.PreToolUse // empty' .claude/settings.json 2>/dev/null)
HOOK_OLD=$(jq -e '.hooks.PostToolUse // empty' .claude/settings.json 2>/dev/null)
SCRIPT_EXISTS=$([ -f .claude/hooks/pre-commit-verify.sh ] && echo yes || echo no)
```

- **PreToolUse presente + script existe:** silêncio (ok — hooks configurados corretamente).
- **PostToolUse legado presente:** adicionar ao UPDATE_REPORT.md:
  ```
  ⚠️  Hook pós-commit legado (PostToolUse) detectado — migrar para PreToolUse com permissionDecision: deny. Ver docs/VERIFY_HOOK.md
  ```
- **Nenhum hook + settings.json não existe ou sem PreToolUse:** adicionar ao UPDATE_REPORT.md:
  ```
  💡 Hooks pré-commit não configurados — bloqueia commits quebrados antes de executar. Ver docs/VERIFY_HOOK.md
  ```
- **PreToolUse presente mas script `.claude/hooks/pre-commit-verify.sh` ausente:** adicionar ao UPDATE_REPORT.md:
  ```
  ⚠️  settings.json tem PreToolUse mas .claude/hooks/pre-commit-verify.sh não existe — recriar o script (ver docs/VERIFY_HOOK.md)
  ```

---

## Fase 5b — Auditoria de completude

> **[Auditoria]** Executar auditoria: ler `AUDIT_DETAILS.md` e aplicar todas as 8 categorias (Existencia, Agents, Skills, Secoes CLAUDE.md, Integridade, Relevancia com 6.1-6.7, Coerencia, Deduplicacao monorepo).

Adicionar o resultado ao final do UPDATE_REPORT.md. Oferecer auto-fix para findings corrigiveis.

---
