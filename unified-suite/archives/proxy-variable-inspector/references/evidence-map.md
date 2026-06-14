# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| PatrickJS/awesome-cursorrules | `rules/network-troubleshoot.mdc` | 13-31,33-47,48-66,157-183 | Network diagnostics should be target-scoped, read-only, redacted, classified by symptom, cross-platform, and verified against the original failure. |

## Skill-specific applicability note

- Skill: `proxy-variable-inspector`
- Description: Inspects proxy-related environment variables and configuration while redacting credentials and avoiding secret leaks.
- Risk level: `high`
- Unique routing anchor: `proxy-variable-inspector`
- Acyclic prerequisites: secret-leak-checker
- Conditional edges: prerequisite:secret-leak-checker
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

