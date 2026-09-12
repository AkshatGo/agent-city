# Agent City

A multi-agent system built on [Hermes Agent](https://github.com/), where specialized
"departments" (skills / MCP-connected tools) handle **WhatsApp, LinkedIn, Instagram, and
project-building** — coordinated through one shared memory and orchestrator, using
different free AI models per department based on ability.

## How it works

```
                         ┌──────────────────────────┐
                         │      Orchestrator        │
                         │   (shared memory hub)    │
                         └────┬─────┬─────┬─────┬────┘
                              │     │     │     │
        ┌──────────────┬──────┘     │     └──────┬──────────────┐
        ▼              ▼            ▼            ▼              ▼
  ┌───────────┐  ┌──────────┐  ┌──────────┐  ┌───────────┐  ┌────────────┐
  │ WhatsApp  │  │ LinkedIn │  │Instagram │  │ project-  │  │ lead-      │
  │ gateway   │  │ (MCP)    │  │ (MCP)    │  │ builder   │  │ qualifier  │
  └───────────┘  └──────────┘  └──────────┘  └───────────┘  └────────────┘
   native bridge   social-connector MCP server    custom skills (SKILL.md)
```

- **Departments** = Hermes skills + MCP-connected toolsets
- **Shared memory** = one Hermes instance, so a contact on WhatsApp is the same
  person when they DM on Instagram
- **Model routing** = `model-routing.yaml` assigns a cheap/fast model to
  high-volume/low-judgment departments, a stronger model to judgment-heavy ones

## Quick start

1. Create the accounts in [`docs/requirements.md`](docs/requirements.md#accounts-to-create-before-you-start)
2. Provision a VPS (Debian 12 / Ubuntu 24.04, 2 vCPU / 4 GB is enough)
3. Run the pinned installer:
   ```bash
   bash scripts/install.sh
   ```
4. Follow the phase-by-phase roadmap in [`docs/roadmap.md`](docs/roadmap.md)
   (Phases 0 → 7)

## Repo layout

This repo **mirrors** the live `~/.hermes` state on the VPS — it is not what runs.
Keeping a version-controlled mirror means config changes are reviewable as diffs,
a bad skill edit is rollback-able, and the whole system can be rebuilt on a fresh
server.

```
agent-city/
├── docs/                  # ADR, requirements, roadmap
├── hermes-config/         # mirrors ~/.hermes on the server
├── skills/                # mirrors ~/.hermes/skills on the server
├── scripts/               # install / backup / healthcheck / sync / fixture checks
├── tests/                 # Phase 6 fixtures (lead-qualifier triage set)
├── .env.example           # template for API keys (never commit the real .env)
└── .gitignore
```

## Safety rails

- `write_approval: true` stays on for skills until behavior is proven (Phase 6+).
- `content-drafter` never auto-publishes; `lead-qualifier` decides who needs a
  human reply.
- Backups are not optional: `scripts/backup.sh` git-commits the Hermes data dir
  on a schedule.
- Deploy deliberately: `scripts/sync-config.sh diff` first, then `push`/`pull` —
  live state (sessions, pending, credentials) never syncs.

## Documents

| Doc | Contents |
|---|---|
| [ADR-001](docs/ADR-001-agent-city-architecture.md) | Architecture decision: one Hermes, shared memory, per-department models |
| [requirements.md](docs/requirements.md) | Accounts, technical requirements, budget, non-functional requirements |
| [roadmap.md](docs/roadmap.md) | Phases 0–7 with checklists |
| [integration reference](docs/requirements.md#integration-reference) | Platform / auth / risk matrix |
