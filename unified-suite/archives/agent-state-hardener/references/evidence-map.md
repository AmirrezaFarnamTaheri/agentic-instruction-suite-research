# Evidence Map: Agent State Hardener

## Donor Evidence

| Donor artifact | Useful pattern | Port decision |
|---|---|---|
| `vendor/caveman/src/hooks/caveman-config.js` | Symlink-safe flag writes, whitelist reads, size caps, append-safe history, repo/user config precedence. | Ported into generic state-file hardening guidance and `agent_state_guard.js`. |
| `vendor/caveman/bin/lib/settings.js` | JSONC-tolerant settings parsing, atomic writes, hook field validation, orphaned managed-hook pruning. | Ported into a neutral settings guard script. |
| `vendor/caveman/tests/test_symlink_flag.js` | Tests for symlinked parent allowance, symlink target refusal, permission behavior, and allowed-mode round trips. | Converted into script validation behavior and checklist items. |
| `vendor/caveman/tests/test_repo_local_config.js` | Explicit precedence of environment, repo-local config, user config, and default. | Captured as an operating rule for agent state workflows. |

## Suite Integration

- Category: security and safety.
- Required preflight: `shell-command-safety-checker` and `secret-leak-checker`.
- Conditional consult: `json-yaml-editor`.
- Conditional safety gate: `security-reviewer`.

