# Gemini Gems Adapter

## Placement

- Put compact global behavior from `GLOBAL_CONTROLLER.md` into the Gem instructions.
- Include `WORKSPACE_POLICY.md` as operating policy and tell the Gem to request or read `MANIFEST.json` for routing.
- Do not embed all archive skills into the Gem prompt.

## Verification

- Test with a broad request and confirm the Gem asks for or reads only the relevant skill body.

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



