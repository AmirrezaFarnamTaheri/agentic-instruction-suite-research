# Agentic Instruction Suite Research

This workspace contains the production source, provenance source, release artifacts, and validation reports for the Portable Coding-Agent Skill Suite.

## Production Boundary

| Path | Role |
|---|---|
| `unified-suite/` | Canonical production source for the Portable Coding-Agent Skill Suite. |
| `dist/` | Generated release packages. Regenerate this directory through `unified-suite/tools/run-all-checks.ps1`. |
| `reports/` | Generated release and validation reports. |
| `vendor/caveman/` | Upstream provenance source used for reviewed capability porting. It is not part of the generated production package. |
| `docs/` | Repository-level governance and architecture notes. |

## License

The Portable Coding-Agent Skill Suite is distributed under the GNU Affero General Public License v3.0. See `LICENSE.md` and `unified-suite/LICENSE.md`.

Third-party provenance notices are recorded in `unified-suite/THIRD_PARTY_NOTICES.md`.

External benchmark decisions and source references are recorded in `docs/EXTERNAL_BENCHMARK.md`.

Production quality controls and report gap closure are recorded in `docs/PRODUCTION_QUALITY_MATRIX.md`.

## Release Gate

Run the full production gate from the workspace root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File unified-suite\tools\run-all-checks.ps1 -SuiteRoot unified-suite
```

The gate reads `unified-suite/VERSION`, regenerates platform packages, validates source structure, runs synthetic smoke tests, validates installer behavior, builds the release package, verifies packaged checksums, and refreshes `reports/`.

GitHub Actions runs the same gate on Ubuntu, macOS, and Windows. Treat CI-generated artifacts as release evidence; local reports are useful for development but are not independent certification.

Run the whole-workspace production audit after the release gate:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\workspace-audit.ps1
```

The workspace audit verifies root licensing, third-party notices, generated package boundaries, zip sidecar integrity, report/hash consistency, absence of transient artifacts outside donor provenance source, and absence of pre-release markers in active production files.

Cross-platform Node entrypoint:

```bash
npm run audit
npm run eval
```

Install into a target repository without PowerShell:

```bash
npx portable-coding-agent-skill-suite install --target /path/to/repo --profiles codex,cursor --apply
```
