# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| addyosmani/agent-skills | `AGENTS.md` | 11-20,22-32,47-68,70-84,151-159,161-189 | Skill routing should be mandatory when intent matches; skills, personas and slash commands are separate layers; SKILL.md should stay under 500 lines with progressive disclosure. |
| PatrickJS/awesome-cursorrules | `rules/network-troubleshoot.mdc` | 13-31,33-47,48-66,157-183 | Network diagnostics should be target-scoped, read-only, redacted, classified by symptom, cross-platform, and verified against the original failure. |
| PatrickJS/awesome-cursorrules | `rules/gitflow.mdc` | 10-34,36-55,57-83,85-115 | Gitflow rules emphasize protected main/develop branches, branch classes, conventional commits, PR checks, branch protection, release and hotfix process. |
| PatrickJS/awesome-cursorrules | `rules/codequality.mdc` | 10-15,28-38,43-50 | Code-quality rules stress verifying information, preserving existing code, avoiding invented changes, and editing file-by-file. |
| nedcodes-ok/cursorrules-collection | `rules-mdc/practices/error-handling.mdc` | 13-24,27-45,47-51 | Error handling should distinguish operational from programmer errors, use typed errors, catch at boundaries, avoid ignored errors, redact sensitive logs, and use language-specific patterns. |

## Skill-specific applicability note

- Skill: `feature-implementer`
- Description: Implements scoped features through smallest reversible Atomic Logical Deltas and evidence-backed validation.
- Risk level: `medium`
- Unique routing anchor: `feature-implementer`
- Acyclic prerequisites: implementation-planner
- Conditional edges: prerequisite:implementation-planner, postcheck:test-writer, postcheck:verify-after-change
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

