<#
.SYNOPSIS
Store and load development OAuth settings with Windows user-bound encryption.
.DESCRIPTION
Dot-source this file to use the helpers. Values never enter source control or
machine-wide environment settings. The caller chooses an ignored private path.
#>

function Get-StackBridgeLocalAuth {
    <# .SYNOPSIS Read a Windows DPAPI-encrypted settings map without displaying it. #>
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return @{} }
    $encrypted = [IO.File]::ReadAllText($Path)
    $secure = ConvertTo-SecureString $encrypted
    $json = [Net.NetworkCredential]::new('', $secure).Password
    $values = ConvertFrom-Json -InputObject $json -AsHashtable
    if ($values -isnot [System.Collections.IDictionary]) {
        throw 'Local OAuth file must contain a settings map.'
    }
    $allowed = @('GOOGLE_CLIENT_ID','GOOGLE_CLIENT_SECRET','GITHUB_CLIENT_ID','GITHUB_CLIENT_SECRET','MICROSOFT_CLIENT_ID','MICROSOFT_CLIENT_SECRET','MICROSOFT_TENANT_ID')
    foreach ($key in $values.Keys) {
        if ($key -notin $allowed -or $values[$key] -isnot [string] -or [string]::IsNullOrWhiteSpace($values[$key])) {
            throw 'Local OAuth file contains an unsupported setting.'
        }
    }
    return $values
}

function Save-StackBridgeLocalAuth {
    <# .SYNOPSIS Merge allowlisted settings and atomically replace the encrypted local file. #>
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][hashtable]$Values)
    $allowed = @('GOOGLE_CLIENT_ID','GOOGLE_CLIENT_SECRET','GITHUB_CLIENT_ID','GITHUB_CLIENT_SECRET','MICROSOFT_CLIENT_ID','MICROSOFT_CLIENT_SECRET','MICROSOFT_TENANT_ID')
    $stored = Get-StackBridgeLocalAuth -Path $Path
    foreach ($key in $Values.Keys) {
        if ($key -notin $allowed -or $Values[$key] -isnot [string] -or [string]::IsNullOrWhiteSpace($Values[$key])) {
            throw 'Unsupported or empty local OAuth setting.'
        }
        $stored[$key] = $Values[$key]
    }
    $encrypted = ConvertTo-SecureString -String ($stored | ConvertTo-Json -Compress) -AsPlainText -Force | ConvertFrom-SecureString
    # Same-directory replacement avoids exposing a partially written settings file.
    $temporary = $Path + '.tmp'
    try {
        [IO.File]::WriteAllText($temporary, $encrypted)
        Move-Item -LiteralPath $temporary -Destination $Path -Force
    } finally {
        if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
    }
}

function Import-StackBridgeLocalAuth {
    <# .SYNOPSIS Load only missing process variables; explicit caller settings take precedence. #>
    param([Parameter(Mandatory)][string]$Path)
    $stored = Get-StackBridgeLocalAuth -Path $Path
    foreach ($key in $stored.Keys) {
        if ([string]::IsNullOrEmpty([Environment]::GetEnvironmentVariable($key, 'Process'))) {
            [Environment]::SetEnvironmentVariable($key, $stored[$key], 'Process')
        }
    }
}
