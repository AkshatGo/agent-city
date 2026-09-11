---
name: content-drafter
description: >-
  Drafts LinkedIn/Instagram copy for human review. Never auto-publishes
  without approval. The judgment-heavy, customer-facing department (Agent City).
version: 0.1.0
phase: 4
model_hint: strong  # routed via model-routing.yaml — judgment-heavy, customer-facing
---

# Content Drafter

## Purpose

Produce publish-ready **drafts** of LinkedIn and Instagram copy for human
review. Drafts only — publishing is a separate, deliberate act performed by a
human (or, later, a gated orchestrator action in Phase 7+).

## When this skill runs

- Explicit request ("draft a post about X").
- Scheduled content pipeline (if one is added later).

## Steps

1. **Gather context.** Pull the topic, audience, and any referenced facts from
   the conversation/memory. Verify claims exist in memory or user input —
   never invent stats, quotes, or product claims.
2. **Draft per platform.** Platform conventions differ; produce one draft per
   requested platform, not one text pasted everywhere:
   - **LinkedIn:** hook in line 1, short paragraphs, no hashtag spam (≤ 3).
   - **Instagram:** caption ≤ 2,200 chars, line breaks for readability,
     hashtag set (5–10), note any image/video needed.
3. **Self-check.** Before presenting: no invented facts, tone matches prior
   approved drafts (if any), no platform-ToS-hostile automation language.
4. **Present for review.** Emit the draft(s) with platform, char counts, and
   any asset requirements. Mark `status: DRAFT — awaiting approval`.

## Constraints

- **Never publish.** The social connector runs with `allow_publish: false`
  (mcp_servers/social-connector.yaml). This skill has no publish step at all.
- Keep the last N approved drafts in memory and match their voice.
- One revision loop per request unless the reviewer asks for more.

## "Done" definition (Phase 6)

- **Unit test:** a fixed topic produces a draft meeting platform constraints
  (length, hashtag counts, structure).
- **Integration test:** draft request → draft produced → human approves →
  draft handed to the connector in `draft` mode (publish still blocked).
