# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| eyaltoledano/claude-task-master | `README.md` | 40-62,72-90,91-108,112-156,206-219 | Task-management tooling spans Cursor, Windsurf, VS Code, MCP, Claude Code and Codex, requiring careful API-key handling and task structures. |

## Skill-specific applicability note

- Skill: `task-decomposer`
- Description: Breaks ambiguous requests into bounded tasks, dependencies, acceptance criteria, risks, and validation gates.
- Risk level: `low`
- Unique routing anchor: `task-decomposer`
- Acyclic prerequisites: assumption-checker
- Conditional edges: prerequisite:assumption-checker
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

