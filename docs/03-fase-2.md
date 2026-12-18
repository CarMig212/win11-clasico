# 3. Fase 2: aspecto Windows 7

La lista completa con niveles de riesgo está en `payload/postinstall/FASE-2-checklist.txt` (también queda en el escritorio después de instalar).

## Orden recomendado

1. **StartAllBack:** licencia y revisar tu configuración importada.
2. **Windhawk:** mods. Son los más fáciles de quitar si algo falla.
3. **Efecto Aero:** transparencia y desenfoque de ventanas.
4. **Tema visual de 7:** parcheador de temas + `.msstyles`.
5. **Iconos de 7:** de preferencia por redirección (Windhawk), sin reemplazar DLLs del sistema.
6. **Sonidos.**
7. **Pantalla de bloqueo e inicio de sesión (AuthUX u otra):** al final y con mucho cuidado.

## Reglas

- Una cosa a la vez, con snapshot antes.
- Descarga solo de la página o el repo oficial de cada proyecto.
- Después de cada cambio: reinicia, bloquea con Win+L, abre el Explorador, un juego y un programa pesado. Si todo jala, se queda.
- Si después de una actualización de Windows algo se rompe (pasa con temas y con la pantalla de inicio de sesión), espera a que el proyecto saque versión compatible o desactívalo.

## Pasar cambios al repo

- Ajustes de registro → `payload/postinstall/02-tweaks.ps1`
- Configuraciones exportadas → `.reg` en `config/settings/` (con cuidado con licencias)
- Instaladores y recursos → `assets/tools/`, `assets/themes/`, etc.
- Programas con Id de winget → `config/winget-apps.txt`
