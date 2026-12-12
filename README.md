# AddonTemplate

[Español](README.es.md)

Addon for WoW Forever (client 1.60, Interface 16001), made by [GG Forge](https://gg-forge.com/en/?ref=addontemplate). In English, Spanish and Portuguese.

## Usage
- Minimap icon or `/addontemplate`: open or close the window.
- `/addontemplate minimap`: show or hide the minimap icon.
- `/addontemplate help`: list the commands.

## Lightweight
No background timers, the window is created only when you open it, and it does nothing in combat.

## Development
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Releases are published to CurseForge and Wago by pushing a `vX.Y.Z` tag (see `docs/publicar.md`).
