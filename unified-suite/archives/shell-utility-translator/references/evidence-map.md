# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| eyaltoledano/claude-task-master | `README.md` | 40-62,72-90,91-108,112-156,206-219 | Task-management tooling spans Cursor, Windsurf, VS Code, MCP, Claude Code and Codex, requiring careful API-key handling and task structures. |

## Skill-specific applicability note

- Skill: `shell-utility-translator`
- Description: Translates POSIX Bash operations into native PowerShell and fallback agent-tool equivalents without alias traps.
- Risk level: `low`
- Unique routing anchor: `shell-utility-translator`
- Acyclic prerequisites: shell-command-safety-checker
- Conditional edges: prerequisite:shell-command-safety-checker
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

