param(
    [switch]$Force,
    [ValidateSet("start", "dev")]
    [string]$Profile = "start"
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$runtimeDir = Join-Path $root ".runtime"
$logsDir = Join-Path $runtimeDir "logs"
$stateDir = Join-Path $runtimeDir "state"

$services = @(
    @{
        Name = "DataAPI"
        RepoPath = Join-Path $root "DataAPI"
        StartScript = "start"
        DevScript = "dev"
        Port = 3003
    },
    @{
        Name = "AgentX"
        RepoPath = Join-Path $root "AgentX"
        StartScript = "start"
        DevScript = "dev"
        Port = 3080
    }
)

New-Item -ItemType Directory -Path $logsDir -Force | Out-Null
New-Item -ItemType Directory -Path $stateDir -Force | Out-Null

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

function Get-LiveProcess {
    param([int]$ProcessId)

    if ($ProcessId -le 0) {
        return $null
    }

    return Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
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

function Write-State {
    param([hashtable]$State)

    $statePath = Get-StatePath -Name $State.Name
    $State | ConvertTo-Json -Depth 4 | Set-Content -Path $statePath -Encoding UTF8
}

Write-Host "Starting HQ services..." -ForegroundColor Cyan
$scriptModeLabel = if ($Profile -eq "dev") { "nodemon/dev scripts" } else { "start scripts" }
Write-Host "Profile: $Profile ($scriptModeLabel)" -ForegroundColor DarkGray
$summary = @()

foreach ($service in $services) {
    if (-not (Test-Path $service.RepoPath)) {
        throw "Missing repository path for $($service.Name): $($service.RepoPath)"
    }

    $existingState = Read-State -Name $service.Name
    if ($existingState) {
        $existingProcess = Get-LiveProcess -ProcessId ([int]$existingState.Pid)
        if ($existingProcess -and -not $Force) {
            Write-Host "$($service.Name) is already running (PID $($existingProcess.Id)). Use -Force to restart it." -ForegroundColor Yellow
            $summary += [PSCustomObject]@{
                Service = $service.Name
                Action = "already-running"
                PID = $existingProcess.Id
                Port = $service.Port
            }
            continue
        }

        if ($existingProcess -and $Force) {
            Stop-Process -Id $existingProcess.Id -Force
            Start-Sleep -Milliseconds 300
        }

        Remove-Item (Get-StatePath -Name $service.Name) -Force -ErrorAction SilentlyContinue
    }

    $portInUse = Test-TcpPort -HostName "127.0.0.1" -Port $service.Port
    if ($portInUse) {
        Write-Host "$($service.Name) port $($service.Port) is already in use. Skipping startup for unmanaged instance." -ForegroundColor Yellow
        $summary += [PSCustomObject]@{
            Service = $service.Name
            Action = "port-in-use"
            PID = "-"
            Port = $service.Port
        }
        continue
    }

    $scriptName = if ($Profile -eq "dev") { $service.DevScript } else { $service.StartScript }
    $stdoutPath = Join-Path $logsDir ("{0}.out.log" -f $service.Name.ToLowerInvariant())
    $stderrPath = Join-Path $logsDir ("{0}.err.log" -f $service.Name.ToLowerInvariant())

    if (Test-Path $stdoutPath) {
        Remove-Item $stdoutPath -Force
    }
    if (Test-Path $stderrPath) {
        Remove-Item $stderrPath -Force
    }

    Write-Host "Starting $($service.Name) (npm run $scriptName)..." -ForegroundColor Cyan
    $process = Start-Process `
        -FilePath "npm.cmd" `
        -ArgumentList @("run", $scriptName) `
        -WorkingDirectory $service.RepoPath `
        -RedirectStandardOutput $stdoutPath `
        -RedirectStandardError $stderrPath `
        -PassThru `
        -WindowStyle Hidden

    Start-Sleep -Milliseconds 1200

    if ($process.HasExited) {
        $tail = if (Test-Path $stderrPath) {
            (Get-Content $stderrPath -Tail 20) -join "`n"
        }
        else {
            "No stderr log was captured."
        }

        throw "$($service.Name) exited immediately. Check $stderrPath`n$tail"
    }

    $state = @{
        Name = $service.Name
        Pid = $process.Id
        Port = $service.Port
        Script = $scriptName
        RepoPath = $service.RepoPath
        Stdout = $stdoutPath
        Stderr = $stderrPath
        StartedAt = (Get-Date).ToString("o")
    }
    Write-State -State $state

    $summary += [PSCustomObject]@{
        Service = $service.Name
        Action = "started"
        PID = $process.Id
        Port = $service.Port
    }
}

Write-Host ""
$summary | Format-Table -AutoSize | Out-String | Write-Host
Write-Host "Runtime state: $stateDir" -ForegroundColor DarkGray
Write-Host "Logs: $logsDir" -ForegroundColor DarkGray
