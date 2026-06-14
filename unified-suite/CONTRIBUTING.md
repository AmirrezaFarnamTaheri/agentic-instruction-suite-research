# Contributing

## Canonical Source

`MANIFEST.json`, `archives/`, `WORKSPACE_POLICY.md`, and platform generator scripts are canonical. Generated platform files should be regenerated rather than hand-edited when shared behavior changes.

## Change Workflow

1. Make the smallest scoped edit.
2. Update manifest routing, typed dependency edges, index, categories, docs, and platform outputs when relevant.
3. Run `tools/generate-platform-packages.ps1` if platform entrypoints are affected.
4. Run `tools/suite-validator.ps1`.
5. Run `tools/smoke-test-harness.ps1`.
6. For release changes, run `tools/build-release-package.ps1 -Zip` and `tools/verify-release-package.ps1`.

## License Expectations

Contributions are accepted under the GNU Affero General Public License v3.0. Do not add files with incompatible license terms, and include source-availability notes when a change affects hosted, network-accessible use.

## Skill Authoring Rules

- Keep `SKILL.md` under 500 lines.
- Put heavy references under `references/`.
- Include inherited suite rules, command matrix, Atomic Logical Deltas, safety rules, validation checklist, and telemetry block.
- Use typed dependencies: `prerequisite`, `consult`, `safety_gate`, `postcheck`.
- Never introduce recursive prerequisite chains.

## Review Checklist

- No unapproved destructive command guidance.
- No secret exposure.
- No stale production-readiness claims.
- No platform-specific instructions inside the wrong adapter.
- No validation claims without evidence.

