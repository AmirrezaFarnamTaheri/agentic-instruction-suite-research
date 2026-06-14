# Optional Container Compute Profile

The suite remains zero-dependency by default. Enable this profile only when Docker or Podman is already available and the user accepts container-based verification. Use `tools/capability-probe.ps1` for a read-only host capability check and `docs/cap-operations-guide.md` for operator procedures.

## Use Cases

- Isolated Python or Node.js logic verification.
- AST-oriented code topology checks.
- Playwright/browser inspection for UI rendering and accessibility.
- Local MCP gateway isolation for tool servers.

## Canonical Suite Hooks

| Capability | Primary Skill | Output Template |
|---|---|---|
| AST topology | `repo-cartographer` plus `sandbox-verifier` when needed | `templates/ast-query-result.schema.json` |
| Isolated logic execution | `sandbox-verifier` and the calling skill, such as `bug-fixer` | `templates/sandbox-ndjson-result.schema.json` |
| Browser vision | `ux-copy-reviewer` or frontend skills | `templates/browser-capture-result.schema.json` |
| MCP gateway | `mcp-resource-navigator` | `templates/mcp-gateway-map.schema.json` |

## Mandatory Boundaries

- Run `docker info` or `podman info` once before use.
- Use `--rm` for all short-lived containers.
- Use `--network none` for logic sandboxes.
- Use explicit resource caps such as `--memory 512m --cpus 0.5`.
- Use `.tmp/` as the only host/container bridge for generated verification scripts.
- Emit one NDJSON result line from sandbox scripts.
- Switch to `RESTRICTED_MANUAL_MODE` when the engine is unavailable.
- Use named cache volumes only after approval when repeated package downloads are needed.

## PowerShell Example

```powershell
docker run --rm --network none --memory 512m --cpus 0.5 `
  -v "${PWD}/.tmp:/workspace" `
  -w /workspace python:3.11-slim python verify_logic.py
```

## POSIX Example

```bash
docker run --rm --network none --memory 512m --cpus 0.5 \
  -v "$(pwd)/.tmp:/workspace" \
  -w /workspace python:3.11-slim python verify_logic.py
```

Container output is validation evidence only when the command was actually run and the output was inspected.

## Optional Cache Volumes

```powershell
docker run --rm --memory 512m --cpus 0.5 `
  -v "${PWD}/.tmp:/workspace" `
  -v "node-cache-vault:/root/.npm" `
  -v "pip-cache-vault:/root/.cache/pip" `
  -w /workspace node:20-alpine node sandbox_run.js
```

Named volumes preserve package caches without installing packages on the host. They still require user approval when they trigger downloads or image pulls.

## Structured Output

Sandbox scripts should print exactly one NDJSON object:

```json
{"status":"SUCCESS","exit_code":0,"payload":{},"error_trace":"None"}
```

Raw stack traces should be captured into `error_trace`, summarized, and not sprayed into the active chat context.

## Exit-Code Matrix

| Exit Code | Meaning | Required Action |
|---:|---|---|
| 0 | Validation passed. | Proceed with the planned source delta. |
| 1 or 2 | Runtime, assertion, or syntax failure. | Fix the `.tmp/` harness or planned logic and rerun when safe. |
| 125 or 126 | Container engine/invocation failure. | Switch to `RESTRICTED_MANUAL_MODE`. |
| 137 | Resource limit exceeded. | Report the resource failure; increase limits only with approval. |
