# Administrator Guide

## Repository Ownership

Treat `unified-suite/` as the canonical source. Treat `dist/` as generated release output and `reports/` as generated release evidence.

Canonical files:

- `MANIFEST.json`
- `archives/`
- `WORKSPACE_POLICY.md`
- `tools/generate-platform-packages.ps1`
- `tools/run-all-checks.ps1`
- `tools/suite-validator.ps1`

## Release Administration

1. Update `VERSION`.
2. Update `CHANGELOG.md`.
3. Make source changes.
4. Run `tools/run-all-checks.ps1`.
5. Verify the new zip hash in `reports/validation_report.md` and the `.zip.sha256` sidecar.
6. Archive or distribute the generated package under `dist/`.

## Policy Changes

Any change to routing, dependency semantics, inherited rules, or CAP behavior must be reflected in the canonical policy file and any affected generated platform entrypoints. Run the platform generator before validation.

## Access Control

Do not store secrets, credentials, private keys, proxy credentials, cookies, or authorization headers in suite files, reports, scratchpads, CAP outputs, or generated platform files.

## Audit Checklist

- Validator passes with zero errors and zero warnings.
- Release verifier passes for the staged package.
- Final reports match the current zip hash.
- License file is AGPL v3.
- Third-party notices are present when upstream material influenced shipped code or docs.
- Documentation is present for user, operator, administrator, release, installation, CAP, routing, safety, telemetry, and license compliance.
