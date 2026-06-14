# Routing Guide

Use `MANIFEST.json` as the only routing source of truth. Match user intent against `trigger_keywords`, choose the narrowest skill, then mount `archives/<skill>/SKILL.md`.

## Dependency Rules

- `dependencies` means one-hop acyclic prerequisites.
- `dependency_edges.type=prerequisite` may mount before execution.
- `consult`, `safety_gate`, and `postcheck` edges are conditional and non-recursive.
- Cycles are validation failures for prerequisite graphs and warnings for conditional references.

## Tie Breaks

Prefer safety gates, then reproduction/testing, then implementation, then review, docs, and handoff. If two skills still tie, choose the more specific trigger phrase.
