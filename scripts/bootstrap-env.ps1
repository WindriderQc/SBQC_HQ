param()

$root = Split-Path -Parent $PSScriptRoot

$targets = @(
    @{
        Source = Join-Path $root "AgentX\.env.example"
        Destination = Join-Path $root "AgentX\.env"
        Name = "AgentX"
    },
    @{
        Source = Join-Path $root "DataAPI\.env.example"
        Destination = Join-Path $root "DataAPI\.env"
        Name = "DataAPI"
    }
)

foreach ($target in $targets) {
    if (Test-Path $target.Destination) {
        Write-Host "$($target.Name): .env already exists, leaving it untouched." -ForegroundColor Yellow
        continue
    }

    Copy-Item $target.Source $target.Destination
    Write-Host "$($target.Name): created .env from template." -ForegroundColor Green
}

Write-Host ""
Write-Host "Bootstrap only creates missing .env files from .env.example." -ForegroundColor Green
Write-Host "Existing .env files are left untouched." -ForegroundColor Cyan
