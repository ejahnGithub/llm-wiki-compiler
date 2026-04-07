#!/bin/bash
# preToolUse hook: protect raw/ (immutable) and warn on direct wiki/ edits
# Reads JSON from stdin per Copilot CLI hooks spec
set -e

INPUT=$(cat)

# Read config
if [ ! -f ".wiki-compiler.json" ]; then
  exit 0
fi

TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName // ""' 2>/dev/null || echo "")

# Only check edit/create operations
case "$TOOL_NAME" in
  edit|create) ;;
  *) exit 0 ;;
esac

TOOL_ARGS=$(echo "$INPUT" | jq -r '.toolArgs // ""' 2>/dev/null || echo "")
FILE_PATH=$(echo "$TOOL_ARGS" | jq -r '.path // ""' 2>/dev/null || echo "")

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Read wiki config safely
WIKI_DIR=$(node -e "
  const fs = require('fs');
  try {
    const c = JSON.parse(fs.readFileSync('.wiki-compiler.json', 'utf8'));
    console.log(c.output || '');
  } catch { console.log(''); }
")
RAW_DIR="raw/"

# Block edits to raw/ — sources are immutable
if echo "$FILE_PATH" | grep -q "^${RAW_DIR}"; then
  jq -n '{permissionDecision: "deny", permissionDecisionReason: "raw/ sources are immutable. Add new files manually, never modify existing ones."}' 2>/dev/null || \
  echo '{"permissionDecision":"deny","permissionDecisionReason":"raw/ sources are immutable. Add new files manually, never modify existing ones."}'
  exit 0
fi

# Allow edits to wiki/ — the agent is supposed to write wiki pages
# (We don't block these; the AGENTS.md guides proper usage)

exit 0
