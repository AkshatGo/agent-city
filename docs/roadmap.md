# Agent City — Roadmap

Progress is tracked here. Mark `[x]` as phases complete.

## Phase 0 — Prep (½ day)
- [ ] Create all accounts from the [requirements table](requirements.md#accounts-to-create-before-you-start)
- [ ] Provision the VPS
- [ ] Create the private GitHub repo for config backup, add a deploy key with write access

## Phase 1 — Core install (½ day)
- [ ] Install Hermes on the VPS (prefer a pinned/verified install script over a blind `curl | bash` from a moving branch)
- [ ] Run `hermes setup`, register your LLM provider(s)
- [ ] Confirm with `hermes doctor` that the install is healthy
- [ ] Commit the resulting `config.yaml` (secrets stripped) to the repo

## Phase 2 — Messaging integration (½–1 day)
- [ ] Run `hermes gateway setup`, connect WhatsApp
- [ ] Send a real test message end-to-end
- [ ] Turn on `write_approval: true` for skills while you're still validating behavior

## Phase 3 — Social integration (1 day)
- [ ] Connect the chosen MCP server (Composio/Postiz/Blotato) for LinkedIn + Instagram + posting
- [ ] Authenticate each platform via OAuth
- [ ] Test one read action (e.g. fetch a profile) and one write action (e.g. draft a post, don't publish) on each platform before trusting it with real outreach

## Phase 4 — Custom departments (1–2 days)
- [ ] Install `project-builder` skill, test with a real scaffold request
- [ ] Build `lead-qualifier` skill — triages inbound messages, decides who needs a human reply vs. an automated one
- [ ] Build `content-drafter` skill — drafts LinkedIn/Instagram copy for your review, never auto-publishes without approval
- [ ] Commit all skill files to the repo

## Phase 5 — Model routing (½ day)
- [ ] Assign a fast/cheap free model to `lead-qualifier` (high volume, low judgment)
- [ ] Assign a stronger free model to `content-drafter` and `project-builder` (judgment-heavy, customer-facing)
- [ ] Document the routing decisions in `model-routing.yaml` with a one-line reason for each choice

## Phase 6 — Testing & hardening (1 day)
- [ ] Run the full cross-channel test: WhatsApp message → triage → routed to the right department → memory updated → verify on a second channel
- [ ] Set up `backup.sh` as a cron job — git-committing the Hermes data directory on a schedule
- [ ] Set up `healthcheck.sh` — alerts you if a gateway or MCP connection drops
- [ ] Define what "done" looks like for each skill (unit test for skill logic, one integration test for the end-to-end flow)

## Phase 7 — Launch & monitor (ongoing)
- [ ] Turn off `write_approval` gate once behavior is trusted (or leave it on for anything customer-facing — your call)
- [ ] Review skill self-improvement writes weekly at first
- [ ] Revisit WhatsApp bridge choice (personal vs. Business Cloud API) if volume or reliability demands it
- [ ] Add new departments (new platforms, new workflows) the same way: new MCP server or new skill, plugged into the existing orchestrator — no core rework needed

## What to build next

Once Phases 0–7 are stable, natural extensions (each is just a new department,
not a rebuild):
- Email gateway (Hermes supports it natively)
- A "reporting" skill that summarizes cross-channel activity weekly
- Scaling WhatsApp from personal to Business API if volume grows
