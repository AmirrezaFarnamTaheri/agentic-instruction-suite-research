# Codex Adapter

## Placement

- Use generated `AGENTS.md` as the primary Codex entrypoint.
- Keep `CODEX.md` as a pointer for humans or tools that look for Codex-specific naming.
- Keep `MANIFEST.json`, `WORKSPACE_POLICY.md`, and `archives/` in the project root.

## Verification

- Ask Codex to inspect the repo and verify it reads `AGENTS.md` plus the manifest before choosing a skill.
- Confirm final answers include actual validation evidence or an explicit limitation.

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



