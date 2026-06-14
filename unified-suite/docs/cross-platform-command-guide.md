# Cross-Platform Command Guide

Use native commands for the detected shell. Avoid PowerShell aliases that look like POSIX tools. Prefer read-only probes before changes.

Fallback entries are not success states. If no native command or tool equivalent can validate the step, pause and request explicit manual confirmation before continuing.

| Operation | POSIX | PowerShell |
|---|---|---|
| List files | `find . -type f` | `Get-ChildItem -Recurse -File` |
| Read prefix | `sed -n '1,160p' file` | `Get-Content -Path file -TotalCount 160` |
| Search | `grep -RIn "text" .` | `Get-ChildItem -Recurse -File | Select-String -Pattern "text"` |
