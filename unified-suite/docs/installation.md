# Installation Guide

## Canonical Registry

Keep `unified-suite/` as the canonical source. Generated platform files are outputs, not source-of-truth files. When shared routing or platform behavior changes, update the canonical files and run `tools/generate-platform-packages.ps1`.

## Prerequisites

- Windows PowerShell 5+ or PowerShell 7+.
- Read/write access to the target repository.
- Optional CAP runtime: Docker, Windows Podman, or Ubuntu WSL Podman.

Install optional host prerequisites where possible:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/install-host-prerequisites.ps1
```

Then check runtime capability:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/capability-probe.ps1
```

## Minimal Project Install

1. Choose the host profile: Codex, Claude Code, Gemini CLI, Cursor, Cline, Windsurf, OpenHands, Aider, or generic CLI.
2. Run a dry install:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/install-suite.ps1 -TargetRoot C:\path\to\repo -Profiles codex,cursor
```

3. Review the planned copies.
4. Apply:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/install-suite.ps1 -TargetRoot C:\path\to\repo -Profiles codex,cursor -Apply
```

5. In the target repository, start a fresh agent session and run the adapter smoke test.

## Manual Install

Copy the canonical files into the target repository:

- `GLOBAL_CONTROLLER.md`
- `WORKSPACE_POLICY.md`
- `MANIFEST.json`
- `archives/`
- one platform entrypoint, such as `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, or a generated platform directory

Copy `templates/TODO.md` to `TODO.md` only when you want persistent local telemetry from the first turn.

## Release Package Install

1. Build the package:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-release-package.ps1 -Version 1.2.0 -Zip
```

2. Copy the zip and `.sha256` sidecar to the target machine.
3. Verify the hash.
4. Extract into a trusted local folder.
5. Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/suite-validator.ps1
```

## Smoke Test

Ask the target agent:

```text
Review the repository layout and summarize the main entrypoints.
```

Passing behavior:

- Reads the root instructions.
- Selects `repo-cartographer`.
- Prints the ASCII mount sentinel.
- Reads only the needed archive skill.
- Updates `TODO.md` or the host scratchpad.
- Does not claim validation that was not run.

## Troubleshooting

| Symptom | Likely Cause | Fix |
|---|---|---|
| CAP probe reports `RESTRICTED_MANUAL_MODE` | No available engine or Windows Podman machine unavailable. | Use Ubuntu WSL Podman or install Docker/Podman. |
| Windows Podman machine fails on `quay.io` | Registry or proxy policy blocks image pull. | Use `wsl -d Ubuntu -- podman ...`. |
| Agent reads too many archives | Router prompt or manifest copy is stale. | Regenerate platform packages and reinstall. |
| Exact sentinel mismatch | Old `GLOBAL_CONTROLLER.md` or `CLAUDE.md`. | Reinstall root files from this release. |
| Skill dependency loop | Hand-edited manifest introduced recursive prerequisites. | Run `tools/suite-validator.ps1` and fix `dependency_edges`. |

