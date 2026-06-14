# Authoring Guide

New skills must include frontmatter, compatibility, risk level, read-before-execution, max line budget, telemetry ID, workflow, command matrix, Atomic Logical Deltas, safety rules, validation checklist, and references.

Keep `SKILL.md` under 500 lines. Put heavy examples, evidence, and templates under `references/`. Update `MANIFEST.json`, `INDEX.md`, categories, and validator expectations together.

## Release Checklist

- Add the archive folder and references.
- Add the manifest registry entry with typed dependency edges.
- Add category and index references.
- Run the suite validator.
- Run at least one host smoke test if the skill changes routing or safety behavior.

