# fatpat_hud

A minimal white-outline HUD for FiveM: circular minimap outline plus health, armour, food and drink rings in one row. Built for **Qbox** (also supports QBCore, ESX and a standalone mode).

## Install

1. Put the `fatpat_hud` folder in your server's `resources` folder.
2. Add to `server.cfg`, after `qbx_core`:
   ```
   ensure fatpat_hud
   ```
3. **Qbox:** stop `qbx_hud` (or any other HUD/minimap script) so two HUDs don't fight over the minimap.
4. Restart the server.

The HUD hides on the character screen and while the pause menu is open.

## Align with the minimap (one time)

1. In game, type `/hudalign`. A red box shows where the UI thinks the minimap is.
2. Move it with `/hudmove <left> <bottom> <size>`, for example `/hudmove 1.1 2.4 25` (left in vw, bottom and size in vh).
3. When the box sits on the radar, copy the line shown in chat into `Config.Ui` in `config.lua`.
4. Type `/hudalign` again to hide the box.

## Config

Everything is in `config.lua`.

| Option | What it does |
| --- | --- |
| `Config.Framework` | `'qbox'` (default), `'auto'`, `'qb'`, `'esx'` or `'standalone'` |
| `Config.UseCircleMask` | `false` draws dark corners over the square minimap. `true` gives a real round map and needs `stream/circlemap.ytd` (not included) |
| `Config.Ui` | Position and size of the HUD |
| `Config.Decay` | Standalone food/water drain |
| `Config.DebugCommands` | `/eat`, `/drink`, `/hurt` for standalone testing |

## Exports (standalone food and drink)

```lua
exports['fatpat_hud']:AddFood(25)
exports['fatpat_hud']:AddWater(25)
exports['fatpat_hud']:SetNeeds(food, water)
```

## Files

- `fxmanifest.lua`: resource manifest
- `config.lua`: settings
- `client.lua`: minimap setup, stats, framework hooks
- `html/`: the UI (`index.html`, `style.css`, `script.js`)
