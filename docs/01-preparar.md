# 1. Preparar (en tu Windows actual, sin formatear nada)

## Descargar la ISO oficial

1. Entra a la página de descarga de Windows 11 de Microsoft (microsoft.com/software-download/windows11).
2. En "Descargar imagen de disco (ISO)" elige **Windows 11 (multi-edition ISO)**.
3. Idioma: **Español (México)**. Importa porque la plantilla usa `es-MX`. Si bajas otro idioma, cambia los `es-MX` en `unattend/autounattend.template.xml`.
4. Guárdala en una carpeta fuera del repo, por ejemplo `D:\ISOs\`.

## Instalar herramientas

| Herramienta | Para qué | Cómo |
|---|---|---|
| Windows ADK | Trae `oscdimg`, que arma la ISO | Instalador de "Windows ADK" de Microsoft. Al instalar, marca **solo "Herramientas de implementación"** |
| VirtualBox 7 (o VMware Workstation Pro, gratis para uso personal) | Probar la ISO | `winget install Oracle.VirtualBox` |
| Rufus | Pasar la ISO a una USB al final | `winget install Rufus.Rufus` |
| Git | El repo | `winget install Git.Git` |

Tu laptop trae Windows 11 **Home**, que no tiene Hyper-V. Por eso VirtualBox o VMware.

## Guardar tu configuración actual

```powershell
.\tools\export-current-settings.ps1
```

Esto exporta tu configuración de StartAllBack a `payload/postinstall/config/settings/`. Anota también tus mods de Windhawk y lo que tengas personalizado. Sirve para irlo pasando al repo.

## Juntar los assets

Pon en `assets/` los fondos, sonidos, temas e iconos que ya usabas (ver `assets/LEEME.md`).

## Personalizar listas

- `payload/postinstall/config/remove-apps.txt`: qué apps quitar
- `payload/postinstall/config/winget-apps.txt`: qué programas instalar. Revisa los Id con `winget search <nombre>`.
