param(
  [Parameter(Mandatory = $true)]
  [ValidatePattern('^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$')]
  [string]$Version,

  [string]$SuiteRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$root = Resolve-Path -LiteralPath $SuiteRoot
$versionPath = Join-Path $root 'VERSION'
if (-not (Test-Path -LiteralPath $versionPath)) {
  throw "VERSION not found under $root"
}

$oldVersion = (Get-Content -LiteralPath $versionPath -Raw).Trim()
if (-not $oldVersion) { throw 'Current VERSION is empty.' }

function Write-Utf8NoBom {
  param([string]$Path, [string]$Text)
  [IO.File]::WriteAllText($Path, ($Text.TrimEnd() + "`n"), (New-Object Text.UTF8Encoding $false))
}

Write-Utf8NoBom -Path $versionPath -Text $Version

$versionedFiles = @(
  'CHANGELOG.md',
  'docs/release-process.md'
)

foreach ($relativePath in $versionedFiles) {
  $path = Join-Path $root $relativePath
  if (-not (Test-Path -LiteralPath $path)) { continue }
  $raw = Get-Content -LiteralPath $path -Raw
  if ($raw -notlike "*$oldVersion*") { continue }
  Write-Utf8NoBom -Path $path -Text ($raw -replace [regex]::Escape($oldVersion), $Version)
}

[pscustomobject]@{
  status = 'PASS'
  old_version = $oldVersion
  new_version = $Version
  updated = @('VERSION') + $versionedFiles
} | ConvertTo-Json -Depth 3
