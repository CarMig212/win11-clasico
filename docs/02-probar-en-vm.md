# 2. Probar en una máquina virtual

Aquí puedes romper todo sin miedo. Tu Windows actual no se toca.

## Generar la ISO de prueba

```powershell
.\build-iso.ps1 -SourceIso "D:\ISOs\Win11_es-MX_x64.iso" -NoPrompt
```

`-NoPrompt` quita el "Press any key to boot from CD" para que la VM arranque directo.

## Crear la VM en VirtualBox

1. **Nueva** → elige la ISO, tipo Windows, versión **Windows 11 (64-bit)**. **Marca "Skip Unattended Installation" / "Omitir instalación desatendida"**, para que VirtualBox no meta su propia instalación automática y use la tuya.
2. Recursos: **8 GB de RAM**, **4 CPUs**, disco de **64 GB**.
3. En Configuración → Sistema revisa que estén **EFI**, **TPM 2.0** y **Secure Boot** (VirtualBox 7 los pone solos para Windows 11).
4. Almacenamiento → pon `out\Win11-Clasico.iso` en la unidad óptica.
5. Arranca.

## Durante la instalación

- **Clave de producto:** en la VM elige "No tengo clave de producto" y luego **Windows 11 Home**. En tu laptop esto no aparece, porque la toma del firmware.
- **Disco:** elige el disco de la VM y "Siguiente".
- Lo demás pasa solo. Al primer inicio se abre la ventana de post-instalación: déjala terminar.

## Antes de experimentar

Apaga la VM y toma una **instantánea** (snapshot) llamada "Recién instalado". Antes de cada cambio de la fase 2, toma otra. Si algo truena, regresas en segundos.

## El ciclo

1. Pruebas algo en la VM.
2. Si te gusta, lo pasas al repo (script, `.reg`, lista de apps o assets).
3. Haces commit.
4. Cada tanto regeneras la ISO e instalas desde cero en la VM para confirmar que **la ISO sola** deja todo como quieres.

Logs de la post-instalación: `C:\Windows\Setup\Scripts\postinstall\logs\`
