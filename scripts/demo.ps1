<#
.SYNOPSIS
Run an isolated StackBridge demo on loopback port 4001.
.DESCRIPTION
Uses an ignored synthetic SQLite database under the repository's .tools folder.
Does not reset an existing profile or change the main development database.
#>
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
New-Item -ItemType Directory -Force -Path (Join-Path $projectRoot '.tools') | Out-Null
$env:STACKBRIDGE_DEMO = 'true'
$env:PORT = '4001'
& (Join-Path $PSScriptRoot 'mix.ps1') ecto.setup
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& (Join-Path $PSScriptRoot 'mix.ps1') phx.server
exit $LASTEXITCODE
