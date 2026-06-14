# Claude Code Adapter

## Placement

- Put `CLAUDE.md`, `WORKSPACE_POLICY.md`, `MANIFEST.json`, and `archives/` in the project root.
- Optionally keep compact global behavior in a user-level Claude memory file, but do not duplicate the full archive globally.
- Use `/memory` or the host memory inspection command after installation to confirm loaded context.

## Verification

- Start a fresh task and confirm the agent reads `TODO.md` or creates it in the project root.
- Confirm it prints `[SYSTEM]: Mounting runtime playbook for <task-name>...` before reading an archive skill.
- Confirm dependency edges are one-hop and non-recursive.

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



