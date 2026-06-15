# Production Audit & Improvement Plan — Portable Coding-Agent Skill Suite

**Repository:** `agentic-instruction-suite-research`
**Product:** Portable Coding-Agent Skill Suite v1.2.0
**Audit date:** 2026-06-15
**Verdict:** Strong, genuinely well-architected release candidate. Production-grade in structure and governance; the remaining gaps are in *automated verification depth* and *spec conformance*, not in design.

---

## 1. Executive Summary

This is not an early-stage project. It is a portable instruction/skill suite of **87 skills** for coding agents (Codex, Claude, Cursor, Gemini, Aider, Cline, Windsurf, OpenHands, generic CLI agents), built on the now-standard three-tier progressive-disclosure architecture (`MANIFEST.json` → `INDEX.md`/category maps → `archives/<skill>/SKILL.md` → `references/`). It ships with a Node CLI, a PowerShell release gate, deterministic routing evals, cross-platform CI, an SBOM, a container smoke build, and thorough governance docs.

I independently verified the project's own claims by running its tooling:

- `npm run audit` → **0 errors, 0 warnings**, all 7 boundary checks pass (layout, source boundary, license parity, manifest count = 87, archive-sprawl, no-BOM, dist hash match).
- `npm run eval` → **15/15 routing golden cases PASS** with deterministic scoring.
- Git is initialized with a clean tree, three baseline commits, and tag `v1.2.0-preCI`.

The project's self-assessment (`PRODUCTION_QUALITY_MATRIX.md`) is honest and largely accurate. The team has already closed 14 named gaps (G1–G14). My audit confirms those closures and surfaces a **second tier of gaps** the existing matrix does not name — gaps that separate "passes its own checks" from "production-grade software product." These cluster around three themes: **eval coverage is shallow (17%)**, **the Node and PowerShell toolchains duplicate logic with no test that they agree**, and **the SKILL.md schema has drifted from the official open standard**.

**Bottom line:** ship-able today as a v1.2.0 internal/repository-hosted release. To call it "proper production" for public distribution, execute the plan in Section 6 to reach a hardened **v1.3.0**.

---

## 2. What the Project Is (Architecture)

| Layer | Artifact | Role |
|---|---|---|
| Routing contract | `unified-suite/MANIFEST.json` | Lists all 87 skills: path, description, trigger keywords, routing anchor, risk level, typed dependency edges (`prerequisite`/`consult`/`safety_gate`/`postcheck`). |
| Navigation | `INDEX.md`, `categories/` | Derived navigation surfaces (not sources of truth). |
| Capability unit | `archives/<skill>/SKILL.md` | One playbook per skill: frontmatter + when-to-use + workflow + safety rules + anti-rationalization table + telemetry comment. All 87 carry a `references/` folder; only 3 carry `scripts/`; 0 carry `templates/`. |
| Host adapters | `adapters/*.md`, `.cursor/`, `.windsurf/`, `.clinerules`, `.openhands/` | Per-platform entrypoints generated from canonical source. |
| Tooling (Node) | `tools/portable-suite.mjs` (364 LOC) | `audit`, `eval`, `install`, `sbom` — cross-platform, no PowerShell needed. |
| Tooling (PowerShell) | `unified-suite/tools/*.ps1` | Release-authoritative gate: validate, generate platform packages, smoke test, build release zip, verify checksums. |
| Governance | `.github/workflows/` (ci, release, scorecard), `dependabot.yml`, `CODEOWNERS`, docs | Matrix CI (Ubuntu/macOS/Windows), OpenSSF Scorecard, SPDX SBOM, AGPL-3.0. |
| Provenance | `vendor/caveman/` | Upstream MIT donor source, attributed, excluded from the production package. |

The design is sound and matches what the industry settled on. The skills themselves are high quality: evidence-backed (each cites `source_inspirations`), cross-platform command matrices, explicit stop conditions, anti-rationalization tables, and a strict one-hop non-recursive dependency-mounting policy. This is above the median for published skill collections.

---

## 3. Verified Strengths

1. **Clean boundary discipline.** Canonical source (`unified-suite/`), provenance (`vendor/`), build outputs (`dist/`, `reports/`) are cleanly separated and *enforced by automated audit*, not just convention.
2. **Deterministic routing.** Routing is keyword/anchor scoring (anchor +100, anchor-keyword +10, keyword +1, tie-break by id). Zero-token, reproducible, no LLM-as-judge cost. The 15 golden cases all pass.
3. **Honest self-documentation.** The quality matrix explicitly flags "Closed in source" vs "Closed locally" vs "remote-only" — it does not overclaim hosted CI evidence that doesn't yet exist.
4. **Supply-chain posture above baseline.** SPDX SBOM generation, SHA256 release sidecars, Scorecard workflow, Dependabot, `persist-credentials: false` on Scorecard checkout.
5. **Real cross-platform parity.** Node path exists specifically so non-Windows users aren't blocked on PowerShell — a deliberate, correct portability decision.

---

## 4. Findings — Gaps to Close for "Proper Production"

Ranked by production impact. G-prefixed items are *new* (not in the project's existing G1–G14 matrix).

### Tier 1 — Verification depth (highest impact)

**F1. Routing eval coverage is 17%.** Only 15 of 87 skills have a golden routing case; **72 skills have zero coverage**. The eval *passes*, but it proves correct routing for a small minority. A regression that misroutes any of the 72 uncovered skills would ship green. **This is the single biggest gap between "passes checks" and "trustworthy."**

**F2. No tests for the tooling itself.** `portable-suite.mjs` (the audit/eval/install/sbom engine, 364 LOC) and ~11 PowerShell scripts have **no unit tests**. There is no `npm test`. The verification engine is itself unverified. If `routePrompt()` or the BOM/hash logic breaks, nothing catches it.

**F3. Routing logic is duplicated, with no parity test.** Scoring/validation logic exists in both `portable-suite.mjs` (Node) and `suite-validator.ps1`/`smoke-test-harness.ps1` (PowerShell). Nothing asserts the two implementations produce identical routing decisions. Over time they *will* drift, and the "release-authoritative" PowerShell path could disagree with the cross-platform Node path that most users run.

**F4. No negative / ambiguity eval cases.** All 15 goldens are positive "prompt X → skill Y." There are no cases for ambiguous prompts (two skills tie), no-match prompts (should route to a router/clarifier), or adversarial prompts. Robust routers are proven by their hard cases, not their easy ones.

### Tier 2 — Spec conformance & ecosystem fit

**F5. SKILL.md extends the official standard without documenting or testing the conformance.** Anthropic opened the Agent Skills spec on 2025-12-18; by March 2026, 25+ products (OpenAI, Microsoft, JetBrains, Cursor, Gemini CLI, Goose) shipped compatible implementations. The standard requires only `name` + `description`. This suite adds `compatibility`, `risk_level`, `read_before_execution`, `max_lines`, `telemetry_id`, `source_inspirations`. **Verified against the official rules, all 87 skills are 100% compliant on the required fields** (name ≤64 chars, lowercase/hyphen only, no reserved words; description non-empty, ≤1024 chars) — see Section 9. So this is *not* a violation. The two real gaps: (a) the extension fields are undocumented as a deliberate named superset, and (b) no automated test pins the compliance, so a future edit could silently regress. Also: the suite does **not** use the official optional `allowed-tools` field, so its `risk_level` is prose-only rather than an enforced capability boundary.

**F6. `compatibility` table claims are unverified.** Each skill's frontmatter declares `claude_code: compatible`, `cursor: adapter_needed`, etc. There is no smoke test that actually loads a representative skill into each host (or its adapter) to confirm the claim. These are assertions without evidence — exactly the thing the suite's own skills tell agents never to do.

**F7. Telemetry is a static markdown comment.** Every SKILL.md ends with `invocation_count: 0` and `performance_yield: Unknown`. The "telemetry model" is documentation, not instrumentation — nothing increments these. Either wire a real counter (even a local JSONL log the agent appends to) or rename it to "telemetry placeholder" so it's not mistaken for live data.

### Tier 3 — Distribution & supply chain hardening

**F8. CI actions are pinned to mutable tags, not SHAs.** Workflows use `actions/checkout@v4`, `actions/setup-node@v4`, `ossf/scorecard-action@v2.4.0`. OpenSSF Scorecard itself penalizes tag-pinning; production supply-chain hygiene is full 40-char commit-SHA pinning. (Currently the project *runs* Scorecard but would score below its own implied standard.)

**F9. SLSA provenance is "planned," not present.** `release.yml` uploads assets but generates no SLSA provenance attestation. For a security-positioned AGPL distribution, build provenance is expected, not optional.

**F10. No published consumption proof.** `npx portable-coding-agent-skill-suite install ...` is documented, but the package is unpublished and there is no end-to-end test that a fresh `npx` install into a clean repo actually lands the right files. The install path is the *product's front door* and is the least-tested surface.

**F11. AGPL-3.0 may create adoption friction for the actual use case.** The product is an *instruction/skill distribution meant to be copied into other repos*. AGPL's network-copyleft is a deliberate, documented choice — but for a "copy these instructions into your agent" artifact, permissive (MIT/Apache-2.0) is the ecosystem norm and AGPL can deter exactly the integration the suite wants. Worth an explicit revisit (the donor material is MIT). *Decision item, not a defect.*

### Tier 4 — Minor / hygiene

**F12.** Only 3/87 skills ship runnable `scripts/`; 0 ship `templates/`. The standard supports skills bundling executable helpers — most skills here are pure prose. Not wrong, but it under-uses the format and means little of the suite is independently testable via its own artifacts.
**F13.** Tag is `v1.2.0-preCI` — no post-CI release tag exists yet; first hosted CI run is still pending (correctly acknowledged by the project).
**F14.** No `CONTRIBUTING`-level "how to add a skill + its eval case" runbook tying skill authoring to mandatory eval coverage (this is what would *prevent* F1 from recurring).

---

## 5. Peer & Industry Benchmark

I evaluated the project against the official standards and comparable implementations, and checked which patterns are portable here.

| Dimension | Industry standard / peer | This project | Portable improvement |
|---|---|---|---|
| Skill format | Anthropic Agent Skills open spec (`name`+`description`, 3-tier progressive disclosure) — adopted by 25+ products by Mar 2026 | Conformant *superset* with extra keys; progressive disclosure correct | Add a spec-conformance validator asserting required keys present + body well-formed; document the extension fields (**F5**) |
| `AGENTS.md` | agents.md open format; Codex reads it pre-work | Generated and CI-validated for presence | Already strong; add content-shape assertion (setup/tests/style sections present) |
| Routing evals | promptfoo (deterministic, zero-token, YAML assertions) vs DeepEval (pytest, LLM-as-judge, agent metrics) | Custom deterministic golden runner, 15 cases | Keep the zero-token deterministic core (correct choice for routing); **expand to ≥1 case per skill** and add a promptfoo adapter as an optional second opinion (**F1, F4**) |
| Tooling tests | Mature OSS ships unit tests for its own CLI | None | Port a minimal `node:test` suite for `portable-suite.mjs`; add Pester for the `.ps1` gate (**F2, F3**) |
| Action pinning | OpenSSF Scorecard rewards full-SHA pinning | Tag-pinned | Pin all actions to commit SHAs (**F8**) |
| Build provenance | SLSA GitHub generator | Planned only | Wire SLSA provenance into `release.yml` on tag (**F9**) |
| License for copy-in artifacts | MIT/Apache-2.0 is the ecosystem norm for instruction distributions | AGPL-3.0 (deliberate) | Revisit explicitly against adoption goals (**F11**) |

**Conclusion from the benchmark:** the project *already matches* the core architecture the industry converged on. Its real deficit, relative to mature peers, is **test/eval depth and supply-chain pinning** — not design. The highest-ROI ports are: (1) full per-skill routing coverage, (2) unit tests for the toolchain, (3) a parity test between Node and PowerShell, (4) SHA-pinned actions + SLSA provenance.

---

## 6. Production Plan → v1.3.0

Phased, each phase independently shippable. Effort is rough engineering-days.

### Phase 1 — Verification depth (the gate to "trustworthy"). ~3–5 days
1. **Expand routing goldens to ≥1 case per skill (87+).** Auto-scaffold from each skill's `trigger_keywords`, then hand-tune. Target: 100% skill coverage. (**F1**)
2. **Add negative + ambiguity cases:** no-match → router/clarifier; deliberate keyword collisions → assert correct tie-break; adversarial/injection prompts → assert safety-gate routing. (**F4**)
3. **Add `npm test`:** a `node:test` suite covering `routePrompt`, BOM detection, hash/sidecar logic, install dry-run, and SBOM shape. Wire into CI. (**F2**)
4. **Add a Node↔PowerShell routing parity test:** run both engines over the full golden set, assert identical decisions; fail CI on divergence. (**F3**)

### Phase 2 — Spec conformance & integrity. ~2–3 days
5. **Spec-conformance validator + `allowed-tools`:** lock in the now-verified 100% base-spec compliance with an automated check (name/description rules), document the extended keys as a named superset, and add the official `allowed-tools` field to `medium`/`high` risk skills to make the safety boundary enforced rather than prose-only. (**F5**)
6. **Host-compatibility smoke matrix:** for each declared host (or its adapter), load one representative skill and confirm it parses/activates; downgrade any unverifiable claim to `unverified`. (**F6**)
7. **Resolve telemetry honestly:** either wire a real local invocation counter (append-only JSONL the agent writes) or relabel the block as a placeholder so it isn't read as live data. (**F7**)

### Phase 3 — Supply-chain & distribution hardening. ~2–3 days
8. **Pin all GitHub Actions to full commit SHAs** with a comment naming the version; let Dependabot bump them. (**F8**)
9. **Add SLSA provenance generation** to `release.yml` on tag; publish the attestation as a release asset. (**F9**)
10. **Add an end-to-end install test:** in CI, `npx`/node-install the package into a temp repo with `--profiles codex,cursor --apply` and assert the expected files land with correct content. (**F10**)
11. **First hosted CI + release run:** push to remote, enable branch protection requiring green CI, cut the post-CI tag `v1.3.0`. (**F13**, plus the project's own remote-only G1/G2/G4/G10 criteria.)

### Phase 4 — Governance & sustainability. ~1–2 days
12. **License decision review:** explicitly re-decide AGPL vs MIT/Apache-2.0 against the "copy into your repo" use case; record the outcome either way. (**F11**)
13. **"Add-a-skill" contributor runbook** that makes a routing golden case *mandatory* for every new skill — this structurally prevents F1 from recurring. (**F14**)
14. **Optional:** enrich a handful of high-value skills with runnable `scripts/`/`templates/` so the format is exercised and parts of the suite become self-testing. (**F12**)

### Suggested acceptance criteria for v1.3.0
- Routing eval ≥ 100% skill coverage, including negative/ambiguity/adversarial cases.
- `npm test` exists and is green in CI on all three OS.
- Node↔PowerShell routing parity test green.
- All CI actions SHA-pinned; SLSA provenance attached to release; OpenSSF Scorecard ≥ target.
- E2E install test green; first hosted CI + release run produced independent artifacts.
- Spec-conformance validator green; host-compatibility claims verified or downgraded.

---

## 7. Risk Register

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Misrouting in an uncovered skill ships green | High (today) | High | Phase 1.1/1.2 — full coverage + hard cases |
| Node and PowerShell engines drift apart | Medium | High | Phase 1.4 — parity test in CI |
| Toolchain regression goes undetected | Medium | Medium | Phase 1.3 — `npm test` |
| Stricter host loader rejects extended frontmatter | Low–Med | Medium | Phase 2.5 — conformance validator + documented superset |
| AGPL deters integration the suite wants | Medium | Medium (adoption) | Phase 4.12 — explicit license review |
| Supply-chain (mutable action tag compromised) | Low | High | Phase 3.8 — SHA pinning |

---

## 8. Verification Appendix (commands I ran)

```
node --version                      → v22.22.3
npm run audit                       → 0 errors, 0 warnings; 7/7 checks pass; dist hash matches
npm run eval                        → 15/15 PASS (deterministic)
git log --oneline                   → 3 commits; tag v1.2.0-preCI; clean working tree
manifest registry count             → 87 (matches total_skills)
routing eval coverage               → 15 / 87 skills = 17%
archives with references/scripts/tpl → 87 / 3 / 0
unit tests for tooling              → none found; no `npm test`
CI action pinning                   → mutable tags (@v4, @v2.4.0), not SHAs
```

*Findings F1–F14 are independent of the project's own G1–G14 matrix; where they overlap (e.g., remote-CI), I confirmed the project's status is accurately stated.*

---

## 9. Cross-Check Against Official Sources

I re-verified the spec-sensitive claims directly against the official Anthropic Agent Skills specification (the `anthropics/skills` format spec and Claude API docs), not just secondary summaries.

**Official `name` rules:** ≤64 chars, lowercase letters/numbers/hyphens only, no XML tags, no reserved words (`anthropic`, `claude`).
**Official `description` rules:** non-empty, ≤1024 chars, no XML tags, should state *what* + *when*.
**Required frontmatter:** `name` + `description` only. **Optional:** e.g. `allowed-tools`.

I then ran these exact constraints against all 87 skills:

```
bad name chars/length : 0 / 87
empty description     : 0 / 87
description > 1024    : 0 / 87
reserved word in name : 0 / 87
```

**Result: 100% compliant with the strict official base spec.** This *upgrades* finding F5: the suite is not at risk of rejection on the required fields — the only real gap is that (a) the intentional *extension* fields are undocumented as a named superset, and (b) no automated test pins this compliance so it can't silently regress. F5 is therefore a "document + lock-in" task, not a "fix violations" task. I also note the suite does **not** use the official optional `allowed-tools` field; its risk model is prose-only — wiring `allowed-tools` (or `disallowed-tools`) on the `risk_level: medium/high` skills would convert a documented intent into an *enforced* capability boundary and is a high-value, low-cost add.

Two earlier suspicions were checked and **cleared**: `dist/` is correctly git-ignored and untracked (only the 4 current evidence files under `reports/` are tracked, which is the documented intent); and there is no loose archive/checksum sprawl. The project's boundary claims hold up under direct inspection.

---

## 10. Project Structure — Cleanup & Re-Architecture

The structure is already good. The issues below are about *tightening* an already-clean layout, reducing duplication, and making the tree self-explanatory to a first-time contributor.

### 10.1 Observed structural friction

1. **Governance-doc sprawl at `unified-suite/` root.** 14 top-level markdown files sit beside `archives/` (`AGENTS.md`, `CLAUDE.md`, `CODEX.md`, `GEMINI.md`, `CONVENTIONS.md`, `GLOBAL_CONTROLLER.md`, `WORKSPACE_POLICY.md`, `SECURITY.md`, `THIRD_PARTY_NOTICES.md`, `CHANGELOG.md`, …). Several are *generated* host entrypoints; others are hand-written policy. They are visually indistinguishable, so a reader can't tell source from artifact at a glance.
2. **License documentation is spread across 5 locations** (root `LICENSE.md`, `docs/LICENSE_DECISION.md`, `unified-suite/LICENSE.md`, `unified-suite/docs/license-compliance.md`, `vendor/caveman/LICENSE`). All legitimate, but there is no single "license map" pointing to which is canonical.
3. **17 README/AGENTS-class files across the tree** — discoverability is fine, but there's no top-level "repository map" that orients a newcomer in 30 seconds.
4. **Generated vs authored is enforced but not visually obvious.** The audit *knows* `adapters/`, host dotfiles, and `dist/` are generated; the directory names don't say so.
5. **Two parallel toolchains, one `tools/` at root and one at `unified-suite/tools/`** — correct (Node vs PowerShell-release), but the split rationale lives only in prose docs, not in the folders themselves.

### 10.2 Recommended structure changes (non-breaking, high clarity-ROI)

These are deliberately *additive/relocating*, sequenced so nothing breaks the release gate:

1. **Add a top-level `REPOSITORY_MAP.md`** (or a "Repository layout" section in `README.md`) with a one-line role for every top-level path and an explicit **generated vs authored** column. This is the single highest-clarity change.
2. **Mark generated surfaces in-place.** Add a short `GENERATED.md` (or header banner) inside `unified-suite/adapters/` and any generated host file, stating "Do not edit by hand — regenerate via `generate-platform-packages.ps1`." Have the validator assert the banner exists. This makes the boundary self-documenting, not doc-dependent.
3. **Group the host entrypoints.** Move generated host files (`CLAUDE.md`, `CODEX.md`, `GEMINI.md`, and the `.cursor/`, `.windsurf/`, `.clinerules`, `.openhands/` surfaces) conceptually under a single `hosts/` (or clearly label them) so the `unified-suite/` root shows *authored policy* first and *generated host shims* second. If moving them breaks host auto-discovery, keep them in place but add the banner from (2) and list them under a "Generated host entrypoints" heading in `INDEX.md`.
4. **Add a one-line "license map"** at the top of root `LICENSE.md` pointing to the canonical license, the decision record, the compliance doc, and the third-party notices — so the 5 files read as one intentional system.
5. **Co-locate each skill's eval case with the skill** (or generate `evals/routing-golden.json` from per-skill `examples:` frontmatter). This structurally couples "a skill exists" with "a skill has a routing test," directly preventing F1/F14 from recurring.
6. **Promote `allowed-tools` into the skill frontmatter** for `medium`/`high` risk skills (see Section 9) so the directory artifact itself carries the enforced safety boundary rather than only prose.
7. **Add `CONTRIBUTING`-level "anatomy of a skill" doc** at `unified-suite/` root that shows the canonical folder shape (`SKILL.md` + `references/` + optional `scripts/`/`templates/` + mandatory eval case) — making the structure reproducible by contributors instead of tribal.

### 10.3 What to explicitly NOT change

- Don't flatten `archives/<skill>/` — the per-skill folder is the spec-correct unit and enables progressive disclosure.
- Don't merge the Node and PowerShell toolchains — the split is a deliberate portability decision (just test their parity per F3).
- Don't move `vendor/caveman/` into source — it's correctly fenced as provenance.
- Don't commit `dist/` — current `.gitignore` behavior is correct.

### 10.4 Target tree (illustrative)

```
repo-root/
├── README.md                ← + "Repository layout" section / map
├── REPOSITORY_MAP.md        ← NEW: every path's role, generated vs authored
├── LICENSE.md               ← + license-map header
├── package.json             ← + "test" script (Phase 1)
├── docs/                     ← repo-level governance (architecture, benchmark, license, quality matrix, THIS audit)
├── tools/                    ← cross-platform Node CLI (+ unit tests)
├── container/                ← CAP smoke Dockerfile
├── reports/                  ← generated evidence (tracked: current set only)
├── dist/                     ← generated release packages (git-ignored)
├── vendor/caveman/           ← MIT provenance (fenced, attributed)
└── unified-suite/            ← CANONICAL PRODUCT SOURCE
    ├── README.md / INDEX.md / MANIFEST.json   ← authored contracts
    ├── docs/                 ← suite docs (platform quickstarts, license-compliance)
    ├── policy/  (or kept at root, labeled)    ← AGENTS/CONVENTIONS/SECURITY/WORKSPACE_POLICY/GLOBAL_CONTROLLER
    ├── hosts/   (or labeled in place)         ← GENERATED host entrypoints (CLAUDE/CODEX/GEMINI/.cursor/.windsurf/…)
    ├── adapters/             ← GENERATED adapter notes (+ "do not edit" banner)
    ├── archives/<skill>/     ← SKILL.md + references/ (+ scripts/ + eval case)
    ├── evals/                ← routing goldens (≥1 per skill; generated from skill examples)
    ├── templates/ playbooks/ categories/
    └── tools/                ← PowerShell release-authoritative gate (+ Pester tests)
```

The net effect: a contributor can open the repo and, without reading prose, see **what is product, what is generated, what is provenance, and where a new skill + its test go**.
