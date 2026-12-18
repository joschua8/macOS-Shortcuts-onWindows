# Installiert MacShortcuts: prueft/installiert AutoHotkey v2, kopiert das Skript
# nach %LOCALAPPDATA%\MacShortcuts und startet es bei jeder Anmeldung mit
# Adminrechten (ohne UAC-Abfrage) ueber die Aufgabenplanung.
$ErrorActionPreference = 'Stop'

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

function Find-AutoHotkey {
    $candidates = @(
        "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe",
        "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe",
        "${env:ProgramFiles(x86)}\AutoHotkey\v2\AutoHotkey64.exe"
    )
    foreach ($c in $candidates) { if ($c -and (Test-Path $c)) { return $c } }
    return $null
}

try {
    $ahk = Find-AutoHotkey
    if (-not $ahk) {
        Write-Host "AutoHotkey v2 nicht gefunden - Installation ueber winget ..." -ForegroundColor Yellow
        winget install --id AutoHotkey.AutoHotkey -e
        $ahk = Find-AutoHotkey
        if (-not $ahk) { throw "AutoHotkey v2 nicht gefunden. Bitte von https://www.autohotkey.com installieren und erneut ausfuehren." }
    }
    Write-Host "AutoHotkey: $ahk"

    $target = Join-Path $env:LOCALAPPDATA 'MacShortcuts'
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    Copy-Item (Join-Path $PSScriptRoot 'MacShortcuts.ahk') $target -Force
    $script = Join-Path $target 'MacShortcuts.ahk'

    # Laufende Instanz beenden (wird gleich neu gestartet)
    Get-CimInstance Win32_Process |
        Where-Object { $_.Name -like 'AutoHotkey*' -and $_.CommandLine -like '*MacShortcuts.ahk*' } |
        ForEach-Object { Invoke-CimMethod -InputObject $_ -MethodName Terminate | Out-Null }

    $user     = "$env:USERDOMAIN\$env:USERNAME"
    $action   = New-ScheduledTaskAction -Execute $ahk -Argument "`"$script`""
    $trigger  = New-ScheduledTaskTrigger -AtLogOn -User $user
    $taskUser = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
                    -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
    Register-ScheduledTask -TaskName 'MacShortcuts' -Action $action -Trigger $trigger `
        -Principal $taskUser -Settings $settings -Force | Out-Null
    Start-ScheduledTask -TaskName 'MacShortcuts'

    # Windows-Tasten auf Treiber-Ebene umbelegen: LWin -> F13, RWin -> F14.
    # Dadurch kann Windows Kuerzel wie Win+L nicht mehr abfangen.
    $kbKey  = 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layout'
    $ourMap = [byte[]](0,0,0,0, 0,0,0,0, 3,0,0,0, 0x64,0x00,0x5B,0xE0, 0x65,0x00,0x5C,0xE0, 0,0,0,0)
    $current = (Get-ItemProperty -Path $kbKey -ErrorAction SilentlyContinue).'Scancode Map'
    $needReboot = $false
    if ($null -eq $current) {
        New-ItemProperty -Path $kbKey -Name 'Scancode Map' -PropertyType Binary -Value $ourMap -Force | Out-Null
        $needReboot = $true
    } elseif (Compare-Object $current $ourMap) {
        Write-Host "Es gibt bereits eine andere Tastenumbelegung (Scancode Map) - wird NICHT ueberschrieben." -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "Fertig! Mac-Shortcuts laufen und starten automatisch bei der Anmeldung." -ForegroundColor Green
    Write-Host "Pausieren: Strg+Alt+Esc oder ueber das Tray-Icon. Sperren: Strg+Cmd+Q."
    if ($needReboot) {
        Write-Host ""
        Write-Host "WICHTIG: Bitte den PC neu starten - erst dann ist die Cmd-Taste umgestellt." -ForegroundColor Yellow
    }
} catch {
    Write-Host "Fehler: $_" -ForegroundColor Red
}
Read-Host "Enter zum Schliessen"
