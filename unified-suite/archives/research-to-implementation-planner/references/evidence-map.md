# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| openai/skills | `skills/.system/skill-creator/SKILL.md` | 16-27,52-75,129-140,217-222 | Skills are modular folders with SKILL.md, optional scripts, references and assets; progressive disclosure keeps SKILL.md lean and references loaded only when needed. |
| anthropics/skills | `skills/skill-creator/SKILL.md` | 47-70,88-115,143-169,201-221 | Skill creation should capture intent, triggers, outputs, test cases, progressive disclosure, and no-surprise security rules. |
| addyosmani/agent-skills | `AGENTS.md` | 11-20,22-32,47-68,70-84,151-159,161-189 | Skill routing should be mandatory when intent matches; skills, personas and slash commands are separate layers; SKILL.md should stay under 500 lines with progressive disclosure. |
| nedcodes-ok/cursorrules-collection | `rules-mdc/practices/error-handling.mdc` | 13-24,27-45,47-51 | Error handling should distinguish operational from programmer errors, use typed errors, catch at boundaries, avoid ignored errors, redact sensitive logs, and use language-specific patterns. |

## Skill-specific applicability note

- Skill: `research-to-implementation-planner`
- Description: Converts research findings into implementable technical plans, experiments, benchmarks, and validation criteria.
- Risk level: `medium`
- Unique routing anchor: `research-to-implementation-planner`
- Acyclic prerequisites: literature-reviewer
- Conditional edges: prerequisite:literature-reviewer, consult:benchmark-analyzer
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

