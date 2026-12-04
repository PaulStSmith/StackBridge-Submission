<#
.SYNOPSIS
Run Mix against StackBridge using workspace-local Hex and Mix state.
.DESCRIPTION
Finds the official Windows runtime installation without modifying the user's
permanent PATH, forwards all arguments to Mix, restores the caller's location,
and propagates Mix's exit status for scripts and manual checks.
.EXAMPLE
.\scripts\mix.ps1 precommit
#>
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
