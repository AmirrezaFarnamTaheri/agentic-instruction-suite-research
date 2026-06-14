# Portable Coding-Agent Suite

This project has 87 archived skills. Use this file as the compact Codex-compatible entrypoint.

## Shared Operating Contract

- Treat `MANIFEST.json` plus `archives/` as the canonical suite.
- Mount the narrowest matching `archives/<skill>/SKILL.md` before execution.
- Resolve only one-hop `prerequisite` dependency edges automatically; never recurse dependency chains.
- Treat `consult`, `safety_gate`, and `postcheck` edges as conditional references.
- Use `TODO.md` or the host scratchpad for telemetry; do not mutate archived skill telemetry blocks.
- Fallback validation is a hard halt until an equivalent tool-native check runs or the user confirms manual validation.
- Never claim test/build/scan success without evidence.

## Startup Routine

1. Read this file, `WORKSPACE_POLICY.md`, and `MANIFEST.json`.
2. Route through the manifest and read only the selected skill.
3. Print `[SYSTEM]: Mounting runtime playbook for <task-name>...` before archive loading.
4. Apply changes as Atomic Logical Deltas and validate before reporting success.
