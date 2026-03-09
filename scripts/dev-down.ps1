param()

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$runtimeDir = Join-Path $root ".runtime"
$stateDir = Join-Path $runtimeDir "state"

$serviceOrder = @("AgentX", "DataAPI")

function Get-StatePath {
    param([string]$Name)
    return Join-Path $stateDir ("{0}.json" -f $Name.ToLowerInvariant())
}

function Read-State {
    param([string]$Name)

    $statePath = Get-StatePath -Name $Name
    if (-not (Test-Path $statePath)) {
        return $null
    }

    try {
        return Get-Content $statePath -Raw | ConvertFrom-Json
    }
    catch {
        Remove-Item $statePath -Force -ErrorAction SilentlyContinue
        return $null
    }
}

if (-not (Test-Path $stateDir)) {
    Write-Host "No runtime state found (.runtime/state). Nothing to stop." -ForegroundColor Yellow
    exit 0
}

Write-Host "Stopping HQ services..." -ForegroundColor Cyan
$summary = @()

foreach ($serviceName in $serviceOrder) {
    $state = Read-State -Name $serviceName
    if (-not $state) {
        $summary += [PSCustomObject]@{
            Service = $serviceName
            Action = "not-managed"
            PID = "-"
        }
        continue
    }

    $processId = [int]$state.Pid
    $process = if ($processId -gt 0) { Get-Process -Id $processId -ErrorAction SilentlyContinue } else { $null }

    if ($process) {
        Stop-Process -Id $processId -Force
        $action = "stopped"
    }
    else {
        $action = "stale-state"
    }

    Remove-Item (Get-StatePath -Name $serviceName) -Force -ErrorAction SilentlyContinue
    $summary += [PSCustomObject]@{
        Service = $serviceName
        Action = $action
        PID = $processId
    }
}

Write-Host ""
$summary | Format-Table -AutoSize | Out-String | Write-Host
