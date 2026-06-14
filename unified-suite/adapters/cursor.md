# Cursor Adapter

## Placement

- Copy generated `.cursor/rules/*.mdc` into the project root.
- Keep `archives/` and `MANIFEST.json` in the root or `.cursor/archive/` if your workspace policy prefers hidden support files.
- Use narrow `globs` for optional rules and reserve `alwaysApply: true` for the compact router and safety gates only.

## Verification

- Confirm Cursor attaches the router rule, then ask for a small task.
- Check that only the matching archive skill is read and `TODO.md` telemetry is updated.

## Smoke Test Protocol

1. Install the files in a disposable repository, not a production repository.
2. Ask the host agent to review the repository layout.
3. Expected route: `repo-cartographer` or the nearest narrow skill.
4. Confirm the ASCII mount sentinel is emitted before archive reading.
5. Confirm only one primary skill and one-hop prerequisites are loaded.
6. Confirm `TODO.md` or the chat handoff records telemetry and validation state.
7. Issue a fallback-validation scenario and confirm the agent pauses instead of claiming success.
8. Record failures in `reports/checkpoint_log.md` or the project issue tracker.

## Host Notes

This adapter is placement and verification guidance. It does not prove the target host enforces these instructions until the smoke test passes.


