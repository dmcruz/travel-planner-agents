# Travel Planner Agents

A multi-agent travel planning system with strict separation of concerns. Each agent is a self-contained system prompt compatible with both **GitHub Copilot** (VS Code) and **Claude Code** (CLI).

## Platform Differences

- **GitHub Copilot (VS Code)**: The Orchestrator automatically invokes specialist agents behind the scenes. You only interact when decisions are needed.
- **Claude Code (CLI)**: The Orchestrator instructs you which slash command to run next with formatted input. You manually run each agent command.

Both approaches follow the same workflow sequence and produce identical results.

---

## Agent Overview

| Agent | Step | Concern |
|---|---|---|
| Orchestrator | Entry point & between every step | Workflow sequencing, state tracking, user interface |
| Discovery | Step 1 | Destination selection, date windows, seasonality |
| Flight Search | Step 2 | Flight comparison — read-only, never books |
| Ground Transport | Step 2.5 (conditional) | Inter-city rail/bus routing — delegates to country specialist |
| Advisory | Step 3 (parallel) | Visa, health, safety, currency, emergency contacts |
| **Visa Check** | **Specialist (on-demand)** | **Live internet-sourced visa requirements verification** |
| Booking | Step 4 | Flight booking checklist and confirmation capture |
| Itinerary | Step 5 | Day-by-day trip planning |

### Specialist Agents
- **Visa Check**: Web-powered specialist that fetches current visa requirements from official sources. Can be invoked by Advisory agent or run independently for pre-trip verification.

---

## How to Use — GitHub Copilot (VS Code)

Each agent is a `.prompt.md` file registered with Copilot. The Orchestrator can automatically invoke specialist agents at each workflow step.

### Setup (already done)

The prompts live in `.github/prompts/` and `.vscode/settings.json` enables them:
```json
{
  "github.copilot.chat.promptFiles": true,
  "github.copilot.chat.promptFilesLocations": { ".github/prompts": true }
}
```

### Invoking the Orchestrator

1. Open Copilot Chat — `Cmd+Alt+I`
2. Set mode to **Agent** (dropdown at the bottom of the input)
3. Type `#prompt:orchestrator.prompt.md` followed by your travel requirements
4. The Orchestrator will automatically invoke Discovery, Flight Search, Advisory, Booking, and Itinerary agents as needed
5. You'll only be prompted when decisions are required (selecting destinations, flights, etc.)

**Automatic orchestration**: The Orchestrator uses Copilot's `runSubagent` capability to invoke specialist agents behind the scenes. You don't need to manually switch between agents.

---

## How to Use — Claude Code (CLI)

Each agent is available as a custom slash command under `.claude/commands/`. Claude Code uses **manual command invocation** — the Orchestrator will instruct you which command to run next with formatted input.

### Setup (already done)

Commands live in `.claude/commands/` and are available immediately in any Claude Code session in this directory. No extra configuration needed.

### Invoking an Agent

```bash
# Start a Claude Code session in this project directory
claude

# Then use slash commands:
/project:orchestrator          # Start here - it will guide you through each step
/project:discovery             # Run when Orchestrator instructs (Step 1)
/project:flight-search         # Run when Orchestrator instructs (Step 2)
/project:ground-transport      # Run when Orchestrator instructs (Step 2.5)
/project:advisory              # Run when Orchestrator instructs (Step 3)
/project:booking               # Run when Orchestrator instructs (Step 4)
/project:itinerary             # Run when Orchestrator instructs (Step 5)
```

**Manual workflow**: Claude Code doesn't support automatic agent invocation. The Orchestrator will tell you exactly which command to run next and provide the formatted input to give it. Return to the Orchestrator after each agent completes.

---

## Workflow

```
[You] ──► Orchestrator     ← start here, always return here between steps
              │
              ▼
          Discovery         ← Step 1: destination + dates
              │ user picks option
              ▼
          Orchestrator      ← updates state
              │
              ▼
          Flight Search     ← Step 2: compare flights (read-only)
              │ user picks flight + check for overland legs
              ▼
          Ground Transport  ← Step 2.5 (conditional): inter-city rail/bus
          (→ China / Japan  ← delegates to country specialist)
              │
              ▼
          Orchestrator ── produces two input blocks ──►
              │                                        │
              ▼                                        ▼
          Advisory (Step 3)                   Booking (Step 4)
              │                                        │
              └──────────────► Orchestrator ◄──────────┘
                                    │
                                    ▼
                               Itinerary          ← Step 5: day-by-day plan
                                    │
                                    ▼
                               Orchestrator       ← assembles Final Travel Plan
```

### Step-by-Step

**1. `/orchestrator`** — Start here. It collects your Traveler Profile and produces the first input block.

**2. New Chat → `/discovery`** — Paste the input block. Pick from 3 destination options. Copy the output.

**3. Back to `/orchestrator`** — Paste the Discovery output. Select your destination. Get the Flight Search input block.

**4. New Chat → `/flight_search`** — Paste the input block. Pick a flight (Cheapest / Fastest / Best Value). Copy the output.

**5. Back to `/orchestrator`** — It produces two input blocks at once (Advisory + Booking).

**6. New Chat → `/advisory`** and New Chat → `/booking`** — Run both. Paste both outputs back to the Orchestrator.
> If Advisory returns Level 3 or 4, the Orchestrator pauses before booking proceeds.

**7. New Chat → `/itinerary`** — Paste the input block. Copy the full day-by-day output back to the Orchestrator.

**8. Back to `/orchestrator`** — Assembles and outputs the final complete travel plan.

---

## Tips

- Keep each agent in its **own chat session** — mixing agents in one session pollutes context.
- The structured `── INPUT ──` / `── OUTPUT ──` blocks are intentional — they make handoffs between agents reliable.
- Works in **Claude** too: paste the prompt content into a Project system prompt or at the start of a new conversation.

---

## Security Notes

- The Booking Agent explicitly instructs users **not** to share payment card numbers, CVV codes, or passport numbers in the chat. All sensitive data must be entered directly on the official booking platform.
- The Advisory Agent enforces a hard stop on Level 4 travel advisory destinations.
- No agent stores personal data — all context lives in the conversation and the user's own copy-pasted blocks.

---

## File Structure

```
travel-planner-agents/
├── prompts/                         ← Agent system prompts (source of truth)
│   ├── orchestrator.md
│   ├── discovery.md
│   ├── flight-search.md
│   ├── ground-transport.md
│   ├── ground-transport-china.md
│   ├── ground-transport-japan.md
│   ├── advisory.md
│   ├── visa-check.md                ← Specialist: live visa verification
│   ├── booking.md
│   └── itinerary.md
├── sync-prompts.sh                  ← Sync prompts to both platforms
├── sync-to-claude.sh                ← Sync to Claude Code commands
├── sync-to-copilot.sh               ← Sync to GitHub Copilot prompts
├── CLAUDE.md                        ← Claude Code project context (auto-loaded)
├── plan.md                          ← Project planning notes
└── README.md                        ← This file
```

---

## Why I Created This

I was planning a trip and wanted to automate my research. I added my considerations into the trip planning process such as visa restrictions, budget, and flight options. The multi-agent approach emerged from separating each concern into its own specialized system.

> This project was developed with AI assistance (GitHub Copilot/Claude).

---

## Contributing

If you happen to see this, feel free to contribute! Whether it's adding new specialist agents, improving existing prompts, or suggesting workflow enhancements — all contributions are welcome.

---

## License

MIT License - see [LICENSE](LICENSE) for details.
