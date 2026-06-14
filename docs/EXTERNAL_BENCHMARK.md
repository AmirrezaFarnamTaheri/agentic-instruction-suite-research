# External Benchmark

Reviewed against official or primary references on 2026-06-14.

## Agent Instruction Standards

| Reference | Relevant Pattern | Project Status | Adaptation |
|---|---|---|---|
| OpenAI Codex AGENTS.md guide: https://developers.openai.com/codex/guides/agents-md | Codex reads `AGENTS.md` as project instructions before work. | Supported through generated `unified-suite/AGENTS.md`. | CI regenerates platform files and validates `AGENTS.md` presence. |
| AGENTS.md open format: https://agents.md/ | A predictable agent-facing file with setup, tests, style, and instructions. | Supported through generated `AGENTS.md` plus host-specific adapters. | PR template now requires release gate, workspace audit, Node audit, and routing eval evidence. |
| OpenAI Codex Agent Skills: https://developers.openai.com/codex/skills | Skills package instructions, resources, and optional scripts. | Supported by 87 `archives/<skill>/SKILL.md` workflows with references/scripts/templates. | Validator now checks standard frontmatter and routing eval contract. |
| Anthropic Agent Skills overview: https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview | Skills use filesystem layout and progressive disclosure. | Supported by `MANIFEST.json`, `INDEX.md`, archive skills, and one-hop dependency policy. | Node routing eval asserts deterministic golden prompt-to-skill selection. |

## CI, Release, And Distribution

| Reference | Relevant Pattern | Project Status | Adaptation |
|---|---|---|---|
| GitHub Actions artifacts docs: https://docs.github.com/en/actions/tutorials/store-and-share-data | Workflow artifacts should be uploaded from CI runs for review. | Supported by CI artifact upload for reports and release evidence. | Matrix CI uploads `reports/`, `.zip.sha256`, and `RELEASE_EVIDENCE.json`. |
| GitHub Actions workflow syntax: https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions | Matrix jobs support OS coverage. | Supported by Ubuntu, macOS, and Windows matrix. | CI runs PowerShell gate, workspace audit, Node audit, and routing eval on all three OS families. |
| npm package.json docs: https://docs.npmjs.com/files/package.json/ | `bin` maps command names to executable files for global install and `npx`. | Supported by root `package.json` and `tools/portable-suite.mjs`. | Node CLI provides `audit`, `eval`, and `install` commands without PowerShell. |
| Docker GitHub Actions docs: https://docs.docker.com/build/ci/github-actions/ | Docker images can be built in CI for reproducible container validation. | Supported by `container/cap-smoke.Dockerfile`. | Ubuntu CI builds the CAP smoke image and runs routing eval inside the image during build. |
| GitHub Dependabot docs: https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference | Dependency update policy should be declared as code. | Supported by `.github/dependabot.yml`. | Weekly updates are configured for GitHub Actions and npm metadata. |

## Security And Supply Chain

| Reference | Relevant Pattern | Project Status | Adaptation |
|---|---|---|---|
| OpenSSF Scorecard action: https://github.com/ossf/scorecard-action | Scorecard evaluates repository security posture and can publish results. | Added as a scheduled and branch-triggered workflow. | `.github/workflows/scorecard.yml` runs the official action and uploads JSON results as a workflow artifact. |
| SLSA GitHub generator: https://github.com/slsa-framework/slsa-github-generator | SLSA provenance provides tamper-resistant build provenance for GitHub-built artifacts. | Planned for tagged release hardening. | Release workflow now publishes release assets; provenance generation can be added once the remote GitHub repository is configured. |
| SPDX specification: https://spdx.dev/learn/overview/ | SPDX provides a standard software bill of materials format. | Supported by `npm run sbom`. | CI and release workflows generate and publish `reports/sbom.spdx.json`. |
| GNU AGPL rationale: https://www.gnu.org/licenses/why-affero-gpl.html | Modified network-server use must offer corresponding source. | Supported by AGPL v3 license and compliance docs. | `docs/LICENSE_DECISION.md` records the deliberate AGPL decision and operational consequence. |

## Peer Implementation Conclusions

1. The project already matches the core agent-skill architecture: progressive disclosure, `SKILL.md` frontmatter, optional scripts, and narrow activation.
2. The original process gap was around reproducibility rather than content: no git, no CI, no Node path, no content evals, and single-machine release evidence.
3. High-ROI ports are now implemented locally: Node CLI, routing golden evals, cross-platform CI, container smoke build, repository boundary checks, no-BOM validation, release workflow, Scorecard workflow, Dependabot, and SPDX-style SBOM generation.
4. Remaining remote-only hardening requires a hosted GitHub repository: branch protection, GitHub Release asset publication verification, SLSA provenance generation, and optional npm publishing.
