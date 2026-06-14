# Claude Projects Adapter

## Placement

- Use `GLOBAL_CONTROLLER.md` as compact project instructions only if global/system space is limited.
- Attach or place `WORKSPACE_POLICY.md`, `MANIFEST.json`, and selected archive skills as project knowledge.
- Avoid loading the entire archive into every conversation; use progressive disclosure.

## Verification

- Ask for a repository map task and verify one narrow skill is selected.
- Confirm validation boundaries are stated honestly when project tools are unavailable.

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



