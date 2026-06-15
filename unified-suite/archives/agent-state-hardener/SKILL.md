---
name: agent-state-hardener
description: Hardens local agent state files, hook settings, mode flags, statusline files, and JSON/JSONC configuration merges against symlink clobbering, malformed hook entries, orphaned commands, credential leakage, and unsafe atomic writes. Use when modifying agent hooks, status files, settings.json, mode flags, plugin state, or installer-managed local configuration.
category: security-safety
version: 1.0.0
source_inspirations:
  - vendor/caveman:src/hooks/caveman-config.js
  - vendor/caveman:bin/lib/settings.js
  - vendor/caveman:tests/test_symlink_flag.js
  - vendor/caveman:tests/test_repo_local_config.js
compatibility:
  claude_projects: compatible
  claude_code: compatible
  codex: compatible
  gemini_gems: adapter_needed
  gemini_cli: compatible
  cursor: adapter_needed
  aider: adapter_needed
  cline: adapter_needed
  opencode: adapter_needed
  windsurf: adapter_needed
  openhands: adapter_needed
  generic_cli_agent: compatible
risk_level: high
read_before_execution: true
max_lines: 500
telemetry_id: agent-state-hardener
allowed-tools:
  - read_file
  - write_file
  - run_command
---

# Agent State Hardener

## When to use this skill

Use this skill when the request matches: agent hooks, settings.json, JSONC, mode flag, statusline, local state file, plugin config, installer merge, symlink-safe write, orphaned hook, agent-state-hardener.

Do not use this skill for ordinary application config edits unless an agent, hook, plugin, or local automation state boundary is involved. Typed dependency edges: prerequisites = shell-command-safety-checker, secret-leak-checker; consult = json-yaml-editor; safety gates = security-reviewer; postchecks = verify-after-change.

## Inherited suite rules

- Fallback entries are hard halt conditions, not implicit passes. If a native shell command cannot execute and no equivalent tool-native check is available, pause, present manual fallback validation steps, and require explicit user confirmation before proceeding.
- Dependency mounting is non-recursive. Mount only one-hop `prerequisite` edges automatically; treat `consult`, `safety_gate`, and `postcheck` edges as conditional references.
- Do not claim tests, builds, scans, compatibility, or command success without direct evidence.
- During context pruning, output a `State Synchronization` block with `Preserved Goal`, `Active Files`, and `Next Action`.

## Inputs

| Input | Required | Notes |
|---|---:|---|
| State or settings path | Yes | Can be JSON, JSONC, flag file, statusline suffix, or hook settings. |
| Operation | Yes | Inspect, repair JSONC, write flag, read flag, or prune orphaned hooks. |
| Allowed values | Conditional | Required for flag files. |
| Managed marker | Conditional | Required for hook pruning or installer-managed entries. |

## Evidence-backed operating model

| Source | File | Pattern extracted |
|---|---|---|
| vendor/caveman | `src/hooks/caveman-config.js` | State files should use symlink-safe reads/writes, size caps, allowed-value validation, atomic temp+rename, and silent-fail hook behavior. |
| vendor/caveman | `bin/lib/settings.js` | Agent settings should be JSONC-tolerant, atomically written, malformed hook entries repaired before write, and orphaned managed commands pruned. |
| vendor/caveman | `tests/test_symlink_flag.js` | Symlinked parent directories can be legitimate, but symlinked target files must be refused. |
| vendor/caveman | `tests/test_repo_local_config.js` | Config precedence should be explicit: environment, repo-local config, user config, default. |

## Workflow

| Step | Action | Stop Condition |
|---:|---|---|
| 1 | Read this skill before execution and log telemetry load in `TODO.md` or scratchpad. | Stop if this skill was routed incorrectly. |
| 2 | Classify the state boundary: settings JSONC, flag file, statusline, hook command list, or installer-managed config. | Stop if the file may contain unredacted secrets and user did not approve inspection. |
| 3 | Run `node archives/agent-state-hardener/scripts/agent_state_guard.js inspect-settings <path>` or `read-flag <path> --allowed ...`. | Stop if Node is unavailable and no equivalent check exists. |
| 4 | For settings repair, run without `--apply` first; review dropped malformed hooks and orphaned managed commands. | Stop before modifying user config without explicit apply intent. |
| 5 | Apply with `repair-settings <path> --apply` or `write-flag <path> <value> --allowed ...` only after validation. | Stop on symlink target refusal or parse failure. |
| 6 | Re-read the state file through the guard script. | Stop if output differs from expected normalized state. |
| 7 | Report changed keys, removed entries, backup/atomic write behavior, and residual platform caveats. | Stop without claiming hardening if script did not run. |

## Cross-platform command matrix

| Operation | POSIX Bash | Windows PowerShell | Fallback / Notes |
|---|---|---|---|
| Inspect JSONC settings | `node archives/agent-state-hardener/scripts/agent_state_guard.js inspect-settings "$FILE"` | `node archives\agent-state-hardener\scripts\agent_state_guard.js inspect-settings $File` | Does not modify file. |
| Repair settings | `node .../agent_state_guard.js repair-settings "$FILE" --apply` | `node ...\agent_state_guard.js repair-settings $File --apply` | Atomic write, mode best-effort. |
| Read flag | `node .../agent_state_guard.js read-flag "$FILE" --allowed full,off` | `node ...\agent_state_guard.js read-flag $File --allowed full,off` | Refuses symlink targets and oversize files. |
| Write flag | `node .../agent_state_guard.js write-flag "$FILE" full --allowed full,off` | `node ...\agent_state_guard.js write-flag $File full --allowed full,off` | Atomic symlink-safe write. |

## Atomic Logical Deltas

| Target file | Target structure | Operation | Intent | Validation hook | Risk |
|---|---|---|---|---|---|
| Agent settings or flag | Hook entries, statusline command, state value | Normalize, prune, or write | Prevent local-state corruption and symlink clobbering | `agent_state_guard.js` inspect/read after write | Removing user hook, leaking path, clobbering symlink target |

## Anti-rationalization table

| Agent Excuse Attempt | Hard Enforcement Rule |
|---|---|
| "It is only a tiny flag file." | Reject. Predictable state paths are symlink attack surfaces. |
| "JSON comments are rare." | Reject. Agent settings often use JSONC; tolerate comments before parse failure. |
| "Malformed hooks are user responsibility." | Reject. One malformed hook can poison the whole settings file. |
| "Missing hook scripts are harmless." | Reject. Orphaned hooks can crash every session start. |
| "Direct write is simpler." | Reject. Use temp+rename and re-read validation. |

## Output

| Field | Required |
|---|---:|
| Target path | Yes |
| Operation | Yes |
| Parse/validation status | Yes |
| Changed or removed entries | If changed |
| Symlink and size checks | If flag operation |
| Remaining risks | Yes |

## Safety rules

- Redact credentials, tokens, proxy credentials, cookies, and authorization headers before reporting settings content.
- Refuse symlinked flag targets; allow symlinked parent directories only when ownership or home-directory constraints are satisfied.
- Cap flag reads and validate against an explicit allowlist.
- Repair hook settings by dropping malformed managed entries, not by rewriting unrelated user settings.
- Use dry-run inspection before `--apply`.

## Token discipline

- Report setting shapes and counts, not entire config bodies.
- Summarize removed hook commands by basename and marker.
- Load full settings only when needed for repair.
- Keep state-hardening reports compact and redacted.

## Validation checklist

- [ ] Trigger matched this skill.
- [ ] Correct skill file was read before execution.
- [ ] Telemetry load was noted.
- [ ] State boundary and trust level were classified.
- [ ] Secret exposure was considered.
- [ ] Dry-run inspect ran before apply.
- [ ] Post-apply inspect/read ran.
- [ ] Removed entries and risks were reported.

## Failure handling

If parse fails, do not overwrite the file. If repair would remove unrelated user entries, stop and ask. If a flag path is symlinked, refuse the write/read and report the path class without printing target contents.

## References

Load files under `references/` only when the current task requires deeper static knowledge.

<!--
[SKILL_TELEMETRY: agent-state-hardener]
- invocation_count: 0
- context_token_weight: ~1500 tokens
- performance_yield: Expected high reduction in hook/config corruption and local-state attack risk
- common_failure_mode: Directly editing agent settings without JSONC parsing, validation, or atomic write
-->

