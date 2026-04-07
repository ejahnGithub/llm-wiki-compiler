#!/bin/bash
# Session start hook for Copilot CLI / Copilot cloud agent
# Logs session start to wiki/log.md if wiki is configured
set -e

INPUT=$(cat)

# Read config to find wiki directory
if [ ! -f ".wiki-compiler.json" ]; then
  exit 0
fi

# Safe JSON parsing (no require())
WIKI_DIR=$(node -e "
  const fs = require('fs');
  try {
    const c = JSON.parse(fs.readFileSync('.wiki-compiler.json', 'utf8'));
    console.log(c.output || '');
  } catch { console.log(''); }
")

if [ -z "$WIKI_DIR" ] || [ ! -f "${WIKI_DIR}log.md" ]; then
  exit 0
fi

SOURCE=$(echo "$INPUT" | jq -r '.source // "unknown"' 2>/dev/null || echo "unknown")
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp // 0' 2>/dev/null || echo "0")

# Convert ms timestamp to date
if command -v date >/dev/null 2>&1; then
  if [ "$TIMESTAMP" != "0" ] && [ "$TIMESTAMP" != "null" ]; then
    SECS=$((TIMESTAMP / 1000))
    DATE=$(date -r "$SECS" "+%Y-%m-%d %H:%M" 2>/dev/null || date -d "@$SECS" "+%Y-%m-%d %H:%M" 2>/dev/null || echo "unknown")
  else
    DATE=$(date "+%Y-%m-%d %H:%M")
  fi
else
  DATE="unknown"
fi

echo "" >> "${WIKI_DIR}log.md"
echo "## [$DATE] session | Session started ($SOURCE)" >> "${WIKI_DIR}log.md"

exit 0
