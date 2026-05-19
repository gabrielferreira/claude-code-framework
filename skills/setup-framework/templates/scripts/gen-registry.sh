#!/bin/bash
# Generates the Skills and Agents tables in CLAUDE.md from the frontmatter of
# .claude/skills/*/SKILL.md (or README.md) and .claude/agents/*.md.
#
# Usage:
#   bash scripts/gen-registry.sh --output                    # print tables to stdout
#   bash scripts/gen-registry.sh --inplace [CLAUDE.md path]  # replace markers in-place
#
# Markers in CLAUDE.md delimit the auto-generated region:
#   <!-- skills-table:start -->
#   ...table...
#   <!-- skills-table:end -->
#   <!-- agents-table:start -->
#   ...table...
#   <!-- agents-table:end -->
#
# Content outside the markers is preserved.
#
# Frontmatter fields read (skills and agents):
#   description       — fallback for trigger if trigger is empty
#   trigger           — text used in the "Trigger" / "Quando invocar" column
#   default-required  — "true" | "false" | "if-subagents" (string), default false
#
# Override block (optional, in CLAUDE.md):
#   ## Skills — overrides do projeto
#   | Skill | Obrigatório? | Trigger custom |
#   |-------|--------------|----------------|
#   | spec-driven | ⛔ Sempre | Custom trigger text |
#   Same shape for Agents under "## Agents — overrides do projeto".

set -euo pipefail

# ───────────────────────────────────────────────────────────────────────────
# Args
# ───────────────────────────────────────────────────────────────────────────

MODE="output"
TARGET=""

while [ $# -gt 0 ]; do
  case "$1" in
    --output) MODE="output"; shift ;;
    --inplace) MODE="inplace"; shift; TARGET="${1:-}"; [ -n "$TARGET" ] && shift || true ;;
    -h|--help)
      sed -n '2,30p' "$0"
      exit 0
      ;;
    *)
      echo "ERRO: argumento desconhecido: $1" >&2
      exit 2
      ;;
  esac
done

# Default target for inplace mode
if [ "$MODE" = "inplace" ] && [ -z "$TARGET" ]; then
  TARGET="CLAUDE.md"
fi

# ───────────────────────────────────────────────────────────────────────────
# Scan roots
# ───────────────────────────────────────────────────────────────────────────

# Scan order:
#   1. .claude/skills/ (project layout — when running in a real project)
#   2. skills/setup-framework/templates/skills/ (framework dev — canonical
#      view of what gets distributed; excludes framework-internal skills like
#      setup-framework)
#   3. skills/ (raw source — fallback when templates aren't set up)

if [ -d ".claude/skills" ]; then
  SKILLS_ROOT=".claude/skills"
elif [ -d "skills/setup-framework/templates/skills" ]; then
  SKILLS_ROOT="skills/setup-framework/templates/skills"
else
  SKILLS_ROOT="skills"
fi

if [ -d ".claude/agents" ]; then
  AGENTS_ROOT=".claude/agents"
elif [ -d "skills/setup-framework/templates/agents" ]; then
  AGENTS_ROOT="skills/setup-framework/templates/agents"
else
  AGENTS_ROOT="agents"
fi

# ───────────────────────────────────────────────────────────────────────────
# Helpers — YAML frontmatter parsing (single-line fields only)
# ───────────────────────────────────────────────────────────────────────────

# Extract value of a frontmatter field. Returns empty if not present or no
# frontmatter at all. Strips surrounding quotes.
fm_get() {
  local file="$1"
  local field="$2"
  awk -v f="$field" '
    NR==1 && $0 != "---" { exit }
    NR==1 { in_fm=1; next }
    in_fm && /^---$/ { exit }
    in_fm {
      prefix = f ": "
      if (index($0, prefix) == 1) {
        v = substr($0, length(prefix) + 1)
        gsub(/^["'\''[:space:]]+|["'\''[:space:]]+$/, "", v)
        print v
        exit
      }
    }
  ' "$file"
}

# Resolve the SKILL file for a skill directory: SKILL.md first, then README.md.
skill_file() {
  local dir="$1"
  if [ -f "$dir/SKILL.md" ]; then
    echo "$dir/SKILL.md"
  elif [ -f "$dir/README.md" ]; then
    echo "$dir/README.md"
  else
    echo ""
  fi
}

# Map default-required value to display string.
# Accepts: literal display strings (passthrough), or aliases (always, recommended, etc.)
required_display() {
  case "${1:-}" in
    "") echo "Recomendado" ;;
    always|true) echo "⛔ Sempre" ;;
    recommended|false) echo "Recomendado" ;;
    if-subagents) echo "⛔ Sim (se sub-agents)" ;;
    if-trivial) echo "⛔ Sempre (se trivial)" ;;
    if-large) echo "⛔ Sempre (Grande/Complexo)" ;;
    *) echo "$1" ;;  # passthrough — frontmatter declared display string verbatim
  esac
}

# Read override row for a given name from a CLAUDE.md override block.
# Args: $1=CLAUDE.md path, $2=block-header (e.g. "Skills — overrides do projeto"), $3=name
# Returns 2 lines (required + trigger) or empty if no override.
read_override() {
  local file="$1"
  local block="$2"
  local name="$3"
  [ -f "$file" ] || return 0
  awk -v block="$block" -v name="$name" '
    $0 ~ "^## " block "$" { in_block=1; next }
    in_block && /^## / { exit }
    in_block && /^\| / {
      # Skip header and separator rows
      if ($0 ~ /Obrigatório|Trigger/) next
      if ($0 ~ /^\|[ -]+\|/) next
      # Parse columns
      n = split($0, c, "|")
      if (n < 4) next
      sk = c[2]; gsub(/^[ \t]+|[ \t]+$/, "", sk)
      gsub(/^`|`$/, "", sk)
      if (sk == name) {
        req = c[3]; gsub(/^[ \t]+|[ \t]+$/, "", req)
        trg = c[4]; gsub(/^[ \t]+|[ \t]+$/, "", trg)
        print req
        print trg
        exit
      }
    }
  ' "$file"
}

# ───────────────────────────────────────────────────────────────────────────
# Generate Skills table
# ───────────────────────────────────────────────────────────────────────────

gen_skills_table() {
  local override_source="${1:-}"
  echo "| # | Trigger | Skill | Obrigatório? |"
  echo "|---|---------|-------|-------------|"

  local idx=0
  for dir in "$SKILLS_ROOT"/*/; do
    [ -d "$dir" ] || continue
    local name
    name=$(basename "$dir")
    local file
    file=$(skill_file "$dir")
    if [ -z "$file" ]; then
      continue
    fi

    local description trigger required
    description=$(fm_get "$file" "description")
    trigger=$(fm_get "$file" "trigger")
    required=$(fm_get "$file" "default-required")

    # Fallback: trigger ← description
    if [ -z "$trigger" ]; then
      trigger="${description:-(sem trigger declarado)}"
    fi

    # Override (if CLAUDE.md available)
    if [ -n "$override_source" ]; then
      local ov
      ov=$(read_override "$override_source" "Skills — overrides do projeto" "$name")
      if [ -n "$ov" ]; then
        local ov_req ov_trg
        ov_req=$(echo "$ov" | sed -n '1p')
        ov_trg=$(echo "$ov" | sed -n '2p')
        [ -n "$ov_req" ] && required="$ov_req"
        [ -n "$ov_trg" ] && trigger="$ov_trg"
      fi
    fi

    idx=$((idx + 1))

    # If required came from override, use as-is; else map from default-required token
    required_disp=$(required_display "$required")

    # Path: prefer SKILL.md if exists, else README.md, relative to project
    local skill_path
    if [ -f "$dir/SKILL.md" ]; then
      skill_path="\`.claude/skills/$name/SKILL.md\`"
    else
      skill_path="\`.claude/skills/$name/README.md\`"
    fi

    echo "| $idx | $trigger | $skill_path | $required_disp |"
  done
}

# ───────────────────────────────────────────────────────────────────────────
# Generate Agents table
# ───────────────────────────────────────────────────────────────────────────

gen_agents_table() {
  local override_source="${1:-}"
  echo "| # | Agent | Quando invocar | Obrigatório? |"
  echo "|---|-------|---------------|-------------|"

  local idx=0
  for file in "$AGENTS_ROOT"/*.md; do
    [ -f "$file" ] || continue
    local name
    name=$(basename "$file" .md)

    local description trigger required
    description=$(fm_get "$file" "description")
    trigger=$(fm_get "$file" "trigger")
    required=$(fm_get "$file" "default-required")

    if [ -z "$trigger" ]; then
      trigger="${description:-(sem trigger declarado)}"
    fi

    # Override
    if [ -n "$override_source" ]; then
      local ov
      ov=$(read_override "$override_source" "Agents — overrides do projeto" "$name")
      if [ -n "$ov" ]; then
        local ov_req ov_trg
        ov_req=$(echo "$ov" | sed -n '1p')
        ov_trg=$(echo "$ov" | sed -n '2p')
        [ -n "$ov_req" ] && required="$ov_req"
        [ -n "$ov_trg" ] && trigger="$ov_trg"
      fi
    fi

    idx=$((idx + 1))

    required_disp=$(required_display "$required")

    echo "| $idx | \`$name.md\` | $trigger | $required_disp |"
  done
}

# ───────────────────────────────────────────────────────────────────────────
# In-place replacement
# ───────────────────────────────────────────────────────────────────────────

replace_in_place() {
  local target="$1"
  if [ ! -f "$target" ]; then
    echo "ERRO: arquivo nao encontrado: $target" >&2
    exit 3
  fi

  # Detect markers present
  local skills_markers agents_markers
  skills_markers=$(grep -c "skills-table:start" "$target" || true)
  agents_markers=$(grep -c "agents-table:start" "$target" || true)

  if [ "$skills_markers" = "0" ] && [ "$agents_markers" = "0" ]; then
    echo "AVISO: $target nao tem marcadores skills-table:start nem agents-table:start. Nada alterado." >&2
    exit 4
  fi

  # Write tables to temp files (avoids awk -v multi-line issues)
  local skills_file agents_file
  skills_file=$(mktemp)
  agents_file=$(mktemp)
  gen_skills_table "$target" > "$skills_file"
  gen_agents_table "$target" > "$agents_file"

  local tmp
  tmp=$(mktemp)
  awk -v skills_file="$skills_file" -v agents_file="$agents_file" '
    function emit_file(path,    line) {
      while ((getline line < path) > 0) print line
      close(path)
    }
    # Markers must be the only content on the line (allow leading/trailing whitespace).
    # This prevents prose references like "see `<!-- skills-table:start -->` for details" from being treated as markers.
    /^[[:space:]]*<!-- skills-table:start -->[[:space:]]*$/ {
      print
      emit_file(skills_file)
      in_skills=1
      next
    }
    /^[[:space:]]*<!-- skills-table:end -->[[:space:]]*$/ {
      in_skills=0
      print
      next
    }
    /^[[:space:]]*<!-- agents-table:start -->[[:space:]]*$/ {
      print
      emit_file(agents_file)
      in_agents=1
      next
    }
    /^[[:space:]]*<!-- agents-table:end -->[[:space:]]*$/ {
      in_agents=0
      print
      next
    }
    in_skills || in_agents { next }
    { print }
  ' "$target" > "$tmp"

  rm -f "$skills_file" "$agents_file"
  mv "$tmp" "$target"
  echo "OK: $target atualizado (skills=$skills_markers marcador(es), agents=$agents_markers marcador(es))."
}

# ───────────────────────────────────────────────────────────────────────────
# Main
# ───────────────────────────────────────────────────────────────────────────

case "$MODE" in
  output)
    echo "## Skills"
    echo ""
    gen_skills_table ""
    echo ""
    echo "## Agents"
    echo ""
    gen_agents_table ""
    ;;
  inplace)
    replace_in_place "$TARGET"
    ;;
esac
