param(
  [string]$SuiteRoot = (Split-Path -Parent $PSScriptRoot),
  [string]$OutDir = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'dist'),
  [string]$Version = '',
  [switch]$Zip
)

$ErrorActionPreference = 'Stop'

function Write-Utf8NoBom {
  param([string]$Path, [string]$Text)
  [IO.File]::WriteAllText($Path, ($Text.TrimEnd() + "`n"), (New-Object Text.UTF8Encoding $false))
}

function Get-PowerShellHostPath {
  $current = (Get-Process -Id $PID).Path
  if ($current) { return $current }
  $pwsh = Get-Command pwsh -ErrorAction SilentlyContinue
  if ($pwsh) { return $pwsh.Source }
  $powershell = Get-Command powershell -ErrorAction SilentlyContinue
  if ($powershell) { return $powershell.Source }
  throw 'No PowerShell host executable found.'
}

function Copy-ReleaseItem {
  param([string]$RelativePath)
  $src = Join-Path $script:Suite $RelativePath
  $dst = Join-Path $script:Stage $RelativePath
  if (-not (Test-Path -LiteralPath $src)) {
    throw "Missing release source: $RelativePath"
  }
  $parent = Split-Path -Parent $dst
  if ($parent -and -not (Test-Path -LiteralPath $parent)) {
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
  }
  Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force
}

function Get-RelativePath {
  param([string]$Base, [string]$Path)
  $baseUri = [Uri](([IO.Path]::GetFullPath($Base).TrimEnd([IO.Path]::DirectorySeparatorChar)) + [IO.Path]::DirectorySeparatorChar)
  $pathUri = [Uri]([IO.Path]::GetFullPath($Path))
  return [Uri]::UnescapeDataString($baseUri.MakeRelativeUri($pathUri).ToString()).Replace('/', [IO.Path]::DirectorySeparatorChar)
}

$script:Suite = Resolve-Path -LiteralPath $SuiteRoot
$versionPath = Join-Path $script:Suite 'VERSION'
if (-not $Version) {
  if (-not (Test-Path -LiteralPath $versionPath)) { throw "VERSION not found under $script:Suite" }
  $Version = (Get-Content -LiteralPath $versionPath -Raw).Trim()
}
if (-not $Version) { throw 'Version is empty.' }
$manifest = Get-Content -LiteralPath (Join-Path $script:Suite 'MANIFEST.json') -Raw | ConvertFrom-Json
$validator = Join-Path $script:Suite 'tools/suite-validator.ps1'
$powerShellHost = Get-PowerShellHostPath
& $powerShellHost -NoProfile -ExecutionPolicy Bypass -File $validator -SuiteRoot $script:Suite | Out-Null

if (-not (Test-Path -LiteralPath $OutDir)) {
  New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
}

$packageName = "portable-coding-agent-skill-suite-$Version"
$script:Stage = Join-Path (Resolve-Path -LiteralPath $OutDir) $packageName
if (Test-Path -LiteralPath $script:Stage) {
  Remove-Item -LiteralPath $script:Stage -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $script:Stage | Out-Null

$releaseItems = @(
  'GLOBAL_CONTROLLER.md',
  'CLAUDE.md',
  'AGENTS.md',
  'CODEX.md',
  'GEMINI.md',
  'CONVENTIONS.md',
  'CONTRIBUTING.md',
  'CHANGELOG.md',
  'LICENSE.md',
  'THIRD_PARTY_NOTICES.md',
  'SECURITY.md',
  'VERSION',
  'WORKSPACE_POLICY.md',
  'MANIFEST.json',
  'INDEX.md',
  'README.md',
  'archives',
  'adapters',
  'categories',
  'docs',
  'playbooks',
  'templates',
  'tools',
  '.cursor',
  '.clinerules',
  '.windsurf',
  '.openhands'
)

foreach ($item in $releaseItems) {
  Copy-ReleaseItem $item
}

foreach ($cacheDir in @(Get-ChildItem -LiteralPath $script:Stage -Recurse -Force -Directory -Filter '__pycache__')) {
  Remove-Item -LiteralPath $cacheDir.FullName -Recurse -Force
}
foreach ($bytecodeFile in @(Get-ChildItem -LiteralPath $script:Stage -Recurse -Force -File | Where-Object { $_.Extension -in '.pyc','.pyo' })) {
  Remove-Item -LiteralPath $bytecodeFile.FullName -Force
}

$files = Get-ChildItem -LiteralPath $script:Stage -Recurse -File | Sort-Object FullName
$checksums = foreach ($file in $files) {
  [pscustomobject]@{
    path = (Get-RelativePath $script:Stage $file.FullName)
    sha256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    bytes = $file.Length
  }
}

$evidence = [ordered]@{
  package = $packageName
  version = $Version
  suite_name = $manifest.suite_name
  total_skills = $manifest.total_skills
  generated_at = (Get-Date).ToString('o')
  validator = 'PASS'
  file_count = @($files).Count
  checksum_algorithm = 'SHA256'
  checksums = $checksums
}

$evidencePath = Join-Path $script:Stage 'RELEASE_EVIDENCE.json'
Write-Utf8NoBom -Path $evidencePath -Text ($evidence | ConvertTo-Json -Depth 6)

$zipPath = $null
if ($Zip) {
  $zipPath = Join-Path (Resolve-Path -LiteralPath $OutDir) "$packageName.zip"
  if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
  }
  Compress-Archive -Path (Join-Path $script:Stage '*') -DestinationPath $zipPath -Force
  if (-not (Test-Path -LiteralPath $zipPath)) {
    throw "Zip archive was requested but was not created: $zipPath"
  }
  $zipHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash
  Write-Utf8NoBom -Path "$zipPath.sha256" -Text "$zipHash  $(Split-Path -Leaf $zipPath)"
}

[pscustomobject]@{
  status = 'PASS'
  package = $script:Stage
  zip = $zipPath
  file_count = @($files).Count
  evidence = $evidencePath
} | ConvertTo-Json -Depth 4

