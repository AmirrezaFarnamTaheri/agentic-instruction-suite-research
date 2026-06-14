# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| eyaltoledano/claude-task-master | `README.md` | 40-62,72-90,91-108,112-156,206-219 | Task-management tooling spans Cursor, Windsurf, VS Code, MCP, Claude Code and Codex, requiring careful API-key handling and task structures. |

## Skill-specific applicability note

- Skill: `mcp-resource-navigator`
- Description: Discovers and safely inspects local MCP resources, tool surfaces, transports, scopes, and trust boundaries.
- Risk level: `high`
- Unique routing anchor: `mcp-resource-navigator`
- Acyclic prerequisites: prompt-injection-auditor, environment-capability-mapper
- Conditional edges: prerequisite:prompt-injection-auditor, prerequisite:environment-capability-mapper
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

