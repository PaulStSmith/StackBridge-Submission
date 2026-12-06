<#
.SYNOPSIS Configure loopback IIS proxy and a normal-user Phoenix logon task.
.DESCRIPTION Run elevated after downloading signed Microsoft installers into .tools/iis-installers.
#>
param([string]$TaskUser = "$env:USERDOMAIN\$env:USERNAME")
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
Start-Transcript -Path (Join-Path $projectRoot '.tools\iis-deploy.log') -Force | Out-Null
try {
    $appcmd = Join-Path $env:windir 'System32\inetsrv\appcmd.exe'
    # Check native exit codes so a failed IIS operation cannot be reported as success.
    function Invoke-IisCommand {
        param([Parameter(ValueFromRemainingArguments=$true)][string[]]$CommandArguments)
        & $appcmd @CommandArguments
        if ($LASTEXITCODE -ne 0) { throw "IIS command failed: $($CommandArguments[0])" }
    }
    $backup = 'StackBridge-before-' + (Get-Date -Format 'yyyyMMdd-HHmmss')
    Invoke-IisCommand add backup $backup
    foreach ($package in @('rewrite','arr')) {
        $dll = if ($package -eq 'rewrite') { 'rewrite.dll' } else { 'requestRouter.dll' }
        if (-not (Test-Path (Join-Path $env:windir "System32\inetsrv\$dll"))) {
            $installer = Join-Path $projectRoot ".tools\iis-installers\$package.msi"
            $signature = Get-AuthenticodeSignature -LiteralPath $installer
            if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'CN=Microsoft Corporation') { throw 'Microsoft installer signature validation failed.' }
            $installation = Start-Process msiexec.exe -WindowStyle Hidden -Wait -PassThru -ArgumentList @('/i',"`"$installer`"",'/qn','/norestart')
            if ($installation.ExitCode -notin @(0,3010)) { throw "$package install failed: $($installation.ExitCode)" }
            if ($installation.ExitCode -eq 3010) { Write-Output "$package requested restart; no automatic reboot performed." }
        }
    }
    Enable-WindowsOptionalFeature -Online -FeatureName IIS-WebSockets -All -NoRestart | Select-Object RestartNeeded
    Invoke-IisCommand set config /section:system.webServer/proxy /enabled:true /preserveHostHeader:true /timeout:00:05:00 /commit:apphost
    Add-Type -Path (Join-Path $env:windir 'System32\inetsrv\Microsoft.Web.Administration.dll')
    $manager = New-Object Microsoft.Web.Administration.ServerManager
    $sitePath = Join-Path $projectRoot '.tools\iis-site'
    New-Item -ItemType Directory -Force -Path $sitePath | Out-Null
    $site = $manager.Sites['StackBridgeLocal']
    if (-not $site) {
        $conflict = @($manager.Sites | ForEach-Object { $_.Bindings } | Where-Object { $_.BindingInformation -match ':4000:' })
        if ($conflict.Count -gt 0) { throw 'Port 4000 is already bound by another IIS site.' }
        if (-not $manager.ApplicationPools['StackBridgeLocal']) {
            $pool = $manager.ApplicationPools.Add('StackBridgeLocal')
            $pool.ManagedRuntimeVersion = ''
        }
        $site = $manager.Sites.Add('StackBridgeLocal','http','127.0.0.1:4000:localhost',$sitePath)
        $site.Bindings.Add('[::1]:4000:localhost', 'http')
        $site.Applications['/'].ApplicationPoolName = 'StackBridgeLocal'
        $manager.CommitChanges()
    } elseif ($site.Applications['/'].VirtualDirectories['/'].PhysicalPath -ne $sitePath) {
        throw 'StackBridgeLocal exists with an unexpected physical path.'
    }
    Invoke-IisCommand set config StackBridgeLocal /section:system.webServer/webSocket /enabled:true /commit:apphost
    @"
<?xml version="1.0" encoding="utf-8"?>
<configuration><system.webServer>
  <httpErrors existingResponse="PassThrough" />
  <rewrite><rules><rule name="StackBridge loopback proxy" stopProcessing="true">
    <match url="(.*)" />
    <action type="Rewrite" url="http://127.0.0.1:4002/{R:1}" appendQueryString="true" />
  </rule></rules></rewrite>
</system.webServer></configuration>
"@ | Set-Content -Encoding utf8 -LiteralPath (Join-Path $sitePath 'web.config')
    & icacls.exe $sitePath /grant 'IIS AppPool\StackBridgeLocal:(OI)(CI)(RX)' /T
    if ($LASTEXITCODE -ne 0) { throw 'Failed to grant site-only IIS read access.' }
    # Interactive limited token preserves CLI login and DPAPI without running Phoenix as administrator.
    $launcher = Join-Path $projectRoot 'scripts\start-iis-backend.ps1'
    $powershell = Join-Path $env:ProgramFiles 'PowerShell\7\pwsh.exe'
    if (-not (Test-Path -LiteralPath $powershell)) { throw 'PowerShell 7 is required for the user-encrypted OAuth loader.' }
    $action = New-ScheduledTaskAction -Execute $powershell -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$launcher`"" -WorkingDirectory $projectRoot
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User $TaskUser
    $principal = New-ScheduledTaskPrincipal -UserId $TaskUser -LogonType Interactive -RunLevel Limited
    $settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew
    Register-ScheduledTask -TaskName StackBridgeLocalBackend -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Select-Object TaskName,State
    Start-ScheduledTask -TaskName StackBridgeLocalBackend
    $manager.Dispose()
    Write-Output "Configured http://localhost:4000 with backend 127.0.0.1:4002. IIS backup: $backup"
} catch {
    Write-Output "DEPLOYMENT FAILED: $($_.Exception.Message)"
    exit 1
} finally { Stop-Transcript | Out-Null }
