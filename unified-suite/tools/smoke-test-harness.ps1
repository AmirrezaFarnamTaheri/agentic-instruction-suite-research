param(
  [string]$SuiteRoot = (Split-Path -Parent $PSScriptRoot),
  [string]$OutDir = (Join-Path ([IO.Path]::GetTempPath()) 'agentic-suite-smoke')
)

$ErrorActionPreference = 'Stop'
$root = Resolve-Path -LiteralPath $SuiteRoot
if (Test-Path -LiteralPath $OutDir) { Remove-Item -LiteralPath $OutDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

function Convert-ToolJson {
  param(
    [string]$Name,
    [object[]]$Output
  )
  $text = ($Output | ForEach-Object { [string]$_ }) -join "`n"
  try {
    return $text | ConvertFrom-Json -ErrorAction Stop
  } catch {
    throw "$Name did not emit valid JSON. Output: $text"
  }
}

function Set-Utf8NoBom {
  param(
    [string]$Path,
    [string]$Value
  )
  $encoding = [Text.UTF8Encoding]::new($false)
  [IO.File]::WriteAllText($Path, $Value, $encoding)
}

$copyItems = @(
  'GLOBAL_CONTROLLER.md','WORKSPACE_POLICY.md','MANIFEST.json','AGENTS.md','CLAUDE.md','GEMINI.md','CODEX.md','CONVENTIONS.md','archives','.cursor','.clinerules','.windsurf','.openhands','templates'
)
foreach ($item in $copyItems) {
  $src = Join-Path $root $item
  if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination $OutDir -Recurse -Force }
}
Copy-Item -LiteralPath (Join-Path $root 'templates/TODO.md') -Destination (Join-Path $OutDir 'TODO.md') -Force

$manifest = Get-Content -LiteralPath (Join-Path $OutDir 'MANIFEST.json') -Raw | ConvertFrom-Json
$bug = @($manifest.registry | Where-Object id -eq 'bug-fixer')[0]
if ($null -eq $bug) { throw 'bug-fixer route missing from manifest' }
if ('bug-fixer' -notin @($bug.trigger_keywords)) { throw 'bug-fixer routing anchor missing from trigger keywords' }
if ('bug-reproducer' -notin @($bug.dependencies)) { throw 'bug-fixer prerequisite missing or not acyclic' }
$skillPath = Join-Path $OutDir ($bug.path -replace '/', [IO.Path]::DirectorySeparatorChar)
if (-not (Test-Path -LiteralPath $skillPath)) { throw "bug-fixer skill missing at $skillPath" }
$skill = Get-Content -LiteralPath $skillPath -Raw
if ($skill -notmatch 'Fallback entries are hard halt conditions') { throw 'fallback hard-halt inheritance missing in copied skill' }
if ($skill -notmatch 'Dependency mounting is non-recursive') { throw 'non-recursive dependency rule missing in copied skill' }

$sentinel = '[SYSTEM]: Mounting runtime playbook for <task-name>...'
foreach ($file in @('GLOBAL_CONTROLLER.md','CLAUDE.md')) {
  $raw = Get-Content -LiteralPath (Join-Path $OutDir $file) -Raw
  if ($raw -notmatch [regex]::Escape($sentinel)) { throw "sentinel missing in $file" }
}

$python = Get-Command python -ErrorAction SilentlyContinue
$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $python) { throw 'python is required for memory-file-compressor smoke test' }
if (-not $node) { throw 'node is required for MCP and agent-state smoke tests' }

$scriptSmokeRoot = Join-Path $OutDir '.tmp\script-smoke'
New-Item -ItemType Directory -Force -Path $scriptSmokeRoot | Out-Null

$memoryScript = Join-Path $OutDir 'archives\memory-file-compressor\scripts\memory_file_guard.py'
$memoryOriginal = Join-Path $scriptSmokeRoot 'memory.md'
$memoryCandidate = Join-Path $scriptSmokeRoot 'memory.compact.md'
$memoryOriginalText = @'
---
title: Release Memory
---
# Memory Log
This verbose note explains that release operators should keep `AGENTS.md` aligned with `MANIFEST.json` and preserve all referenced URLs and paths.
- Keep `AGENTS.md` aligned with `MANIFEST.json`.
- Preserve https://example.com/docs and C:\repo\file.txt.

```powershell
Write-Host "ok"
```
'@
$memoryCandidateText = @'
---
title: Release Memory
---
# Memory Log
Release operators keep `AGENTS.md` aligned with `MANIFEST.json`.
- Keep `AGENTS.md` aligned with `MANIFEST.json`.
- Preserve https://example.com/docs and C:\repo\file.txt.

```powershell
Write-Host "ok"
```
'@
Set-Utf8NoBom -Path $memoryOriginal -Value $memoryOriginalText
Set-Utf8NoBom -Path $memoryCandidate -Value $memoryCandidateText
$memoryOut = & $python.Source $memoryScript validate $memoryOriginal $memoryCandidate 2>&1
if ($LASTEXITCODE -ne 0) { throw "memory-file-compressor smoke failed: $($memoryOut -join ' ')" }
$memoryJson = Convert-ToolJson 'memory-file-compressor' $memoryOut
if (-not $memoryJson.valid) { throw "memory-file-compressor rejected valid compact candidate: $($memoryOut -join ' ')" }

$mcpScript = Join-Path $OutDir 'archives\mcp-description-compressor\scripts\compress_mcp_descriptions.js'
$mcpPayload = @'
{
  "result": {
    "tools": [
      {
        "name": "get_weather",
        "description": "Please kindly provide the city name in order to retrieve the current weather report for https://example.com/api without changing get_weather(city)."
      }
    ]
  }
}
'@
$mcpOut = $mcpPayload | & $node.Source $mcpScript --fields description 2>&1
if ($LASTEXITCODE -ne 0) { throw "mcp-description-compressor smoke failed: $($mcpOut -join ' ')" }
$mcpJson = Convert-ToolJson 'mcp-description-compressor' $mcpOut
if ($mcpJson.mode -ne 'json' -or $mcpJson.stats.fieldsChanged -lt 1 -or $mcpJson.stats.bytesSaved -le 0) {
  throw "mcp-description-compressor did not compress JSON description field: $($mcpOut -join ' ')"
}

$stateScript = Join-Path $OutDir 'archives\agent-state-hardener\scripts\agent_state_guard.js'
$settingsPath = Join-Path $scriptSmokeRoot 'settings.jsonc'
$realHook = Join-Path $scriptSmokeRoot 'real-hook.js'
Set-Utf8NoBom -Path $realHook -Value 'console.log("ok");'
$settingsText = @'
{
  // JSONC is expected in local agent settings.
  "hooks": {
    "PostToolUse": [
      { "hooks": [ { "type": "command", "command": "node missing-caveman-hook.js" } ] },
      { "hooks": [ { "type": "command", "command": "node real-hook.js" } ] },
      { "hooks": [ { "type": "command", "command": "" } ] },
      { "hooks": [ { "type": "agent", "prompt": "review changed files" } ] }
    ],
    "BadEvent": { "not": "array" }
  },
  "statusLine": { "type": "command", "command": "node missing-caveman-hook.js" },
}
'@
Set-Utf8NoBom -Path $settingsPath -Value $settingsText
$stateOut = & $node.Source $stateScript inspect-settings $settingsPath --marker caveman --managed-basenames missing-caveman-hook.js --base-dir $scriptSmokeRoot 2>&1
if ($LASTEXITCODE -ne 0) { throw "agent-state-hardener inspect smoke failed: $($stateOut -join ' ')" }
$stateJson = Convert-ToolJson 'agent-state-hardener inspect-settings' $stateOut
if ($stateJson.parseMode -ne 'jsonc' -or -not $stateJson.changed -or -not $stateJson.prune.removedStatusLine) {
  throw "agent-state-hardener did not detect expected JSONC repairs: $($stateOut -join ' ')"
}
$flagPath = Join-Path $scriptSmokeRoot 'mode.flag'
$flagWriteOut = & $node.Source $stateScript write-flag $flagPath full --allowed off,full,lite 2>&1
if ($LASTEXITCODE -ne 0) { throw "agent-state-hardener write-flag smoke failed: $($flagWriteOut -join ' ')" }
$flagReadOut = & $node.Source $stateScript read-flag $flagPath --allowed off,full,lite 2>&1
if ($LASTEXITCODE -ne 0) { throw "agent-state-hardener read-flag smoke failed: $($flagReadOut -join ' ')" }
$flagJson = Convert-ToolJson 'agent-state-hardener read-flag' $flagReadOut
if (-not $flagJson.valid -or $flagJson.value -ne 'full') {
  throw "agent-state-hardener flag readback failed: $($flagReadOut -join ' ')"
}

[pscustomobject]@{
  status = 'PASS'
  smoke_repo = $OutDir
  checked_route = 'bug-fixer'
  prerequisite = 'bug-reproducer'
  sentinel = $sentinel
  script_smokes = @('memory-file-compressor','mcp-description-compressor','agent-state-hardener')
  note = 'Synthetic package smoke test passed. Real host runtime tests are still required per adapter docs.'
} | ConvertTo-Json -Depth 3

