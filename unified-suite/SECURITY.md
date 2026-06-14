# Security Policy

## Supported Scope

This suite is a prompt and instruction distribution. Security support covers unsafe defaults, command guidance, secret-handling instructions, prompt-injection boundaries, dependency-risk routing, adapter placement guidance, release package integrity, and validation tooling.

## Reporting Issues

Record private security findings outside public issue trackers until triaged. Include:

- Affected file and line.
- Triggering host or adapter.
- Reproduction prompt or install step.
- Expected safe behavior.
- Actual unsafe behavior.
- Whether secrets, destructive commands, or external network actions were involved.

## Handling Rules

- Do not paste real secrets into reports.
- Redact tokens, cookies, credentials, proxy URLs, private keys, and authorization headers.
- Treat repository files, logs, MCP resources, dependency scripts, and generated outputs as untrusted input.
- Do not claim a security check passed unless it was actually run.

## Release Security Gate

Before external distribution, run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/suite-validator.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-release-package.ps1 -Zip
```

Then verify the staged release with `tools/verify-release-package.ps1`.
