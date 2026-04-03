#!/usr/bin/env bash
# sync-prompts.sh
# Convenience wrapper — runs both sync-to-claude.sh and sync-to-copilot.sh.
# Edit prompts in prompts/ then run this to update both targets at once.
#
# To sync only one target:
#   ./sync-to-claude.sh
#   ./sync-to-copilot.sh
#
# Usage: ./sync-prompts.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Syncing to Claude Code ==="
"$SCRIPT_DIR/sync-to-claude.sh"

echo ""
echo "=== Syncing to GitHub Copilot ==="
"$SCRIPT_DIR/sync-to-copilot.sh"

