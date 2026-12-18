# Win11 Clásico

Mi Windows 11 personalizado: limpio, ligero y con el aspecto de Windows 7. Se hace con la ISO **oficial** de Microsoft más scripts, sin activadores ni ISOs de terceros.

Pensado para mi Lenovo LOQ 15IAX9, que trae licencia de Windows 11 Home en el firmware y se activa sola.

## Cómo funciona

```
ISO oficial de Windows 11  ─┐
autounattend (plantilla)   ─┼─► build-iso.ps1 ─► out\Win11-Clasico.iso ─► VM (pruebas) ─► USB ─► laptop
payload\ (post-instalación) ─┤
assets\ (fondos, temas...) ─┘
```

1. **Instalación:** `autounattend.xml` pone el idioma es-MX, crea tu cuenta local (sin cuenta Microsoft obligatoria) y se salta las pantallas de la bienvenida. **La elección del disco se deja manual a propósito.**
2. **Primer inicio:** `setup.ps1` corre solo y ejecuta:
   | Paso | Qué hace | Se configura en |
   |---|---|---|
   | `01-debloat.ps1` | Quita apps de relleno | `config/remove-apps.txt` |
   | `02-tweaks.ps1` | Sin anuncios, widgets, Bing ni Copilot; menú contextual clásico | el mismo script |
   | `03-apps.ps1` | Instala programas con winget (StartAllBack, Windhawk, Lenovo Vantage...) | `config/winget-apps.txt` |
   | `04-restore-settings.ps1` | Importa tu configuración guardada (StartAllBack) | `config/settings/*.reg` |
   | `05-assets.ps1` | Copia fondos, sonidos, temas e iconos | `assets/` |
3. **Fase 2 (manual):** efecto Aero, tema de 7, iconos y pantalla de inicio de sesión. Deja una lista en el escritorio: `payload/postinstall/FASE-2-checklist.txt`.

Nada de esto desactiva Defender, el firewall ni Windows Update.

## Uso rápido

```powershell
# En PowerShell como administrador, dentro del repo
.\tools\export-current-settings.ps1                                  # una vez, en tu Windows actual
.\build-iso.ps1 -SourceIso "D:\ISOs\Win11_es-MX_x64.iso" -NoPrompt   # ISO para la VM
.\build-iso.ps1 -SourceIso "D:\ISOs\Win11_es-MX_x64.iso"             # ISO para la laptop
```

Si PowerShell no te deja correr scripts: `Set-ExecutionPolicy -Scope Process Bypass`.

## Guías

1. [Preparar](docs/01-preparar.md): qué instalar y qué descargar
2. [Probar en VM](docs/02-probar-en-vm.md)
3. [Fase 2: aspecto Windows 7](docs/03-fase-2.md)
4. [Instalar en la laptop](docs/04-instalar-en-laptop.md)

## Qué NO se sube al repo

ISOs, `work/`, `out/`, el `autounattend.xml` generado (lleva tu contraseña), los `.reg` exportados (pueden traer licencias) y `assets/` (recursos con derechos de autor). Ver `.gitignore`.
