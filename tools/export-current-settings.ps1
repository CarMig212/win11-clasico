<#
  Corre esto en tu Windows ACTUAL (antes de formatear) para guardar la
  configuracion que ya tienes y meterla en la ISO.

  Exporta:
    - StartAllBack  (HKCU\Software\StartIsBack)

  Se guardan en payload\postinstall\config\settings\*.reg
  Esos .reg estan en .gitignore porque pueden incluir datos de licencia.
#>
$dest = Join-Path $PSScriptRoot "..\payload\postinstall\config\settings"
New-Item -ItemType Directory -Path $dest -Force | Out-Null

$exports = @{
    "startallback.reg" = "HKCU\Software\StartIsBack"
}

foreach ($file in $exports.Keys) {
    $key = $exports[$file]
    $out = Join-Path $dest $file
    reg query $key *> $null
    if ($LASTEXITCODE -ne 0) { Write-Warning "No existe $key (se salta)"; continue }
    reg export $key $out /y | Out-Null
    Write-Host "Exportado $key -> $out" -ForegroundColor Green
}

Write-Host "`nAgrega aqui mas claves si encuentras otras configuraciones que quieras conservar."
