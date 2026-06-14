# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| eyaltoledano/claude-task-master | `README.md` | 40-62,72-90,91-108,112-156,206-219 | Task-management tooling spans Cursor, Windsurf, VS Code, MCP, Claude Code and Codex, requiring careful API-key handling and task structures. |

## Skill-specific applicability note

- Skill: `environment-capability-mapper`
- Description: Maps OS, shell, repository root, permissions, network posture, runtimes, and execution constraints before operations.
- Risk level: `low`
- Unique routing anchor: `environment-capability-mapper`
- Acyclic prerequisites: local-tool-capability-detector
- Conditional edges: prerequisite:local-tool-capability-detector
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

