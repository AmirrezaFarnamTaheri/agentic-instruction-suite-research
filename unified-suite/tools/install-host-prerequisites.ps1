param(
  [switch]$SkipScoop,
  [switch]$SkipPodman,
  [switch]$LaunchElevatedWslInstall
)

$ErrorActionPreference = 'Stop'

function Add-UserPathToProcess {
  $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  if (-not $userPath) { return }
  foreach ($segment in $userPath -split ';') {
    if ($segment -and ($env:PATH -split ';') -notcontains $segment) {
      $env:PATH = "$segment;$env:PATH"
    }
  }
}

function Test-Admin {
  $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-WslInstalled {
  try {
    $output = & wsl.exe -l -v 2>$null
    return ($LASTEXITCODE -eq 0 -and ($output -notmatch 'not installed'))
  } catch {
    return $false
  }
}

Add-UserPathToProcess

if (-not $SkipScoop -and -not (Get-Command scoop -ErrorAction SilentlyContinue)) {
  Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
  Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
  Add-UserPathToProcess
}

if (-not $SkipPodman -and -not (Get-Command podman -ErrorAction SilentlyContinue)) {
  if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    throw 'Scoop is required for the user-level Podman install. Re-run without -SkipScoop.'
  }
  scoop install podman
  Add-UserPathToProcess
}

$isAdmin = Test-Admin
$wslInstalled = Test-WslInstalled

if (-not $wslInstalled -and $LaunchElevatedWslInstall) {
  Start-Process powershell -Verb RunAs -ArgumentList @(
    '-NoProfile',
    '-ExecutionPolicy', 'Bypass',
    '-Command', 'wsl --install; Write-Host "If WSL requested a reboot, restart Windows before running podman machine init."; pause'
  )
}

$podmanVersion = if (Get-Command podman -ErrorAction SilentlyContinue) { (& podman --version 2>$null) } else { 'MISSING' }
$wslPodmanVersion = 'MISSING'
try {
  $previousPreference = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $wslOutput = & wsl -d Ubuntu -- bash -lc 'command -v podman >/dev/null 2>&1 && podman --version || true' 2>&1
  $ErrorActionPreference = $previousPreference
  $versionLine = @($wslOutput | Where-Object { $_ -match '^podman version ' } | Select-Object -First 1)
  if ($versionLine.Count) { $wslPodmanVersion = [string]$versionLine[0] }
} catch {
  $ErrorActionPreference = 'Stop'
  $wslPodmanVersion = 'MISSING'
}

[pscustomobject]@{
  scoop = [bool](Get-Command scoop -ErrorAction SilentlyContinue)
  podman = $podmanVersion
  wsl_podman = $wslPodmanVersion
  wsl_installed = $wslInstalled
  admin_shell = $isAdmin
  next_step = if ($wslPodmanVersion -ne 'MISSING') {
    'CAP is available through Ubuntu WSL Podman. Use: wsl -d Ubuntu -- podman ...'
  } elseif ($wslInstalled) {
    'Run: podman machine init; podman machine start'
  } elseif ($isAdmin) {
    'Run: wsl --install, reboot if requested, then run podman machine init/start.'
  } else {
    'Open an elevated PowerShell and run: wsl --install. Reboot if requested, then run podman machine init/start.'
  }
} | ConvertTo-Json -Depth 4
