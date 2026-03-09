param()

$root = Split-Path -Parent $PSScriptRoot
$repos = @("AgentX", "DataAPI")

foreach ($repo in $repos) {
    $repoPath = Join-Path $root $repo
    Write-Host ""
    Write-Host "=== Installing $repo ===" -ForegroundColor Cyan
    npm install --prefix $repoPath
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}
