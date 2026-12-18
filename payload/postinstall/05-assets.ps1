# Copia lo que pusiste en assets\ del repo a su lugar en el sistema.
#   assets\wallpapers\  -> C:\Windows\Web\Wallpaper\Clasico\  (el primero queda de fondo)
#   assets\sounds\      -> C:\Windows\Media\Clasico\
#   assets\themes\      -> C:\Windows\Resources\Themes\      (aplicarlos es parte de la FASE-2)
#   assets\icons\       -> C:\Clasico\icons\
#   assets\tools\       -> C:\Clasico\tools\                 (instaladores para la FASE-2)

$assets = Join-Path $PSScriptRoot "assets"
if (-not (Test-Path $assets)) { Write-Host "  . No hay carpeta assets (nada que copiar)" -ForegroundColor DarkGray; return }

$map = @{
    "wallpapers" = "C:\Windows\Web\Wallpaper\Clasico"
    "sounds"     = "C:\Windows\Media\Clasico"
    "themes"     = "C:\Windows\Resources\Themes"
    "icons"      = "C:\Clasico\icons"
    "tools"      = "C:\Clasico\tools"
}

foreach ($k in $map.Keys) {
    $src = Join-Path $assets $k
    if (Test-Path $src) {
        Write-Host "  - $k -> $($map[$k])"
        New-Item -ItemType Directory -Path $map[$k] -Force | Out-Null
        Copy-Item (Join-Path $src "*") $map[$k] -Recurse -Force
    }
}

# Fondo de pantalla
$wp = Get-ChildItem "C:\Windows\Web\Wallpaper\Clasico" -Include *.jpg,*.jpeg,*.png -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($wp) {
    Write-Host "  - Fondo: $($wp.Name)"
    Add-Type @"
using System.Runtime.InteropServices;
public class Wp { [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int SystemParametersInfo(int a, int b, string c, int d); }
"@
    [Wp]::SystemParametersInfo(20, 0, $wp.FullName, 3) | Out-Null
}
