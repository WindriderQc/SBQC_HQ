param()

$root = Split-Path -Parent $PSScriptRoot

function Test-CommandExists {
    param([string]$Name)
    return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

function Write-Check {
    param(
        [string]$Label,
        [bool]$Ok,
        [string]$Detail
    )

    $status = if ($Ok) { "OK" } else { "MISSING" }
    $color = if ($Ok) { "Green" } else { "Red" }
    Write-Host ("{0,-18} {1,-8} {2}" -f $Label, $status, $Detail) -ForegroundColor $color
}

Write-Host "SBQC HQ Doctor" -ForegroundColor Cyan
Write-Host ""

$nodeVersion = if (Test-CommandExists "node") { node --version } else { $null }
$npmVersion = if (Test-CommandExists "npm") { npm --version } else { $null }

Write-Check "node" ($null -ne $nodeVersion) ($nodeVersion | Out-String).Trim()
Write-Check "npm" ($null -ne $npmVersion) ($npmVersion | Out-String).Trim()
Write-Check "AgentX .env" (Test-Path (Join-Path $root "AgentX\.env")) "Covers AgentX local config"
Write-Check "DataAPI .env" (Test-Path (Join-Path $root "DataAPI\.env")) "Covers DataAPI local config"
Write-Check "MongoDB" (Test-CommandExists "mongod") "Optional if using remote MongoDB"
Write-Check "Ollama" (Test-CommandExists "ollama") "Required for local AgentX AI flows"

Write-Host ""
Write-Host "Repository state:" -ForegroundColor Cyan
powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "repo-status.ps1")
