# Evidence Map

| Source | Path | Lines | Use |
|---|---|---:|---|
| PatrickJS/awesome-cursorrules | `rules/network-troubleshoot.mdc` | 13-31,33-47,48-66,157-183 | Network diagnostics should be target-scoped, read-only, redacted, classified by symptom, cross-platform, and verified against the original failure. |

## Skill-specific applicability note

- Skill: `network-environment-diagnoser`
- Description: Diagnoses connectivity, DNS, TLS, proxy, VPN, timeout, registry, and API reachability problems safely.
- Risk level: `medium`
- Unique routing anchor: `network-environment-diagnoser`
- Acyclic prerequisites: proxy-variable-inspector
- Conditional edges: prerequisite:proxy-variable-inspector
- Validation focus: apply the cited patterns only to this skill's trigger boundary, evidence needs, risk profile, and declared validation hook; do not treat this category template as a substitute for runtime proof.

