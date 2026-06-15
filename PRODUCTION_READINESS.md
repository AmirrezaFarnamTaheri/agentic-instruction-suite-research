# Production Readiness

## Status

Portable Coding-Agent Skill Suite `1.2.0` is finalized as a production release candidate for repository-hosted distribution.

The repository now has:

- Canonical product source under `unified-suite/`.
- Upstream provenance under `vendor/caveman/`.
- Generated release artifacts under `dist/`.
- Generated release evidence under `reports/`.
- Repository governance under `.github/`, `docs/`, and root policy files.
- Cross-platform Node audit, eval, install, and SBOM commands.
- PowerShell release packaging and verification.
- Matrix CI, release, Scorecard, Dependabot, and CAP container smoke workflow definitions.

## Release Evidence

The authoritative local release gate is:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File unified-suite\tools\run-all-checks.ps1 -SuiteRoot unified-suite
```

The gate validates structure, platform package generation, archive contracts, routing evals, installer behavior, release package build, release package verification, and SBOM generation.

The whole-workspace audit is:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\workspace-audit.ps1
```

The portable Node checks are:

```bash
npm run audit
npm run eval
npm run sbom
```

## Production Boundary

Only `unified-suite/` is canonical product source. Donor code under `vendor/caveman/` is provenance and reference material, not packaged product source. Generated archives and checksum sidecars are release outputs and are excluded from source control except for the current generated evidence retained under `reports/`.

## Distribution

The release package is produced under `dist/portable-coding-agent-skill-suite-1.2.0/` with a matching `.zip` and `.zip.sha256` sidecar.

GitHub release publication is defined in `.github/workflows/release.yml`. Hosted CI is expected to produce independent release evidence after the repository is pushed to a remote.

## License

The suite is distributed under GNU AGPL v3. The license decision is documented in `docs/LICENSE_DECISION.md`, and third-party attribution is preserved in `unified-suite/THIRD_PARTY_NOTICES.md`.

## Current Local Limitation

Container runtime validation is defined as a CI build target in `container/cap-smoke.Dockerfile`. Local container verification depends on an active Docker or Podman daemon on the operator machine.
