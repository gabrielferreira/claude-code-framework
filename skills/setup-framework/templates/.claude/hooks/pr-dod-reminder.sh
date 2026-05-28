#!/bin/bash
# PreToolUse hook: remind DoD before gh pr create.
# Emits additionalContext pointing to definition-of-done skill.

set -eu

# Only react to gh pr create
if ! echo "${CLAUDE_TOOL_INPUT_COMMAND:-}" | grep -q 'gh pr create'; then
  exit 0
fi

cat <<EOF
{"hookSpecificOutput":{"additionalContext":"DoD obrigatorio antes de abrir PR. Verifique .claude/skills/definition-of-done/README.md e confirme todos os itens aplicaveis antes de prosseguir."}}
EOF
