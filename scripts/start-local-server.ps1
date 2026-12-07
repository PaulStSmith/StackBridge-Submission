<# .SYNOPSIS Run StackBridge directly on loopback as the signed-in Windows user. #>
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
$env:PORT = '4000'
$env:MIX_ENV = 'dev'
$env:STACKBRIDGE_LOCAL_SERVER = 'true'
Remove-Item Env:STACKBRIDGE_LOCAL_IIS -ErrorAction SilentlyContinue
$env:STACKBRIDGE_LLM_BACKEND = 'codex'
# Logon tasks may inherit an older PATH than an interactive terminal. Select the
# installed interpreter explicitly so PDF extraction can import its dependencies.
$resumePython = Join-Path $env:LOCALAPPDATA 'Programs\Python\Python314\python.exe'
if (Test-Path -LiteralPath $resumePython) {
    $env:PATH = (Split-Path $resumePython) + ';' + $env:PATH
}
$nativeCodex = Join-Path $env:LOCALAPPDATA 'Programs\OpenAI\Codex\bin\codex.exe'
if (Test-Path -LiteralPath $nativeCodex) { $env:STACKBRIDGE_CODEX_EXECUTABLE = $nativeCodex }
# The Mix helper loads the existing user-encrypted OAuth vault; logs remain ignored.
& (Join-Path $PSScriptRoot 'mix.ps1') phx.server *> (Join-Path $projectRoot '.tools\local-server.log')
exit $LASTEXITCODE
