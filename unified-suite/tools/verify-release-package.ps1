param(
  [Parameter(Mandatory = $true)]
  [string]$PackageRoot
)

$ErrorActionPreference = 'Stop'

$root = Resolve-Path -LiteralPath $PackageRoot
$evidencePath = Join-Path $root 'RELEASE_EVIDENCE.json'
if (-not (Test-Path -LiteralPath $evidencePath)) {
  throw "RELEASE_EVIDENCE.json not found under $root"
}

$evidence = Get-Content -LiteralPath $evidencePath -Raw | ConvertFrom-Json
$failures = New-Object System.Collections.Generic.List[string]

foreach ($entry in @($evidence.checksums)) {
  $path = Join-Path $root $entry.path
  if (-not (Test-Path -LiteralPath $path)) {
    $failures.Add("missing: $($entry.path)") | Out-Null
    continue
  }
  $file = Get-Item -LiteralPath $path
  if ($file.Length -ne [int64]$entry.bytes) {
    $failures.Add("size mismatch: $($entry.path)") | Out-Null
  }
  $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
  if ($hash -ne $entry.sha256) {
    $failures.Add("sha256 mismatch: $($entry.path)") | Out-Null
  }
}

$validatorPath = Join-Path $root 'tools/suite-validator.ps1'
if (Test-Path -LiteralPath $validatorPath) {
  & powershell -NoProfile -ExecutionPolicy Bypass -File $validatorPath -SuiteRoot $root | Out-Null
} else {
  $failures.Add('missing validator in release package') | Out-Null
}

if ($failures.Count) {
  [pscustomobject]@{
    status = 'FAIL'
    package = $root.Path
    failures = $failures
  } | ConvertTo-Json -Depth 4
  exit 1
}

[pscustomobject]@{
  status = 'PASS'
  package = $root.Path
  checked_files = @($evidence.checksums).Count
  validator = 'PASS'
} | ConvertTo-Json -Depth 4
