# ADR-001: Agent City Architecture

- **Status:** Accepted
- **Date:** 2026-09-12
- **Deciders:** Agent City project owner

## Context

We want a multi-agent system where specialized "departments" handle WhatsApp,
LinkedIn, Instagram, and project-building. Two architectural options exist:

**Option A — per-platform bots.** One bot per channel (a WhatsApp bot, a LinkedIn
bot, an Instagram bot), each with its own model, memory, and deployment.

**Option B — one orchestrator with shared memory.** A single Hermes Agent instance
whose skills and MCP-connected toolsets act as departments, coordinated by one
orchestrator, with model choice made per department rather than per bot.

## Decision

**Option B: one Hermes Agent instance, shared memory, per-department model routing.**

Concretely:

1. **Single orchestrator, shared memory.** All departments run inside one Hermes
   instance. A contact who messages on WhatsApp and later DMs on Instagram is
   recognized as the same person — this is the primary reason Option B was chosen.
2. **Departments are pluggable units.** A department is either:
   - a **skill** (a `SKILL.md` directory under `~/.hermes/skills/`) — e.g.
     `project-builder`, `lead-qualifier`, `content-drafter`, or
   - an **MCP-connected toolset** — e.g. the social connector providing LinkedIn +
     Instagram actions.
3. **Per-department models.** `model-routing.yaml` assigns a different free model
   per department based on ability: cheap/fast for high-volume low-judgment work
   (`lead-qualifier`), stronger for judgment-heavy customer-facing work
   (`content-drafter`, `project-builder`).
4. **New departments plug in, no core rework.** Adding a platform or workflow means
   adding an MCP server or a skill, not changing the orchestrator.

## Consequences

**Positive**
- Cross-channel memory continuity for free (one memory store).
- One config surface to back up, review, and roll back.
- Model spend is controlled per department, not per bot.

**Negative / risks**
- Single point of failure — mitigated by `scripts/backup.sh` + `healthcheck.sh`
  and the config mirror in this repo.
- A bad skill edit can affect the whole system — mitigated by `write_approval: true`
  during validation (Phase 2+), weekly review of skill self-improvement writes
  (Phase 7), and git-based rollback via the repo mirror.

**Neutral**
- WhatsApp via Baileys bridge carries ban risk at high volume; revisit the
  Business Cloud API path if volume or reliability demands it (Phase 7).

## Alternatives considered

- **Per-platform bots (Option A):** rejected — no shared memory across channels,
  N× the config/deployment/backup surface, and no single place to reason about
  what the system is doing.
- **Framework-X multi-agent library:** rejected — adds a second runtime to host
  and keep updated; Hermes already provides skills, MCP support, gateways, and
  approval gates natively.
