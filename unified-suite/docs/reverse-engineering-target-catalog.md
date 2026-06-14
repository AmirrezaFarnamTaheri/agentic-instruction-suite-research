# Reverse-Engineering Target Catalog

The suite imports cognitive algorithms from adjacent agent frameworks without copying runtime dependencies. Framework code remains external; extracted behavior becomes declarative Markdown skills.

| Source | Extracted Concept | Suite Skill | Runtime Dependency Policy |
|---|---|---|---|
| `rohitg00/agentmemory` | Persistent fact capture, search, entity/relation memory, durable project knowledge. | `persistent-memory-manager` | Do not install runtime package; write flat local knowledge files with validation and redaction. |
| `VoltAgent/voltagent` | Multi-agent task decomposition, scoped delegation, guardrails, handoff boundaries. | `subagent-delegator` | Do not install framework; write `SUBTASK_CONTEXT.md` packets for external harnesses or user-driven delegation. |
| Container/CAP proposal | Isolated execution, AST/browser verification, NDJSON result boundaries. | `sandbox-verifier` | Optional profile only; zero-dependency base remains valid when containers are absent. |

## Extraction Rule

Extract algorithms, not dependencies. If a framework capability requires Node, Python, Docker, network access, global packages, or hosted services, convert the idea into a local instruction workflow with explicit fallback and validation gates.
