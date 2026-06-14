# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| PatrickJS/awesome-cursorrules | `rules/network-troubleshoot.mdc` | 13-31,33-47,48-66,157-183 | Network diagnostics should be target-scoped, read-only, redacted, classified by symptom, cross-platform, and verified against the original failure. |

## Skill-specific applicability note

- Skill: `download-failure-triager`
- Description: Triages failed downloads, package registry access, checksum mismatch, mirrors, timeout, and transport fallback.
- Risk level: `medium`
- Unique routing anchor: `download-failure-triager`
- Acyclic prerequisites: network-environment-diagnoser
- Conditional edges: prerequisite:network-environment-diagnoser
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

