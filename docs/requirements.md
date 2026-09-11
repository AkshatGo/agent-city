# Agent City — Requirements

## Accounts to create before you start

| Account | Why | Notes |
|---|---|---|
| VPS provider (Hetzner, Contabo, DigitalOcean) | Hosts Hermes 24/7 | 2 vCPU / 4GB RAM tier is enough (~$5–8/mo) |
| LLM provider(s) | Powers the agents | OpenRouter or Nous Portal give easy access to multiple free/cheap models in one account — needed for the "different model per ability" requirement |
| Composio or Postiz/Blotato | MCP bridge for LinkedIn + Instagram + posting | Free tiers exist; check current limits before committing |
| WhatsApp | Messaging channel | Personal number works with the built-in bridge; a business number needs a Meta Business account for the official API path |
| LinkedIn | Outreach/engagement | Use an account you're comfortable putting through third-party automation — read the MCP provider's ToS stance on this first |
| Instagram | Content/DM handling | Business or creator account recommended for API-level access |
| GitHub (or similar) | Config backup + version control | Private repo, deploy key with write access from the VPS |

## Technical requirements

- Debian 12 or Ubuntu 24.04 on the VPS
- Python 3.10+ and Node.js v22 (the installer handles both, but good to know)
- At least one LLM with a 64,000-token context window as the default model
- Outbound network access from the VPS to your chosen LLM provider, messaging
  platforms, and MCP servers (check the provider doesn't block outbound
  connections by default)

## Budget estimate (monthly, rough)

| Item | Cost |
|---|---|
| VPS | $5–8 |
| LLM usage | $0 if staying within free tiers, otherwise usage-based |
| Social MCP connector | often free tier available; paid tiers start around $29/mo for hosted multi-platform posting |
| **Total to start** | **roughly $5–10/month** if you stay on free model and connector tiers |

## Non-functional requirements

- **Memory continuity:** a contact who messages on WhatsApp and later DMs on
  Instagram should be recognized as the same person, not treated as new — this is
  why shared memory (not per-platform bots) was the architecture choice (see
  [ADR-001](ADR-001-agent-city-architecture.md)).
- **Auditability:** every skill write and MCP tool call should be reviewable — use
  Hermes's `write_approval` gate while you're still trusting the system, relax it
  later once behavior is proven.
- **Recoverability:** losing the VPS should not mean losing memory/skills/config —
  backups are not optional (`scripts/backup.sh`).

## Integration reference

| Platform | Native to Hermes? | Auth method | Risk notes |
|---|---|---|---|
| WhatsApp | Yes | Baileys bridge (no account needed) or Business Cloud API (Meta Business account) | Baileys carries ban risk for high volume; Business API is the stable path for production |
| LinkedIn | No — via MCP | OAuth through MCP provider | No official LinkedIn automation API — read your MCP provider's ToS guidance |
| Instagram | No — via MCP | OAuth through MCP provider (Business/Creator account recommended) | Meta's Graph API is the official path where available |
| Cross-platform posting | No — via MCP | Single connector (Composio/Postiz/Blotato) covering multiple platforms | Prefer one connector over building per-platform integrations |
