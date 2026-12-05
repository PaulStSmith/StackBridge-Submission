<# .SYNOPSIS Verify encrypted local settings, validation and environment precedence with disposable data. #>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'local-auth.ps1')
$testPath = Join-Path ([IO.Path]::GetTempPath()) ('stackbridge-auth-' + [guid]::NewGuid() + '.dpapi')
$previous = [Environment]::GetEnvironmentVariable('GOOGLE_CLIENT_ID', 'Process')
$previousSecret = [Environment]::GetEnvironmentVariable('GOOGLE_CLIENT_SECRET', 'Process')
$previousGithub = [Environment]::GetEnvironmentVariable('GITHUB_CLIENT_ID', 'Process')
try {
    Save-StackBridgeLocalAuth -Path $testPath -Values @{ GOOGLE_CLIENT_ID = 'synthetic-client'; GOOGLE_CLIENT_SECRET = 'synthetic-secret' }
    if ([IO.File]::ReadAllText($testPath).Contains('synthetic')) { throw 'Plaintext leaked to disk.' }
    $roundTrip = Get-StackBridgeLocalAuth -Path $testPath
    if ($roundTrip.GOOGLE_CLIENT_SECRET -ne 'synthetic-secret') { throw 'Encryption round-trip failed.' }
    Save-StackBridgeLocalAuth -Path $testPath -Values @{ GITHUB_CLIENT_ID = 'other-synthetic-client' }
    $merged = Get-StackBridgeLocalAuth -Path $testPath
    if ($merged.GOOGLE_CLIENT_SECRET -ne 'synthetic-secret' -or $merged.GITHUB_CLIENT_ID -ne 'other-synthetic-client') {
        throw 'Saving another provider lost existing settings.'
    }
    [Environment]::SetEnvironmentVariable('GOOGLE_CLIENT_ID', 'explicit-client', 'Process')
    Import-StackBridgeLocalAuth -Path $testPath
    if ($env:GOOGLE_CLIENT_ID -ne 'explicit-client') { throw 'Explicit environment was overwritten.' }
    [Environment]::SetEnvironmentVariable('GOOGLE_CLIENT_ID', $null, 'Process')
    Import-StackBridgeLocalAuth -Path $testPath
    if ($env:GOOGLE_CLIENT_ID -ne 'synthetic-client') { throw 'Missing environment was not loaded.' }
    $rejected = $false
    try { Save-StackBridgeLocalAuth -Path $testPath -Values @{ UNRELATED_KEY = 'invalid' } } catch { $rejected = $true }
    if (-not $rejected) { throw 'Unknown setting was accepted.' }
    # Valid encrypted JSON must still be a settings map, rather than a scalar or list.
    $invalidMap = ConvertTo-SecureString -String '[]' -AsPlainText -Force | ConvertFrom-SecureString
    [IO.File]::WriteAllText($testPath, $invalidMap)
    $rejected = $false
    try { Get-StackBridgeLocalAuth -Path $testPath | Out-Null } catch { $rejected = $true }
    if (-not $rejected) { throw 'Non-map settings were accepted.' }
    [IO.File]::WriteAllText($testPath, 'invalid encrypted data')
    $rejected = $false
    try { Get-StackBridgeLocalAuth -Path $testPath | Out-Null } catch { $rejected = $true }
    if (-not $rejected) { throw 'Malformed vault was accepted.' }
    Write-Output 'Local authentication checks passed.'
} finally {
    [Environment]::SetEnvironmentVariable('GOOGLE_CLIENT_ID', $previous, 'Process')
    # The fixture can also populate this variable; restore it independently of assertion failures.
    [Environment]::SetEnvironmentVariable('GOOGLE_CLIENT_SECRET', $previousSecret, 'Process')
    [Environment]::SetEnvironmentVariable('GITHUB_CLIENT_ID', $previousGithub, 'Process')
    if (Test-Path -LiteralPath $testPath) { Remove-Item -LiteralPath $testPath }
}
