#!/usr/bin/env bash
# sync-to-copilot.sh
# Syncs prompts/ (single source of truth) → .github/prompts/ (GitHub Copilot)
# Copilot requires:
#   - .prompt.md extension
#   - YAML frontmatter with description: (and optionally mode:)
#   - underscored filenames (no hyphens)
#
# Usage: ./sync-to-copilot.sh

set -euo pipefail

SOURCE="prompts"
DEST=".github/prompts"

mkdir -p "$DEST"

# Copilot slug: hyphens → underscores (Copilot does not allow hyphens in names)
copilot_name() {
  case "$1" in
    flight-search)          echo "flight_search" ;;
    ground-transport)       echo "ground_transport" ;;
    ground-transport-china) echo "ground_transport_china" ;;
    ground-transport-japan) echo "ground_transport_japan" ;;
    *)                      echo "$1" ;;
  esac
}

# Description shown in Copilot's slash-command picker (/agentname tooltip)
description() {
  case "$1" in
    orchestrator)
      echo "Orchestrator Agent — the entry point and coordinator for the travel planning workflow. Run this first, and return to it between every agent step." ;;
    discovery)
      echo "Discovery Agent — analyzes traveler preferences and suggests ranked destinations with optimal date windows. Run this as Step 1, after the Orchestrator collects the Traveler Profile." ;;
    flight-search)
      echo "Flight Search Agent — compares flights for a confirmed destination and date window. Read-only. Never books. Run this as Step 2, after destination and dates are confirmed." ;;
    ground-transport)
      echo "Ground Transport Agent (Router) — determines the best inter-city surface transport mode for any country and delegates to the correct country specialist. Run as Step 2.5, after Flight Search, when the itinerary includes overland legs between cities." ;;
    ground-transport-china)
      echo "Ground Transport Specialist — China. Researches inter-city rail, bus, and ferry connections within mainland China. Invoked by the Ground Transport Router when Country/Region is China." ;;
    ground-transport-japan)
      echo "Ground Transport Specialist — Japan. Researches Shinkansen, Limited Express, and regional rail connections within Japan. Invoked by the Ground Transport Router when Country/Region is Japan." ;;
    advisory)
      echo "Advisory Agent — checks visa requirements, health recommendations, travel advisories, currency, and safety for a confirmed destination. Run in parallel with the Booking Agent as Step 3." ;;
    booking)
      echo "Booking Agent — guides the user through flight booking for a selected option. Handles verification checklist, booking steps, and confirmation capture. Run this as Step 4, after a flight is selected." ;;
    itinerary)
      echo "Itinerary Agent — builds a structured day-by-day trip plan. Run this as Step 5, after the flight is booked and booking confirmation is available." ;;
    *)
      echo "$1" ;;
  esac
}

# mode: agent is only needed for the orchestrator (makes it the default agent mode entry point)
mode() {
  [[ "$1" == "orchestrator" ]] && echo "agent" || echo ""
}

count=0
for src in "$SOURCE"/*.md; do
  name=$(basename "$src" .md)
  cname=$(copilot_name "$name")
  desc=$(description "$name")
  m=$(mode "$name")

  {
    echo "---"
    echo "description: $desc"
    [[ -n "$m" ]] && echo "mode: $m"
    echo "---"
    echo ""
    cat "$src"
  } > "$DEST/$cname.prompt.md"

  echo "✓  $name → $DEST/$cname.prompt.md"
  (( count++ )) || true
done

echo ""
echo "Done. $count prompts synced to $DEST."
