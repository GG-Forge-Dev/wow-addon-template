# AddonTemplate

[English](README.md)

Addon para WoW Forever (cliente 1.60, Interface 16001), hecho por [GG Forge](https://gg-forge.com/?ref=addontemplate). En inglés, español y portugués.

## Uso
- Icono del minimapa o `/addontemplate`: abre o cierra la ventana.
- `/addontemplate minimap`: muestra u oculta el icono del minimapa.
- `/addontemplate help`: lista los comandos.

## Ligero
Sin temporizadores en segundo plano, la ventana se crea solo al abrirla y no hace nada en combate.

## Desarrollo
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Se publica subiendo un tag `vX.Y.Z` (ver `docs/publicar.md`).
