# Evidence Map: subagent-delegator

| Source | Pattern | Suite Translation |
|---|---|---|
| VoltAgent/voltagent:README.md | Runtime framework behavior is useful as an algorithmic pattern. | Extracted as declarative Markdown workflow with no runtime dependency. |
| WORKSPACE_POLICY.md | Optional compute, fallback hard halt, dependency semantics, and Atomic Logical Deltas. | Used as the safety and validation boundary for this skill. |

## Skill-specific applicability note

- Skill: `subagent-delegator`
- Description: Writes isolated context boundaries and delegation prompts so large tasks can be executed by scoped sub-agents without polluting the main thread.
- Risk level: `medium`
- Unique routing anchor: `subagent-delegator`
- Acyclic prerequisites: task-decomposer
- Conditional edges: postcheck:handoff-writer, consult:context-compressor
- Validation focus: Delegation packet contains objective, files, constraints, non-goals, validation hook, return contract, and no unrelated context.

