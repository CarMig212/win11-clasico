# Instala con winget los programas de config\winget-apps.txt.
# Espera a que haya internet y a que winget este listo (en el primer inicio tarda un poco).

function Test-Internet {
    try { return (Test-NetConnection -ComputerName "www.microsoft.com" -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue) }
    catch { return $false }
}

Write-Host "  Esperando internet (hasta 5 min). Si no hay Wi-Fi, conectate desde la barra de tareas..."
$deadline = (Get-Date).AddMinutes(5)
while (-not (Test-Internet) -and (Get-Date) -lt $deadline) { Start-Sleep 10 }
if (-not (Test-Internet)) {
    Write-Warning "Sin internet: me salto la instalacion de programas. Usa 'Repetir post-instalacion' cuando tengas conexion."
    return
}

Write-Host "  Esperando a winget..."
$deadline = (Get-Date).AddMinutes(5)
while (-not (Get-Command winget -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline) {
    # Forzar el registro de App Installer (trae winget)
    Get-AppxPackage -Name Microsoft.DesktopAppInstaller -ErrorAction SilentlyContinue |
        ForEach-Object { Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppxManifest.xml" -ErrorAction SilentlyContinue }
    Start-Sleep 10
}
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Warning "winget no esta disponible todavia. Actualiza 'Instalador de aplicacion' en la Store y repite."
    return
}

winget source update --disable-interactivity | Out-Null

$list = Join-Path $PSScriptRoot "config\winget-apps.txt"
$apps = Get-Content $list | ForEach-Object { ($_ -split "#")[0].Trim() } | Where-Object { $_ }

$failed = @()
foreach ($line in $apps) {
    # Formato: Id   o   msstore:Id
    $source = "winget"; $id = $line
    if ($line.StartsWith("msstore:")) { $source = "msstore"; $id = $line.Substring(8) }

    Write-Host "  + $id ($source)"
    winget install --id $id --exact --source $source --silent `
        --accept-package-agreements --accept-source-agreements --disable-interactivity
    # 0 = instalado; -1978335189 = ya estaba instalado y al dia
    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189) { $failed += $id }
}

if ($failed) {
    Write-Warning ("No se pudieron instalar: " + ($failed -join ", "))
    Write-Warning "Revisa el Id con: winget search <nombre>  y corrige config\winget-apps.txt"
}
