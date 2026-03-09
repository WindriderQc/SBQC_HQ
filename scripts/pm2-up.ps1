param()

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$pm2LogDir = Join-Path $root ".runtime\pm2"
$ecosystemPath = Join-Path $PSScriptRoot "pm2\ecosystem.config.cjs"
$apps = @(
    @{ Name = "sbqc-dataapi"; Port = 3003 },
    @{ Name = "sbqc-agentx"; Port = 3080 }
)

if (-not (Test-Path $ecosystemPath)) {
    throw "Missing PM2 ecosystem file: $ecosystemPath"
}

New-Item -ItemType Directory -Path $pm2LogDir -Force | Out-Null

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

$pm2Json = npx pm2 jlist | Out-String
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

$existingNames = @()
if (-not [string]::IsNullOrWhiteSpace($pm2Json)) {
    $existingApps = $pm2Json | ConvertFrom-Json
    if ($existingApps -is [System.Array]) {
        $existingNames = $existingApps | ForEach-Object { $_.name }
    }
    elseif ($existingApps) {
        $existingNames = @($existingApps.name)
    }
}

$conflicts = @()
foreach ($app in $apps) {
    $portOpen = Test-TcpPort -HostName "127.0.0.1" -Port $app.Port
    if (-not $portOpen) {
        continue
    }

    if (-not ($existingNames -contains $app.Name)) {
        $conflicts += "$($app.Name) needs port $($app.Port), but that port is already in use by an unmanaged process."
    }
}

if ($conflicts.Count -gt 0) {
    throw ($conflicts -join "`n")
}

Write-Host "Starting PM2 apps from ecosystem config..." -ForegroundColor Cyan
npx pm2 start $ecosystemPath --update-env
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host ""
npx pm2 status
