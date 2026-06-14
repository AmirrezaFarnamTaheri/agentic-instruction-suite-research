# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| eyaltoledano/claude-task-master | `README.md` | 40-62,72-90,91-108,112-156,206-219 | Task-management tooling spans Cursor, Windsurf, VS Code, MCP, Claude Code and Codex, requiring careful API-key handling and task structures. |

## Skill-specific applicability note

- Skill: `issue-triager`
- Description: Classifies issues by reproducibility, severity, owner area, missing evidence, and next diagnostic action.
- Risk level: `low`
- Unique routing anchor: `issue-triager`
- Acyclic prerequisites: bug-reproducer
- Conditional edges: prerequisite:bug-reproducer
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

