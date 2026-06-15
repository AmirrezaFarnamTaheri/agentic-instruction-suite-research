# Report Index — Portable Coding-Agent Skill Suite

Consolidated audit trail. Read in this order.

| # | Document | Scope |
|---|---|---|
| 1 | `reports/PRODUCTION_AUDIT_2026-06-15.md` | Core production audit — findings F1–F14, plan to v1.3.0, structure cleanup, official base-spec compliance (100%). |
| 2 | `reports/DEEP_AUDIT_ADDENDUM_2026-06-15.md` | Independent verification of #1 + net-new N1–N6 (SAST, CoC, dummy values, npm trusted publishing, experimental allowed-tools). |
| 3 | `reports/PEER_BENCHMARK_2026-06-15.md` | 7 peer repos + official vendor docs (Anthropic/OpenAI/Google/Cursor/Amazon); portable patterns; net-new N7–N15; what's missed (hooks, profiles, agents, commands). |
| 4 | `reports/validation_report.md`, `final_report.{md,json}`, `sbom.spdx.json` | Project-generated release evidence (self-attested; CI should re-author). |

## The 3 moves that matter most (cross-cutting conclusion)
1. **Enforce, don't just describe** — ship a runtime **hooks** matrix (N12) so the suite's safety model actually fires. *Biggest missed capability.*
2. **Expose + measure** — a user-facing **`detect` CLI** (N8) + a reproducible **3-arm benchmark** (F1/N11). Stop asserting quality.
3. **Cover the rest with proven scaffolding** — eval coverage to 100% (F1, Anthropic's prescribed eval-first method), `npm test` (F2), SAST/lint/governance (N1/N2/N10), SHA-pinned actions + npm trusted-publishing provenance (F8/N4), use-case install profiles (N13), and an explicit license revisit (F11 — 5/7 peers permissive).

## Consolidated finding count
- F1–F14 (production audit) · N1–N6 (addendum) · N7–N15 (peer benchmark) = **29 tracked findings**, all process/verification/governance — **architecture remains sound and standard-aligned**.
