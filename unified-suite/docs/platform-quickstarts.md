# Platform Quickstarts

These quickstarts define the supported installation path for operators who cannot or do not want to run PowerShell.

## Node CLI

From the repository root:

```bash
npm run audit
npm run eval
```

Install selected profiles into a target repository:

```bash
node tools/portable-suite.mjs install --target /path/to/repo --profiles codex,cursor --apply
```

Omit `--apply` for a dry run. The installer copies only platform entrypoints, routing policy, manifest, and index files. It does not copy donor source, release zips, reports, tests, or benchmark folders.

## PowerShell Gate

From `unified-suite/`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-all-checks.ps1
```

The PowerShell gate remains the release-authoritative path because it regenerates platform packages, builds the zip, verifies checksums, and refreshes release reports.

## CI Contract

GitHub Actions runs both layers:

- PowerShell release gate on Ubuntu, macOS, and Windows.
- Node audit and routing eval on Ubuntu, macOS, and Windows.

Both layers must pass before a release can be treated as current.
