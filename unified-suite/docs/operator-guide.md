# Operator Guide

## Operating Model

The suite has four layers:

1. Root control files define global routing and safety rules.
2. `WORKSPACE_POLICY.md` defines workspace behavior, dependency semantics, command rules, CAP boundaries, and report expectations.
3. `MANIFEST.json` maps trigger language to skills and typed dependency edges.
4. `archives/` contains the on-demand skill workflows.

## Validation Routine

Run the full gate before release or after structural changes:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-all-checks.ps1
```

This regenerates platform packages, validates structure, runs synthetic smoke tests, applies installer smoke tests, builds the release package, verifies packaged checksums, and rewrites final reports with the current zip hash.

## Deployment Routine

1. Dry-run the installer against the target repository.
2. Review planned file copies.
3. Apply the installer.
4. Open the target host and run the adapter smoke test.
5. Record any target-host notes in local project documentation.

## CAP Runtime

CAP is optional. Use `tools/capability-probe.ps1` to discover Docker, Windows Podman, or Ubuntu WSL Podman. On this machine, Ubuntu WSL Podman is the verified runtime path.

Operational boundaries:

- Use `.tmp/` for generated sandbox files.
- Use `--network none` for logic sandboxes.
- Use explicit memory and CPU caps.
- Emit NDJSON for sandbox results.
- Delete temporary bridge files after validation.

## Incident Handling

If an adapter loads the wrong rules, remove the generated profile files from the target repository and rerun the installer. If validation is stale, rerun `tools/run-all-checks.ps1` so final reports are regenerated from the current artifact.

