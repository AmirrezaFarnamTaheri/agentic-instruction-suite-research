# Production Quality Matrix

This matrix maps the production-readiness findings to implemented controls, official-reference alignment, and remote-hosting acceptance criteria.

| Gap | Status | Evidence In Repository | External / Peer Reference | Remaining Work |
|---|---|---|---|---|
| G1 no version control | Closed locally | Git initialized, baseline commit `add1550`, tag `v1.2.0-preCI`. | GitHub branch protection and release-tag workflows are common OSS governance patterns. | Push to remote and enable branch protection. |
| G2 no CI | Closed in source | `.github/workflows/ci.yml` runs Ubuntu/macOS/Windows gate, workspace audit, Node audit, eval, SBOM, and CAP container build. | GitHub Actions matrix workflow syntax. | Verify first hosted CI run after push. |
| G3 PowerShell-only tooling | Partially closed | `tools/portable-suite.mjs` provides Node audit, eval, install, and SBOM commands; PowerShell remains release-authoritative. | npm `bin` package entry pattern; Caveman donor Node installer. | Port full package build/verify to Node if PowerShell-free release generation becomes mandatory. |
| G4 local-only release evidence | Closed in source | CI uploads reports, release evidence, SBOM, and sidecar hashes; release workflow uploads GitHub Release assets. | GitHub Actions artifact and release asset workflows. | Hosted CI/release run must produce first independent artifacts. |
| G5 no eval tests | Closed | `unified-suite/evals/routing-golden.json` plus `npm run eval`, CI gate, and release gate. | Promptfoo/DeepEval pattern: golden prompt-to-expected-output assertions. | Optional promptfoo/DeepEval adapter if an LLM-scored eval budget is approved. |
| G6 root `skills/` dump | Closed | Root `skills/` removed; workspace audit fails if it returns. | Clean source-boundary practice from mature OSS repos. | None. |
| G7 vendored zip/checksum sprawl | Closed | `.gitignore` excludes generated archives; workspace and Node audits fail loose archive/checksum files outside `dist/`. | Release artifacts should be generated and attached, not committed. | None. |
| G8 BOM inconsistency | Closed | `.gitattributes`, `.editorconfig`, suite validator, Node audit, and workspace audit enforce UTF-8 no BOM for active text. | Cross-platform text hygiene and generated-file stability. | None. |
| G9 version hardcoding | Mostly closed | Release gate reads `unified-suite/VERSION`; validator checks version references; `bump-version.ps1` exists. | SemVer release discipline. | Port bump-version to Node if PowerShell-free maintenance is required. |
| G10 single-machine CAP proof | Closed in source | `container/cap-smoke.Dockerfile` and CI Docker build step. | Docker GitHub Actions CI build pattern. | Local Docker daemon must be running to verify locally; hosted CI verifies after push. |
| G11 thin docs | Closed | `unified-suite/docs/platform-quickstarts.md`, root architecture, benchmark, license, and remediation docs. | AGENTS.md and agent-skill docs emphasize setup/test instructions and progressive disclosure. | Continue expanding per-host smoke evidence as real host access becomes available. |
| G12 no non-Windows install path | Closed | `portable-suite install --target ... --profiles ... --apply` via npm bin. | npm package `bin` and donor Caveman installer UX. | Optional npm publish after package name/registry ownership is confirmed. |
| G13 dangling `state_manifest.json` ref | Closed | Validator no longer references missing `reports/state_manifest.json`; reports regenerate cleanly. | CI should fail stale generated-reference drift. | None. |
| G14 spec drift risk | Closed in source | Validator checks `SKILL.md` frontmatter; `AGENTS.md` generated and CI validated; benchmark doc maps to official references. | OpenAI Codex AGENTS.md, OpenAI Skills, Anthropic Agent Skills, AGENTS.md format. | Periodically refresh source links and conformance checks as specs evolve. |

## Effective Ports From Peers

- Caveman-style Node distribution was adapted as `tools/portable-suite.mjs`.
- Donor eval discipline was adapted as deterministic routing golden tests.
- Mature OSS governance was adapted as CI, release workflow, CODEOWNERS, PR template, Dependabot, Scorecard, and release assets.
- Supply-chain norms were adapted as SHA256 release evidence plus generated SPDX-style SBOM.

## Remote-Only Acceptance Criteria

These cannot be fully completed in the local workspace:

- Push repository to GitHub.
- Enable branch protection requiring green CI.
- Run the first hosted CI matrix and release workflow.
- Enable GitHub security features appropriate to the repository plan.
- Optionally enable SLSA provenance once release assets are built by hosted GitHub Actions.
