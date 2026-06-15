# Peer Benchmark — 7 Comparable Repos

**Date:** 2026-06-15 · **Method:** fetched each repo, extracted structure/license/tooling, mapped portable patterns onto this suite's open findings (F1–F14, N1–N6).
**One URL was mistyped** (`ECChttps://…`) — read as `affaan-m/ECC` + `rohitg00/agentmemory`.

---

## 1. The comparables at a glance

| Repo | ★ | License | What it is | Closest to this suite on… |
|---|---|---|---|---|
| **JuliusBrussee/caveman** | 69.4k | MIT | The donor. Output-compression skill across 30+ hosts | everything — it's the upstream |
| **pewdiepie-archdaemon/odysseus** | 68.4k | **AGPL-3.0** | Self-hosted AI workspace (app) | the AGPL license choice |
| **pbakaus/impeccable** | 28k | Apache-2.0 | Design skill: 1 skill + 23 commands + deterministic linter CLI | skill+CLI+multi-host packaging |
| **affaan-m/ECC** | — | MIT | "Agent harness perf system": skills, instincts, memory, security | breadth + governance depth |
| **rohitg00/agentmemory** | — | Apache-2.0 | Persistent memory for agents, benchmark-driven | benchmarks + real memory subsystem |
| **ruvnet/ruflo** | — | MIT | Agent meta-harness: swarms, memory, RAG | verification artifacts + subagents |
| **VoltAgent/awesome-design-md** | 75 | MIT | Curated DESIGN.md collection (Google Stitch format) | the AGENTS.md/DESIGN.md convention |

**License signal:** 5 of 7 peers are **MIT/Apache-2.0**; only odysseus (a *hosted workspace app*, not a copy-in artifact) is AGPL. This is direct evidence for finding **F11/N-license**: for a *copy-into-your-repo skill distribution*, the ecosystem norm is permissive. AGPL fits apps you host, not instructions others embed.

---

## 2. What to port, mapped to open findings

### From caveman (the donor — re-adopt what the fork dropped)
- **Published benchmark table + reproduction script** (`benchmarks/` with real Claude-API token counts, a per-task % table, and a **3-arm honest eval**: baseline / "answer concisely" / skill — so the delta isn't gamed). → Directly upgrades **F1/F4**: don't just assert routing PASS, publish a reproducible scorecard. Adopt the 3-arm honesty pattern.
- **`skills-lock.json`** — a lockfile pinning installed skill versions. → New idea for the suite: a lock/integrity manifest so installs are reproducible and tamper-evident.
- **`install.sh` + `install.ps1`** dual installers + statusline badge. → Closes **F10/N-install**: cross-platform install front door the suite still lacks in Node form.

### From impeccable (closest functional peer)
- **Deterministic linter CLI** (`npx impeccable detect`, regex rules + optional LLM pass, **no API key**). → The suite already has a 23-invariant validator; expose it as a **user-facing `portable-suite detect`** that scores a target repo's agent setup. High-value, low-cost, and it's the move that turned impeccable from "a skill" into "a tool." Maps to **F2/F6**.
- **Per-tool `dist/` bundles + download website.** → Ship ready-to-extract bundles per host (`dist/cursor/`, `dist/claude-code/`, …) instead of one generic zip. Improves **F10/distribution**.
- **`pin <command>`** to mint standalone shortcuts; **`NOTICE.md`** attribution pattern (it also builds on Anthropic frontend-design). Clean precedent for the suite's THIRD_PARTY_NOTICES.

### From ECC (governance + lint depth, broadest host coverage)
- **Full lint/commit governance stack:** `eslint.config.js`, `.markdownlint.json`, `commitlint.config.js`, plus `CODE_OF_CONDUCT.md`, `EVALUATION.md`, `TROUBLESHOOTING.md`, `RULES.md`. → Closes **N1 (SAST/lint) + N2 (CoC/governance)** with named, proven configs. Add ESLint for `portable-suite.mjs`, markdownlint for the 87 SKILL.md, commitlint for the conventional-commit discipline the suite already preaches.
- **Widest host matrix** (`.zed/.qwen/.trae/.vscode/.codebuddy/.kiro/.opencode`). → The suite covers ~9 hosts; ECC shows ~14. Expands the adapter set if reach matters.
- **i18n README (`README.zh-CN.md`)** and **`REPO-ASSESSMENT.md`** (a self-audit doc, exactly like this suite's reports). Validates the suite's report-driven approach.

### From agentmemory (benchmark-first + real memory)
- **`GOVERNANCE.md` + `MAINTAINERS.md` + `ROADMAP.md`** trio. → Standard OSS governance the suite is missing; pairs with N2.
- **Benchmark-driven positioning** ("#1 … based on real-world benchmarks", `benchmark/` dir). → Reinforces: lead the README with a measured number, not a claim.
- **Real persistent-memory subsystem** (not a static comment). → Directly addresses **F7**: the suite's telemetry is a static markdown block; agentmemory shows what a genuine memory/telemetry layer looks like if the suite wants to make that claim real.
- **TS toolchain** (`tsdown.config.ts`, `tsconfig.json`, `packages/` monorepo). → If the Node CLI grows, TypeScript + a `packages/` split is the peer norm.

### From ruflo (verification + orchestration)
- **`verification/` dir + `verification.md`** — formal, separate verification artifacts beyond a single RELEASE_EVIDENCE.json. → Enriches **F4** (independent, structured release evidence).
- **`.githooks/`** — local pre-commit gate. → "Make mess impossible to re-commit" (my earlier cleanliness guardrail): wire the audit/eval as a git pre-commit hook, not just CI.
- **Swarm / subagent orchestration + RAG over the corpus.** → Elevation idea: a RAG index over the 87 skills for semantic routing, and subagent playbooks — both beyond current scope but on the frontier these peers occupy.

### From awesome-design-md (convention)
- **AGENTS.md (how to build) vs DESIGN.md (how it looks) split**, and a **9-section DESIGN.md schema** (Google Stitch format). → If the suite's UI/frontend skills ever emit design guidance, adopt the standard DESIGN.md schema rather than a bespoke one. Also the **awesome-list curation + shields badges** (skill count, last-update) as a lightweight credibility surface.

---

## 3. Net-new findings surfaced by the benchmark

- **N7 — No lockfile / integrity manifest for installs.** caveman ships `skills-lock.json`; the suite has none. Add a lock so `install --apply` is reproducible and verifiable.
- **N8 — Validator is internal-only.** Every functional peer (impeccable especially) exposes its checks as a **user-facing CLI command**. The suite's strongest asset (the 23-invariant validator) is hidden behind release tooling. Expose `portable-suite detect <target>`.
- **N9 — No local git hooks.** ruflo/`.githooks` + ECC commit tooling show pre-commit enforcement is standard; the suite relies on CI only.
- **N10 — Governance trio missing** (GOVERNANCE/MAINTAINERS/ROADMAP) — present in agentmemory/ECC, absent here (extends N2).
- **N11 — README leads with claims, peers lead with measured benchmarks.** caveman/agentmemory headline a reproducible number; the suite should too once F1 coverage exists.

---

## 4. Priority ports (highest ROI first)

1. **Expose the validator as `portable-suite detect`** (from impeccable) — turns the suite's best asset into a product surface. *(N8, F2/F6)*
2. **Publish a reproducible benchmark/eval scorecard** with a 3-arm honest harness (from caveman/agentmemory) — replaces assertion with measurement. *(F1/F4, N11)*
3. **Add the lint/governance stack** — ESLint + markdownlint + commitlint + CODE_OF_CONDUCT + GOVERNANCE/MAINTAINERS/ROADMAP (from ECC/agentmemory). *(N1/N2/N10)*
4. **Ship per-host `dist/` bundles + dual installers + `skills-lock.json`** (from impeccable/caveman). *(F10, N7)*
5. **Add `.githooks/` pre-commit gate + a `verification/` artifact set** (from ruflo). *(N9, F4)*
6. **Re-decide license against the permissive-peer norm** — 5/7 peers MIT/Apache; AGPL is the outlier and only odysseus (a hosted app) shares it. *(F11)*

---

## 5. Bottom line
The suite's architecture already sits with the best of this cohort — its gaps are exactly the *product-surface, measurement, and governance* layers these peers have built. The single highest-leverage move, seen across impeccable + caveman + agentmemory, is the same: **stop asserting quality and start exposing + measuring it** (a public `detect` CLI + a reproducible benchmark). Everything else is proven, copy-adaptable scaffolding.

*Repos reviewed:* [caveman](https://github.com/JuliusBrussee/caveman) · [impeccable](https://github.com/pbakaus/impeccable) · [awesome-design-md](https://github.com/VoltAgent/awesome-design-md) · [ECC](https://github.com/affaan-m/ECC) · [agentmemory](https://github.com/rohitg00/agentmemory) · [odysseus](https://github.com/pewdiepie-archdaemon/odysseus) · [ruflo](https://github.com/ruvnet/ruflo)

---

## 6. Official vendor-doc cross-check (Anthropic · OpenAI · Google · Cursor · Amazon)

Verified the suite's conformance claims against primary vendor docs, not summaries.

- **O1 — Anthropic prescribes eval-FIRST, incremental skill dev.** Official best-practices: *"Start with evaluation — identify capability gaps via representative tasks, then build skills incrementally."* This makes **F1 (17% eval coverage)** not a nice-to-have but a deviation from the *vendor-recommended methodology*. Description must state *what + when* (suite complies). [Anthropic best-practices](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/best-practices) · [Anthropic blog](https://claude.com/blog/equipping-agents-for-the-real-world-with-agent-skills)
- **O2 — Cursor natively added Agent Skills in v2.4 (Jan 2026).** The suite's frontmatter still says `cursor: adapter_needed` — that is now likely **stale**; Cursor reads `SKILL.md` directly and supports custom commands + **hooks**. → Concrete instance of **F6** (compatibility claims unverified): re-test against current host versions and upgrade `adapter_needed`→`compatible` where true. Cursor also supports **hooks** the suite doesn't ship. [Cursor skills docs](https://cursor.com/docs/skills)
- **O3 — `~/.agents/skills/` is the emerging cross-vendor install path.** Gemini CLI treats `.agents/skills/` as an official alias; caveman, impeccable, and ECC all install there. The suite installs only to host-specific dirs. → Adopt `.agents/skills/` as a canonical install target to cover many hosts at once. [Gemini CLI skills](https://geminicli.com/docs/cli/skills/)
- **O4 — Kiro "steering" + Gemini "consent" formalize the suite's prose model.** Kiro steering files have always-on/auto/manual modes — a 1:1 match for the suite's `always_apply` + typed edges. Gemini shows a **consent prompt with directory access** on activation — which is exactly where the official **`allowed-tools`** field (N5) plugs in. → Wiring `allowed-tools` turns the suite's prose `risk_level` into an enforced boundary the vendors' loaders actually honor. [Kiro steering](https://aws.amazon.com/documentation-overview/kiro/)
- **O5 — Host coverage gap vs official ecosystem.** Vendors/peers now target Kiro, Zed, Qwen, Trae, VS Code Copilot (`.github/skills/`), Codex (`.agents/skills/`). The suite covers ~9 hosts and lacks Kiro/Zed/Qwen/Trae. → Expand adapters (cheap, doc-driven) if reach is a goal.

**Cross-check verdict:** the suite is spec-aligned with every major vendor's model, but two claims are drifting against *current* vendor releases (Cursor `adapter_needed`, no `allowed-tools` despite Gemini/Anthropic consent models), and the official Anthropic methodology elevates the eval-coverage gap from "should" to "the vendor's prescribed way." All fixable with doc-driven edits, no redesign.

---

## 7. Deep dive — what's MISSED (capabilities the suite lacks entirely)

Read beyond READMEs into eval/governance internals. (Limitation: GitHub `/tree/` file listings are JS-rendered, so WebFetch can't enumerate every internal file without a browser; this section is built from rendered docs — notably ECC's `EVALUATION.md` — plus README structure.)

**ECC is far larger than its README implied** — it is "everything-claude-code" **v1.9.0, 187k★**: 28 agents · 116 skills · 59 commands · 12 language rule sets · 9 JSON schemas · 46+ Node CLIs · **58 test files** · 5 install profiles. That exposes whole *categories* the suite doesn't have:

| Missed capability | Seen in | Suite today | Port |
|---|---|---|---|
| **Agent lifecycle HOOKS** (PreToolUse dangerous-cmd block `rm -rf`/force-push, PostToolUse auto-format, SessionStart, Stop git-hygiene, cost tracking, session-eval capture, MCP-health) | ECC, caveman (Stop hook), Cursor (hooks) | **none** — safety is *prose only* ("hard-halt fallback") | **HIGHEST.** The suite *describes* safety it never *enforces*. Ship a `hooks.json` matrix so the dangerous-command/validation gates actually fire at runtime. This is the gap between "the skill says don't" and "the harness won't." |
| **Use-case install profiles** (core / developer / security / research / full) | ECC | host-profiles only (codex/cursor/…) | Layer capability bundles on top of host profiles so users install a curated subset, not all 87 |
| **Subagent layer** (28 specialized agents: planner, code-reviewer, security-reviewer, tdd-guide, language reviewers/build-resolvers) | ECC, ruflo (swarms) | skills only, no agent tier | Add an `agents/` tier for multi-step orchestration the single-skill router can't express |
| **Slash-command surface** | impeccable (23), ECC (59) | skills + few commands | Expose high-value skills as `/commands` (`/audit`, `/plan`, `/tdd`, `/quality-gate`) — the discoverable UX peers lead with |
| **58 test files / language rule packs** | ECC | 0 tests (F2) | Confirms F2 is the cohort outlier; also optional per-language rule packs |
| **Stop-hook git-hygiene** ("block session end if uncommitted/unpushed") | ECC, caveman | none | Cheap, high-value local enforcement (pairs with N9 `.githooks/`) |

### Per-repo "what to take" (final)
- **caveman:** 3-arm honest eval harness · reproducible benchmark table · `skills-lock.json` · dual installers · statusline/cost badge · Stop hook.
- **impeccable:** deterministic **`detect` CLI** (no API key) · 23 slash commands · per-host `dist/` bundles + website · `pin` shortcuts · `NOTICE.md`.
- **ECC:** **hook matrix** · use-case install profiles · agent tier · 59 commands · lint/commit governance (eslint/markdownlint/commitlint) · CODE_OF_CONDUCT · EVALUATION.md/TROUBLESHOOTING.md · i18n README · self-assessment doc pattern.
- **agentmemory:** benchmark-first positioning · GOVERNANCE/MAINTAINERS/ROADMAP · real persistent-memory subsystem (fixes static telemetry F7) · TS monorepo (`packages/`, tsdown).
- **ruflo:** `verification/` + `verification.md` · `.githooks/` pre-commit gate · swarm/subagent orchestration · RAG over the corpus.
- **odysseus:** evidence that AGPL suits *hosted apps*, not copy-in artifacts (reinforces license revisit).
- **awesome-design-md:** AGENTS.md-vs-DESIGN.md split · standard 9-section DESIGN.md schema · awesome-list curation + shields badges.

### Final net-new findings
- **N12 — No runtime hooks.** The suite's entire safety model is advisory text; every serious peer enforces via hooks. Biggest missed capability.
- **N13 — No use-case install profiles** (only host profiles).
- **N14 — No agent/subagent tier** for multi-step orchestration.
- **N15 — Thin slash-command surface** vs peers' 23–59.
