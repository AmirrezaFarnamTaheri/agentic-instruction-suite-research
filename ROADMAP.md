# Project Roadmap

This document outlines the current plan and vision for the Portable Coding-Agent Skill Suite.

## Current Version (v1.2.0)
- Canonical product source under `unified-suite/`.
- Cross-platform Node and PowerShell release verification.
- SPDX-style SBOM generation and validation.
- Initial matrix of 87 instruction skills.

## Short-Term Goals (v1.3.0)
- Achieve 100% routing eval test coverage (done).
- Guard toolchain code and add unit tests (done).
- Establish static analysis and secret scanning via GitHub Actions (done).
- Re-pin all actions to full commit SHAs for supply-chain security.
- Standardize OSS governance files (CoC, issue templates, roadmap).

## Medium-Term Goals (v1.4.0)
- **Runtime Hooks Matrix**: Introduce executable agent hooks (pre/post tool execution safety checks) so safety guidelines are programmatically enforced.
- **`portable-suite detect` CLI**: Expose the validator CLI as a user-facing command to audit target repositories.
- **Install Profiles**: Group skills into functional profiles (e.g. dev, security, research) rather than just host-specific maps.

## Long-Term Vision
- Semantic RAG-based routing over the skill corpus.
- Deep integration with multi-agent orchestration frameworks.
- Community-contributed adapters for new IDEs and coding agents.
