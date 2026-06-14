# Telemetry Guide

Telemetry is local scratchpad state, not analytics. Use `TODO.md`, `reports/checkpoint_log.md`, or chat handoff summaries.

Track skill ID, invocation count, context weight, validation result, common failure mode, and next action. Do not mutate archive `SKILL.md` telemetry comments during normal work.

## Example Entry

| Skill | Result | Notes |
|---|---|---|
| `bug-fixer` | Loop | Reproduction found; validation blocked by missing test dependency. |

Telemetry is operational memory, not a benchmark claim. Keep it compact and local.

