# Evidence Map: sandbox-verifier

| Source | Pattern | Suite Translation |
|---|---|---|
| container-compute-profile:docs/container-compute-profile.md | Runtime framework behavior is useful as an algorithmic pattern. | Extracted as declarative Markdown workflow with no runtime dependency. |
| WORKSPACE_POLICY.md | Optional compute, fallback hard halt, dependency semantics, and Atomic Logical Deltas. | Used as the safety and validation boundary for this skill. |

## Skill-specific applicability note

- Skill: `sandbox-verifier`
- Description: Uses an optional isolated container profile to verify complex logic, parsers, regexes, transformations, or AST queries before source edits are applied.
- Risk level: `medium`
- Unique routing anchor: `sandbox-verifier`
- Acyclic prerequisites: shell-command-safety-checker
- Conditional edges: consult:environment-capability-mapper, postcheck:bug-reproducer
- Validation focus: Sandbox command actually ran, returned expected NDJSON, and either passed assertions or produced a documented manual fallback gate.

