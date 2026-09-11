---
name: lead-qualifier
description: >-
  Triages inbound WhatsApp/DM leads and decides who needs a human reply vs an
  automated one. The high-volume, low-judgment department (Agent City).
version: 0.1.0
phase: 4
model_hint: fast-cheap  # routed via model-routing.yaml — high volume, low judgment
---

# Lead Qualifier

## Purpose

First read of every inbound message across channels (WhatsApp first, DMs later).
Classify the lead and decide the reply path so the human only touches messages
that need judgment.

## When this skill runs

- Triggered by the WhatsApp gateway (and later the social MCP DMs) on every
  inbound message, **before** any reply is composed.

## Classification

| Category | Meaning | Action |
|---|---|---|
| `hot` | Wants to buy/work with us, asks pricing, asks for a call | Notify human **now**; hold a draft reply |
| `warm` | Serious interest, questions about the offer | Auto-reply with useful info; flag for human review |
| `cold` | Generic/automated/spam/broadcast | No reply, log only |
| `existing` | Known contact with an open thread | Route to the owning department/thread |

## Steps

1. **Identify.** Look up the sender in shared memory — the same person across
   WhatsApp and Instagram must be recognized as one contact (ADR-001).
   Unknown sender → create a memory entry with channel + first-seen date.
2. **Classify.** Assign exactly one category above. Low confidence → treat as
   `warm` and flag for review (never silently drop).
3. **Act.** Execute the category's action. Outbound sends respect
   `outbound_requires_approval` (gateways/whatsapp.yaml).
4. **Log.** Append sender, channel, category, confidence, action taken to the
   triage log so Phase 6 tests and weekly reviews have an audit trail.

## Constraints

- Never send more than one automated reply per contact per 24h.
- Never reply to `cold` messages.
- High-volume/low-judgment job: if a message genuinely needs judgment, escalate
  to a human — do not improvise.

## "Done" definition (Phase 6)

- **Unit test:** given a labeled message set, classifications match the
  expected categories.
- **Integration test:** one inbound WhatsApp message flows to triage → the
  correct action fires → memory entry created/updated → log line written.
