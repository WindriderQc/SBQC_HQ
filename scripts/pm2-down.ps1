param()

$ErrorActionPreference = "Stop"

$apps = @("sbqc-agentx", "sbqc-dataapi")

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

Write-Host "Stopping PM2 apps..." -ForegroundColor Cyan
foreach ($app in $apps) {
    if (-not ($existingNames -contains $app)) {
        Write-Host "$app is not running in PM2." -ForegroundColor Yellow
        continue
    }

    npx pm2 delete $app
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

Write-Host ""
npx pm2 status
