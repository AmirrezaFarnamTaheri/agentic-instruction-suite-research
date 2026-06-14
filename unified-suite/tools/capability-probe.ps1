param(
  [switch]$Json
)

$ErrorActionPreference = 'Stop'

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($userPath) {
  foreach ($segment in $userPath -split ';') {
    if ($segment -and ($env:PATH -split ';') -notcontains $segment) {
      $env:PATH = "$segment;$env:PATH"
    }
  }
}

function Test-CommandAvailable {
  param([string]$Name)
  return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

function Test-Engine {
  param([string]$Name)
  if (-not (Test-CommandAvailable $Name)) {
    return [pscustomobject]@{
      name = $Name
      command_available = $false
      daemon_available = $false
      mode = 'UNAVAILABLE'
      note = 'Command not found.'
    }
  }

  try {
    $null = & $Name info 2>$null
    if ($LASTEXITCODE -eq 0) {
      return [pscustomobject]@{
        name = $Name
        command_available = $true
        daemon_available = $true
        mode = 'AVAILABLE'
        note = 'Engine responded to info probe.'
      }
    }
  } catch {
    return [pscustomobject]@{
      name = $Name
      command_available = $true
      daemon_available = $false
      mode = 'RESTRICTED_MANUAL_MODE'
      note = $_.Exception.Message
    }
  }

  return [pscustomobject]@{
    name = $Name
    command_available = $true
    daemon_available = $false
    mode = 'RESTRICTED_MANUAL_MODE'
    note = 'Command exists but engine did not respond successfully.'
  }
}

function Test-WslPodman {
  if (-not (Test-CommandAvailable 'wsl')) {
    return [pscustomobject]@{
      name = 'wsl-podman'
      command_available = $false
      daemon_available = $false
      mode = 'UNAVAILABLE'
      note = 'wsl.exe not found.'
    }
  }

  try {
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $output = & wsl -d Ubuntu -- bash -lc 'command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1 && echo WSL_PODMAN_AVAILABLE' 2>&1
    $ErrorActionPreference = $previousPreference
    if (($output -join "`n") -match 'WSL_PODMAN_AVAILABLE') {
      return [pscustomobject]@{
        name = 'wsl-podman'
        command_available = $true
        daemon_available = $true
        mode = 'AVAILABLE'
        note = 'Ubuntu WSL Podman responded to info probe. Invoke with: wsl -d Ubuntu -- podman ...'
      }
    }
  } catch {
    $ErrorActionPreference = 'Stop'
    return [pscustomobject]@{
      name = 'wsl-podman'
      command_available = $true
      daemon_available = $false
      mode = 'RESTRICTED_MANUAL_MODE'
      note = $_.Exception.Message
    }
  }

  return [pscustomobject]@{
    name = 'wsl-podman'
    command_available = $true
    daemon_available = $false
    mode = 'RESTRICTED_MANUAL_MODE'
    note = 'WSL exists but Ubuntu Podman did not respond successfully.'
  }
}

$engines = @((Test-Engine 'docker'), (Test-Engine 'podman'), (Test-WslPodman))
$available = @($engines | Where-Object daemon_available -eq $true)
$result = [pscustomobject]@{
  status = if ($available.Count) { 'AVAILABLE' } else { 'RESTRICTED_MANUAL_MODE' }
  checked_at = (Get-Date).ToString('o')
  engines = $engines
  guidance = if ($available.Count) {
    'Optional CAP workflows may run after user/task approval. Still use resource caps, .tmp bridge files, and NDJSON output.'
  } else {
    'Container CAP workflows are unavailable. Use manual validation paths and do not claim automated sandbox proof.'
  }
}

if ($Json) {
  $result | ConvertTo-Json -Depth 5
} else {
  "Status: $($result.status)"
  foreach ($engine in $engines) {
    "[$($engine.name)] command=$($engine.command_available) daemon=$($engine.daemon_available) mode=$($engine.mode) note=$($engine.note)"
  }
  $result.guidance
}
