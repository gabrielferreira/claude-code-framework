#!/bin/bash
# framework-tag: v2.53.0 framework-file: .claude/hooks/pre-commit-verify.sh
# Bloqueia git commit quando verify.sh falha.
# Invocado via PreToolUse filtrado para "Bash(*git commit*)" no settings.json.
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
