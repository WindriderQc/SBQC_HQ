param()

$root = Split-Path -Parent $PSScriptRoot
$tests = @(
    @{ Name = "AgentX"; Path = Join-Path $root "AgentX"; Command = "test" },
    @{ Name = "DataAPI"; Path = Join-Path $root "DataAPI"; Command = "test" }
)

foreach ($test in $tests) {
    Write-Host ""
    Write-Host "=== Testing $($test.Name) ===" -ForegroundColor Cyan
    npm run $test.Command --prefix $test.Path
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}
