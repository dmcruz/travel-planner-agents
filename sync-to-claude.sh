#!/usr/bin/env bash
# sync-to-claude.sh
# Syncs prompts/ (single source of truth) → .claude/commands/ (Claude Code)
# Files are copied as-is; Claude Code derives the slash command name from the filename.
# Command will be available as /project:<filename-without-.md>
#
# Usage: ./sync-to-claude.sh

set -euo pipefail

SOURCE="prompts"
DEST=".claude/commands"

mkdir -p "$DEST"

count=0
for src in "$SOURCE"/*.md; do
  name=$(basename "$src" .md)
  cp "$src" "$DEST/$name.md"
  echo "✓  $name → $DEST/$name.md"
  (( count++ )) || true
done

echo ""
echo "Done. $count prompts synced to $DEST."
