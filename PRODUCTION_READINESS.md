# Production Readiness Review — Portable Coding-Agent Skill Suite

**Reviewed:** 2026-06-14 · **Version on disk:** 1.2.0 · **Reviewer:** Claude (Cowork)
**Workspace:** `agentic-instruction-suite-research/` — 128 MB, ~7,800 files
**Scope:** End-to-end — every top-level folder, all 9 tools read in full, all 87 skills scanned, dist↔source parity, checksum, and an independent (bash) re-verification of the PowerShell validator's claims.

---

## 1. What this project is

A distribution of **87 portable "agent skills"** — structured `SKILL.md` playbooks that route a coding agent's behavior — plus tooling to validate, package, and install them across Codex, Claude Code, Gemini CLI, Cursor, Cline, Windsurf, OpenHands, Aider, and generic CLI agents. Capabilities were partially **ported from the upstream Caveman project** (MIT) into a new suite licensed **AGPL-3.0**.

### Repository map (corner to corner)

| Path | Role | Verdict |
|---|---|---|
| `unified-suite/` | Canonical production source: 87 skills + 19 docs + 9 tools + 12 adapters + 5 playbooks + 9 templates + 16 category maps | The real product — solid |
| `dist/portable-…-1.2.0/` + `.zip` + `.sha256` | Generated release package | Clean; checksum + parity verified ✓ |
| `reports/` | Author-generated `final_report.{md,json}` + `validation_report.md` | Self-attested PASS |
| `caveman-main/` | Upstream provenance (MIT) — incl. `evals/`, `tests/`, `benchmarks/`, Node installer | Reference only; **underused asset** |
| `skills/` (root, 28 dirs) | Loose donor/vendored skill bundles | **Undocumented, tangled, not shipped** |
| `tools/workspace-audit.ps1` | Whole-workspace audit (license/dist/report integrity) | Good — but Windows-only |

### What's genuinely strong (verified, not just claimed)
- **Real engineering rigor.** Typed acyclic dependency model (`prerequisite`/`consult`/`safety_gate`/`postcheck`), a 328-line structural validator enforcing **23 invariants**, progressive-disclosure routing (`MANIFEST.json` + `INDEX.md` + category maps), 12 platform adapters, explicit safety model (hard-halt fallbacks, non-recursive one-hop mounting, "no claims without evidence").
- **Integrity holds under independent check.** I re-ran the validator's hygiene assertions with a *different* toolchain (bash, not PowerShell): zero trailing whitespace, all final newlines present, all markdown fences balanced, **zip SHA-256 matches its sidecar exactly**, and the dist package differs from source only by the intended additions (`RELEASE_EVIDENCE.json` added, `archives/archives.zip` excluded). All 87 skills have complete frontmatter, references, are under the 500-line budget, and have unique descriptions/routing anchors. **The QA is real, not theater.**

---

## 2. Verdict

The reports declare "production-ready, no blockers." That is true in a **narrow** sense — the suite passes its *own* 23-invariant validator on *one Windows machine*. By the bar for *proper* production — reproducible, externally verifiable, cross-platform, version-controlled, continuously tested — **it is not there yet.** Crucially, the gaps are **process and infrastructure**, not content quality. The product is good; the engineering process around it is the weak link.

**Headline blockers:** no version control · no CI · Windows/PowerShell-only build & validation · entirely self-attested release evidence.

---

## 3. Findings by severity

### 🔴 Critical — block "proper production"

1. **No version control anywhere.** `git rev-parse` fails at every level (root, `unified-suite/`, `dist/`). No history, tags, branches, change provenance, or rollback. 128 MB of loose files including vendored zips. The single biggest gap.

2. **No CI/CD.** `unified-suite/` has no `.github/workflows`. The entire release gate (`run-all-checks.ps1`) runs **manually on the author's laptop**. Tellingly, the upstream Caveman repo *has* CI (`.github/workflows/sync-skill.yml`) — the production fork dropped it. Nothing reproduces PASS independently.

3. **Windows/PowerShell-only toolchain.** All 9 build/validate/install/release tools are `.ps1`; there is **zero** `.sh`/`.py` tooling in `unified-suite/`, and the README documents only PowerShell invocations. For a project whose whole value proposition is *cross-platform portability*, the suite can only be built and validated on Windows. Linux/macOS maintainers and standard Linux CI cannot run the gate.

4. **Self-attested release evidence.** `reports/*` are produced by the same scripts they certify, on the same machine, asserting PASS with no independent observer. CAP/container evidence is explicitly "verified **for this machine**" (a specific WSL2 + Scoop + Podman stack) — non-reproducible by design.

### 🟠 High

5. **Ambiguous workspace boundary + tangled staging area.** Three overlapping skill trees coexist: `unified-suite/archives/` (87, canonical), root `skills/` (28 loose), `caveman-main/skills/`. README governs only four paths; root `skills/` is undocumented, has **no overlap** with the shipped 87, and its frontmatter is **scrambled** — e.g. `frontend-design` and `skill-creator` both carry an "algorithmic art / p5.js" description; `tdd`, `improve-codebase-architecture` carry a "generate interface designs" description; `systematic-debugging` carries the brainstorming description. It's an uncurated dump, not part of the product, and it pollutes the repo.

6. **Vendored binary sprawl.** ~15 committed `.zip` files (`archives/archives.zip`, `caveman-main.zip`, six `vercel-react-best-practices/*.zip`, etc.) plus `checksums.sha256` files — exactly the generated artifacts that should be `.gitignore`d. They drive most of the 128 MB.

7. **Single-machine container verification.** CAP smoke evidence depends on one developer's WSL Podman setup; not reproducible elsewhere or in CI without that exact stack.

8. **License decision needs explicit owner sign-off.** Incorporating MIT (Caveman) into AGPL-3.0 is legally fine and attribution is correctly preserved in `THIRD_PARTY_NOTICES.md`. But **AGPL-3.0 is strong network-copyleft** — anyone who modifies and serves the suite over a network must publish source. For a prompt/instruction distribution meant for broad reuse, confirm AGPL is intended vs. a permissive license (MIT/Apache-2.0); it materially affects adoption.

### 🟡 Medium

9. **The donor's real test/eval suite was dropped — and should be reclaimed.** `caveman-main/` ships `evals/` (`llm_run.py`, `measure.py`, `plot.py`, prompt sets, result snapshots), `tests/` (Node `.mjs` installer tests, `test_compress_safety.py`, `test_hooks.py`), and `benchmarks/` (`run.py`, prompts, results). The production suite has **no content-level/eval tests** — only structural validation + 3 helper-script smoke tests. The capability to fix this already exists in the workspace; port it.

10. **UTF-8 BOM inconsistency.** Adapters, `.clinerules`, `.windsurf`, `.openhands`, and `reports/*` start with a UTF-8 BOM; most other files don't. The validator's control-char check doesn't catch BOM (U+FEFF). BOMs can break Linux tooling, shebangs, and clean diffs — a real (if minor) portability nit for a cross-platform product.

11. **Version is hardcoded in multiple places.** `1.2.0` is a default param in `run-all-checks.ps1`, `build-release-package.ps1`, etc. The validator checks consistency, but `VERSION` should be the single source of truth driving a bump tool — not duplicated literals.

12. **Operator docs are thin.** Real but light: user/operator/admin guides are 40–45 lines each; the validator only requires >8 lines, so "expanded beyond skeletal" is a low bar.

13. **No non-Windows distribution path.** Upstream Caveman ships via `npm` (`bin/install.js`, `engines: node>=18`). The unified suite offers only PowerShell installers — no `npm`/registry/`curl | sh` route for Linux/macOS.

---

## 4. Production plan

Phased so each step unblocks the next. Effort: **S** < 0.5d · **M** 1–2d · **L** 3–5d.

### Phase 0 — Ground truth (do first)
- **[S] Initialize git** at the workspace root; first commit tagged `v1.2.0-preCI` for provenance.
- **[S] Add `.gitignore`**: `dist/`, all `*.zip`, `*.sha256`, `**/__pycache__`, build temp. Stop committing generated artifacts.
- **[M] Resolve the boundary.** Decide the fate of root `skills/` and `caveman-main/`: move provenance to a clearly-marked `vendor/` (git-ignored or a submodule), delete the scrambled root `skills/` staging dump, and remove `archives/archives.zip` + vendored skill zips. Document `unified-suite/` as the single canonical source in README.
- **[S] Confirm the license decision** (AGPL-3.0 vs permissive) with the owner; record rationale in `docs/license-compliance.md`.

### Phase 1 — Reproducible, cross-platform build (the real unlock)
- **[L] Port the toolchain off Windows-only PowerShell.** Preferred: reimplement the 9 tools in **Node.js** (matches Caveman's existing Node installer, runs everywhere, enables `npm` distribution). Faster stopgap: add **Bash** equivalents alongside the `.ps1` so Linux/macOS/CI can run the gate. (`pwsh` on Linux is a weak fallback that keeps the portability story hollow.)
- **[M] Make `VERSION` the single source of truth**; have every tool read it; add a `bump-version` script.
- **[S] Normalize encoding** — strip BOMs, enforce UTF-8 (no BOM) + LF via `.gitattributes` and an editorconfig; extend the validator to flag BOM.

### Phase 2 — Independent verification (kills "self-attested")
- **[M] Add GitHub Actions CI** running the full gate on `ubuntu-latest` (ideally + `windows-latest` + `macos-latest`) for every PR: validator → smoke → installer-apply → build → verify-checksum.
- **[M] Make CI the author of release evidence.** `reports/*` and `RELEASE_EVIDENCE.json` should be produced by a CI job and attached to a GitHub Release — replace "verified for this machine" with "verified by CI run #N."
- **[S] Gate merges on green CI**; require validator 0 errors / 0 warnings.

### Phase 3 — Test depth & release engineering
- **[L] Reclaim the donor eval/test suite.** Port `caveman-main/evals/` + `tests/` into the product as content-level coverage: golden trigger→skill routing assertions and safety-gate firing checks. Even 10–15 golden cases sharply raises confidence.
- **[M] Containerize CAP verification** as a Dockerfile + CI job so container evidence is reproducible anywhere (not just WSL Podman).
- **[S] Automate release packaging** via a tagged-release workflow (build zip, compute sha256, attach to GitHub Release, optional `npm publish`).
- **[S] SemVer + CHANGELOG discipline** tied to git tags.

### Phase 4 — Distribution & governance
- **[M] Provide a non-Windows install path** (`npm i -g …` or `curl … | sh`) matching the cross-platform promise.
- **[S] Repo hygiene:** issue/PR templates, `CODEOWNERS`, branch protection, public `SECURITY.md` contact, contribution guide pointing at CI.
- **[S] Strengthen thin operator docs** beyond the >8-line validator floor; add a real quickstart per platform.

### Suggested sequence
`Phase 0 → 1 → 2` are the true blockers — land them before calling this "production." `3 → 4` harden and broaden.

---

## 5. One-line summary

The **content and internal architecture are production-grade and the QA genuinely holds up under independent checking** — what's missing is the *engineering process around it*. Put it under git, make the build/validation cross-platform, and let CI (not the author's laptop) certify releases; those three moves convert a well-built local artifact into a properly productionized project.

---

### Appendix — what I verified independently (not taken on the report's word)
- Recomputed `dist` zip SHA-256 → **matches** sidecar `0DEFF71E…1BE24`.
- Diffed dist package vs `unified-suite/` → only intended delta (`RELEASE_EVIDENCE.json` +, `archives.zip` −).
- All 87 `SKILL.md`: frontmatter complete (name/description/version/risk_level/telemetry_id/max_lines = 87/87), all have `references/`, none > 500 lines, no duplicate descriptions.
- Re-ran hygiene checks in bash: no trailing whitespace, 0 missing final newlines, 0 odd code-fence counts across `unified-suite/`.
- Read all 9 PowerShell tools and `workspace-audit.ps1` in full.
- Confirmed root `skills/` has zero overlap with the shipped 87 and carries mismatched frontmatter.
- Licensing assessment grounded in external sources (below).

*Sources for the licensing assessment:* [GNU AGPL overview (Wikipedia)](https://en.wikipedia.org/wiki/GNU_Affero_General_Public_License) · [MIT→AGPL change discussion (Cloudogu)](https://platform.cloudogu.com/en/blog/license-change-agpl3/) · [Open-source license guide (dev.to)](https://dev.to/juanisidoro/open-source-licenses-which-one-should-you-pick-mit-gpl-apache-agpl-and-more-2026-guide-p90)

---

## 6. Deep folder audit (skills · reports · unified-suite · tools)

### `reports/` — 3 files, all author-generated
`final_report.md`, `final_report.json`, `validation_report.md`. All carry a UTF-8 BOM. `final_report.json` cleanly mirrors the zip hash and PASS gate. `validation_report.md` references `reports/state_manifest.json` (read by the validator with `-ErrorAction SilentlyContinue`) which **does not exist** — a dangling reference, harmless today but rot-prone. Nothing here is machine-independent evidence (see Critical #4).

### `tools/` (root) — 1 file
Only `workspace-audit.ps1` (208 lines). Strong audit (license match, dist boundary, hash, report parity, donor-leak, pre-release language) — but Windows-only and never wired into CI.

### `unified-suite/tools/` — 9 PowerShell tools, all read in full
Genuinely competent: `suite-validator` (23 invariants), `generate-platform-packages`, `build-release-package` (+`verify-release-package` via `RELEASE_EVIDENCE.json` checksums), `install-suite` (dry-run/apply, per-profile), `install-host-prerequisites` (Scoop/WSL/Podman), `capability-probe`, `smoke-test-harness`, `run-all-checks`. Code-level issues found:
- **BOM root cause:** `generate-platform-packages.ps1` writes outputs with `Set-Content -Encoding UTF8` (emits a BOM on Windows PowerShell 5), while `smoke-test-harness.ps1` deliberately uses a no-BOM writer. Encoding is inconsistent *by construction*.
- **Smoke is synthetic by its own admission:** harness note — *"Real host runtime tests are still required per adapter docs."* No real-host coverage exists.
- **Version drift surface:** `build-release-package.ps1` defaults `Version` to a timestamp; correctness depends on the caller passing `1.2.0`. Reinforces "make `VERSION` the single source of truth."

### `skills/` (root) — the big problem: 122 MB of 128 MB, duplicated and misnamed
28 directories, ~7,000 files, **zero overlap** with the shipped 87. Only 7 are real single skills (the `caveman*`/`cavecrew` set). The other 21 are large multi-skill dumps that are **byte-identical duplicates under different names** (verified by content fingerprint):

| Fingerprint group | Folders (identical content) | Size each |
|---|---|---|
| `994beee0…` | `caveman-pocock` = `grill-me` = `grill-with-docs` = `improve-codebase-architecture` = `tdd` | 494 KB ×5 |
| `16575b4f…` | `azure-ai` = `microsoft-foundry` | **20.6 MB ×2** |
| `9a20a50a…` | `agent-browser-qu` = `web-search` | 1.6 MB ×2 |
| `14912bb6…` | `brainstorming` = `systematic-debugging` | 1.58 MB ×2 |
| (~14.4 MB, near-dup) | `skill-creator` ≈ `frontend-design` | 14.5 MB ×2 |
| (~9.6 MB, near-dup) | `vercel-react-best-practices` ≈ `web-design-guidelines` | 9.7 MB ×2 |

Folder names do not match contents (e.g. `tdd/` holds "generate interface designs" skills; `skill-creator/` holds p5.js algorithmic-art). This is a botched bulk-download staging area, not product. **It is the single largest cleanliness liability** and should leave the repo entirely.

---

## 7. Structure, architecture & cleanliness plan

Goal: a repo a stranger can navigate in 60 seconds, where every file has one obvious home and nothing generated is committed.

### 7.1 Target repository layout
```
repo-root/
  unified-suite/        # the product (unchanged internally)
  vendor/caveman/       # upstream provenance, git submodule or clearly-marked, gitignored from packaging
  .github/workflows/    # CI (new)
  docs/                 # top-level project docs (CONTRIBUTING, governance) — product docs stay in unified-suite/docs
  README.md  LICENSE.md  .gitignore  .gitattributes  .editorconfig
```
- **Delete root `skills/` entirely** (−122 MB). If any of those donor skills are actually wanted, cherry-pick the *unique* ones into `unified-suite/archives/` through the normal `skill-author` + validator path; never keep the duplicated dump.
- **Collapse `caveman-main/` → `vendor/caveman/`** as a git submodule pinned to a commit (preserves provenance + AGPL attribution without 4 MB of loose files and stray zips).
- **`dist/` and all `*.zip`/`*.sha256` become build output only** — gitignored, produced by CI, attached to Releases.

### 7.2 Cleanliness guardrails (make mess impossible to re-commit)
- `.gitignore`: `dist/`, `**/*.zip`, `**/*.sha256`, `**/__pycache__/`, `*.tmp`, `*.log`.
- `.gitattributes` + `.editorconfig`: enforce UTF-8 **no BOM** + LF everywhere; fix the generator to emit no-BOM; extend the validator to *fail* on BOM (closes the gap it currently misses).
- Add a `repo-structure` validator check: assert only the canonical top-level entries exist (no stray `skills/`, no loose zips), so drift fails CI.
- One-paragraph `ARCHITECTURE.md` describing the routing model (MANIFEST → INDEX → archive, typed edges, one-hop mount) so the design is documented, not just implemented.

### 7.3 Architecture hardening
- **Single source of truth for version** (`VERSION` drives all tools + a `bump` script).
- **Decouple build from Windows** (Phase 1) — the architecture's portability claim should hold for the *build system too*, not just the emitted skills.
- **Make the manifest the contract**: today `MANIFEST.json` + 87 `SKILL.md` are hand-aligned and validated after the fact. Consider generating `INDEX.md`, category maps, and platform files *from* the manifest as the build's first step, so they cannot drift (the generator already does part of this).

---

## 8. Elevate & push the project further (beyond "production-ready")

Ordered by leverage.

1. **Real eval harness as the headline feature.** Port `caveman-main/evals/` + `benchmarks/` into the product and publish a **routing-accuracy + token-savings scorecard** per release (golden prompt → expected skill, safety-gate firing, before/after token counts). For an *instruction* product, measured routing accuracy is the credibility differentiator competitors won't have.
2. **Public, reproducible proof.** CI-published reports + a status badge ("87 skills · validator 0/0 · gate green on Linux/macOS/Windows") turn self-attestation into verifiable trust.
3. **Skill marketplace / registry shape.** Treat each skill as a versioned, independently-installable unit (per-skill SemVer, `skill add <name>`), enabling partial installs and community contributions without shipping all 87.
4. **Contribution flywheel.** `skill-author` + validator + CI already make a clean PR path — document a "add a skill in 10 minutes" guide; gate PRs on validator + eval. Lowers the barrier to outside skills.
5. **Telemetry → insight loop.** The suite already defines `telemetry_id` per skill. Add an opt-in aggregation that reports which skills route most/least and where fallbacks hard-halt, feeding skill pruning and eval expansion.
6. **Broaden host coverage with evidence.** Replace per-adapter "adapter_needed" claims with adapter-specific smoke runs in CI containers, so the compatibility matrix is *tested*, not asserted.
7. **Distribution reach.** `npm` package + `curl | sh` + a one-command installer for each agent (mirror Caveman's installer UX, which the donor already proves works).
8. **Supply-chain integrity.** Sign releases (Sigstore/cosign), publish SBOM, and attach provenance attestations — natural fit given the security-conscious safety model already in place.


---

## 9. Gap → fill matrix

| # | Gap | Impact | How to fill | Effort |
|---|---|---|---|---|
| G1 | No version control | No history/rollback/provenance | `git init`, tag `v1.2.0-preCI`, push to GitHub | S |
| G2 | No CI | PASS not reproducible | GitHub Actions matrix (ubuntu/macos/windows) running the full gate | M |
| G3 | Windows/PowerShell-only build | Can't build/validate the "portable" suite off Windows | Reimplement tools in Node (preferred) or add Bash equivalents | L |
| G4 | Self-attested reports | No external trust | CI authors `reports/*` + `RELEASE_EVIDENCE.json`; attach to Releases | M |
| G5 | No content/eval tests | Routing/safety unproven | Adopt **promptfoo** YAML evals (golden prompt→skill, safety-gate firing) in CI; optional DeepEval pytest metrics | L |
| G6 | 122 MB duplicated `skills/` dump | Repo bloat, confusion | Delete `skills/`; cherry-pick only unique skills via `skill-author`+validator | S |
| G7 | Vendored zips committed | Bloat, drift | `.gitignore` all `*.zip`/`*.sha256`; `dist/` build-only | S |
| G8 | BOM inconsistency (generator source) | Cross-platform breakage | Fix generator to no-BOM; `.gitattributes`/`.editorconfig`; validator fails on BOM | S |
| G9 | Version hardcoded in tools | Release drift | `VERSION` single source + `bump` script | S |
| G10 | CAP verified on one machine | Non-reproducible | Dockerfile + CI container job | M |
| G11 | Thin operator docs (40–45 lines) | Weak onboarding | Per-platform quickstart; raise validator floor | S |
| G12 | No non-Windows install path | Excludes Linux/macOS users | `npm` package + `curl \| sh` installer | M |
| G13 | `state_manifest.json` dangling ref | Silent rot | Remove ref or create the file | S |
| G14 | Spec drift risk | Falls behind open standards | Conform `SKILL.md`/`AGENTS.md` to published specs; add a spec-conformance validator check | M |

---

## 10. Peer & industry benchmarking — what to port

Findings double-checked against comparable systems and current standards (June 2026).

### How this project stacks up
- **SKILL.md is now a published open standard** (agentskills.io, released Dec 2025; supported by Claude Code, Codex CLI, Gemini CLI, Copilot, Cursor). It mandates YAML frontmatter (`name`, `description`) + three-tier progressive disclosure. **This project independently implements that exact pattern** — strong validation of the architecture. *Action:* align frontmatter field names to the spec verbatim and add a conformance check, so the suite is provably standard-compliant rather than parallel.
- **AGENTS.md is a formal standard** (jointly launched by Google/OpenAI/Cursor/Sourcegraph/Factory; now under the Linux Foundation's Agentic AI Foundation; 60k+ repos). The suite already emits `AGENTS.md` — good. *Action:* conform to the published format and advertise compatibility.
- **The donor (Caveman) is the closest peer** and already solves three gaps this fork dropped: a **Node installer** (cross-platform distribution, G3/G12), an **eval harness** (`evals/`, G5), and **CI** (`.github/workflows`, G2). The fastest path is to *re-adopt* what the donor already proved, not invent.

### Concrete ports / adaptations (ranked by leverage)
1. **promptfoo for the eval CI gate (G5).** Industry-standard, YAML-defined, runs in GitHub Actions, gates PRs on assertions; ~51k users. Far cheaper and more trusted than maintaining bespoke `llm_run.py`. Use it for routing-accuracy + safety-gate golden tests; optionally add **DeepEval** (pytest, 50+ scored metrics) for metric gates. This is the standard production pattern (promptfoo + DeepEval).
2. **Caveman's Node installer + npm publish (G3/G12).** Port its `bin/install.js` UX to ship the suite cross-platform via `npm i -g` / `npx`.
3. **AGENTS.md + SKILL.md spec conformance (G14).** Pin to the open specs; add a validator invariant that checks field/section names against the published schema so the suite never silently diverges.
4. **Standard repo governance scaffolding** (mirrors every mature OSS peer): `.github/workflows`, issue/PR templates (Caveman has these), `CODEOWNERS`, branch protection, release-please or semantic-release for automated SemVer + CHANGELOG.
5. **Supply-chain norms** now standard for distributed dev tooling: Sigstore/cosign signing, SBOM, provenance attestation — a natural extension of the suite's existing security model.

### Net
The *architecture already matches the emerging industry standard*; the deficits are precisely the **engineering-process layer** that peers (and the project's own donor) have already built. Re-adopting promptfoo-style eval CI, the donor's Node installer, and standard repo governance closes most gaps with proven, off-the-shelf parts rather than custom work.

*Peer/standard sources:* [SKILL.md open standard (agensi.io)](https://www.agensi.io/learn/agent-skills-open-standard) · [Agent Skills explained (Firecrawl)](https://www.firecrawl.dev/blog/agent-skills) · [AGENTS.md (agents.md)](https://agents.md/) · [AGENTS.md deep dive (PRPM)](https://prpm.dev/blog/agents-md-deep-dive) · [promptfoo CI/CD docs](https://www.promptfoo.dev/docs/integrations/ci-cd/) · [Promptfoo vs DeepEval (genai.qa)](https://genai.qa/blog/promptfoo-vs-deepeval/)
