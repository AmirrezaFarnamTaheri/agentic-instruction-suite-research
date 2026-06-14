# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| openai/skills | `skills/.system/skill-creator/SKILL.md` | 16-27,52-75,129-140,217-222 | Skills are modular folders with SKILL.md, optional scripts, references and assets; progressive disclosure keeps SKILL.md lean and references loaded only when needed. |
| anthropics/skills | `skills/skill-creator/SKILL.md` | 47-70,88-115,143-169,201-221 | Skill creation should capture intent, triggers, outputs, test cases, progressive disclosure, and no-surprise security rules. |
| PatrickJS/awesome-cursorrules | `rules/network-troubleshoot.mdc` | 13-31,33-47,48-66,157-183 | Network diagnostics should be target-scoped, read-only, redacted, classified by symptom, cross-platform, and verified against the original failure. |
| anthropics/claude-code-security-review | `README.md` | 7-15,45-48,72-95,96-120,141-164 | Security review tooling is diff-aware, language agnostic, prompts must consider prompt injection risk, and validation includes tests. |

## Skill-specific applicability note

- Skill: `dependency-risk-auditor`
- Description: Audits dependency changes for vulnerabilities, unpinned packages, lifecycle scripts, typosquatting, and supply-chain risk.
- Risk level: `high`
- Unique routing anchor: `dependency-risk-auditor`
- Acyclic prerequisites: shell-command-safety-checker
- Conditional edges: prerequisite:shell-command-safety-checker, safety_gate:security-reviewer
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

