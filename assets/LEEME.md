# assets

Aquí van los recursos que quieres que la ISO traiga. Esta carpeta no se sube al repo (todo menos este archivo está en `.gitignore`), porque los fondos, iconos, sonidos y temas de Windows 7 tienen derechos de autor.

```
assets/
├── wallpapers/   fondos (.jpg/.png); el primero queda como fondo de pantalla
├── sounds/       sonidos (.wav)
├── themes/       temas .msstyles y su carpeta
├── icons/        paquetes de iconos
└── tools/        instaladores para la fase 2 (por ejemplo, la herramienta del efecto Aero)
```

`build-iso.ps1` copia todo esto dentro de la ISO, y `05-assets.ps1` lo acomoda en el sistema al instalar.
