# Deep Audit Addendum — Portable Coding-Agent Skill Suite

**Date:** 2026-06-15 · **Builds on:** `reports/PRODUCTION_AUDIT_2026-06-15.md` (F1–F14)
**Purpose:** Independently re-verify the existing audit, double-check spec claims against **official sources**, benchmark against **named high-quality repos**, and surface **net-new findings (N-series)** the prior audit did not name.
**Scope:** Full re-read of the current tree (heavily refactored since v1 review) + live tool execution + official-doc cross-checks.

---

## 1. Verification of the existing audit (does it hold up?)

I re-ran the project's tooling and re-checked the prior audit's specific claims. **Every F-series claim verified true.**

| Prior claim | Independent check | Result |
|---|---|---|
| `npm run audit` = 0/0, 7 checks | ran it | ✅ PASS, dist hash `D869C5B5…` matches sidecar |
| `npm run eval` = 15/15 | ran it | ✅ PASS |
| Eval coverage 15/87 = 17% (F1) | enumerated covered vs registry | ✅ exactly 15; 72 uncovered (skill-author, skill-validator, architecture-mapper, …) |
| No `npm test` (F2) | parsed `package.json` scripts | ✅ scripts = audit/eval/sbom/install:dry-run only |
| `allowed-tools` absent (F5/§9) | grep all 87 SKILL.md | ✅ 0 occurrences |
| 3 scripts/, 0 templates/ (F12) | counted dirs | ✅ 3 / 0 |
| Telemetry static (F7) | grep counters | ✅ 87/87 carry `invocation_count`/`performance_yield` |
| Actions tag-pinned (F8) | grep `uses:` | ✅ `@v4`/`@v2.4.0`, no SHAs |
| Git: 3 commits, tag `v1.2.0-preCI` (F13) | `git log`/`tag` | ✅ confirmed |

**Conclusion:** the existing audit is accurate and honest. It is not overclaiming. This addendum therefore extends rather than corrects it.

---

## 2. Net-new findings (not in the F1–F14 matrix)

### N1 — No SAST / CodeQL / secret-scanning workflow *(security; high for a public release)*
Workflows are only `ci`, `release`, `scorecard`. There is **no CodeQL**, no secret scanner (gitleaks/trufflehog), no Semgrep. The product *distributes shell-command guidance* and ships a 364-LOC Node CLI — both warrant static analysis. OpenSSF Scorecard (already run) explicitly rewards a SAST check, so the repo will score below its own implied bar. **Fill:** add `codeql.yml` (JavaScript) + a secret-scan step; cheap, high Scorecard yield.

### N2 — Missing OSS governance files *(governance)*
Has `CODEOWNERS` + `pull_request_template.md`, but **no `.github/ISSUE_TEMPLATE/`** and **no `CODE_OF_CONDUCT.md`**. The donor (`vendor/caveman/.github/ISSUE_TEMPLATE/`) already has bug/feature templates to port. **Fill:** copy/adapt issue templates + add a standard CoC (Contributor Covenant).

### N3 — Two literal placeholders block a clean publish *(release blockers, concrete)*
- `.github/CODEOWNERS` = `* @owner` — not a real GitHub handle; CODEOWNERS silently no-ops.
- SBOM `documentNamespace` = `https://example.invalid/spdx/…` (hard-coded in `portable-suite.mjs`) — an invalid namespace makes the published SBOM non-conformant for consumers that resolve it.
**Fill:** set the real org/repo handle and a real namespace (e.g. the GitHub repo URL) before first publish.

### N4 — npm **trusted publishing** is a better provenance path than the prior audit's SLSA-generator suggestion *(supply chain, refinement of F9/F10)*
Official npm docs: when you publish via **trusted publishing (OIDC) from GitHub Actions, npm auto-generates SLSA provenance and signs via Sigstore/Rekor — no `--provenance` flag and no stored npm token needed.** This is simpler and stronger than wiring the standalone SLSA generator. **Fill:** add an `npm publish` job to `release.yml` using OIDC trusted publishing; provenance comes free. (Also closes F10's "unpublished front door.")

### N5 — `allowed-tools` is officially **experimental** *(nuance on F5)*
Confirmed against the spec: `allowed-tools` (e.g. `Bash(git:*) Read`) exists but is flagged **experimental**. The prior audit's recommendation to adopt it for `medium`/`high` risk skills is sound, but should be treated as *progressive enhancement*, not a hard gate — host support varies. Keep the prose risk model as the floor.

### N6 — Release notes are static *(minor)*
`release.yml` publishes a fixed notes string. **Fill:** generate notes from `CHANGELOG.md`/commits (e.g. release-please) so notes track content.

---

## 3. Deeper peer benchmark — checked against official docs + named repos

| Dimension | Authoritative reference (checked) | Best-in-class peer | This project | Port to adopt |
|---|---|---|---|---|
| Skill spec | agentskills.io / `anthropics/skills` — required `name`+`description`; optional `license`, `metadata`, **experimental** `allowed-tools`; 32+ tools interop by 2026 | `anthropics/skills` (`skill-creator`) | 100% base-spec compliant superset; no `allowed-tools` | Document the superset; add `allowed-tools` as opt-in (N5) |
| Eval | promptfoo (deterministic YAML, zero-token) / DeepEval (pytest, LLM-judge) | promptfoo CI gate | Custom deterministic runner, 15 cases | Keep core; **≥1 case/skill**; optional promptfoo adapter (F1/F4) |
| CLI tests | mature OSS ships `node:test` for its CLI | donor Caveman has `tests/installer/*.mjs` | none | Port Caveman's `node:test` pattern (F2) |
| Security scanning | OpenSSF Scorecard rewards SAST + pinned deps | most CNCF repos run CodeQL | Scorecard only | Add CodeQL + secret scan (**N1**) |
| Provenance | npm trusted publishing → auto SLSA + Sigstore (official npm docs) | `twbs/icons`, `select2` enabling npm provenance | none (planned SLSA) | npm OIDC trusted publishing (**N4**) — simpler than SLSA generator |
| Action pinning | Scorecard "Pinned-Dependencies" wants 40-char SHAs | most hardened repos SHA-pin + Dependabot | tag-pinned | SHA-pin all actions (F8) |
| Governance | GitHub community-standards checklist | Caveman ships issue templates | PR template + CODEOWNERS only | Add issue templates + CoC (**N2**) |

**Net:** architecture matches the standard; the residual deltas vs mature peers are all in **automated verification + supply-chain/governance plumbing**, and several have *easier* off-the-shelf answers than the prior plan assumed (npm trusted publishing > manual SLSA; Caveman's own `node:test` > greenfield).

---

## 4. Refined acceptance delta for v1.3.0 (additions to the existing plan)

The existing §6 plan (Phases 1–4) stands. Add these:

- **+CodeQL + secret-scan workflows** green in CI (N1).
- **+Issue templates + CODE_OF_CONDUCT** present (N2).
- **+Replace `@owner` and `example.invalid` placeholders** (N3) — gate the first publish on a "no placeholders" audit check.
- **+npm trusted-publishing job** producing auto-provenance on tag (N4) — supersedes the manual SLSA step in prior F9.
- **+Extend the Node `audit`** to also fail on: placeholder strings, missing `allowed-tools` on `risk_level:high` (warning), and tag-pinned actions — so these can't regress.

---

## 5. Verification appendix (this addendum)
```
node tools/portable-suite.mjs audit   → PASS, 0/0, dist hash D869C5B5… matches
node tools/portable-suite.mjs eval    → PASS 15/15
eval coverage                          → 15/87 skills (72 uncovered)
allowed-tools in skills                → 0/87
scripts/ , templates/ in skills        → 3 , 0
static telemetry blocks                → 87/87
npm test script                        → absent
security workflows (CodeQL/secret)     → none (only ci/release/scorecard)
issue templates / CODE_OF_CONDUCT      → absent
CODEOWNERS owner                       → literal "@owner" placeholder
SBOM documentNamespace                 → "https://example.invalid/..." placeholder
GitHub Actions pinning                 → mutable tags (not SHA)
```

*Official sources cross-checked:* agentskills.io / `anthropics/skills` spec (required fields + experimental `allowed-tools`); npm Docs "Generating provenance" + "Trusted publishers"; OpenSSF Scorecard action; GitHub community-standards. Peer repos referenced: `anthropics/skills`, `vendor/caveman` (donor), `twbs/icons` & `select2` (npm provenance adopters), promptfoo/DeepEval.
