# Importa los .reg de config\settings\ (por ejemplo, la configuracion de StartAllBack
# que exportaste de tu Windows actual con tools\export-current-settings.ps1).

$dir = Join-Path $PSScriptRoot "config\settings"
$files = Get-ChildItem $dir -Filter *.reg -ErrorAction SilentlyContinue
if (-not $files) { Write-Host "  . No hay .reg en config\settings (nada que importar)" -ForegroundColor DarkGray; return }

foreach ($f in $files) {
    Write-Host "  - Importando $($f.Name)"
    reg import "$($f.FullName)" 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Warning "No se pudo importar $($f.Name)" }
}

# Reiniciar el Explorador para que StartAllBack tome la configuracion
Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
