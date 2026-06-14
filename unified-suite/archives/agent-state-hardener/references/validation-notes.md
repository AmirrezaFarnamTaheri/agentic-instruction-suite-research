# Validation Notes: Agent State Hardener

## Required Checks

1. Dry-run inspect before apply.
2. JSONC settings must parse after comment stripping.
3. Hook entries must retain only valid command or agent hooks.
4. Orphaned managed hook commands may be pruned only when their target script is absent.
5. Flag files must be read and written through symlink-safe logic with an explicit allowed-value list.

## Reporting Rules

Report counts, keys, basenames, and markers. Do not print raw settings values unless the user specifically asks and secrets have been checked/redacted.

