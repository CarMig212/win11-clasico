#Requires -RunAsAdministrator
<#
.SYNOPSIS
  Genera tu ISO personalizada de Windows 11 a partir de la ISO oficial.

.DESCRIPTION
  1. Copia el contenido de la ISO oficial a una carpeta de trabajo.
  2. Genera autounattend.xml desde la plantilla con tu usuario y contrasena.
  3. Mete la carpeta payload\ (scripts de post-instalacion) en
     sources\$OEM$\$$\Setup\Scripts\  -> Windows la copia a C:\Windows\Setup\Scripts\
  4. Mete assets\ (fondos, temas, iconos que tu pongas) junto a los scripts.
  5. Arma la ISO nueva con oscdimg (viene con el Windows ADK).

  La ISO oficial NO se modifica: todo se hace sobre una copia.

.EXAMPLE
  .\build-iso.ps1 -SourceIso "D:\ISOs\Win11_es-MX_x64.iso"

.EXAMPLE
  # Para la maquina virtual: sin el mensaje "Press any key to boot from CD"
  .\build-iso.ps1 -SourceIso "D:\ISOs\Win11_es-MX_x64.iso" -NoPrompt
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$SourceIso,

    [string]$OutputIso = (Join-Path $PSScriptRoot "out\Win11-Clasico.iso"),

    [string]$ComputerName = "LOQ-CARLOS",

    # Quita el "Press any key..." al arrancar. Comodo en la VM; en la laptop
    # mejor dejarlo para no reinstalar por accidente si se queda la USB puesta.
    [switch]$NoPrompt
)

$ErrorActionPreference = "Stop"
$root    = $PSScriptRoot
$workDir = Join-Path $root "work\iso"

function Write-Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }

# --- 0. Buscar oscdimg -------------------------------------------------------
Write-Step "Buscando oscdimg (Windows ADK)"
$oscdimg = Join-Path ${env:ProgramFiles(x86)} "Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe"
if (-not (Test-Path $oscdimg)) {
    $found = Get-Command oscdimg.exe -ErrorAction SilentlyContinue
    if ($found) { $oscdimg = $found.Source }
    else {
        throw "No encontre oscdimg.exe. Instala el Windows ADK (solo hace falta 'Herramientas de implementacion'). Ver docs\01-preparar.md"
    }
}
Write-Host "    $oscdimg"

if (-not (Test-Path $SourceIso)) { throw "No existe la ISO: $SourceIso" }

# --- 1. Datos de la cuenta -----------------------------------------------------
Write-Step "Datos de tu cuenta local (no se guardan en el repo)"
$user = Read-Host "Nombre de usuario (sin espacios ni simbolos, ej. carlos)"
if ($user -notmatch '^[A-Za-z0-9._-]{1,20}$') { throw "Usuario invalido. Usa letras, numeros, punto, guion o guion bajo (max 20)." }
$display = Read-Host "Nombre para mostrar (ej. Carlos Miguel)"
if ([string]::IsNullOrWhiteSpace($display)) { $display = $user }
$sec1 = Read-Host "Contrasena" -AsSecureString
$sec2 = Read-Host "Repite la contrasena" -AsSecureString
$p1 = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec1))
$p2 = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec2))
if ($p1 -ne $p2) { throw "Las contrasenas no coinciden." }
if ([string]::IsNullOrEmpty($p1)) { throw "Pon una contrasena: el inicio automatico la necesita y es mas seguro." }

# --- 2. Copiar la ISO oficial ------------------------------------------------
Write-Step "Copiando el contenido de la ISO oficial a work\iso"
if (Test-Path $workDir) { Remove-Item $workDir -Recurse -Force }
New-Item -ItemType Directory -Path $workDir -Force | Out-Null

$mount = Mount-DiskImage -ImagePath (Resolve-Path $SourceIso).Path -PassThru
try {
    $letter = ($mount | Get-Volume).DriveLetter
    if (-not $letter) { throw "No se pudo montar la ISO." }
    robocopy "$($letter):\" $workDir /E /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy fallo con codigo $LASTEXITCODE" }
}
finally {
    Dismount-DiskImage -ImagePath (Resolve-Path $SourceIso).Path | Out-Null
}
# Los archivos copiados de una ISO quedan de solo lectura
Get-ChildItem $workDir -Recurse -File | ForEach-Object { $_.IsReadOnly = $false }

if (-not (Test-Path (Join-Path $workDir "sources\install.wim")) -and
    -not (Test-Path (Join-Path $workDir "sources\install.esd"))) {
    throw "Esto no parece una ISO de Windows (no hay sources\install.wim/esd)."
}

# --- 3. Generar autounattend.xml ---------------------------------------------
Write-Step "Generando autounattend.xml"
$esc = { param($s) [Security.SecurityElement]::Escape($s) }
$xml = Get-Content (Join-Path $root "unattend\autounattend.template.xml") -Raw -Encoding UTF8
$xml = $xml.Replace("{{USERNAME}}",      (& $esc $user))
$xml = $xml.Replace("{{DISPLAY_NAME}}",  (& $esc $display))
$xml = $xml.Replace("{{PASSWORD}}",      (& $esc $p1))
$xml = $xml.Replace("{{COMPUTER_NAME}}", (& $esc $ComputerName))
if ($xml -match '\{\{[A-Z_]+\}\}') { throw "Quedo un marcador sin reemplazar en la plantilla: $($Matches[0])" }
[xml]$null = $xml   # valida que sea XML correcto
[IO.File]::WriteAllText((Join-Path $workDir "autounattend.xml"), $xml, (New-Object Text.UTF8Encoding $false))
$p1 = $p2 = $null

# --- 4. Meter payload y assets -----------------------------------------------
Write-Step "Copiando scripts de post-instalacion y assets"
$scriptsDest = Join-Path $workDir 'sources\$OEM$\$$\Setup\Scripts'
New-Item -ItemType Directory -Path $scriptsDest -Force | Out-Null
Copy-Item (Join-Path $root "payload\*") $scriptsDest -Recurse -Force

$assets = Join-Path $root "assets"
if (Test-Path $assets) {
    $assetsDest = Join-Path $scriptsDest "postinstall\assets"
    New-Item -ItemType Directory -Path $assetsDest -Force | Out-Null
    Copy-Item (Join-Path $assets "*") $assetsDest -Recurse -Force -Exclude "LEEME.md"
}

# --- 5. Armar la ISO -----------------------------------------------------------
Write-Step "Armando la ISO con oscdimg (tarda unos minutos)"
$etfs   = Join-Path $workDir "boot\etfsboot.com"
$efiBin = if ($NoPrompt) { "efisys_noprompt.bin" } else { "efisys.bin" }
$efi    = Join-Path $workDir "efi\microsoft\boot\$efiBin"
if (-not (Test-Path $efi)) { throw "No encontre $efi en la ISO." }

New-Item -ItemType Directory -Path (Split-Path $OutputIso) -Force | Out-Null
if (Test-Path $OutputIso) { Remove-Item $OutputIso -Force }

# Se pasa como una sola cadena para que las comillas lleguen tal cual a oscdimg
# (asi funciona aunque la ruta tenga espacios, ej. C:\Users\Carlos Miguel\...)
$argLine = "-m -o -u2 -udfver102 -lWIN11_CLASICO -bootdata:2#p0,e,b`"$etfs`"#pEF,e,b`"$efi`" `"$workDir`" `"$OutputIso`""
$proc = Start-Process -FilePath $oscdimg -ArgumentList $argLine -Wait -NoNewWindow -PassThru
if ($proc.ExitCode -ne 0) { throw "oscdimg fallo con codigo $($proc.ExitCode)" }

# El autounattend.xml de work\ tiene tu contrasena: se borra
Remove-Item (Join-Path $workDir "autounattend.xml") -Force

$size = [math]::Round((Get-Item $OutputIso).Length / 1GB, 2)
Write-Host "`nListo: $OutputIso ($size GB)" -ForegroundColor Green
Write-Host "Siguiente paso: pruebala en una maquina virtual (docs\02-probar-en-vm.md)."
Write-Host "Ojo: la ISO generada SI lleva tu contrasena dentro. No la compartas." -ForegroundColor Yellow
