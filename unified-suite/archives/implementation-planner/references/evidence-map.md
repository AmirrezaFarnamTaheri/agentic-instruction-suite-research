# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| eyaltoledano/claude-task-master | `README.md` | 40-62,72-90,91-108,112-156,206-219 | Task-management tooling spans Cursor, Windsurf, VS Code, MCP, Claude Code and Codex, requiring careful API-key handling and task structures. |

## Skill-specific applicability note

- Skill: `implementation-planner`
- Description: Builds a staged implementation plan with files, deltas, tests, rollback, and reporting boundaries.
- Risk level: `low`
- Unique routing anchor: `implementation-planner`
- Acyclic prerequisites: task-decomposer
- Conditional edges: prerequisite:task-decomposer
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

