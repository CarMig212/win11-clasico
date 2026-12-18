# Quita las apps de config\remove-apps.txt (para tu usuario y para usuarios nuevos).
# Las que no existan se saltan sin error.

$list = Join-Path $PSScriptRoot "config\remove-apps.txt"
$patterns = Get-Content $list | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") }

$provisioned = Get-AppxProvisionedPackage -Online

foreach ($p in $patterns) {
    $found = $false

    Get-AppxPackage -AllUsers -Name $p -ErrorAction SilentlyContinue | ForEach-Object {
        $found = $true
        Write-Host "  - Quitando $($_.Name)"
        Remove-AppxPackage -Package $_.PackageFullName -AllUsers -ErrorAction SilentlyContinue
    }

    $provisioned | Where-Object { $_.DisplayName -like $p } | ForEach-Object {
        $found = $true
        Write-Host "  - Quitando (preinstalada) $($_.DisplayName)"
        Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction SilentlyContinue | Out-Null
    }

    if (-not $found) { Write-Host "  . $p no esta instalada" -ForegroundColor DarkGray }
}
