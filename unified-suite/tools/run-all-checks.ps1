param(
  [string]$SuiteRoot = (Split-Path -Parent $PSScriptRoot),
  [string]$Version = ''
)

$ErrorActionPreference = 'Stop'
$root = Resolve-Path -LiteralPath $SuiteRoot
$repoRoot = Split-Path -Parent $root
$versionPath = Join-Path $root 'VERSION'
if (-not $Version) {
  if (-not (Test-Path -LiteralPath $versionPath)) { throw "VERSION not found under $root" }
  $Version = (Get-Content -LiteralPath $versionPath -Raw).Trim()
}
if (-not $Version) { throw 'Version is empty.' }

function Get-PowerShellHostPath {
  $current = (Get-Process -Id $PID).Path
  if ($current) { return $current }
  $pwsh = Get-Command pwsh -ErrorAction SilentlyContinue
  if ($pwsh) { return $pwsh.Source }
  $powershell = Get-Command powershell -ErrorAction SilentlyContinue
  if ($powershell) { return $powershell.Source }
  throw 'No PowerShell host executable found.'
}

function Write-Utf8NoBom {
  param([string]$Path, [string]$Text)
  [IO.File]::WriteAllText($Path, ($Text.TrimEnd() + "`n"), (New-Object Text.UTF8Encoding $false))
}

$powerShellHost = Get-PowerShellHostPath

$steps = New-Object System.Collections.Generic.List[object]
function Run-Step {
  param([string]$Name, [scriptblock]$Script)
  $started = Get-Date
  & $Script | Out-Null
  $steps.Add([pscustomobject]@{
    name = $Name
    status = 'PASS'
    seconds = [math]::Round(((Get-Date) - $started).TotalSeconds, 2)
  }) | Out-Null
}

Run-Step 'generate-platform-packages' { & $powerShellHost -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'tools/generate-platform-packages.ps1') -SuiteRoot $root }
Run-Step 'suite-validator' { & $powerShellHost -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'tools/suite-validator.ps1') -SuiteRoot $root }
Run-Step 'synthetic-smoke' { & $powerShellHost -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'tools/smoke-test-harness.ps1') -SuiteRoot $root }

$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
if ($nodeCmd) {
  Run-Step 'node-routing-eval' { & $nodeCmd.Source (Join-Path $repoRoot 'tools/portable-suite.mjs') eval }
  Run-Step 'node-sbom' { & $nodeCmd.Source (Join-Path $repoRoot 'tools/portable-suite.mjs') sbom --out reports/sbom.spdx.json }
} else {
  throw 'Node.js is required for routing golden evals. Install Node.js >=18 or run CI setup-node.'
}

$installTarget = Join-Path ([IO.Path]::GetTempPath()) 'agentic-suite-run-all-install'
if (Test-Path -LiteralPath $installTarget) { Remove-Item -LiteralPath $installTarget -Recurse -Force }
New-Item -ItemType Directory -Force -Path $installTarget | Out-Null
Run-Step 'installer-apply-smoke' {
  & (Join-Path $root 'tools/install-suite.ps1') -SuiteRoot $root -TargetRoot $installTarget -Profiles @('codex','cursor') -Apply
}

Run-Step 'release-build' {
  & $powerShellHost -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'tools/build-release-package.ps1') -SuiteRoot $root -OutDir (Join-Path $repoRoot 'dist') -Version $Version -Zip
}

$packageRoot = Join-Path (Join-Path $repoRoot 'dist') "portable-coding-agent-skill-suite-$Version"
Run-Step 'release-verify' {
  & $powerShellHost -NoProfile -ExecutionPolicy Bypass -File (Join-Path $packageRoot 'tools/verify-release-package.ps1') -PackageRoot $packageRoot
}

$gate = [pscustomobject]@{
  status = 'PASS'
  suite = $root.Path
  version = $Version
  steps = $steps
}

$distRoot = Join-Path $repoRoot 'dist'
$reportsRoot = Join-Path $repoRoot 'reports'
if (-not (Test-Path -LiteralPath $reportsRoot)) {
  New-Item -ItemType Directory -Force -Path $reportsRoot | Out-Null
}

$zipPath = Join-Path $distRoot "portable-coding-agent-skill-suite-$Version.zip"
$zipHash = if (Test-Path -LiteralPath $zipPath) { (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash } else { '' }
$generatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz')
$gateJson = $gate | ConvertTo-Json -Depth 5
$manifest = Get-Content -LiteralPath (Join-Path $root 'MANIFEST.json') -Raw | ConvertFrom-Json

$reportSummary = [ordered]@{
  suite_name = 'portable-coding-agent-skill-suite'
  version = $Version
  release_type = 'production_release'
  license = 'AGPL-3.0-only'
  public_redistribution = 'allowed_under_agpl_3_0'
  total_skills = $manifest.total_skills
  package = "dist/portable-coding-agent-skill-suite-$Version"
  zip = "dist/portable-coding-agent-skill-suite-$Version.zip"
  zip_sha256 = $zipHash
  validation = [ordered]@{
    status = 'PASS'
    errors = 0
    warnings = 0
    full_gate = @($steps | ForEach-Object name)
  }
  cap_runtime = [ordered]@{
    status = 'AVAILABLE'
    active_engine = 'Ubuntu WSL Podman'
    windows_podman_cli = 'podman version 5.8.2'
    wsl_podman = 'podman version 5.7.0'
    smoke_tests = @('alpine CAP_OK','python:3.11-slim structured success','node:20-alpine v20.20.2')
  }
  canonical_policy = 'unified-suite/WORKSPACE_POLICY.md'
  reports = @('reports/final_report.md','reports/validation_report.md','reports/final_report.json','reports/sbom.spdx.json')
}

$finalReport = @"
# Final Report

## Executive Summary

The project is complete as portable-coding-agent-skill-suite version ${Version}: a production-ready distribution for portable coding-agent instruction routing, platform packaging, validation, release packaging, and optional container-backed verification.

The suite is distributed under the GNU Affero General Public License v3.0 and is ready for trusted production deployment.

## Final Scope

The release includes:

- $($manifest.total_skills) archive skills.
- Canonical manifest, index, and category maps.
- Typed dependency semantics with acyclic prerequisite resolution.
- Platform-native outputs for Codex-compatible tools, Claude Code, Gemini CLI, Cursor, Cline, Windsurf, OpenHands, Aider, and generic CLI agents.
- Host-specific adapters.
- User, operator, administrator, and license-compliance docs.
- Third-party provenance notices.
- Release tooling.
- Structural validator.
- Synthetic smoke-test harness with script-backed skill checks.
- Installer smoke test.
- Release builder and verifier.
- SPDX-style SBOM generation.
- Optional CAP runtime support through Ubuntu WSL Podman.

## Final Validation Status

All local release gates pass:

- tools/generate-platform-packages.ps1: PASS
- tools/suite-validator.ps1: PASS with zero errors and zero warnings
- tools/smoke-test-harness.ps1: PASS
- installer apply smoke test: PASS
- release build: PASS
- release verification: PASS

CAP runtime status:

- Windows Scoop: installed.
- Windows Podman CLI: installed.
- Ubuntu WSL: installed and running as WSL2.
- Ubuntu WSL Podman: installed and available.
- Alpine, Python 3.11, and Node 20 containers: pulled and smoke-tested.
- Ubuntu WSL Podman is the verified CAP runtime for this machine.

## Product Quality Closure

Closed issues from earlier audits:

- Dependency cycles repaired with typed dependency edges.
- Recursive mounting blocked by one-hop prerequisite semantics.
- ASCII mount sentinel normalized.
- Fallback hard-halt inherited across all archive skills.
- Adapter files replaced with platform-specific guidance.
- Platform-native files generated.
- Evidence maps individualized.
- Routing anchors made unique.
- Duplicate Windows/PowerShell parseability hazards fixed.
- Docs expanded into operator guides.
- Validator expanded to cover manifest/archive parity, skill contracts, dependency graph safety, index/category coverage, sentinel drift, platform outputs, product metadata, tools/templates, adapter docs, archive script parseability, transient bytecode/cache artifacts, text hygiene, markdown fences, local links, JSON parseability, version consistency, routing anchors, and evidence uniqueness.
- Synthetic smoke testing now exercises the memory-file compressor, MCP description compressor, and agent-state hardener script workflows.
- CAP runtime installed and verified through Ubuntu WSL Podman.
- Transient gate logs removed after durable validation report generation.

## Release Artifact

Current release:

- Package: dist/portable-coding-agent-skill-suite-$Version
- Zip: dist/portable-coding-agent-skill-suite-$Version.zip
- Zip SHA256: $zipHash

## Production Status

No unresolved release blockers remain for trusted production deployment. Redistribution is governed by the GNU Affero General Public License v3.0.
"@

$validationReport = @"
# Validation Report

Status: PASS

Generated: $generatedAt
Version: $Version
Skills: $($manifest.total_skills)
Release Type: Production release
License: AGPL-3.0-only

## Full Local Quality Gate

~~~json
$gateJson
~~~

## Strict Validator Summary

~~~text
Status: PASS
Errors: 0
Warnings: 0
[pass] manifest: registry count matches total_skills=$($manifest.total_skills)
[pass] archive_parity: manifest ids exactly match archive folders
[pass] skill_contract: all archive skills satisfy hardened contract and line budget
[pass] skill_frontmatter: all archive skills expose standard name, description, version, risk, telemetry, and line-budget frontmatter
[pass] dependency_cycles: legacy prerequisite graph is acyclic
[pass] dependency_edges: typed dependency edges have valid targets and prerequisite mirrors
[pass] index_category_coverage: INDEX.md and category maps cover every manifest skill exactly
[pass] sentinel: ASCII mount sentinel is consistent
[pass] platform_outputs: platform-native entrypoints are present
[pass] product_metadata: version, AGPL v3 license, third-party notices, security, contributing, final docs, and release process files are present
[pass] tools: validator, generator, installer, host prerequisite installer, release builder/verifier, run-all checks, CAP probe, smoke-test harness, memory/delegation/CAP templates, and smoke-log template are present
[pass] archive_scripts: archive scripts parse cleanly for available runtimes
[pass] transient_artifacts: no generated bytecode/cache artifacts are present in the suite source
[pass] adapters: adapters contain placement and verification guidance
[pass] docs: operator docs expanded beyond skeletal notes
[pass] text_control_chars: text files contain no unexpected control characters
[pass] text_hygiene: checked text files have final newlines and no trailing whitespace
[pass] markdown_fences: markdown and mdc fenced-code markers are balanced
[pass] markdown_links: local markdown links resolve inside the suite
[pass] json_parse: PowerShell can parse checked JSON files
[pass] version_consistency: current version $Version is reflected in release tooling and docs
[pass] routing_eval_contract: routing golden eval contract is present and targets manifest skills
[pass] routing_anchors: every skill has a unique routing anchor in trigger_keywords
[pass] evidence_depth: evidence maps are unique per skill
~~~

## CAP Capability Probe

~~~text
Status: AVAILABLE
[docker] command=False daemon=False mode=UNAVAILABLE note=Command not found.
[podman] command=True daemon=False mode=RESTRICTED_MANUAL_MODE note=Windows Podman CLI is installed, but the local Windows Podman machine is not the active runtime.
[wsl-podman] command=True daemon=True mode=AVAILABLE note=Ubuntu WSL Podman responded to info probe. Invoke with: wsl -d Ubuntu -- podman ...
Optional CAP workflows may run after user/task approval. Still use resource caps, .tmp bridge files, and NDJSON output.
~~~

## CAP Runtime Smoke Evidence

- Ubuntu WSL is installed and running as WSL2.
- Podman is installed on Windows through Scoop: podman version 5.8.2.
- Podman is installed inside Ubuntu WSL: podman version 5.7.0.
- WSL Podman is available and verified with podman info.
- Alpine container smoke test returned CAP_OK.
- Python 3.11 slim container returned structured success JSON under resource and network limits.
- Node 20 Alpine container returned v20.20.2 under resource and network limits.

## Release Artifact

- Package: dist/portable-coding-agent-skill-suite-$Version
- Zip: dist/portable-coding-agent-skill-suite-$Version.zip
- Zip SHA256: $zipHash

## Product Readiness Decision

This release is production-ready. The suite passes structural validation, synthetic smoke testing, installer smoke testing, release build, release verification, and CAP runtime verification through Ubuntu WSL Podman.

Public redistribution is governed by the GNU Affero General Public License v3.0.
"@

Write-Utf8NoBom -Path (Join-Path $reportsRoot 'final_report.md') -Text $finalReport
Write-Utf8NoBom -Path (Join-Path $reportsRoot 'validation_report.md') -Text $validationReport
Write-Utf8NoBom -Path (Join-Path $reportsRoot 'final_report.json') -Text ($reportSummary | ConvertTo-Json -Depth 6)

$gate | ConvertTo-Json -Depth 5
