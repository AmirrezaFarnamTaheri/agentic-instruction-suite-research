param(
  [string]$SuiteRoot = (Split-Path -Parent $PSScriptRoot),
  [switch]$Json
)

$ErrorActionPreference = 'Stop'

function Add-Result {
  param([string]$Severity, [string]$Check, [string]$Message)
  $script:Results.Add([pscustomobject]@{ severity = $Severity; check = $Check; message = $Message }) | Out-Null
}

function Test-Cycle {
  param([hashtable]$Graph)
  $cycles = New-Object System.Collections.Generic.List[string]
  function Visit([string]$Node, [string[]]$Path) {
    if ($Path -contains $Node) {
      $idx = [Array]::IndexOf($Path, $Node)
      $cycle = (@($Path[$idx..($Path.Length - 1)] + $Node) -join ' -> ')
      if (-not $cycles.Contains($cycle)) { $cycles.Add($cycle) | Out-Null }
      return
    }
    if (-not $Graph.ContainsKey($Node)) { return }
    $newPath = @($Path + $Node)
    foreach ($next in $Graph[$Node]) { Visit $next $newPath }
  }
  foreach ($node in $Graph.Keys) { Visit $node @() }
  return @($cycles | Sort-Object -Unique)
}

function Invoke-NativeQuiet {
  param(
    [string]$FilePath,
    [string[]]$Arguments
  )
  $oldPreference = $ErrorActionPreference
  try {
    $ErrorActionPreference = 'Continue'
    $output = & $FilePath @Arguments 2>&1
    $exitCode = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $oldPreference
  }
  return [pscustomobject]@{
    ExitCode = $exitCode
    Output = @($output | ForEach-Object { [string]$_ })
  }
}

$script:Results = New-Object System.Collections.Generic.List[object]
$root = Resolve-Path -LiteralPath $SuiteRoot
$repoRoot = Split-Path -Parent $root
$manifestPath = Join-Path $root 'MANIFEST.json'
if (-not (Test-Path -LiteralPath $manifestPath)) { throw "MANIFEST.json not found under $root" }
$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
$registry = @($manifest.registry)
$ids = @($registry | ForEach-Object id)
$versionPath = Join-Path $root 'VERSION'
$suiteVersion = if (Test-Path -LiteralPath $versionPath) { (Get-Content -LiteralPath $versionPath -Raw).Trim() } else { '' }

if ($manifest.total_skills -ne $registry.Count) { Add-Result error manifest "total_skills=$($manifest.total_skills) but registry has $($registry.Count)" }
else { Add-Result pass manifest "registry count matches total_skills=$($manifest.total_skills)" }

$archives = Join-Path $root 'archives'
$archiveDirs = @(Get-ChildItem -LiteralPath $archives -Directory | ForEach-Object Name | Sort-Object)
$missingArchive = @($ids | Where-Object { $_ -notin $archiveDirs })
$extraArchive = @($archiveDirs | Where-Object { $_ -notin $ids })
if ($missingArchive.Count -or $extraArchive.Count) { Add-Result error archive_parity "missing=[$($missingArchive -join ', ')] extra=[$($extraArchive -join ', ')]" }
else { Add-Result pass archive_parity 'manifest ids exactly match archive folders' }

$requiredSections = @('## When to use this skill','## Inherited suite rules','## Inputs','## Evidence-backed operating model','## Workflow','## Cross-platform command matrix','## Atomic Logical Deltas','## Anti-rationalization table','## Safety rules','## Token discipline','## Validation checklist','## Failure handling','## References')
$skillIssues = New-Object System.Collections.Generic.List[string]
$frontmatterIssues = New-Object System.Collections.Generic.List[string]
foreach ($entry in $registry) {
  $skillPath = Join-Path $root ($entry.path -replace '/', [IO.Path]::DirectorySeparatorChar)
  if (-not (Test-Path -LiteralPath $skillPath)) { $skillIssues.Add("$($entry.id): missing SKILL.md") | Out-Null; continue }
  $raw = Get-Content -LiteralPath $skillPath -Raw
  $lines = @(Get-Content -LiteralPath $skillPath)
  $frontmatterMatch = [regex]::Match($raw, '(?ms)^---\s*\n(.*?)\n---\s*\n')
  if (-not $frontmatterMatch.Success) {
    $frontmatterIssues.Add("$($entry.id): missing YAML frontmatter block") | Out-Null
  } else {
    $productFrontmatter = $frontmatterMatch.Groups[1].Value
    foreach ($key in @('name','description','version','risk_level','telemetry_id','max_lines')) {
      if ($productFrontmatter -notmatch "(?m)^$([regex]::Escape($key))\s*:") { $frontmatterIssues.Add("$($entry.id): missing frontmatter key $key") | Out-Null }
    }
    if ($productFrontmatter -notmatch "(?m)^name\s*:\s*$([regex]::Escape($entry.id))\s*$") { $frontmatterIssues.Add("$($entry.id): frontmatter name does not match manifest id") | Out-Null }
    if ($productFrontmatter -match '(?m)^description\s*:\s*$') { $frontmatterIssues.Add("$($entry.id): empty frontmatter description") | Out-Null }
  }
  if ($lines.Count -gt 500) { $skillIssues.Add("$($entry.id): $($lines.Count) lines > 500") | Out-Null }
  foreach ($section in $requiredSections) { if ($raw -notlike "*$section*") { $skillIssues.Add("$($entry.id): missing $section") | Out-Null } }
  if ($raw -notmatch "\[SKILL_TELEMETRY: $([regex]::Escape($entry.id))\]") { $skillIssues.Add("$($entry.id): missing telemetry block") | Out-Null }
  if ($raw -notmatch 'Fallback entries are hard halt conditions') { $skillIssues.Add("$($entry.id): missing fallback hard-halt inheritance") | Out-Null }
}
if ($skillIssues.Count) { Add-Result error skill_contract ($skillIssues -join '; ') }
else { Add-Result pass skill_contract 'all archive skills satisfy hardened contract and line budget' }
if ($frontmatterIssues.Count) { Add-Result error skill_frontmatter ($frontmatterIssues -join '; ') }
else { Add-Result pass skill_frontmatter 'all archive skills expose standard name, description, version, risk, telemetry, and line-budget frontmatter' }

$graph = @{}
foreach ($entry in $registry) { $graph[$entry.id] = @($entry.dependencies | Where-Object { $_ }) }
$cycles = @(Test-Cycle $graph)
if ($cycles.Count) { Add-Result error dependency_cycles ($cycles -join '; ') }
else { Add-Result pass dependency_cycles 'legacy prerequisite graph is acyclic' }

$edgeIssues = New-Object System.Collections.Generic.List[string]
$validTypes = @('prerequisite','consult','safety_gate','postcheck')
foreach ($entry in $registry) {
  foreach ($edge in @($entry.dependency_edges)) {
    if ($edge.id -notin $ids) { $edgeIssues.Add("$($entry.id): edge target missing $($edge.id)") | Out-Null }
    if ($edge.type -notin $validTypes) { $edgeIssues.Add("$($entry.id): bad edge type $($edge.type)") | Out-Null }
    if ($edge.type -eq 'prerequisite' -and $edge.id -notin @($entry.dependencies)) { $edgeIssues.Add("$($entry.id): prerequisite edge not mirrored in dependencies $($edge.id)") | Out-Null }
  }
}
if ($edgeIssues.Count) { Add-Result error dependency_edges ($edgeIssues -join '; ') }
else { Add-Result pass dependency_edges 'typed dependency edges have valid targets and prerequisite mirrors' }

$coverageIssues = New-Object System.Collections.Generic.List[string]
$indexPath = Join-Path $root 'INDEX.md'
if (-not (Test-Path -LiteralPath $indexPath)) {
  $coverageIssues.Add('INDEX.md missing') | Out-Null
} else {
  $indexRaw = Get-Content -LiteralPath $indexPath -Raw
  foreach ($entry in $registry) {
    $pathText = $entry.path
    if ($indexRaw -notmatch "\| ``$([regex]::Escape($entry.id))`` \|") { $coverageIssues.Add("$($entry.id): missing from INDEX.md") | Out-Null }
    if ($indexRaw -notlike "*$pathText*") { $coverageIssues.Add("$($entry.id): path missing from INDEX.md") | Out-Null }
  }
}
$categoryRoot = Join-Path $root 'categories'
$categoryRefs = New-Object System.Collections.Generic.HashSet[string]
if (-not (Test-Path -LiteralPath $categoryRoot)) {
  $coverageIssues.Add('categories folder missing') | Out-Null
} else {
  foreach ($categoryFile in Get-ChildItem -LiteralPath $categoryRoot -Filter '*.md') {
    $raw = Get-Content -LiteralPath $categoryFile.FullName -Raw
    foreach ($match in [regex]::Matches($raw, 'archives/([^/]+)/SKILL\.md')) {
      $null = $categoryRefs.Add($match.Groups[1].Value)
    }
  }
  $missingCategory = @($ids | Where-Object { -not $categoryRefs.Contains($_) })
  $extraCategory = @($categoryRefs | Where-Object { $_ -notin $ids })
  if ($missingCategory.Count) { $coverageIssues.Add("missing category refs: $($missingCategory -join ', ')") | Out-Null }
  if ($extraCategory.Count) { $coverageIssues.Add("extra category refs: $($extraCategory -join ', ')") | Out-Null }
}
if ($coverageIssues.Count) { Add-Result error index_category_coverage ($coverageIssues -join '; ') }
else { Add-Result pass index_category_coverage 'INDEX.md and category maps cover every manifest skill exactly' }

$global = Get-Content -LiteralPath (Join-Path $root 'GLOBAL_CONTROLLER.md') -Raw
$claude = Get-Content -LiteralPath (Join-Path $root 'CLAUDE.md') -Raw
$sentinel = '[SYSTEM]: Mounting runtime playbook for <task-name>...'
$badSentinelMarkers = @([string]([char]0x2699), ([string]([char]0x00E2) + [string]([char]0x0161)))
if ($global -notmatch [regex]::Escape($sentinel) -or $claude -notmatch [regex]::Escape($sentinel) -or @($badSentinelMarkers | Where-Object { $global.Contains($_) }).Count -gt 0) { Add-Result error sentinel 'mount sentinel drift or non-ASCII marker detected' }
else { Add-Result pass sentinel 'ASCII mount sentinel is consistent' }

$platformPaths = @('AGENTS.md','GEMINI.md','CONVENTIONS.md','CODEX.md','.cursor/rules/suite-router.mdc','.clinerules/suite-router.md','.windsurf/rules/suite-router.md','.openhands/repo.md')
$missingPlatforms = @($platformPaths | Where-Object { -not (Test-Path -LiteralPath (Join-Path $root $_)) })
if ($missingPlatforms.Count) { Add-Result error platform_outputs ("missing: $($missingPlatforms -join ', ')") }
else { Add-Result pass platform_outputs 'platform-native entrypoints are present' }

$productPaths = @('VERSION','LICENSE.md','THIRD_PARTY_NOTICES.md','SECURITY.md','CONTRIBUTING.md','CHANGELOG.md','docs/release-process.md','docs/cap-operations-guide.md','docs/user-guide.md','docs/operator-guide.md','docs/administrator-guide.md','docs/license-compliance.md','docs/platform-quickstarts.md','evals/routing-golden.json')
$missingProduct = @($productPaths | Where-Object { -not (Test-Path -LiteralPath (Join-Path $root $_)) })
if ($missingProduct.Count) {
  Add-Result error product_metadata ("missing: $($missingProduct -join ', ')")
} else {
  $licenseText = Get-Content -LiteralPath (Join-Path $root 'LICENSE.md') -Raw
  if ($licenseText -notmatch 'GNU AFFERO GENERAL PUBLIC LICENSE' -or $licenseText -notmatch 'Version 3') {
    Add-Result error product_metadata 'LICENSE.md is not AGPL v3 text'
  } else {
    Add-Result pass product_metadata 'version, AGPL v3 license, third-party notices, security, contributing, final docs, and release process files are present'
  }
}

$toolPaths = @('tools/suite-validator.ps1','tools/generate-platform-packages.ps1','tools/smoke-test-harness.ps1','tools/install-suite.ps1','tools/install-host-prerequisites.ps1','tools/build-release-package.ps1','tools/verify-release-package.ps1','tools/run-all-checks.ps1','tools/bump-version.ps1','tools/capability-probe.ps1','templates/native-smoke-test-log.md','templates/KNOWLEDGE_GRAPH.md','templates/MEMORY.schema.json','templates/SUBTASK_CONTEXT.md','templates/sandbox-ndjson-result.schema.json','templates/ast-query-result.schema.json','templates/browser-capture-result.schema.json','templates/mcp-gateway-map.schema.json')
$missingTools = @($toolPaths | Where-Object { -not (Test-Path -LiteralPath (Join-Path $root $_)) })
if ($missingTools.Count) { Add-Result error tools ("missing: $($missingTools -join ', ')") }
else { Add-Result pass tools 'validator, generator, installer, host prerequisite installer, release builder/verifier, run-all checks, CAP probe, smoke-test harness, memory/delegation/CAP templates, and smoke-log template are present' }

$archiveScriptIssues = New-Object System.Collections.Generic.List[string]
$archiveScriptWarnings = New-Object System.Collections.Generic.List[string]
$archiveScripts = @(Get-ChildItem -LiteralPath $archives -Recurse -File | Where-Object { $_.FullName -match '[\\/]+scripts[\\/]+' -and $_.Extension -in '.py','.js','.ps1','.sh' })
$pythonCmd = Get-Command python -ErrorAction SilentlyContinue
$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
$bashCmd = Get-Command bash -ErrorAction SilentlyContinue
foreach ($scriptFile in $archiveScripts) {
  if ($scriptFile.Extension -eq '.py') {
    if ($pythonCmd) {
      $probe = "import ast,pathlib,sys; ast.parse(pathlib.Path(sys.argv[1]).read_text(encoding='utf-8'))"
      $probeResult = Invoke-NativeQuiet -FilePath $pythonCmd.Source -Arguments @('-c', $probe, $scriptFile.FullName)
      if ($probeResult.ExitCode -ne 0) { $archiveScriptIssues.Add("$($scriptFile.FullName): python parse failed: $($probeResult.Output -join ' ')") | Out-Null }
    } else {
      $archiveScriptWarnings.Add("$($scriptFile.FullName): python unavailable; parse check skipped") | Out-Null
    }
  } elseif ($scriptFile.Extension -eq '.js') {
    if ($nodeCmd) {
      $probeResult = Invoke-NativeQuiet -FilePath $nodeCmd.Source -Arguments @('--check', $scriptFile.FullName)
      if ($probeResult.ExitCode -ne 0) { $archiveScriptIssues.Add("$($scriptFile.FullName): node --check failed: $($probeResult.Output -join ' ')") | Out-Null }
    } else {
      $archiveScriptWarnings.Add("$($scriptFile.FullName): node unavailable; parse check skipped") | Out-Null
    }
  } elseif ($scriptFile.Extension -eq '.ps1') {
    $tokens = $null
    $parseErrors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($scriptFile.FullName, [ref]$tokens, [ref]$parseErrors) | Out-Null
    if ($parseErrors.Count) { $archiveScriptIssues.Add("$($scriptFile.FullName): PowerShell parse errors: $($parseErrors.Message -join '; ')") | Out-Null }
  } elseif ($scriptFile.Extension -eq '.sh' -and $bashCmd) {
    $probeResult = Invoke-NativeQuiet -FilePath $bashCmd.Source -Arguments @('-n', $scriptFile.FullName)
    if ($probeResult.ExitCode -ne 0) { $archiveScriptIssues.Add("$($scriptFile.FullName): bash -n failed: $($probeResult.Output -join ' ')") | Out-Null }
  }
}
if ($archiveScriptIssues.Count) { Add-Result error archive_scripts ($archiveScriptIssues -join '; ') }
elseif ($archiveScriptWarnings.Count) { Add-Result warning archive_scripts ($archiveScriptWarnings -join '; ') }
else { Add-Result pass archive_scripts 'archive scripts parse cleanly for available runtimes' }

$transientArtifactIssues = @(
  Get-ChildItem -LiteralPath $root -Recurse -Force | Where-Object {
    $_.Name -eq '__pycache__' -or $_.Extension -in '.pyc','.pyo'
  } | ForEach-Object FullName
)
if ($transientArtifactIssues.Count) { Add-Result error transient_artifacts ("generated bytecode/cache artifacts present: $($transientArtifactIssues -join ', ')") }
else { Add-Result pass transient_artifacts 'no generated bytecode/cache artifacts are present in the suite source' }

$adapterIssues = New-Object System.Collections.Generic.List[string]
foreach ($adapter in Get-ChildItem -LiteralPath (Join-Path $root 'adapters') -Filter '*.md') {
  $raw = Get-Content -LiteralPath $adapter.FullName -Raw
  if (@(Get-Content -LiteralPath $adapter.FullName).Count -lt 15) { $adapterIssues.Add("$($adapter.Name): too short") | Out-Null }
  if ($adapter.BaseName -ne 'cursor' -and $raw -match '\.cursor/rules' -and $raw -notmatch 'Cursor') { $adapterIssues.Add("$($adapter.Name): suspicious Cursor-only instruction") | Out-Null }
  if ($raw -notmatch '## Placement' -or $raw -notmatch '## Verification') { $adapterIssues.Add("$($adapter.Name): missing placement/verification sections") | Out-Null }
}
if ($adapterIssues.Count) { Add-Result error adapters ($adapterIssues -join '; ') }
else { Add-Result pass adapters 'adapters contain placement and verification guidance' }

$docsShort = @(Get-ChildItem -LiteralPath (Join-Path $root 'docs') -Filter '*.md' | Where-Object { @(Get-Content -LiteralPath $_.FullName).Count -lt 8 } | ForEach-Object Name)
if ($docsShort.Count) { Add-Result warning docs ("short docs remain: $($docsShort -join ', ')") }
else { Add-Result pass docs 'operator docs expanded beyond skeletal notes' }

$controlCharIssues = New-Object System.Collections.Generic.List[string]
$checkedTextExtensions = @('.md','.mdc','.ps1','.json','.jsonc','.csv','.txt','.py','.js','.mjs','.sh','.yaml','.yml')
$bomIssues = New-Object System.Collections.Generic.List[string]
foreach ($textFile in Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $_.Extension -in $checkedTextExtensions }) {
  $bytes = [IO.File]::ReadAllBytes($textFile.FullName)
  if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
    $bomIssues.Add($textFile.FullName) | Out-Null
  }
}
if ($bomIssues.Count) { Add-Result error text_bom ("UTF-8 BOM found in: $($bomIssues -join ', ')") }
else { Add-Result pass text_bom 'checked text files are UTF-8 without BOM' }

foreach ($textFile in Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $_.Extension -in $checkedTextExtensions }) {
  $raw = Get-Content -LiteralPath $textFile.FullName -Raw
  if ($raw -match '[\x00-\x08\x0B\x0C\x0E-\x1F]') {
    $controlCharIssues.Add($textFile.FullName) | Out-Null
  }
}
if ($controlCharIssues.Count) { Add-Result error text_control_chars ("unexpected control characters in: $($controlCharIssues -join ', ')") }
else { Add-Result pass text_control_chars 'text files contain no unexpected control characters' }

$hygieneIssues = New-Object System.Collections.Generic.List[string]
$textExtensions = $checkedTextExtensions
foreach ($textFile in Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $_.Extension -in $textExtensions }) {
  $bytes = [IO.File]::ReadAllBytes($textFile.FullName)
  if ($bytes.Length -gt 0 -and $bytes[$bytes.Length - 1] -ne 10) { $hygieneIssues.Add("$($textFile.FullName): missing final newline") | Out-Null }
  $lineNo = 0
  foreach ($line in [IO.File]::ReadLines($textFile.FullName)) {
    $lineNo += 1
    if ($line -match '[ \t]+$') { $hygieneIssues.Add("$($textFile.FullName):$lineNo trailing whitespace") | Out-Null; break }
  }
}
if ($hygieneIssues.Count) { Add-Result error text_hygiene ($hygieneIssues -join '; ') }
else { Add-Result pass text_hygiene 'checked text files have final newlines and no trailing whitespace' }

$fenceIssues = New-Object System.Collections.Generic.List[string]
foreach ($mdFile in Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $_.Extension -in '.md','.mdc' }) {
  $fenceCount = 0
  foreach ($line in [IO.File]::ReadLines($mdFile.FullName)) {
    if ($line -match '^\s*```') { $fenceCount += 1 }
  }
  if (($fenceCount % 2) -ne 0) { $fenceIssues.Add("$($mdFile.FullName): odd fenced-code marker count $fenceCount") | Out-Null }
}
if ($fenceIssues.Count) { Add-Result error markdown_fences ($fenceIssues -join '; ') }
else { Add-Result pass markdown_fences 'markdown and mdc fenced-code markers are balanced' }

$linkIssues = New-Object System.Collections.Generic.List[string]
foreach ($mdFile in Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $_.Extension -in '.md','.mdc' }) {
  $raw = Get-Content -LiteralPath $mdFile.FullName -Raw
  foreach ($match in [regex]::Matches($raw, '\[[^\]]+\]\(([^)]+)\)')) {
    $target = $match.Groups[1].Value.Trim()
    if (-not $target -or $target -match '^(https?|mailto|app)://' -or $target.StartsWith('#')) { continue }
    $clean = $target.Trim('<','>')
    $clean = ($clean -split '#')[0]
    if (-not $clean) { continue }
    if ($clean -match '^[A-Za-z]:[\\/]') { $resolvedTarget = $clean } else { $resolvedTarget = Join-Path $mdFile.DirectoryName ($clean -replace '/', [IO.Path]::DirectorySeparatorChar) }
    if (-not (Test-Path -LiteralPath $resolvedTarget)) { $linkIssues.Add("$($mdFile.FullName): broken local link $target") | Out-Null }
  }
}
if ($linkIssues.Count) { Add-Result error markdown_links ($linkIssues -join '; ') }
else { Add-Result pass markdown_links 'local markdown links resolve inside the suite' }

# PowerShell parseability for JSON files in suite root.
$jsonFailures = New-Object System.Collections.Generic.List[string]
foreach ($jsonFile in @(Get-ChildItem -LiteralPath $root -Recurse -Filter '*.json')) {
  if ($null -eq $jsonFile) { continue }
  try { $null = Get-Content -LiteralPath $jsonFile.FullName -Raw | ConvertFrom-Json -ErrorAction Stop } catch { $jsonFailures.Add("$($jsonFile.FullName): $($_.Exception.Message)") | Out-Null }
}
if ($jsonFailures.Count) { Add-Result error json_parse ($jsonFailures -join '; ') }
else { Add-Result pass json_parse 'PowerShell can parse checked JSON files' }

$versionIssues = New-Object System.Collections.Generic.List[string]
if (-not $suiteVersion) { $versionIssues.Add('VERSION missing or empty') | Out-Null }
foreach ($versionedFile in @('README.md','docs/release-process.md','docs/installation.md','CHANGELOG.md')) {
  $path = Join-Path $root $versionedFile
  if (-not (Test-Path -LiteralPath $path)) { continue }
  $raw = Get-Content -LiteralPath $path -Raw
  if ($suiteVersion -and $raw -notlike "*$suiteVersion*") { $versionIssues.Add("$versionedFile does not mention current version $suiteVersion") | Out-Null }
}
if ($versionIssues.Count) { Add-Result error version_consistency ($versionIssues -join '; ') }
else { Add-Result pass version_consistency "current version $suiteVersion is reflected in release tooling and docs" }

$routingEvalIssues = New-Object System.Collections.Generic.List[string]
$evalPath = Join-Path $root 'evals/routing-golden.json'
if (-not (Test-Path -LiteralPath $evalPath)) {
  $routingEvalIssues.Add('evals/routing-golden.json missing') | Out-Null
} else {
  $evalData = Get-Content -LiteralPath $evalPath -Raw | ConvertFrom-Json
  if (@($evalData.cases).Count -lt 15) { $routingEvalIssues.Add("expected at least 15 routing eval cases, found $(@($evalData.cases).Count)") | Out-Null }
  foreach ($case in @($evalData.cases)) {
    if (-not $case.id -or -not $case.prompt -or -not $case.expected_skill) { $routingEvalIssues.Add('routing eval case missing id, prompt, or expected_skill') | Out-Null; continue }
    if ($case.expected_skill -notin $ids) { $routingEvalIssues.Add("$($case.id): expected_skill not in manifest: $($case.expected_skill)") | Out-Null }
  }
}
if ($routingEvalIssues.Count) { Add-Result error routing_eval_contract ($routingEvalIssues -join '; ') }
else { Add-Result pass routing_eval_contract 'routing golden eval contract is present and targets manifest skills' }

# Generic trigger words may overlap, but every skill must have a unique routing anchor.
$anchorIssues = New-Object System.Collections.Generic.List[string]
$anchors = @($registry | ForEach-Object routing_anchor)
foreach ($entry in $registry) {
  if (-not $entry.routing_anchor) { $anchorIssues.Add("$($entry.id): missing routing_anchor") | Out-Null; continue }
  if ($entry.routing_anchor -notin @($entry.trigger_keywords)) { $anchorIssues.Add("$($entry.id): routing_anchor not present in trigger_keywords") | Out-Null }
}
$dupeAnchors = @($anchors | Group-Object | Where-Object Count -gt 1 | ForEach-Object Name)
if ($dupeAnchors.Count) { $anchorIssues.Add("duplicate anchors: $($dupeAnchors -join ', ')") | Out-Null }
if ($anchorIssues.Count) { Add-Result error routing_anchors ($anchorIssues -join '; ') }
else { Add-Result pass routing_anchors 'every skill has a unique routing anchor in trigger_keywords' }

$hashes = @{}
foreach ($evidence in Get-ChildItem -LiteralPath $archives -Recurse -Filter 'evidence-map.md') {
  $sha = [Security.Cryptography.SHA256]::Create()
  try { $hash = ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes((Get-Content -LiteralPath $evidence.FullName -Raw).Trim())))).Replace('-', '') }
  finally { $sha.Dispose() }
  $hashes[$hash] = 1
}
if ($hashes.Keys.Count -lt $registry.Count) { Add-Result warning evidence_depth "evidence maps have $($hashes.Keys.Count) unique bodies for $($registry.Count) skills" }
else { Add-Result pass evidence_depth 'evidence maps are unique per skill' }

$errors = @($Results | Where-Object severity -eq 'error')
$warnings = @($Results | Where-Object severity -eq 'warning')
$status = if ($errors.Count) { 'FAIL' } elseif ($warnings.Count) { 'PASS_WITH_WARNINGS' } else { 'PASS' }
$summary = [pscustomobject]@{ status=$status; errors=$errors.Count; warnings=$warnings.Count; checks=$Results }
if ($Json) { $summary | ConvertTo-Json -Depth 6 } else {
  "Status: $status"
  "Errors: $($errors.Count)"
  "Warnings: $($warnings.Count)"
  foreach ($r in $Results) { "[$($r.severity)] $($r.check): $($r.message)" }
}
if ($errors.Count) { exit 1 }
