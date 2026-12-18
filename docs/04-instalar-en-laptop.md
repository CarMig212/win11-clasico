# 4. Instalar en la laptop (el lanzamiento)

Hazlo solo cuando la ISO ya deje todo bien en la VM, instalando desde cero.

## Checklist antes de formatear

- [ ] **Respaldo** de tus archivos (Documentos, Escritorio, Descargas, proyectos de la escuela) en disco externo o en la nube.
- [ ] **Repos con todo subido:** `git status` en cada uno, sin cambios pendientes ni ramas locales sin push.
- [ ] **Clave de recuperación de BitLocker / cifrado de dispositivo**, si lo tienes activo (búscala en tu cuenta Microsoft → Dispositivos).
- [ ] **Drivers de la LOQ 15IAX9** descargados de la página de soporte de Lenovo, sobre todo Wi-Fi y chipset, guardados en la USB por si Windows no los trae.
- [ ] **Licencia de StartAllBack** a la mano.
- [ ] **Contraseñas** y autenticador del celular funcionando (correo, escuela, GitHub).
- [ ] Exportar la configuración actual: `.\tools\export-current-settings.ps1`.

## Crear la USB

```powershell
.\build-iso.ps1 -SourceIso "D:\ISOs\Win11_es-MX_x64.iso"
```

Esta vez **sin** `-NoPrompt`, para que no reinstale por accidente si dejas la USB puesta.

1. Abre Rufus, elige la USB (mínimo 8 GB; **se borra todo** lo que tenga) y `out\Win11-Clasico.iso`.
2. Esquema de partición **GPT**, sistema destino **UEFI**.
3. Si Rufus ofrece opciones extra de "personalizar la instalación de Windows" (quitar cuenta Microsoft, etc.), **desmárcalas todas**: tu `autounattend.xml` ya hace eso y podrían chocar.

## Instalar

1. Con la laptop apagada y la USB conectada, enciéndela presionando **F12** (menú de arranque de Lenovo) y elige la USB.
2. Presiona una tecla cuando diga "Press any key to boot from CD or DVD".
3. Disco: borra las particiones del disco donde está Windows y elige el espacio sin asignar. **Fíjate bien en el disco** si tienes más de uno.
4. Lo demás es automático. Al primer inicio, conéctate al Wi-Fi si la post-instalación te lo pide.
5. Haz la **fase 2** siguiendo lo que ya probaste en la VM.
6. Corre Windows Update y Lenovo Vantage hasta que no haya nada pendiente.
