# Release Process

## Release Type

The release version is read from `VERSION`. Current version: `1.2.0`.

## Pre-Release Gate

1. Confirm `VERSION` is correct.
2. Confirm `LICENSE.md` matches the intended distribution scope.
3. Run `tools/generate-platform-packages.ps1`.
4. Run `tools/suite-validator.ps1`.
5. Run `tools/smoke-test-harness.ps1`.
6. Run `tools/capability-probe.ps1`.
7. Run target-host smoke tests when installing into a real repository.

## Full Local Gate

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-all-checks.ps1
```

This command reads `VERSION`, regenerates platform files, validates the suite, runs a synthetic smoke test, applies the installer to a disposable target, builds the release package, and verifies the packaged checksums.

CI runs the same gate on Ubuntu, macOS, and Windows. Release evidence should come from the CI run for the tagged release.

## Version Bump

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/bump-version.ps1 -Version 1.2.1
```

The bump tool updates `VERSION` and the release docs that intentionally carry the current version string.

## Build

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-release-package.ps1 -Zip
```

The builder stages the release under `dist/`, writes `RELEASE_EVIDENCE.json`, and creates a zip plus `.sha256` sidecar when `-Zip` is supplied.

## Verify

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-release-package.ps1 -PackageRoot ..\dist\portable-coding-agent-skill-suite-1.2.0
```

Verification checks file presence, byte sizes, SHA256 hashes, and packaged validator status.

## Production Criteria

- Local validator passes with zero errors and zero warnings.
- Synthetic smoke test passes.
- Installer smoke test passes.
- Release package verification passes.
- CAP mode is known and documented.
- Target host smoke tests pass for the intended coding-agent platform.
- AGPL v3 license, redistribution scope, and third-party notices are explicit.

## Post-Release Evidence

Record the final package path, zip path, SHA256 hash, validator summary, CAP probe output, and target-host smoke-test notes in `reports/validation_report.md`.

For public releases, attach the CI-produced zip, `.sha256`, reports, and `RELEASE_EVIDENCE.json` to the tagged release instead of relying on a developer workstation.

