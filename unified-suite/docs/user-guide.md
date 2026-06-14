# User Guide

## Purpose

Portable Coding-Agent Skill Suite gives coding assistants a consistent way to load compact project rules, choose the right workflow, and validate work honestly. The suite is useful when you want the same behavioral contract across Codex-compatible tools, Claude Code, Gemini CLI, Cursor, Cline, Windsurf, OpenHands, Aider, and generic CLI agents.

## First Run

1. Open PowerShell in the suite root.
2. Run `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-all-checks.ps1`.
3. Confirm the result is `PASS`.
4. Read `README.md`, `WORKSPACE_POLICY.md`, and the adapter file for your target host.
5. Install into a target repository with `tools/install-suite.ps1`.

## Daily Use

Use normal coding requests in the target agent. The agent should read the root entrypoint, route through `MANIFEST.json`, and mount only the narrow `archives/<skill>/SKILL.md` file that matches the task.

Expected behavior:

- The agent names the mounted skill before using it.
- The agent follows typed dependency rules without recursive loops.
- Fallback validation paths stop execution until confirmed.
- Reports and scratchpads avoid secrets.
- Validation claims cite commands or explicit manual checks.

## Common Commands

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/suite-validator.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/smoke-test-harness.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/capability-probe.ps1
```

## Choosing A Profile

Use `codex` for Codex-compatible tools, `claude` for Claude Code, `gemini` for Gemini CLI, `cursor` for Cursor, `cline` for Cline, `windsurf` for Windsurf, and `openhands` for OpenHands. Aider and generic CLI agents should use `CONVENTIONS.md` plus `WORKSPACE_POLICY.md`.

## Troubleshooting

If the agent does not mount a skill, confirm the target repository contains the expected profile files and that `MANIFEST.json` is present. If CAP verification is unavailable, use manual validation mode and do not claim automated sandbox verification.

