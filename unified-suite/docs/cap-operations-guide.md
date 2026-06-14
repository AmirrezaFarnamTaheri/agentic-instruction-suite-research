# CAP Operations Guide

Compute-Augmented Prompting (CAP) is optional. The base suite remains zero-dependency and valid when Docker or Podman is unavailable.

## Preflight

Run the read-only probe:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/capability-probe.ps1 -Json
```

If the result is `RESTRICTED_MANUAL_MODE`, do not run CAP workflows. Use manual validation and state that automated sandbox proof is unavailable.

On Windows, run `tools/install-host-prerequisites.ps1` to install user-level Scoop and Podman where possible. Podman can run either through a Windows Podman machine or directly inside Ubuntu WSL. If the Windows Podman machine image is blocked by registry policy, install Podman inside Ubuntu WSL and invoke CAP commands as `wsl -d Ubuntu -- podman ...`.

## Container Portfolio

| Capability | Purpose | Primary Suite Hook |
|---|---|---|
| `engine-ast-parser` | AST/code topology, symbol relationships, call graphs. | `repo-cartographer`, `sandbox-verifier` |
| `engine-safe-sandbox` | Isolated Python/Node logic checks. | `sandbox-verifier`, `bug-fixer` |
| `engine-browser-automation` | Runtime UI, accessibility tree, screenshots. | `ux-copy-reviewer`, frontend skills |
| `engine-mcp-gateway` | Isolated MCP server discovery and mapping. | `mcp-resource-navigator` |

## Resource Boundaries

- Use `--rm` for short-lived containers.
- Use `--network none` for logic sandboxes.
- Use explicit resource caps: `--memory 512m --cpus 0.5`.
- Use `.tmp/` as the only generated-script bridge.
- Do not mount secrets or broad home directories.
- Do not start long-running gateways without explicit user approval.

## Cache Preservation

Named volumes are optional and require approval when they may trigger downloads or image pulls.

```powershell
docker run --rm --memory 512m --cpus 0.5 `
  -v "${PWD}/.tmp:/workspace" `
  -v "node-cache-vault:/root/.npm" `
  -v "pip-cache-vault:/root/.cache/pip" `
  -w /workspace node:20-alpine node sandbox_run.js
```

Cache volumes keep the host clean while avoiding repeated package downloads. They are not proof that a validation ran; always inspect output.

## Structured Logging

Sandbox scripts should emit exactly one NDJSON object:

```json
{"status":"SUCCESS","exit_code":0,"payload":{},"error_trace":"None"}
```

Do not paste raw stack traces into chat. Capture concise trace text under `error_trace`, summarize the failure, and preserve the `.tmp/` file only when needed for debugging.

## Exit-Code Handling

| Exit Code | Meaning | Required Action |
|---:|---|---|
| 0 | Validation passed. | Proceed with the planned Atomic Logical Delta. |
| 1 or 2 | Runtime, assertion, or syntax failure. | Fix the `.tmp/` harness or planned logic and rerun only when safe. |
| 125 or 126 | Engine/invocation failure. | Switch to `RESTRICTED_MANUAL_MODE`. |
| 137 | Resource limit exceeded. | Report the OOM/resource failure; increase limits only with approval. |

## Cleanup

Remove temporary scripts and generated captures after validation unless they are needed as evidence. Never remove user files as part of CAP cleanup.
