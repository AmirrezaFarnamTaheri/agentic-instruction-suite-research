# Skill creation and skill management

| Skill | Path | Risk | Description |
|---|---|---|---|
| `skill-author` | `archives/skill-author/SKILL.md` | low | Creates or updates portable SKILL.md playbooks, references, templates, and adapter-ready skill packages. |
| `skill-validator` | `archives/skill-validator/SKILL.md` | medium | Validates skill frontmatter, trigger determinism, safety rules, line limits, telemetry, and archive packaging readiness. |
| `skill-installer` | `archives/skill-installer/SKILL.md` | medium | Installs or maps skills into Claude, Codex, Gemini, Cursor, Aider, Cline, OpenCode, Windsurf, OpenHands, or generic CLI agents. |
| `skill-router` | `archives/skill-router/SKILL.md` | low | Routes user tasks to exactly one best archived skill unless a bounded multi-skill chain is required. |
| `skill-indexer` | `archives/skill-indexer/SKILL.md` | low | Builds and refreshes MANIFEST.json, INDEX.md, category maps, source evidence maps, and skill registries. |
| `skill-packager` | `archives/skill-packager/SKILL.md` | medium | Packages skills into deterministic archive layouts with references, templates, scripts, docs, and validation metadata. |
| `skill-migrator` | `archives/skill-migrator/SKILL.md` | medium | Migrates agent instructions among SKILL.md, AGENTS.md, CLAUDE.md, GEMINI.md, CODEX.md, Cursor MDC, and generic Markdown formats. |
| `skill-security-auditor` | `archives/skill-security-auditor/SKILL.md` | high | Audits skills for unsafe commands, prompt injection exposure, secret leakage, destructive behavior, and dependency risk. |
