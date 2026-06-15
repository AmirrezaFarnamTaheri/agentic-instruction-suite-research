---
name: memory-file-compressor
description: Safely compresses natural-language memory, instruction, TODO, handoff, and project-note files while preserving headings, code blocks, inline code, URLs, paths, frontmatter, commands, and sensitive-file boundaries. Use when asked to shrink persistent context, reduce token load in markdown/text memory files, rewrite verbose agent instructions compactly, or validate that a compressed memory file did not lose protected technical content.
category: token-context-management
version: 1.0.0
source_inspirations:
  - vendor/caveman:skills/caveman-compress/SKILL.md
  - vendor/caveman:skills/caveman-compress/scripts/compress.py
  - vendor/caveman:skills/caveman-compress/scripts/validate.py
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
telemetry_id: memory-file-compressor
allowed-tools:
  - read_file
  - write_file
  - run_command
---

# Memory File Compressor

## When to use this skill

Use this skill when the request matches: memory file, compress instructions, shrink markdown, reduce token load, persistent context, TODO, handoff, CLAUDE.md, AGENTS.md, GEMINI.md, CODEX.md, project notes, memory-file-compressor.

Do not use this skill when the target is source code, structured config, secrets, logs containing credentials, legal records, or data where exact prose is the artifact. Typed dependency edges: prerequisites = secret-leak-checker; consult = context-compressor; safety gates = none; postchecks = verify-after-change.

## Inherited suite rules

- Fallback entries are hard halt conditions, not implicit passes. If a native shell command cannot execute and no equivalent tool-native check is available, pause, present manual fallback validation steps, and require explicit user confirmation before proceeding.
- Dependency mounting is non-recursive. Mount only one-hop `prerequisite` edges automatically; treat `consult`, `safety_gate`, and `postcheck` edges as conditional references.
- Do not claim tests, builds, scans, compatibility, or command success without direct evidence.
- During context pruning, output a `State Synchronization` block with `Preserved Goal`, `Active Files`, and `Next Action`.

## Inputs

| Input | Required | Notes |
|---|---:|---|
| Target file path | Yes | Must be a natural-language text file, not code or config. |
| Compression objective | Yes | Define whether to preserve tone, shorten for token budget, or keep human readability. |
| Workspace root | Conditional | Needed to place backups under `.tmp/memory-file-compressor/backups` when available. |
| Candidate compressed file | Conditional | Required for deterministic validation before applying changes. |

## Evidence-backed operating model

| Source | File | Pattern extracted |
|---|---|---|
| vendor/caveman | `skills/caveman-compress/SKILL.md` | Compress prose only; preserve code blocks, inline code, URLs, paths, commands, headings, list structure, and frontmatter. |
| vendor/caveman | `skills/caveman-compress/scripts/compress.py` | Refuse sensitive filenames, verify backups before overwrite, reject empty or identical compression, and keep backups away from auto-loaded instruction folders. |
| vendor/caveman | `skills/caveman-compress/scripts/validate.py` | Validate protected regions with deterministic extractors before accepting compressed output. |

## Workflow

| Step | Action | Stop Condition |
|---:|---|---|
| 1 | Read this skill before execution and log telemetry load in `TODO.md` or scratchpad. | Stop if this skill was routed incorrectly. |
| 2 | Run `python archives/memory-file-compressor/scripts/memory_file_guard.py inspect <target>` from the suite root or adapt the path to this skill folder. | Stop if output says `compressible=false` or `sensitive=true`. |
| 3 | Read the target and create a compressed candidate in a temporary file. Compress natural language only; copy protected technical regions byte-for-byte. | Stop if exact content matters more than token savings. |
| 4 | Validate with `python archives/memory-file-compressor/scripts/memory_file_guard.py validate <target> <candidate>`. | Stop on any error; fix candidate only where validation reports loss. |
| 5 | Apply with `python archives/memory-file-compressor/scripts/memory_file_guard.py apply <target> <candidate>`. | Stop if backup exists, backup verification fails, or atomic replace fails. |
| 6 | Validate again against the created backup and modified target. | Stop if validation no longer passes. |
| 7 | Report changed file, backup path, token/size delta if measured, validation evidence, and any warnings. | Stop without claiming compression safety if validator did not run. |

## Cross-platform command matrix

| Operation | POSIX Bash | Windows PowerShell | Fallback / Notes |
|---|---|---|---|
| Inspect target | `python archives/memory-file-compressor/scripts/memory_file_guard.py inspect "$FILE"` | `python archives\memory-file-compressor\scripts\memory_file_guard.py inspect $File` | Use `py -3` if `python` is unavailable on Windows. |
| Validate candidate | `python .../memory_file_guard.py validate "$FILE" "$CANDIDATE"` | `python ...\memory_file_guard.py validate $File $Candidate` | Validation emits JSON and exits nonzero on errors. |
| Apply candidate | `python .../memory_file_guard.py apply "$FILE" "$CANDIDATE"` | `python ...\memory_file_guard.py apply $File $Candidate` | Writes backup before atomic replacement. |
| Compare sizes | `wc -c "$FILE"` | `(Get-Item -LiteralPath $File).Length` | Token counts are optional; byte delta is acceptable. |

## Atomic Logical Deltas

| Target file | Target structure | Operation | Intent | Validation hook | Risk |
|---|---|---|---|---|---|
| Natural-language memory file | Prose outside protected regions | Replace with compressed candidate | Reduce recurring context tokens without technical loss | `memory_file_guard.py validate` | Loss of protected content, secret exposure, backup collision |

## Anti-rationalization table

| Agent Excuse Attempt | Hard Enforcement Rule |
|---|---|
| "It is only markdown, so compression is safe." | Reject. Run `inspect` and secret checks first. |
| "I can restore from memory if validation fails." | Reject. Require verified backup before overwrite. |
| "Code blocks look unchanged by inspection." | Reject. Run deterministic validation. |
| "The file name probably is not sensitive." | Halt on sensitive-name match unless user renames or explicitly supplies a sanitized copy. |
| "Warnings do not matter." | Report warnings; user decides whether path or bullet drift is acceptable. |

## Output

| Field | Required |
|---|---:|
| Target path | Yes |
| Backup path | If changed |
| Compression size delta | If measured |
| Validator command and status | Yes |
| Errors or warnings | Yes |
| Preserved protected regions | Yes |
| Remaining risks | Yes |

## Safety rules

- Never compress files whose names or parent directories suggest secrets, keys, credentials, tokens, SSH, cloud, kube, docker, or password material.
- Never send file contents to an external model unless the user has authorized that data boundary for the target file.
- Never modify code, config, lockfiles, environment files, certificates, private keys, generated reports, or release artifacts with this skill.
- Preserve YAML frontmatter, headings, fenced code blocks, inline code, URLs, paths, commands, numeric values, and identifiers.
- Prefer `.tmp/memory-file-compressor/backups` under the workspace; if a backup must be outside the workspace, tell the user.

## Token discipline

- Inspect and summarize before reading large files fully.
- Compress only durable recurring context, not one-off chat history.
- Keep one good example instead of many redundant examples.
- Remove filler, hedging, pleasantries, and repeated explanations.
- Preserve exact terms that future agents need for routing, commands, APIs, tests, or file names.

## Validation checklist

- [ ] Trigger matched this skill.
- [ ] Correct skill file was read before execution.
- [ ] Telemetry load was noted.
- [ ] `inspect` passed `compressible=true` and `sensitive=false`.
- [ ] Candidate was created outside the target file.
- [ ] `validate` passed before apply.
- [ ] Backup path was created and verified.
- [ ] `validate` passed after apply.
- [ ] Warnings were reported.

## Failure handling

If validation fails, keep the original untouched, report the exact JSON errors, patch only the failing protected region in the candidate, and rerun validation. If apply fails after backup creation, restore from backup and report both paths. Do not retry by recompressing the whole file unless the user approves.

## References

Load files under `references/` only when the current task requires deeper static knowledge.

<!--
[SKILL_TELEMETRY: memory-file-compressor]
- invocation_count: 0
- context_token_weight: ~1500 tokens
- performance_yield: Expected high recurring-token reduction on durable memory files
- common_failure_mode: Compressing code/config or skipping deterministic validation
-->

