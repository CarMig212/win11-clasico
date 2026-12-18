# Ajustes de registro "estilo LTSC": sin anuncios, sin widgets, sin busqueda web,
# menu contextual clasico, extensiones visibles, etc.
# Ninguno toca Defender, el firewall ni Windows Update.

function Set-Reg($path, $name, $value, $type = "DWord") {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    New-ItemProperty -Path $path -Name $name -Value $value -PropertyType $type -Force | Out-Null
}

Write-Host "  - Menu contextual clasico (el de 'Mostrar mas opciones' directo)"
$clsid = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
if (-not (Test-Path $clsid)) { New-Item -Path $clsid -Force | Out-Null }
Set-ItemProperty -Path $clsid -Name "(default)" -Value ""

Write-Host "  - Explorador: ver extensiones y archivos ocultos, abrir en 'Este equipo'"
$adv = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
Set-Reg $adv "HideFileExt" 0
Set-Reg $adv "Hidden" 1
Set-Reg $adv "LaunchTo" 1

Write-Host "  - Sin widgets ni noticias"
Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Dsh" "AllowNewsAndInterests" 0

Write-Host "  - Busqueda del menu inicio sin resultados de Bing"
Set-Reg "HKCU:\Software\Policies\Microsoft\Windows\Explorer" "DisableSearchBoxSuggestions" 1

Write-Host "  - Sin apps sugeridas, anuncios ni instalaciones silenciosas"
$cdm = "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
foreach ($n in "SilentInstalledAppsEnabled","SystemPaneSuggestionsEnabled","SoftLandingEnabled",
               "SubscribedContent-338388Enabled","SubscribedContent-338389Enabled",
               "SubscribedContent-353694Enabled","SubscribedContent-353696Enabled",
               "PreInstalledAppsEnabled","OemPreInstalledAppsEnabled") {
    Set-Reg $cdm $n 0
}
Set-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures" 1
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_IrisRecommendations" 0
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement" "ScoobeSystemSettingEnabled" 0

Write-Host "  - Sin ID de publicidad"
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" 0

Write-Host "  - Copilot apagado (politica)"
Set-Reg "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot" 1

Write-Host "  - Visor de fotos de Windows (el de Windows 7) disponible en 'Abrir con'"
$pv = "HKLM:\SOFTWARE\Microsoft\Windows Photo Viewer\Capabilities\FileAssociations"
foreach ($ext in ".jpg",".jpeg",".png",".bmp",".gif",".tif",".tiff",".ico",".jfif",".dib",".wdp") {
    Set-Reg $pv $ext "PhotoViewer.FileAssoc.Tiff" "String"
}

Write-Host "  - Mostrar segundos y el icono de 'Equipo' en el escritorio"
Set-Reg $adv "ShowSecondsInSystemClock" 1
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel" "{20D04FE0-3AEA-1069-A2D8-08002B30309D}" 0

Write-Host "  - Plan de energia: Alto rendimiento disponible (laptop conectada)"
powercfg -duplicatescheme 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2>$null | Out-Null
