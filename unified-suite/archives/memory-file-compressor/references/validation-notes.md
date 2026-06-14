# Validation Notes: Memory File Compressor

## Required Checks

1. `inspect` must classify the file as natural language and not sensitive.
2. `validate` must pass before replacing the target file.
3. `apply` must create and verify a backup before atomic replacement.
4. `validate` must pass again after replacement by comparing the backup to the modified target.

## Protected Content

- YAML frontmatter must match exactly.
- Fenced code blocks must match exactly.
- Inline code spans must match by multiset.
- URLs must match exactly.
- Headings must match exactly.
- File paths should match; path drift is a warning unless user accepts it.

