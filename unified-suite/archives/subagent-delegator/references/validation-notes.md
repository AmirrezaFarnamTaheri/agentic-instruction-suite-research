# Validation Notes: subagent-delegator

- Confirm the trigger routes to `subagent-delegator`.
- Confirm one-hop prerequisites only: task-decomposer.
- Confirm fallback validation halts instead of passing silently.
- Confirm no runtime dependency from source frameworks is required.
- Confirm validator and synthetic smoke tests pass after changes.
