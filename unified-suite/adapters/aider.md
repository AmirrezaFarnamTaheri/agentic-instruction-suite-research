# Aider Adapter

## Placement

- Add `CONVENTIONS.md` as a read-only/context file when starting Aider.
- Keep `MANIFEST.json` and `archives/` in the repository so the agent can inspect them when asked.
- Do not paste the full skill archive into the chat; ask Aider to read the selected `archives/<skill>/SKILL.md`.

## Verification

- Before edits, ask for the target files and validation command.
- After edits, require Aider to report changed files, tests/checks run, and skipped checks.
- Treat dependency edges as non-recursive unless `type=prerequisite`.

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


