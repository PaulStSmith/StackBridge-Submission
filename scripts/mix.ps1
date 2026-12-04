# Run from any directory: .\scripts\mix.ps1 setup / test / phx.server
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
$toolPaths = @('C:\Program Files\Elixir\bin', 'C:\Program Files\Erlang OTP\bin')
foreach ($toolPath in $toolPaths) {
    if (Test-Path -LiteralPath $toolPath) { $env:PATH = $toolPath + ';' + $env:PATH }
}
$env:MIX_HOME = Join-Path $projectRoot '.mix'
$env:HEX_HOME = Join-Path $projectRoot '.hex'
Push-Location (Join-Path $projectRoot 'stack_bridge')
try {
    & mix.bat @args
    $mixExit = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $mixExit
