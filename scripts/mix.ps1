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
# Use the same PDF interpreter and optional native CLI installed by setup.py.
# Only the child process PATH changes; existing explicit CLI configuration wins.
foreach ($localBin in @('.tools/python/Scripts', '.tools/codex')) {
    $candidate = Join-Path $projectRoot $localBin
    if (Test-Path -LiteralPath $candidate) { $env:PATH = $candidate + ';' + $env:PATH }
}
# Only local server startup loads the optional Windows-encrypted vault. Tests and
# build commands never inherit stored provider credentials from this helper.
$localAuthPath = Join-Path $projectRoot '.tools/local-oauth.dpapi'
if ($args.Count -gt 0 -and $args[0] -eq 'phx.server' -and (Test-Path -LiteralPath $localAuthPath)) {
    . (Join-Path $PSScriptRoot 'local-auth.ps1')
    Import-StackBridgeLocalAuth -Path $localAuthPath
}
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
