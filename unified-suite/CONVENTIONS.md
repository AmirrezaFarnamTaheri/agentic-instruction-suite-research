# Coding-Agent Conventions

Use this file for tools that accept convention or read-only context files.

## Shared Operating Contract

- Treat `MANIFEST.json` plus `archives/` as the canonical suite.
- Mount the narrowest matching `archives/<skill>/SKILL.md` before execution.
- Resolve only one-hop `prerequisite` dependency edges automatically; never recurse dependency chains.
- Treat `consult`, `safety_gate`, and `postcheck` edges as conditional references.
- Use `TODO.md` or the host scratchpad for telemetry; do not mutate archived skill telemetry blocks.
- Fallback validation is a hard halt until an equivalent tool-native check runs or the user confirms manual validation.
- Never claim test/build/scan success without evidence.

## Repository Conventions

- Preserve existing style.
- Make the smallest reversible change.
- Validate with evidence or state the exact boundary.
