#!/bin/bash
# PreToolUse hook: warn when staged files include sensitive code paths.
# Triggers on git commit; emits additionalContext to remind security-review-backend.
# Adapt SENSITIVE_PATHS to the critical paths of your project.

set -eu

# Only react to git commit
if ! echo "${CLAUDE_TOOL_INPUT_COMMAND:-}" | grep -q 'git commit'; then
  exit 0
fi

# {Adaptar: paths críticos do projeto. Default: handlers/middleware/services/gateway/webhooks/nfe}
SENSITIVE_PATHS='/(handlers|middleware|services|gateway|webhooks|nfe)/'

SENSITIVE=$(git diff --cached --name-only 2>/dev/null | grep -E "$SENSITIVE_PATHS" | head -5 || true)

if [ -n "$SENSITIVE" ]; then
  cat <<EOF
{"hookSpecificOutput":{"additionalContext":"Staged files incluem codigo sensivel ($SENSITIVE_PATHS). Verifique .claude/skills/security-review-backend/README.md antes de commitar."}}
EOF
fi
