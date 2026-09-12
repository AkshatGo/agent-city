# Connected MCP servers — what's live, what's granted, what expires

## social-connector (Phase 3)

| Field | Value |
|---|---|
| Provider | **Composio** (locked 2026-09-12 — free tier, per-action allowlist enforcement; see social-connector.yaml) |
| Platforms | LinkedIn, Instagram (+ cross-platform posting) |
| Auth | OAuth per platform, via the provider |
| Scopes granted | _record exactly what was consented at OAuth time_ |
| Token renewal / expiry | _record the date; set a calendar reminder_ |
| Free-tier limits | 20K–100K tool calls/mo by source — verify at signup, record here |
| ToS stance on LinkedIn automation | _TODO before Phase 7: read Composio's guidance before real outreach_ |

## LinkedIn ToS stance — researched 2026-09-12

Source analysis of LinkedIn's User Agreement §8.2 + API Terms of Use §3.1
(contentin.io/blog/linkedin-mcp-terms-of-service, facts verified there
2026-07-28 — not legal advice):

| Category | ToS status | Agent City position |
|---|---|---|
| (a) Member-authorized **API** action on your own content (OAuth scope `w_member_social`) | **Provided for** — self-serve permission, revocable in LinkedIn settings | ✅ The ONLY category we operate in |
| (b) Session/browser automation (li_at cookie drivers, browser extensions) | **Prohibited by name** — account restriction/shutdown risk | ❌ Never provide session cookies to any tool |
| (c) Bulk data extraction about other people (profiles, engagers, connections) | **Prohibited** (§8.2 + API Terms §3.1) | ❌ No lead-list harvesting |

**Operational rules derived from this:**
1. **MCP is neutral transport** — legality is decided by what sits behind the
   server: an approved API token (fine) vs your browser session (ban risk).
   Rule of thumb from the source: *a server that can do dramatically more
   than publish/schedule is almost certainly holding your session cookie.*
2. **Every publish must trace to a member decision.** API Terms §3.1 is
   reasonably read to prohibit scheduled machine-pushed posting with nobody
   in the loop — our human-approval content flow (content-drafter drafts →
   human approves → publish) is exactly the compliant pattern.
3. **Confirm-before-publish echo:** any publish-capable action must echo the
   exact text back for explicit confirmation — standard guard against
   prompt-injected content reaching LinkedIn.
4. **Phase 3 verification task:** confirm each Composio LinkedIn action we
   allowlist is OAuth/API-backed. If any action requires a session cookie,
   remove it from the allowlist.

## Composio plan & limits — researched 2026-09-12

- Free tier: sources vary — composio.dev homepage advertises 100,000 tool
  calls/mo no-card; multiple 2026 reviews cite 20,000/mo free + $29 Pro.
  **Verify the current number on composio.dev/pricing at signup** and record
  it in the table below.
- ⚠ Pricing-churn warning: a public complaint (LinkedIn post, Sep 2026) says
  Composio broke a promised price lock for existing customers after ~6 weeks.
  Consequence for us: re-check limits at each phase; keep the Postiz
  self-host escape hatch documented in social-connector.yaml.

## Guardrails in force

- `allow_publish: false` in `social-connector.yaml` until Phase 7, deliberately.
- Every MCP tool call is reviewable — `write_approval: true` (config.yaml) while
  the system is being validated.

## Change log

| Date | Change | Done by |
|---|---|---|
| 2026-09-12 | Provider chosen: Composio over Postiz (self-host upkeep) and Blotato ($29/mo, trial billing trap). Publish actions deny-by-default via allowlist. | AkshatGo |
| 2026-09-12 | LinkedIn ToS analysis recorded: OAuth/API actions only, no session cookies, no bulk extraction, human-approval publish flow. Composio free-tier numbers flagged for verification at signup. | AkshatGo |
