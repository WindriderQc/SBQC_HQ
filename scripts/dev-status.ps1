param()

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$runtimeDir = Join-Path $root ".runtime"
$logsDir = Join-Path $runtimeDir "logs"
$stateDir = Join-Path $runtimeDir "state"

$services = @(
    @{
        Name = "DataAPI"
        Port = 3003
    },
    @{
        Name = "AgentX"
        Port = 3080
    }
)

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
        return $null
    }
}

function Test-TcpPort {
    param(
        [string]$HostName,
        [int]$Port,
        [int]$TimeoutMs = 500
    )

    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $result = $client.BeginConnect($HostName, $Port, $null, $null)
        $connected = $result.AsyncWaitHandle.WaitOne($TimeoutMs, $false)
        if (-not $connected) {
            return $false
        }
        $client.EndConnect($result) | Out-Null
        return $true
    }
    catch {
        return $false
    }
    finally {
        $client.Close()
    }
}

if (-not (Test-Path $stateDir)) {
    Write-Host "No runtime state found (.runtime/state)." -ForegroundColor Yellow
}

$rows = @()
foreach ($service in $services) {
    $state = Read-State -Name $service.Name
    if (-not $state) {
        $portOpen = Test-TcpPort -HostName "127.0.0.1" -Port $service.Port
        $rows += [PSCustomObject]@{
            Service = $service.Name
            State = if ($portOpen) { "unmanaged" } else { "down" }
            PID = "-"
            Port = $service.Port
            PortOpen = $portOpen
            StartedAt = "-"
        }
        continue
    }

    $processId = [int]$state.Pid
    $process = if ($processId -gt 0) { Get-Process -Id $processId -ErrorAction SilentlyContinue } else { $null }
    $serviceState = if ($process) { "running" } else { "stale-state" }
    $portOpen = Test-TcpPort -HostName "127.0.0.1" -Port $service.Port

    $rows += [PSCustomObject]@{
        Service = $service.Name
        State = $serviceState
        PID = if ($processId -gt 0) { $processId } else { "-" }
        Port = $service.Port
        PortOpen = $portOpen
        StartedAt = if ($state.StartedAt) { $state.StartedAt } else { "-" }
    }
}

Write-Host "HQ Runtime Status" -ForegroundColor Cyan
Write-Host ""
$rows | Format-Table -AutoSize | Out-String | Write-Host

if (Test-Path $logsDir) {
    Write-Host "Logs directory: $logsDir" -ForegroundColor DarkGray
}
