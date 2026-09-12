# Connected MCP servers — what's live, what's granted, what expires

## social-connector (Phase 3)

| Field | Value |
|---|---|
| Provider | **Composio** (locked 2026-09-12 — free tier, per-action allowlist enforcement; see social-connector.yaml) |
| Platforms | LinkedIn, Instagram (+ cross-platform posting) |
| Auth | OAuth per platform, via the provider |
| Scopes granted | _record exactly what was consented at OAuth time_ |
| Token renewal / expiry | _record the date; set a calendar reminder_ |
| Free-tier limits | _check current limits before committing (requirements.md)_ |
| ToS stance on LinkedIn automation | _TODO before Phase 7: read Composio's guidance before real outreach_ |

## Guardrails in force

- `allow_publish: false` in `social-connector.yaml` until Phase 7, deliberately.
- Every MCP tool call is reviewable — `write_approval: true` (config.yaml) while
  the system is being validated.

## Change log

| Date | Change | Done by |
|---|---|---|
| 2026-09-12 | Provider chosen: Composio over Postiz (self-host upkeep) and Blotato ($29/mo, trial billing trap). Publish actions deny-by-default via allowlist. | AkshatGo |
