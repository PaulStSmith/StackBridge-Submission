<# .SYNOPSIS Configure direct Phoenix startup with a limited-user logon task. #>
param([string]$TaskUser = "$env:USERDOMAIN\$env:USERNAME")
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
$taskName = 'StackBridgeLocalBackend'
$existing = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($existing) {
    # Refuse to retarget an unrelated task that happens to reuse this name.
    $oldLauncher = Join-Path $PSScriptRoot 'start-iis-backend.ps1'
    $newLauncher = Join-Path $PSScriptRoot 'start-local-server.ps1'
    if (-not ($existing.Actions.Arguments -like ('*' + $oldLauncher + '*') -or $existing.Actions.Arguments -like ('*' + $newLauncher + '*'))) {
        throw 'Existing task has an unexpected launcher; no task changed.'
    }
    Stop-ScheduledTask -TaskName $taskName -ErrorAction Stop
    # Stop is asynchronous; IgnoreNew would discard a start while the old instance exits.
    $stopDeadline = [DateTime]::UtcNow.AddSeconds(20)
    while ((Get-ScheduledTask -TaskName $taskName).State.ToString() -eq 'Running') {
        if ([DateTime]::UtcNow -ge $stopDeadline) { throw 'Old task did not stop; no competing instance started.' }
        Start-Sleep -Milliseconds 200
    }
}
$powershell = Join-Path $env:ProgramFiles 'PowerShell\7\pwsh.exe'
if (-not (Test-Path -LiteralPath $powershell)) { throw 'PowerShell 7 is required.' }
$launcher = Join-Path $PSScriptRoot 'start-local-server.ps1'
$action = New-ScheduledTaskAction -Execute $powershell -Argument "-NoProfile -WindowStyle Hidden -File `"$launcher`"" -WorkingDirectory $projectRoot
if ($existing) {
    # Preserve the existing interactive, non-elevated identity and trigger/settings.
    if ([int]$existing.Principal.RunLevel -ne 0) { throw 'Expected a limited-user task.' }
    Set-ScheduledTask -TaskName $taskName -Action $action -ErrorAction Stop | Out-Null
} else {
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User $TaskUser
    $principal = New-ScheduledTaskPrincipal -UserId $TaskUser -LogonType Interactive -RunLevel Limited
    $settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew
    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -ErrorAction Stop | Out-Null
}
Start-ScheduledTask -TaskName $taskName -ErrorAction Stop
Write-Output 'Direct Phoenix startup configured at http://localhost:4000 under the limited user.'
