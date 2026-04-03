# Travel Planner Agents — Claude Code Project

This project is a multi-agent travel planning system. Six specialized agents collaborate in a strict workflow sequence, each with a single responsibility.

## How to Start

Run `/project:orchestrator` to begin. The Orchestrator is the entry point and coordinator — it will walk you through every step and tell you which specialist agent command to run next, along with the formatted input.

**In Claude Code**, you manually run each agent command as instructed by the Orchestrator. Do **not** start with any other agent directly — always return to the Orchestrator between steps.

## Agent Commands

| Command | Step | Role |
|---|---|---|
| `/project:orchestrator` | Entry point + between every step | Workflow coordinator, state tracker |
| `/project:discovery` | Step 1 | Destination selection, seasonality, date windows |
| `/project:flight-search` | Step 2 | Flight comparison (read-only, never books) |
| `/project:ground-transport` | Step 2.5 (conditional) | Routes inter-city legs to the correct specialist |
| `/project:ground-transport-china` | Specialist | China rail/bus research |
| `/project:ground-transport-japan` | Specialist | Japan Shinkansen/rail research |
| `/project:advisory` | Step 3 (parallel) | Visa, health, safety, currency, emergency contacts |
| `/project:booking` | Step 4 | Flight booking checklist and confirmation capture |
| `/project:itinerary` | Step 5 | Day-by-day trip planning |

## Workflow Sequence

```
Step 1 → /project:discovery
Step 2 → /project:flight-search
Step 2.5 → /project:ground-transport  (if overland legs exist)
Step 3 → /project:advisory            (in parallel with Step 4)
Step 4 → /project:booking
Step 5 → /project:itinerary
```

## Agent Design Principles

- **Strict separation of concerns** — each agent does only one thing.
- **Orchestrator-led** — all inter-agent transitions go through `/project:orchestrator`.
- **Read-only where needed** — Flight Search and Ground Transport never book anything.
- **Safety gating** — Level 3/4 travel advisories block booking until user explicitly acknowledges.
