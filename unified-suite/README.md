# Portable Coding-Agent Skill Suite

Production-ready release for portable coding-agent instruction routing, validation, platform packaging, and optional container-backed verification.

This suite keeps the core runtime zero-dependency: agents load compact root instructions first, route through `MANIFEST.json`, and mount only the narrow `archives/<skill>/SKILL.md` workflow needed for the task. Optional Compute-Augmented Prompting (CAP) workflows run through Docker, Windows Podman, or Ubuntu WSL Podman when a container engine is available.

## Release Status

| Item | Status |
|---|---|
| Version | `1.2.0` |
| Skills | 87 archive workflows |
| Local validator | PASS |
| Synthetic smoke test | PASS |
| Installer smoke test | PASS |
| Release package verification | PASS |
| CAP runtime | Optional Docker or Podman runtime; CI smoke target defined |
| Public redistribution | Allowed under the GNU Affero General Public License v3.0 |

## What Is Included

- `GLOBAL_CONTROLLER.md`: compact global guardrail and dynamic mount sentinel.
- `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `CODEX.md`, `CONVENTIONS.md`: host-facing entrypoints.
- `WORKSPACE_POLICY.md`: repository policy, command matrix, dependency semantics, telemetry, CAP rules, and validation expectations.
- `MANIFEST.json`: canonical registry with routing anchors and typed dependency edges.
- `archives/<skill>/SKILL.md`: 87 on-demand workflows with evidence maps and validation notes.
- `.cursor/`, `.clinerules/`, `.windsurf/`, `.openhands/`: generated platform packages.
- `adapters/`: host-specific placement and smoke-test guides.
- `tools/`: generator, validator, installer, host prerequisite installer, smoke harness, release builder, release verifier, and CAP probe.
- `templates/`: scratchpad, persistent memory, subtask, smoke-test, and CAP output schemas.
- `docs/`: user, operator, installation, release, compatibility, routing, safety, telemetry, token, CAP, authoring, and license-compliance guides.
- `THIRD_PARTY_NOTICES.md`: upstream attribution for reviewed donor material.

## Quick Verification

Run from the suite root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-all-checks.ps1
```

Expected result:

```text
status: PASS
```

For a direct structural check:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/suite-validator.ps1
```

## Install Into A Target Repository

Dry run first:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/install-suite.ps1 -TargetRoot C:\path\to\repo -Profiles codex,cursor
```

Apply after reviewing the planned copies:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/install-suite.ps1 -TargetRoot C:\path\to\repo -Profiles codex,cursor -Apply
```

Common profiles:

| Host | Profile / Files |
|---|---|
| Codex-compatible tools | `codex`, `AGENTS.md`, `CODEX.md` |
| Claude Code | `claude`, `CLAUDE.md` |
| Gemini CLI | `gemini`, `GEMINI.md` |
| Cursor | `cursor`, `.cursor/rules/*.mdc` |
| Cline | `cline`, `.clinerules/*.md` |
| Windsurf | `windsurf`, `.windsurf/rules/*.md` |
| OpenHands | `openhands`, `.openhands/repo.md` |
| Aider / generic CLI | `CONVENTIONS.md`, `WORKSPACE_POLICY.md` |

## Optional CAP Runtime

Check runtime availability:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/capability-probe.ps1
```

Example CAP invocation when Ubuntu WSL Podman is the selected runtime:

```powershell
wsl -d Ubuntu -- podman run --rm docker.io/library/alpine:latest echo CAP_OK
```

Use CAP only with the documented boundaries:

- `--rm` for short-lived containers.
- `--network none` for logic sandboxes.
- Explicit caps such as `--memory 512m --cpus 0.5`.
- `.tmp/` as the only generated-script bridge.
- NDJSON output for sandbox validation.

## Build A Release

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-release-package.ps1 -Version 1.2.0 -Zip
```

Verify:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-release-package.ps1 -PackageRoot ..\dist\portable-coding-agent-skill-suite-1.2.0
```

The release builder writes `RELEASE_EVIDENCE.json` with SHA256 checksums for every packaged file.

## Operating Rules

- Treat `MANIFEST.json`, `archives/`, `WORKSPACE_POLICY.md`, and generator scripts as canonical.
- Regenerate platform files after manifest or shared-contract changes.
- Do not hand-edit generated platform packages unless the change is immediately folded back into the generator.
- Do not claim validation unless the relevant command or host smoke test actually ran.
- Do not store secrets in `TODO.md`, `KNOWLEDGE_GRAPH.md`, `MEMORY.json`, reports, logs, or CAP outputs.
- Preserve the GNU Affero General Public License v3.0 text in redistributed copies.
- For modified network-accessible deployments, provide corresponding source under AGPL v3 terms.

## Final Gate

The current release is production-ready for trusted deployment when:

1. `tools/run-all-checks.ps1` passes.
2. `tools/capability-probe.ps1` reports the expected CAP mode for the target environment when CAP workflows are required.
3. The target agent host passes its adapter smoke test.
4. The package hash matches the value recorded in `reports/validation_report.md` or the `.zip.sha256` sidecar.

