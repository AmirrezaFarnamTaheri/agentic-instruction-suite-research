param(
  [Parameter(Mandatory = $true)]
  [string]$TargetRoot,

  [string]$SuiteRoot = (Split-Path -Parent $PSScriptRoot),

  [ValidateSet('codex','claude-code','gemini-cli','cursor','cline','windsurf','aider','openhands','generic')]
  [string[]]$Profiles = @('generic'),

  [switch]$Apply,

  [switch]$IncludeArchives = $true
)

$ErrorActionPreference = 'Stop'

function Resolve-ExistingOrCreateParent {
  param([string]$Path)
  $full = [IO.Path]::GetFullPath($Path)
  $parent = Split-Path -Parent $full
  if (-not (Test-Path -LiteralPath $parent)) {
    throw "Parent directory does not exist: $parent"
  }
  return $full
}

function Copy-SuiteItem {
  param([string]$RelativePath)
  $src = Join-Path $script:Suite $RelativePath
  $dst = Join-Path $script:Target $RelativePath
  if (-not (Test-Path -LiteralPath $src)) {
    throw "Missing suite source: $RelativePath"
  }
  $script:Planned.Add([pscustomobject]@{ source = $src; destination = $dst }) | Out-Null
  if ($Apply) {
    $parent = Split-Path -Parent $dst
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
      New-Item -ItemType Directory -Force -Path $parent | Out-Null
    }
    Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force
  }
}

$script:Suite = Resolve-Path -LiteralPath $SuiteRoot
$script:Target = Resolve-ExistingOrCreateParent $TargetRoot
if (-not (Test-Path -LiteralPath $script:Target)) {
  if ($Apply) { New-Item -ItemType Directory -Force -Path $script:Target | Out-Null }
}

if (-not (Test-Path -LiteralPath $script:Target)) {
  throw "Target root does not exist. Re-run with -Apply to create it: $script:Target"
}

$validator = Join-Path $script:Suite 'tools/suite-validator.ps1'
& powershell -NoProfile -ExecutionPolicy Bypass -File $validator | Out-Null

$script:Planned = New-Object System.Collections.Generic.List[object]
$common = @('GLOBAL_CONTROLLER.md','WORKSPACE_POLICY.md','MANIFEST.json','README.md')
foreach ($item in $common) { Copy-SuiteItem $item }
if ($IncludeArchives) { Copy-SuiteItem 'archives' }

foreach ($profile in $Profiles) {
  switch ($profile) {
    'codex' { Copy-SuiteItem 'AGENTS.md'; Copy-SuiteItem 'CODEX.md' }
    'claude-code' { Copy-SuiteItem 'CLAUDE.md' }
    'gemini-cli' { Copy-SuiteItem 'GEMINI.md' }
    'cursor' { Copy-SuiteItem '.cursor' }
    'cline' { Copy-SuiteItem '.clinerules' }
    'windsurf' { Copy-SuiteItem '.windsurf' }
    'aider' { Copy-SuiteItem 'CONVENTIONS.md' }
    'openhands' { Copy-SuiteItem '.openhands' }
    'generic' { Copy-SuiteItem 'AGENTS.md' }
  }
}

if (Test-Path -LiteralPath (Join-Path $script:Suite 'templates/TODO.md')) {
  $src = Join-Path $script:Suite 'templates/TODO.md'
  $dst = Join-Path $script:Target 'TODO.md'
  $script:Planned.Add([pscustomobject]@{ source = $src; destination = $dst; note = 'created only if absent' }) | Out-Null
  if ($Apply -and -not (Test-Path -LiteralPath $dst)) {
    Copy-Item -LiteralPath $src -Destination $dst -Force
  }
}

[pscustomobject]@{
  status = if ($Apply) { 'APPLIED' } else { 'DRY_RUN' }
  target = $script:Target
  profiles = $Profiles
  item_count = $script:Planned.Count
  items = $script:Planned
  next_step = if ($Apply) { 'Run docs/native-smoke-test-matrix.md scenarios in the target host.' } else { 'Re-run with -Apply to copy files.' }
} | ConvertTo-Json -Depth 5

