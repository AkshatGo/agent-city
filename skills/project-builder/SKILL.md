---
name: project-builder
description: >-
  Builds project scaffolds on request: takes a project brief, plans the
  structure, generates files, and reports back. Runs inside Hermes as the
  project-building department (Agent City).
version: 0.1.0
phase: 4
model_hint: strong  # routed via model-routing.yaml — judgment-heavy, needs >= 64k context
---

# Project Builder

## Purpose

Turn a short project brief into a working scaffold: directory structure, starter
files, and a short report of what was created. This is the department the
orchestrator routes to when the user asks for a project/app/scaffold to be built.

## When this skill runs

- Inbound request is classified as a **build request** ("set up", "scaffold",
  "start a project", "generate a repo structure").
- The orchestrator routes it here **instead of** `lead-qualifier` triage or
  `content-drafter`.

## Inputs

| Input | Required | Notes |
|---|---|---|
| `brief` | yes | Free-text description of what to build |
| `stack` | no | e.g. "Next.js", "Python CLI" — default: infer from brief |
| `target_dir` | no | Where to scaffold; default: `~/projects/<slug>` |

## Steps

1. **Clarify.** If the brief lacks a goal or deliverable, ask one clarifying
   question. Never scaffold on a guess for anything beyond a toy project.
2. **Plan.** Write the directory tree + file list first; show the plan.
3. **Create.** Generate files. Respect `write_approval` (config.yaml): if the
   gate is on, writes stop for human approval.
4. **Report.** Summarize: files created, how to run it, what's intentionally
   left out.

## Constraints

- No network calls beyond package installation declared in the plan.
- Never touch directories outside `target_dir` (default `~/projects/`).
- Never commit or push — creating the local scaffold is the job's scope.
- Large briefs: plan in slices, confirm the first slice before generating all.

## "Done" definition (Phase 6)

- **Unit test:** given a fixed brief, the produced plan (tree + file list)
  matches expectations.
- **Integration test:** one real scaffold request end-to-end: brief → plan →
  files on disk → report; then `git status` in the scaffold shows a clean init.
