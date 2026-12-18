# Entfernt MacShortcuts wieder vollstaendig und stellt Win+L (Sperren) wieder her.
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

Get-CimInstance Win32_Process |
    Where-Object { $_.Name -like 'AutoHotkey*' -and $_.CommandLine -like '*MacShortcuts.ahk*' } |
    ForEach-Object { Invoke-CimMethod -InputObject $_ -MethodName Terminate | Out-Null }

Unregister-ScheduledTask -TaskName 'MacShortcuts' -Confirm:$false -ErrorAction SilentlyContinue

$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System'
if (Test-Path $key) {
    Remove-ItemProperty -Path $key -Name 'DisableLockWorkstation' -ErrorAction SilentlyContinue
}

Remove-Item (Join-Path $env:LOCALAPPDATA 'MacShortcuts') -Recurse -Force -ErrorAction SilentlyContinue

# Tastenumbelegung entfernen (nur wenn es unsere ist)
$kbKey  = 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layout'
$ourMap = [byte[]](0,0,0,0, 0,0,0,0, 3,0,0,0, 0x64,0x00,0x5B,0xE0, 0x65,0x00,0x5C,0xE0, 0,0,0,0)
$current = (Get-ItemProperty -Path $kbKey -ErrorAction SilentlyContinue).'Scancode Map'
$removedMap = $false
if ($null -ne $current -and -not (Compare-Object $current $ourMap)) {
    Remove-ItemProperty -Path $kbKey -Name 'Scancode Map'
    $removedMap = $true
}

Write-Host "MacShortcuts entfernt." -ForegroundColor Green
if ($removedMap) {
    Write-Host "Bitte den PC neu starten, damit die Windows-Taste wieder normal funktioniert." -ForegroundColor Yellow
}
Read-Host "Enter zum Schliessen"
