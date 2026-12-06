<# .SYNOPSIS Run the IIS backend as the normal user with existing SQLite and OAuth settings. #>
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
$env:PORT = '4002'
$env:MIX_ENV = 'dev'
$env:STACKBRIDGE_LOCAL_IIS = 'true'
$env:STACKBRIDGE_LLM_BACKEND = 'codex'
$nativeCodex = Join-Path $env:LOCALAPPDATA 'Programs\OpenAI\Codex\bin\codex.exe'
if (Test-Path -LiteralPath $nativeCodex) { $env:STACKBRIDGE_CODEX_EXECUTABLE = $nativeCodex }
# The Mix helper loads user-encrypted OAuth; IIS alone owns the public port.
& (Join-Path $PSScriptRoot 'mix.ps1') phx.server *> (Join-Path $projectRoot '.tools\iis-backend.log')
exit $LASTEXITCODE
