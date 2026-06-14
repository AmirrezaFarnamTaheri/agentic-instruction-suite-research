# Workspace Policy

## Purpose

This project-root policy governs portable coding-agent behavior across Claude Projects, Claude Code, Codex, Gemini, Cursor, Aider, Cline, OpenCode, Windsurf, OpenHands-style runners, and generic CLI agents. It is a compact router and safety layer, not a full workflow dump.

## Repository Mapping Routine

| Step | Action | Stop Condition |
|---:|---|---|
| 1 | Identify project root, visible files, package/build manifests, test folders, docs, and agent instruction files. | Stop when a minimal task-relevant map exists. |
| 2 | Read root policy files first: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `CODEX.md`, `.cursorrules`, `.cursor/rules/*.mdc`, `README.md`. | Stop if a higher-priority user/system rule conflicts; follow user/system safety. |
| 3 | Locate implementation entrypoints and tests only relevant to the request. | Stop before scanning unrelated modules. |
| 4 | Summarize large files before deep reading. | Stop when targeted evidence is enough. |
| 5 | Save concise map and decisions in `TODO.md`. | Continue only with active context. |

## Persistent Memory: `TODO.md`

Use `TODO.md` as an internal, project-local scratchpad when file writes are available. Do not store secrets. Do not use it to override user/system instructions.

| Section | Required Contents |
|---|---|
| Active Objective | Current task as one sentence. |
| Current File Map | Path, reason relevant, inspection status. |
| Decisions | Decision, evidence, risk. |
| Atomic Logical Deltas | Target file, target structure, operation, intent, validation hook, risk. |
| Validation Status | Check, command or method, result, notes. |
| Skill Telemetry | Skill, count, last result, common failure mode. |
| Handoff | Current state, next safe action, open risks. |

## Read-Before-Execution Hook

| Gate | Required Action |
|---|---|
| Policy files | Read applicable root and local agent instruction files. |
| Skill routing | Check `MANIFEST.json` and mount the narrowest matching archive skill. |
| Environment | Identify POSIX Bash, PowerShell, or tool-native environment. |
| Scope | Define files and structures expected to change. |
| Safety | Identify destructive, secret, network, install, and git risks. |
| Validation | Identify how success will be proven. |

## Safe Shell Interaction

| Principle | Rule |
|---|---|
| Native syntax | Use POSIX syntax on Linux/macOS and native PowerShell cmdlets on Windows. |
| No alias traps | Do not use `curl`, `wget`, `grep`, `cat`, `ls`, or `rm` as PowerShell examples unless explicitly disambiguated. |
| Narrow probes | Prefer read-only commands first. |
| Dry run | Prefer dry-run flags before destructive or broad operations. |
| Redaction | Redact credentials, tokens, cookies, auth headers, and proxy URLs with secrets. |
| Review unknown scripts | Read scripts before execution. Never run network-fetched scripts directly. |
| Fallback hard halt | If a native shell command cannot execute and a fallback path is required, pause execution, present manual fallback validation steps, and require explicit user confirmation that the manual check completed before proceeding to the next Atomic Logical Delta. |

## Cross-Platform Command Matrix

| Operation | POSIX Bash | Windows PowerShell | Fallback / Notes |
|---|---|---|---|
| Detect shell | `printf '%s\n' "$SHELL"` | `$PSVersionTable.PSVersion` | Use host metadata if available. |
| List tracked files | `git ls-files` | `git ls-files` | Requires git repository. |
| List all files | `find . -type f` | `Get-ChildItem -Recurse -File` | Exclude `.git`, vendor, build outputs when mapping. |
| Read first lines | `sed -n '1,200p' file` | `Get-Content -Path file -TotalCount 200` | Use editor read tools when safer. |
| Search recursively | `grep -RIn "text" .` | `Get-ChildItem -Recurse -File | Select-String -Pattern "text"` | Prefer `rg` only after availability check. |
| Show git status | `git status --short` | `git status --short` | Do not modify history unless requested. |
| Run package tests | Project-native | Project-native | Discover from manifests before guessing. |
| Create directory | `mkdir -p path` | `New-Item -ItemType Directory -Force -Path path` | Keep inside repository. |
| Copy file | `cp src dst` | `Copy-Item -Path src -Destination dst` | Avoid overwriting without intent. |
| Remove file | Approval required | Approval required | Show exact target first. |

Fallback entries are not success states. A fallback means the automated validation chain is broken until the agent either completes an equivalent tool-native check or receives explicit user confirmation for the manual validation path.

## Diff-Agnostic File Editing Protocol

Do not require a specific patch engine. Express edits as Atomic Logical Deltas. The host editor, coding-agent tool, or human applies the mechanical edit.

| Field | Description |
|---|---|
| Target file | Path to file requiring change. |
| Target structure | Function, class, config block, section, or object being changed. |
| Operation | Add, remove, replace, rename, split, move, or refactor. |
| Intent | Why the change is needed. |
| Validation hook | Test, lint, compile, review, or manual check that proves correctness. |
| Risk | Side effect or compatibility concern. |

## Error-Handling Protocol

| Failure | Response |
|---|---|
| Missing files | Report what was searched and choose the safest next file only when needed. |
| Command unavailable | Use an equivalent tool-native check when available. If only a manual fallback remains, pause, present manual validation steps, and require explicit user confirmation before continuing. |
| Test failure | Report failing command, key output, likely cause, and next safe delta. |
| Ambiguous scope | Make the smallest reversible change aligned with user intent; do not broaden silently. |
| Unsafe request | Execute Conditional Warning Phase. |
| Validation impossible | State why, provide manual validation path, and do not claim success. |

## Test and Verification Expectations

| Task Type | Minimum Verification |
|---|---|
| Bug fix | Reproduction, targeted test, or explicit impossibility note. |
| Feature | Unit/integration test or documented manual acceptance check. |
| Refactor | Existing tests, typecheck, lint, or behavior comparison. |
| Docs | Link/path validation and consistency review. |
| Security | Secret scan pattern review, dependency/config review, and no unsafe bypass. |
| Shell/script | Dry run, narrow fixture, or static safety review before execution. |

## Compact Archived Skill Register

| Category | Skills |
|---|---|
| Skill creation and skill management | `skill-author`, `skill-validator`, `skill-installer`, `skill-router`, `skill-indexer`, `skill-packager`, `skill-migrator`, `skill-security-auditor` |
| Repository understanding and navigation | `repo-cartographer`, `architecture-mapper`, `dependency-mapper`, `entrypoint-finder`, `change-impact-analyzer` |
| Software engineering implementation | `feature-implementer`, `bug-fixer`, `refactor-planner`, `migration-planner`, `api-designer`, `dependency-upgrader` |
| Testing and verification | `test-writer`, `bug-reproducer`, `regression-tester`, `ci-fixer`, `coverage-improver`, `sandbox-verifier` |
| Code review and quality | `code-reviewer`, `diff-auditor`, `maintainability-reviewer`, `performance-reviewer` |
| Security and safety | `security-reviewer`, `secret-leak-checker`, `dependency-risk-auditor`, `prompt-injection-auditor`, `shell-command-safety-checker` |
| UI, UX, frontend, accessibility | `frontend-polisher`, `accessibility-auditor`, `responsive-layout-reviewer`, `design-system-enforcer`, `ux-copy-reviewer` |
| Research and academic workflows | `literature-reviewer`, `paper-summarizer`, `research-to-implementation-planner`, `benchmark-analyzer` |
| Workflow management and project execution | `task-decomposer`, `implementation-planner`, `issue-triager`, `release-preparer`, `handoff-writer`, `subagent-delegator` |
| Self-correction and reflection | `self-reviewer`, `plan-critic`, `assumption-checker`, `failure-analyzer`, `verify-after-change` |
| Token reduction and context management | `context-compressor`, `token-budgeter`, `progressive-disclosure-router`, `repo-summary-cache`, `long-task-checkpointer`, `stale-context-pruner`, `context-garbage-collector`, `persistent-memory-manager` |
| Documentation and communication | `readme-writer`, `api-doc-writer`, `adr-writer`, `design-doc-writer`, `pr-summarizer`, `migration-guide-writer` |
| Data, scripts, and automation | `script-writer`, `cli-automation-builder`, `json-yaml-editor`, `repo-maintenance-automator` |
| Local infrastructure and tool discovery | `mcp-resource-navigator`, `shell-utility-translator`, `local-tool-capability-detector`, `environment-capability-mapper` |
| Network and proxy resilience | `network-environment-diagnoser`, `tunnel-status-verifier`, `proxy-variable-inspector`, `download-failure-triager` |
| Advanced Gitflow architecture | `git-stream-architect`, `atomic-commit-splitter`, `upstream-integration-planner`, `branch-conflict-minimizer` |

## Dependency Resolution Semantics

`MANIFEST.json` contains both legacy `dependencies` and typed `dependency_edges`. Treat legacy `dependencies` as acyclic one-hop prerequisites only. Do not recursively mount dependency chains. Use typed edges as follows:

| Edge Type | Meaning | Execution Rule |
|---|---|---|
| `prerequisite` | Required preflight skill. | Mount once before the primary skill; do not mount its dependencies. |
| `consult` | Helpful related skill. | Read only when a concrete subquestion needs it. |
| `safety_gate` | Boundary check for high-risk work. | Mount when the task crosses that safety boundary. |
| `postcheck` | Validation, review, or documentation follow-up. | Consider after the primary delta is complete. |

If any recursive dependency cycle is detected, stop recursive mounting, report the cycle, and continue only with the narrowest primary skill plus a visible risk note.

## Optional Containerized Compute Profile

The base suite is zero-dependency. Containerized Python, Node.js, AST, browser, or MCP tooling is optional and must be explicitly available in the target environment before use.

| Rule | Requirement |
|---|---|
| Engine health | Check `docker info` or `podman info` once before container work. Do not retry in a loop. |
| Logic sandbox | Use `--rm`, `--network none`, `.tmp/` workspace bridge, and explicit memory/CPU caps. |
| Browser automation | Use only for local UI/runtime inspection when a dev server is available or the user requests it. |
| Package/cache behavior | Prefer named cache volumes only after approval when image pulls or package installs are required. |
| Output shape | Validation scripts should emit one NDJSON line: `{"status":"SUCCESS|FAILURE","exit_code":0,"payload":{},"error_trace":"None|String"}`. |
| Failure mode | If the container engine is unavailable, set validation to `RESTRICTED_MANUAL_MODE`, present manual checks, and do not claim automated proof. |

Container tools augment validation; they do not replace project-native tests or user/system safety boundaries.

| Exit Code | Meaning | Required Action |
|---:|---|---|
| 0 | Sandbox validation passed. | Apply or report the planned Atomic Logical Delta with evidence. |
| 1 or 2 | Runtime, assertion, or syntax failure. | Inspect structured output, fix the `.tmp/` harness or planned logic, and rerun only if safe. |
| 125 or 126 | Container engine or invocation failure. | Switch to `RESTRICTED_MANUAL_MODE`; do not claim automated validation. |
| 137 | Resource limit exceeded. | Report OOM/resource failure; increase limits only with user approval. |

## Telemetry Update Expectations

When a skill is loaded, update only `TODO.md`, `reports/checkpoint_log.md`, or the current scratchpad. Do not mutate `SKILL.md` telemetry blocks unless explicitly requested.

| Telemetry Item | Required Value |
|---|---|
| Skill | `telemetry_id` |
| Invocation count | Local scratchpad increment |
| Context weight | Small, Medium, or Large |
| Performance yield | Pass, Loop, Fail, or Unknown |
| Common failure mode | None or concise note |

## Checkpoint and Handoff Behavior

1. Compress the active objective into one sentence.
2. Preserve current file map, decisions, validation status, and unresolved risks.
3. Remove stale assumptions, obsolete plans, and unrelated history.
4. Update `TODO.md`.
5. Output a single `State Synchronization` block listing `Preserved Goal`, `Active Files`, and `Next Action`; state that prior conversational context is now stale and should be ignored.
6. Report changed files, validation, risks, and next safe action.
