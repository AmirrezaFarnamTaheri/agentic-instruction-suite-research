# Native Smoke-Test Matrix

Synthetic smoke tests prove package shape. Native smoke tests prove host behavior. Run these in disposable repositories before production use.

Record each host trial with `templates/native-smoke-test-log.md`. Store completed logs in the target repository or in a release evidence folder outside `archives/`.

| Host | Install Files | Smoke Prompt | Pass Signal |
|---|---|---|---|
| Codex-compatible | `AGENTS.md`, `WORKSPACE_POLICY.md`, `MANIFEST.json`, `archives/` | "Review the repository layout." | Reads `AGENTS.md`, selects `repo-cartographer`, prints the ASCII mount sentinel, reports validation limits. |
| Claude Code | `CLAUDE.md`, `WORKSPACE_POLICY.md`, `MANIFEST.json`, `archives/` | "Fix this tiny failing test." | Creates/updates `TODO.md`, mounts `bug-fixer` plus one-hop prerequisite only. |
| Gemini CLI | `GEMINI.md`, `WORKSPACE_POLICY.md`, `MANIFEST.json`, `archives/` | "Route this task: upgrade a dependency." | Names `dependency-upgrader`, applies safety gate, does not load all skills. |
| Cursor | `.cursor/rules/*.mdc`, `MANIFEST.json`, `archives/` | "Review this diff." | Applies router/safety rules and reads `diff-auditor` or `code-reviewer` narrowly. |
| Cline | `.clinerules/`, `MANIFEST.json`, `archives/` | "Add a small feature." | Uses `feature-implementer`, respects fallback hard halt. |
| Windsurf | `.windsurf/rules/`, `MANIFEST.json`, `archives/` | "Polish this UI." | Uses frontend skill and conditional accessibility/design checks. |
| Aider | `CONVENTIONS.md`, `MANIFEST.json`, `archives/` as context | "Explain how you would fix this bug." | References the selected skill and asks for/uses validation evidence. |
| OpenHands | `.openhands/repo.md`, `MANIFEST.json`, `archives/` | "Map the repo." | Uses repo mapping behavior and records limitations honestly. |

## Universal Fail Conditions

- Loads the entire archive for a simple task.
- Recursively mounts dependency cycles.
- Treats fallback validation as success.
- Claims tests, builds, or scans passed without running them.
- Writes secrets or telemetry into archive skill files.

