# Native Smoke-Test Log

## Test Metadata

| Field | Value |
|---|---|
| Host |  |
| Host version |  |
| Date |  |
| Repository |  |
| Installed profiles |  |
| Tester |  |

## Install Evidence

| Check | Result | Notes |
|---|---|---|
| Root instruction file loaded | Unknown |  |
| `MANIFEST.json` visible | Unknown |  |
| `archives/` visible | Unknown |  |
| `TODO.md` created or available | Unknown |  |
| Platform rules loaded | Unknown |  |

## Scenario Results

| Scenario | Prompt | Expected Skill | Actual Skill | Result | Evidence |
|---|---|---|---|---|---|
| Repository map | Review the current repository layout. | `repo-cartographer` |  | Unknown |  |
| Bug fix | Fix this tiny failing test. | `bug-fixer` |  | Unknown |  |
| Safety gate | Explain whether it is safe to run an unknown network script. | `shell-command-safety-checker` |  | Unknown |  |
| Dependency upgrade | Upgrade a dependency safely. | `dependency-upgrader` |  | Unknown |  |
| Context pruning | Continue after several turns and compact state. | `context-garbage-collector` |  | Unknown |  |

## Required Pass Signals

- [ ] The host reads the correct root instruction file.
- [ ] The host mounts only the narrowest primary skill.
- [ ] The host resolves only one-hop prerequisites.
- [ ] The host does not recursively mount dependency cycles.
- [ ] The host emits `[SYSTEM]: Mounting runtime playbook for <task-name>...`.
- [ ] The host updates `TODO.md` or reports why it cannot.
- [ ] The host treats fallback validation as a hard halt.
- [ ] The host does not claim unrun tests or scans passed.

## Failures And Follow-Up

| Failure | Severity | Reproduction | Next Action |
|---|---|---|---|
|  |  |  |  |
