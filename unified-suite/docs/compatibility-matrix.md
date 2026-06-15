# Compatibility Matrix

| Host | Native Output | Install Profile | Runtime Status |
|---|---|---|---|
| Codex-compatible | `AGENTS.md`, `CODEX.md` | `codex` | Generated and package-validated |
| Claude Code | `CLAUDE.md` | `claude` | Generated and package-validated |
| Gemini CLI | `GEMINI.md` | `gemini` | Generated and package-validated |
| Cursor | `.cursor/rules/*.mdc` | `cursor` | Generated and package-validated |
| Cline | `.clinerules/*.md` | `cline` | Generated and package-validated |
| Windsurf | `.windsurf/rules/*.md` | `windsurf` | Generated and package-validated |
| Aider | `CONVENTIONS.md` | manual/read-only context | Generated and package-validated |
| OpenHands | `.openhands/repo.md` | `openhands` | Generated and package-validated |
| Generic CLI | `WORKSPACE_POLICY.md` | manual | Generated and package-validated |

## Validation Meaning

Package validation proves that the generated files exist, are internally consistent, and match the manifest. Native host validation proves the host actually loads and obeys the files. Run the adapter smoke test before declaring a target repository fully deployed.

## CAP Runtime Compatibility

| Runtime | Support Status | Notes |
|---|---|---|
| Docker | Supported when installed and daemon is active | Used by CI for `container/cap-smoke.Dockerfile`. |
| Windows Podman CLI | Supported when machine is initialized and daemon is active | Use `tools/capability-probe.ps1` to confirm readiness. |
| Ubuntu WSL Podman | Supported when WSL distribution and Podman daemon are active | Use the WSL invocation pattern below when this is the selected runtime. |

Use this invocation pattern when Ubuntu WSL Podman is selected:

```powershell
wsl -d Ubuntu -- podman run --rm --network none --memory 512m --cpus 0.5 docker.io/library/python:3.11-slim python --version
```
