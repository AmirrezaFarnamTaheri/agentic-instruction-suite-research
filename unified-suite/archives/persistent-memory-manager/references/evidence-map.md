# Evidence Map: persistent-memory-manager

| Source | Pattern | Suite Translation |
|---|---|---|
| rohitg00/agentmemory:README.md | Runtime framework behavior is useful as an algorithmic pattern. | Extracted as declarative Markdown workflow with no runtime dependency. |
| WORKSPACE_POLICY.md | Optional compute, fallback hard halt, dependency semantics, and Atomic Logical Deltas. | Used as the safety and validation boundary for this skill. |

## Skill-specific applicability note

- Skill: `persistent-memory-manager`
- Description: Extracts and maintains long-term repository facts, entity relationships, environment constraints, and durable user preferences without bloating active context.
- Risk level: `medium`
- Unique routing anchor: `persistent-memory-manager`
- Acyclic prerequisites: assumption-checker
- Conditional edges: consult:context-compressor, safety_gate:secret-leak-checker
- Validation focus: Long-term memory file is updated with a verified fact, source/evidence, timestamp or revision note, and no secret material.

