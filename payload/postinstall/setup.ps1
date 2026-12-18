<#
  Post-instalacion. Corre sola en el primer inicio de sesion (FirstLogonCommands),
  y la puedes volver a correr a mano cuando quieras: todos los pasos se pueden
  repetir sin romper nada.

    powershell -ExecutionPolicy Bypass -File C:\Windows\Setup\Scripts\postinstall\setup.ps1

  Log: C:\Windows\Setup\Scripts\postinstall\logs\
#>
$ErrorActionPreference = "Continue"

# Si se abrio sin permisos de administrador (ej. desde el acceso directo), se re-lanza elevado
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

$here = $PSScriptRoot
$logDir = Join-Path $here "logs"
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
Start-Transcript -Path (Join-Path $logDir ("setup-{0:yyyyMMdd-HHmmss}.log" -f (Get-Date))) | Out-Null

$host.UI.RawUI.WindowTitle = "Post-instalacion Win11 Clasico - no cierres esta ventana"

$steps = @(
    "01-debloat.ps1",
    "02-tweaks.ps1",
    "03-apps.ps1",
    "04-restore-settings.ps1",
    "05-assets.ps1"
)

foreach ($s in $steps) {
    Write-Host "`n==================== $s ====================" -ForegroundColor Cyan
    try { & (Join-Path $here $s) }
    catch { Write-Warning "El paso $s fallo: $_  (sigo con los demas)" }
}

# Dejar en el escritorio la lista de la fase 2 (cambios manuales a fondo)
$desktop = [Environment]::GetFolderPath("Desktop")
Copy-Item (Join-Path $here "FASE-2-checklist.txt") (Join-Path $desktop "FASE-2 - aspecto Windows 7.txt") -Force -ErrorAction SilentlyContinue

# Acceso directo para volver a correr esto
$ws  = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut((Join-Path $desktop "Repetir post-instalacion.lnk"))
$lnk.TargetPath = "powershell.exe"
$lnk.Arguments  = "-NoProfile -ExecutionPolicy Bypass -File `"$here\setup.ps1`""
$lnk.Save()

Stop-Transcript | Out-Null

Write-Host "`nListo. Reinicia para que todo se aplique." -ForegroundColor Green
Write-Host "Si algo no se instalo (por ejemplo, por falta de internet), usa el acceso directo 'Repetir post-instalacion' del escritorio."
Read-Host "Presiona Enter para cerrar"
