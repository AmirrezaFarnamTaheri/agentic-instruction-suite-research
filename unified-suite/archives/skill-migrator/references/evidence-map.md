# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| openai/skills | `skills/.system/skill-creator/SKILL.md` | 16-27,52-75,129-140,217-222 | Skills are modular folders with SKILL.md, optional scripts, references and assets; progressive disclosure keeps SKILL.md lean and references loaded only when needed. |
| anthropics/skills | `skills/skill-creator/SKILL.md` | 47-70,88-115,143-169,201-221 | Skill creation should capture intent, triggers, outputs, test cases, progressive disclosure, and no-surprise security rules. |
| addyosmani/agent-skills | `AGENTS.md` | 11-20,22-32,47-68,70-84,151-159,161-189 | Skill routing should be mandatory when intent matches; skills, personas and slash commands are separate layers; SKILL.md should stay under 500 lines with progressive disclosure. |

## Skill-specific applicability note

- Skill: `skill-migrator`
- Description: Migrates agent instructions among SKILL.md, AGENTS.md, CLAUDE.md, GEMINI.md, CODEX.md, Cursor MDC, and generic Markdown formats.
- Risk level: `medium`
- Unique routing anchor: `skill-migrator`
- Acyclic prerequisites: skill-router, skill-validator
- Conditional edges: prerequisite:skill-router, prerequisite:skill-validator
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

