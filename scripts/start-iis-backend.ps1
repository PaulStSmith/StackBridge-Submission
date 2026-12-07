<# .SYNOPSIS Compatibility entry point for the old startup task; now runs direct Phoenix. #>
& (Join-Path $PSScriptRoot 'start-local-server.ps1')
exit $LASTEXITCODE
