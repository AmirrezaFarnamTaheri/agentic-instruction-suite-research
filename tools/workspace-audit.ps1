param(
  [string]$WorkspaceRoot = (Split-Path -Parent $PSScriptRoot),
  [switch]$Json
)

$ErrorActionPreference = 'Stop'

function Add-Result {
  param([string]$Severity, [string]$Check, [string]$Message)
  $script:Results.Add([pscustomobject]@{ severity = $Severity; check = $Check; message = $Message }) | Out-Null
}

function Read-JsonFile {
  param([string]$Path)
  return Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json -ErrorAction Stop
}

function Get-Sha256 {
  param([string]$Path)
  return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

function Test-Within {
  param([string]$Base, [string]$Path)
  $baseFull = [IO.Path]::GetFullPath($Base).TrimEnd([IO.Path]::DirectorySeparatorChar)
  $pathFull = [IO.Path]::GetFullPath($Path)
  return $pathFull.StartsWith($baseFull + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)
}

$script:Results = New-Object System.Collections.Generic.List[object]
$root = Resolve-Path -LiteralPath $WorkspaceRoot
$suiteRoot = Join-Path $root 'unified-suite'
$distRoot = Join-Path $root 'dist'
$reportsRoot = Join-Path $root 'reports'
$vendorRoot = Join-Path $root 'vendor'
$donorRoot = Join-Path $vendorRoot 'caveman'

foreach ($required in @($suiteRoot, $distRoot, $reportsRoot, $vendorRoot, $donorRoot)) {
  if (-not (Test-Path -LiteralPath $required)) { Add-Result error workspace_layout "missing required path: $required" }
}
$allowedRootEntries = @(
  '.editorconfig',
  '.gitattributes',
  '.github',
  '.git',
  '.gitignore',
  'CODE_OF_CONDUCT.md',
  'container',
  'dist',
  'docs',
  'GOVERNANCE.md',
  'LICENSE.md',
  'MAINTAINERS.md',
  'package.json',
  'PRODUCTION_READINESS.md',
  'README.md',
  'reports',
  'ROADMAP.md',
  'tools',
  'unified-suite',
  'vendor'
)
$rootEntries = @(Get-ChildItem -LiteralPath $root -Force | ForEach-Object Name)
$unexpectedRootEntries = @($rootEntries | Where-Object { $_ -notin $allowedRootEntries })
if ($unexpectedRootEntries.Count) {
  Add-Result error workspace_layout ("unexpected root entries: $($unexpectedRootEntries -join ', ')")
} elseif (@($Results | Where-Object severity -eq 'error').Count -eq 0) {
  Add-Result pass workspace_layout 'canonical source, generated dist, reports, donor provenance, and governance folders are present'
}

if (Test-Path -LiteralPath (Join-Path $root 'caveman-main')) {
  Add-Result error source_boundary 'legacy caveman-main directory is present; provenance must live under vendor/caveman'
} elseif (Test-Path -LiteralPath (Join-Path $root 'skills')) {
  Add-Result error source_boundary 'root skills staging dump is present; only unified-suite/archives is canonical'
} elseif (Test-Path -LiteralPath (Join-Path $suiteRoot 'archives/archives.zip')) {
  Add-Result error source_boundary 'unified-suite/archives/archives.zip generated bundle is present in source'
} else {
  Add-Result pass source_boundary 'no legacy donor root, root skills staging dump, or generated archives.zip exists in source'
}

$versionPath = Join-Path $suiteRoot 'VERSION'
$version = if (Test-Path -LiteralPath $versionPath) { (Get-Content -LiteralPath $versionPath -Raw).Trim() } else { '' }
if (-not $version) {
  Add-Result error version 'unified-suite/VERSION is missing or empty'
} elseif ($version -notmatch '^\d+\.\d+\.\d+$') {
  Add-Result error version "VERSION is not semantic x.y.z: $version"
} else {
  Add-Result pass version "current release version is $version"
}

$rootLicense = Join-Path $root 'LICENSE.md'
$suiteLicense = Join-Path $suiteRoot 'LICENSE.md'
if (-not (Test-Path -LiteralPath $rootLicense) -or -not (Test-Path -LiteralPath $suiteLicense)) {
  Add-Result error license 'root or suite LICENSE.md is missing'
} elseif ((Get-Sha256 $rootLicense) -ne (Get-Sha256 $suiteLicense)) {
  Add-Result error license 'root LICENSE.md does not match unified-suite/LICENSE.md'
} else {
  $licenseText = Get-Content -LiteralPath $rootLicense -Raw
  if ($licenseText -notmatch 'GNU AFFERO GENERAL PUBLIC LICENSE' -or $licenseText -notmatch 'Version 3') {
    Add-Result error license 'LICENSE.md is not AGPL v3 text'
  } else {
    Add-Result pass license 'root and suite AGPL v3 license files match'
  }
}

$thirdParty = Join-Path $suiteRoot 'THIRD_PARTY_NOTICES.md'
if (-not (Test-Path -LiteralPath $thirdParty)) {
  Add-Result error provenance 'THIRD_PARTY_NOTICES.md is missing from unified-suite'
} else {
  $thirdPartyText = Get-Content -LiteralPath $thirdParty -Raw
  if ($thirdPartyText -notmatch 'MIT License' -or $thirdPartyText -notmatch 'Julius Brussee') {
    Add-Result error provenance 'THIRD_PARTY_NOTICES.md does not preserve expected Caveman MIT attribution'
  } else {
    Add-Result pass provenance 'third-party notices preserve upstream Caveman MIT attribution'
  }
}

$expectedPackage = Join-Path $distRoot "portable-coding-agent-skill-suite-$version"
$expectedZip = "$expectedPackage.zip"
$expectedSidecar = "$expectedZip.sha256"
$distEntries = @(Get-ChildItem -LiteralPath $distRoot -Force -ErrorAction SilentlyContinue)
$unexpectedDist = @($distEntries | Where-Object {
  $_.Name -ne "portable-coding-agent-skill-suite-$version" -and
  $_.Name -ne "portable-coding-agent-skill-suite-$version.zip" -and
  $_.Name -ne "portable-coding-agent-skill-suite-$version.zip.sha256"
} | ForEach-Object Name)
if ($unexpectedDist.Count) {
  Add-Result error dist_boundary ("unexpected generated dist entries: $($unexpectedDist -join ', ')")
} elseif (-not (Test-Path -LiteralPath $expectedPackage) -or -not (Test-Path -LiteralPath $expectedZip) -or -not (Test-Path -LiteralPath $expectedSidecar)) {
  Add-Result error dist_boundary "current package, zip, or sidecar missing for version $version"
} else {
  Add-Result pass dist_boundary 'dist contains only the current package, zip, and sha256 sidecar'
}

if (Test-Path -LiteralPath $expectedSidecar) {
  $sidecar = (Get-Content -LiteralPath $expectedSidecar -Raw).Trim()
  $actualZipHash = if (Test-Path -LiteralPath $expectedZip) { Get-Sha256 $expectedZip } else { '' }
  if ($sidecar -notmatch "^$actualZipHash\s+portable-coding-agent-skill-suite-$([regex]::Escape($version))\.zip$") {
    Add-Result error dist_hash 'zip .sha256 sidecar does not match the current zip hash and filename'
  } else {
    Add-Result pass dist_hash "zip sidecar matches SHA256 $actualZipHash"
  }
}

$looseArchiveFiles = @(
  Get-ChildItem -LiteralPath $root -Recurse -Force -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Extension -in '.zip','.sha256' } |
    Where-Object {
      -not (Test-Within -Base $distRoot -Path $_.FullName)
    } |
    ForEach-Object FullName
)
if ($looseArchiveFiles.Count) {
  Add-Result error archive_sprawl ("loose archive/checksum files outside dist: $($looseArchiveFiles -join ', ')")
} else {
  Add-Result pass archive_sprawl 'no loose archive/checksum files outside dist'
}

$finalJsonPath = Join-Path $reportsRoot 'final_report.json'
$validationReportPath = Join-Path $reportsRoot 'validation_report.md'
$finalReportPath = Join-Path $reportsRoot 'final_report.md'
if (-not (Test-Path -LiteralPath $finalJsonPath) -or -not (Test-Path -LiteralPath $validationReportPath) -or -not (Test-Path -LiteralPath $finalReportPath)) {
  Add-Result error reports 'final report JSON, final report markdown, or validation report is missing'
} else {
  $finalJson = Read-JsonFile $finalJsonPath
  $validationText = Get-Content -LiteralPath $validationReportPath -Raw
  $actualZipHash = if (Test-Path -LiteralPath $expectedZip) { Get-Sha256 $expectedZip } else { '' }
  $reportErrors = New-Object System.Collections.Generic.List[string]
  if ($finalJson.version -ne $version) { $reportErrors.Add("final_report.json version=$($finalJson.version)") | Out-Null }
  if ($finalJson.zip_sha256 -ne $actualZipHash) { $reportErrors.Add('final_report.json zip_sha256 mismatch') | Out-Null }
  if ($finalJson.validation.status -ne 'PASS') { $reportErrors.Add("final_report.json validation status=$($finalJson.validation.status)") | Out-Null }
  if ($validationText -notmatch "Version: $([regex]::Escape($version))") { $reportErrors.Add('validation_report.md version mismatch') | Out-Null }
  if ($actualZipHash -and $validationText -notmatch [regex]::Escape($actualZipHash)) { $reportErrors.Add('validation_report.md zip hash mismatch') | Out-Null }
  if ($reportErrors.Count) {
    Add-Result error reports ($reportErrors -join '; ')
  } else {
    Add-Result pass reports 'reports match current version, validation status, and zip hash'
  }
}

if (Test-Path -LiteralPath $expectedPackage) {
  $packageNames = @(Get-ChildItem -LiteralPath $expectedPackage -Recurse -Force | ForEach-Object FullName)
  $donorLeaks = @($packageNames | Where-Object { $_ -match '[\\/]vendor[\\/]caveman[\\/]' -or $_ -match '[\\/]caveman-main[\\/]' -or $_ -match '[\\/]tests[\\/]' -or $_ -match '[\\/]benchmarks[\\/]' })
  if ($donorLeaks.Count) {
    Add-Result error package_boundary ("donor/test/benchmark paths leaked into package: $($donorLeaks -join ', ')")
  } else {
    Add-Result pass package_boundary 'release package excludes donor source, tests, and benchmark folders'
  }
}

$transientArtifacts = @(
  Get-ChildItem -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue | Where-Object {
    $_.Name -eq '__pycache__' -or $_.Extension -in '.pyc','.pyo','.tmp','.log' -or $_.Name -eq '.tmp'
  } | Where-Object {
    -not (Test-Within -Base $donorRoot -Path $_.FullName)
  } | ForEach-Object FullName
)
if ($transientArtifacts.Count) {
  Add-Result error transient_artifacts ("transient artifacts outside donor source: $($transientArtifacts -join ', ')")
} else {
  Add-Result pass transient_artifacts 'no transient bytecode, tmp, or log artifacts outside donor provenance source'
}

$bomFiles = @(
  Get-ChildItem -LiteralPath $root -Recurse -Force -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Extension -in '.md','.mdc','.ps1','.json','.jsonc','.csv','.txt','.py','.js','.mjs','.sh','.yaml','.yml' } |
    Where-Object { -not (Test-Within -Base $donorRoot -Path $_.FullName) } |
    Where-Object {
      $bytes = [IO.File]::ReadAllBytes($_.FullName)
      $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
    } |
    ForEach-Object FullName
)
if ($bomFiles.Count) {
  Add-Result error text_bom ("UTF-8 BOM found outside donor provenance: $($bomFiles -join ', ')")
} else {
  Add-Result pass text_bom 'active workspace text files are UTF-8 without BOM'
}

$activeTextRoots = @($rootLicense, (Join-Path $root 'README.md'), $suiteRoot, $reportsRoot)
$preReleaseMarkerMatches = New-Object System.Collections.Generic.List[string]
$blockedMarkers = @(
  ('Un' + 'released'),
  ('int' + 'erim'),
  ('dev ' + 'note'),
  ('developer ' + 'note'),
  ('place' + 'holder'),
  ('unchanged for ' + 'brevity')
)
$blockedMarkerRegex = ($blockedMarkers | ForEach-Object { [regex]::Escape($_) }) -join '|'
foreach ($target in $activeTextRoots) {
  if (-not (Test-Path -LiteralPath $target)) { continue }
  $files = if ((Get-Item -LiteralPath $target).PSIsContainer) {
    Get-ChildItem -LiteralPath $target -Recurse -File | Where-Object { $_.Extension -in '.md','.mdc','.json','.ps1','.py','.js','.txt' }
  } else {
    @(Get-Item -LiteralPath $target)
  }
  foreach ($file in $files) {
    $lineNo = 0
    foreach ($line in [IO.File]::ReadLines($file.FullName)) {
      $lineNo += 1
      if ($line -match $blockedMarkerRegex) {
        $preReleaseMarkerMatches.Add("$($file.FullName):$lineNo") | Out-Null
        break
      }
    }
  }
}
if ($preReleaseMarkerMatches.Count) {
  Add-Result error production_language ("pre-release marker language remains: $($preReleaseMarkerMatches -join ', ')")
} else {
  Add-Result pass production_language 'active production source and reports contain no pre-release marker language'
}

$errors = @($Results | Where-Object severity -eq 'error')
$warnings = @($Results | Where-Object severity -eq 'warning')
$status = if ($errors.Count) { 'FAIL' } elseif ($warnings.Count) { 'PASS_WITH_WARNINGS' } else { 'PASS' }
$summary = [pscustomobject]@{
  status = $status
  errors = $errors.Count
  warnings = $warnings.Count
  version = $version
  checks = $Results
}

if ($Json) {
  $summary | ConvertTo-Json -Depth 6
} else {
  "Status: $status"
  "Errors: $($errors.Count)"
  "Warnings: $($warnings.Count)"
  foreach ($result in $Results) { "[$($result.severity)] $($result.check): $($result.message)" }
}

if ($errors.Count) { exit 1 }
