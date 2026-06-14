param(
  [string]$SuiteRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$root = Resolve-Path -LiteralPath $SuiteRoot
$manifest = Get-Content -LiteralPath (Join-Path $root 'MANIFEST.json') -Raw | ConvertFrom-Json
$skillCount = @($manifest.registry).Count

function Write-Utf8 {
  param([string]$Path, [string]$Text)
  $parent = Split-Path -Parent $Path
  if ($parent -and -not (Test-Path -LiteralPath $parent)) {
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
  }
  [IO.File]::WriteAllText($Path, ($Text.Trim() + "`n"), (New-Object Text.UTF8Encoding $false))
}

$shared = @'
## Shared Operating Contract

- Treat `MANIFEST.json` plus `archives/` as the canonical suite.
- Mount the narrowest matching `archives/<skill>/SKILL.md` before execution.
- Resolve only one-hop `prerequisite` dependency edges automatically; never recurse dependency chains.
- Treat `consult`, `safety_gate`, and `postcheck` edges as conditional references.
- Use `TODO.md` or the host scratchpad for telemetry; do not mutate archived skill telemetry blocks.
- Fallback validation is a hard halt until an equivalent tool-native check runs or the user confirms manual validation.
- Never claim test/build/scan success without evidence.
'@

Write-Utf8 (Join-Path $root 'AGENTS.md') @"
# Portable Coding-Agent Suite

This project has $skillCount archived skills. Use this file as the compact Codex-compatible entrypoint.

$shared

## Startup Routine

1. Read this file, ``WORKSPACE_POLICY.md``, and ``MANIFEST.json``.
2. Route through the manifest and read only the selected skill.
3. Print ``[SYSTEM]: Mounting runtime playbook for <task-name>...`` before archive loading.
4. Apply changes as Atomic Logical Deltas and validate before reporting success.
"@

Write-Utf8 (Join-Path $root 'CODEX.md') @"
# Codex Adapter Entry

Prefer ``AGENTS.md`` as the primary entrypoint. Keep this file as a Codex-specific pointer.

$shared
"@

Write-Utf8 (Join-Path $root 'GEMINI.md') @"
# Gemini CLI / Gemini Gem Entry

Use this as Gemini-facing project context. Reload Gemini memory after changing suite files.

$shared
"@

Write-Utf8 (Join-Path $root 'CONVENTIONS.md') @"
# Coding-Agent Conventions

Use this file for tools that accept convention or read-only context files.

$shared

## Repository Conventions

- Preserve existing style.
- Make the smallest reversible change.
- Validate with evidence or state the exact boundary.
"@

Write-Utf8 (Join-Path $root '.cursor/rules/suite-router.mdc') @'
---
description: Route tasks to the portable archived skill suite using manifest trigger and typed dependency semantics.
globs: "**/*"
alwaysApply: true
---
# Suite Router

Read `MANIFEST.json` and mount the narrowest matching `archives/<skill>/SKILL.md`. Print `[SYSTEM]: Mounting runtime playbook for <task-name>...` before reading the skill. Resolve only one-hop `prerequisite` edges; never recursively mount dependencies.
'@

Write-Utf8 (Join-Path $root '.cursor/rules/suite-safety-gates.mdc') @'
---
description: Enforce irreversible-action, shell, secret, network, and validation safety gates.
globs: "**/*"
alwaysApply: true
---
# Suite Safety Gates

Never delete, reset, push, commit, rewrite history, globally install packages, run unknown network scripts, expose secrets, or disable checks without explicit approval. Fallback validation is a hard halt.
'@

Write-Utf8 (Join-Path $root '.cursor/rules/container-infrastructure-bootstrap.mdc') @'
---
description: Optional container compute profile bootstrap; activates only when Docker/Podman sandbox verification is requested or configured.
globs: "TODO.md,WORKSPACE_POLICY.md"
alwaysApply: false
---
# Optional Container Bootstrap

## 1. Pre-Execution Health Gates

Before downstream container logic, verify local container status once. Do not retry in a loop.

| Environment | Primary Probe Command | Critical Failure Signal |
|---|---|---|
| POSIX Bash | `docker info > /dev/null 2>&1` or `podman info > /dev/null 2>&1` | Command returns non-zero status. |
| Windows PowerShell | `docker info 2>$null` or `podman info 2>$null` | Command unavailable, daemon unavailable, or non-zero exit code. |

## 2. Self-Healing Architecture Loop

If the container engine fails to respond:

1. Do not loop blindly or retry shell executions aggressively.
2. Update `TODO.md` or the active scratchpad: set `Validation State` to `RESTRICTED_MANUAL_MODE`.
3. Execute Conditional Warning Phase: inform the user that automated sandbox, AST, browser, or MCP container verification is offline.
4. Fall back to declarative text-parsing or manual verification protocols.
5. Do not claim automated sandbox proof.

## 3. Container Execution Contract

Logic sandboxes must use `--rm`, `--network none`, explicit memory/CPU caps, `.tmp/` bridge files, and single-line NDJSON output.
'@

Write-Utf8 (Join-Path $root '.cursor/rules/persistent-memory-manager.mdc') @'
---
description: Routes durable fact, project memory, entity relationship, and preference persistence tasks to the canonical archive skill.
globs: "TODO.md,KNOWLEDGE_GRAPH.md,MEMORY.json,**/*.md,**/*.json"
alwaysApply: false
---
# Persistent Memory Manager

For durable cross-session facts, route to `archives/persistent-memory-manager/SKILL.md`. Store verified facts in `KNOWLEDGE_GRAPH.md` or schema-compatible `MEMORY.json`. Do not store secrets, guesses, transient TODO items, or unredacted credentials.
'@

Write-Utf8 (Join-Path $root '.cursor/rules/subagent-delegator.mdc') @'
---
description: Routes large, parallel, worker, delegated, or scoped sub-agent tasks to the canonical archive skill.
globs: "SUBTASK_CONTEXT.md,TODO.md,**/*"
alwaysApply: false
---
# Subagent Delegator

For oversized or parallelizable work, route to `archives/subagent-delegator/SKILL.md`. Write `SUBTASK_CONTEXT.md` with minimal file scope, constraints, validation hook, and return contract. Do not recursively delegate or broaden scope silently.
'@

Write-Utf8 (Join-Path $root '.cursor/rules/sandbox-verifier.mdc') @'
---
description: Routes optional container, sandbox, parser, regex, AST, or NDJSON verification tasks to the canonical archive skill.
globs: ".tmp/**/*,src/**/*,lib/**/*,app/**/*,scripts/**/*"
alwaysApply: false
---
# Sandbox Verifier

For optional isolated verification, route to `archives/sandbox-verifier/SKILL.md`. Use containers only when available, apply `--rm`, `--network none` for logic sandboxes, resource caps, `.tmp/` bridge files, and NDJSON result output. Fallback is a hard halt.
'@

Write-Utf8 (Join-Path $root '.clinerules/suite-router.md') @"
# Cline Suite Router

$shared
"@

Write-Utf8 (Join-Path $root '.windsurf/rules/suite-router.md') @"
# Windsurf Suite Router

$shared
"@

Write-Utf8 (Join-Path $root '.openhands/repo.md') @"
# OpenHands Repository Customization

$shared
"@

[pscustomobject]@{
  status = 'PASS'
  generated = @('AGENTS.md','CODEX.md','GEMINI.md','CONVENTIONS.md','.cursor/rules','.clinerules','.windsurf/rules','.openhands/repo.md')
  skills = $skillCount
} | ConvertTo-Json -Depth 4


