# Generic CLI Agent Adapter

## Placement

- Put `WORKSPACE_POLICY.md`, `MANIFEST.json`, and `archives/` at the project root.
- If the agent supports a root instruction filename, copy `AGENTS.md` or `CLAUDE.md` to that filename.

## Verification

- Confirm the agent can list the manifest, read one selected skill, and write telemetry to `TODO.md` or report why it cannot.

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



