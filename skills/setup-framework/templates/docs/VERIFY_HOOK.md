<!-- framework-tag: v2.54.0 framework-file: docs/VERIFY_HOOK.md -->
# Hooks de automação (pré-commit e PR)

Hooks que bloqueiam ou alertam em momentos críticos do fluxo de desenvolvimento, sem gastar tokens quando tudo está ok.

**O setup-framework configura estes hooks automaticamente** em `.claude/settings.json` quando detecta `scripts/verify.sh`. Esta documentação serve para configuração manual ou para entender como funcionam.

## Hooks disponíveis

| Hook | Evento | Comportamento |
|---|---|---|
| `pre-commit-verify.sh` | `git commit` | Bloqueia commit quando `verify.sh` falha (`permissionDecision: deny`) |
| Aviso de arquivos sensíveis | `git commit` | Injeta aviso como contexto (`additionalContext`) — não bloqueia |
| Lembrete DoD | `gh pr create` | Injeta lembrete como contexto (`additionalContext`) — não bloqueia |

Os hooks informativos (arquivos sensíveis, DoD) usam `additionalContext` — informam sem interromper o fluxo. Só o `pre-commit-verify.sh` bloqueia de fato.

## Por que PreToolUse (e não PostToolUse)

O hook anterior usava `PostToolUse` — executava **após** o commit já ter sido criado, tornando o bloqueio ineficaz. `PreToolUse` com `permissionDecision: deny` bloqueia antes da ação.

## Pré-requisitos

- `scripts/verify.sh` (ou `scripts/check.sh`) existe no projeto e imprime linhas com `❌` nas falhas
- Sai com código não-zero em caso de falha
- `python3` disponível (para gerar o JSON de resposta do hook)

## Configuração completa

### `.claude/settings.json`

Os 3 hooks ficam dentro de uma única entrada `matcher: "Bash"`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "if": "Bash(*git commit*)",
            "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/pre-commit-verify.sh"
          },
          {
            "type": "command",
            "command": "if echo \"${CLAUDE_TOOL_INPUT_COMMAND:-}\" | grep -q 'git commit'; then SENSITIVE=$(git diff --cached --name-only 2>/dev/null | grep -E '/(handlers|middleware|services|gateway|webhooks|nfe)/' | head -5); if [ -n \"$SENSITIVE\" ]; then echo '{\"hookSpecificOutput\":{\"additionalContext\":\"Staged files incluem codigo sensivel (handlers/middleware/services/gateway/webhooks/nfe). Verifique .claude/skills/security-review-backend/README.md antes de commitar.\"}}'; fi; fi",
            "once": true
          },
          {
            "type": "command",
            "command": "if echo \"${CLAUDE_TOOL_INPUT_COMMAND:-}\" | grep -q 'gh pr create'; then echo '{\"hookSpecificOutput\":{\"additionalContext\":\"DoD obrigatorio antes de abrir PR. Verifique .claude/skills/definition-of-done/README.md e confirme todos os itens aplicaveis antes de prosseguir.\"}}'; fi",
            "once": true
          }
        ]
      }
    ]
  }
}
```

**Se o arquivo já tem conteúdo** (ex: permissões ou outros hooks), fazer merge manual adicionando apenas a chave `hooks.PreToolUse`.

**Adaptar o aviso de arquivos sensíveis:** substituir o padrão `/(handlers|middleware|services|gateway|webhooks|nfe)/` pelos paths críticos do projeto.

### `.claude/hooks/pre-commit-verify.sh`

```bash
#!/bin/bash
# Bloqueia git commit quando verify.sh falha.
cd "${CLAUDE_PROJECT_DIR}" || exit 0

VERIFY_SCRIPT=""
for CANDIDATE in scripts/verify.sh scripts/check.sh; do
  [ -f "$CANDIDATE" ] && VERIFY_SCRIPT="$CANDIDATE" && break
done
[ -z "$VERIFY_SCRIPT" ] && exit 0

OUTPUT=$(bash "$VERIFY_SCRIPT" 2>&1)
EXIT=$?

if [ $EXIT -ne 0 ]; then
  REASON=$(echo "$OUTPUT" | grep '❌' | head -20)
  [ -z "$REASON" ] && REASON=$(echo "$OUTPUT" | tail -10)

  python3 -c "
import json, sys
reason = sys.argv[1]
print(json.dumps({
  'hookSpecificOutput': {
    'hookEventName': 'PreToolUse',
    'permissionDecision': 'deny',
    'permissionDecisionReason': 'verify.sh falhou — corrija antes de commitar:\n' + reason
  }
}))
" "$REASON"
  exit 2
fi

exit 0
```

Salvar em `.claude/hooks/pre-commit-verify.sh` e dar `chmod +x`.

## Como o setup configura automaticamente

Ao rodar `/setup-framework` (modo full):

1. Detecta `scripts/verify.sh` (ou `scripts/check.sh`)
2. Copia `.claude/hooks/pre-commit-verify.sh` do framework
3. Faz `chmod +x .claude/hooks/pre-commit-verify.sh`
4. Cria/atualiza `.claude/settings.json` com as entradas PreToolUse
5. Registra no SETUP_REPORT.md

`.claude/settings.json` é versionado no repo — todos os devs compartilham os mesmos hooks automaticamente.

## Migrar do PostToolUse legado

Se o projeto tem o hook antigo (PostToolUse inline), substituir o bloco `PostToolUse` pelo `PreToolUse` acima e criar o script em `.claude/hooks/pre-commit-verify.sh`.

Para verificar se está usando o formato legado:

```bash
jq '.hooks.PostToolUse' .claude/settings.json
```

Se retornar algo (não `null`), o projeto tem o hook legado.

## Verificar

```bash
# Confirmar que settings.json tem PreToolUse configurado
jq '.hooks.PreToolUse' .claude/settings.json

# Confirmar que o script existe
ls -la .claude/hooks/pre-commit-verify.sh
```

## Testar

```bash
# Commit qualquer coisa — se verify.sh passar, silêncio total
git commit -m "test: hook verification"

# Para testar bloqueio: introduzir temporariamente uma falha no verify.sh,
# tentar commitar e confirmar que o commit é bloqueado com mensagem ❌
```

## Desativar

Remover o bloco `PreToolUse` de `.claude/settings.json` ou apagar o arquivo.

## Limitações

- Os hooks detectam comandos via glob pattern no `if` ou grep no `CLAUDE_TOOL_INPUT_COMMAND` — commits feitos fora do Claude Code não disparam os hooks
- Em monorepos, o `pre-commit-verify.sh` usa `CLAUDE_PROJECT_DIR` para localizar o verify.sh — funciona em qualquer sub-projeto que tenha `scripts/verify.sh`
