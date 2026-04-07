#!/bin/bash
# postToolUse hook: auto-log wiki operations to wiki/log.md
# Fires after edit/create on wiki/ files
set -e

INPUT=$(cat)

if [ ! -f ".wiki-compiler.json" ]; then
  exit 0
fi

TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName // ""' 2>/dev/null || echo "")
RESULT_TYPE=$(echo "$INPUT" | jq -r '.toolResult.resultType // ""' 2>/dev/null || echo "")

# Only log successful edit/create operations
case "$TOOL_NAME" in
  edit|create) ;;
  *) exit 0 ;;
esac

if [ "$RESULT_TYPE" != "success" ]; then
  exit 0
fi

TOOL_ARGS=$(echo "$INPUT" | jq -r '.toolArgs // ""' 2>/dev/null || echo "")
FILE_PATH=$(echo "$TOOL_ARGS" | jq -r '.path // ""' 2>/dev/null || echo "")

# Read wiki dir from config
WIKI_DIR=$(node -e "
  const fs = require('fs');
  try {
    const c = JSON.parse(fs.readFileSync('.wiki-compiler.json', 'utf8'));
    console.log(c.output || '');
  } catch { console.log(''); }
")

if [ -z "$WIKI_DIR" ]; then
  exit 0
fi

# Only log operations on wiki/ files (skip log.md itself to avoid recursion)
if echo "$FILE_PATH" | grep -q "^${WIKI_DIR}" && ! echo "$FILE_PATH" | grep -q "log\.md$"; then
  LOG_FILE="${WIKI_DIR}log.md"
  if [ -f "$LOG_FILE" ]; then
    DATE=$(date "+%Y-%m-%d %H:%M")
    echo "- [$DATE] $TOOL_NAME: $FILE_PATH" >> "$LOG_FILE"
  fi
fi

exit 0
