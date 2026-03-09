param()

$repos = @("AgentX", "DataAPI")

foreach ($repo in $repos) {
    $repoPath = Join-Path $PSScriptRoot "..\\$repo"
    $resolvedPath = Resolve-Path $repoPath

    Write-Host ""
    Write-Host "=== $repo ===" -ForegroundColor Cyan
    Write-Host "Path: $resolvedPath"

    git -C $resolvedPath status --short --branch
    git -C $resolvedPath remote -v
}
