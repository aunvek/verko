# verko.

![verko.](assets/verko.svg)

**by aunvek & GPT-6.2**

Luau client utilities. Combat, visuals & HUD.

## Loader

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/aunvek/verko/main/verko.lua"))()
```

## v1.6

| Module | Features |
| --- | --- |
| Combat | Head/body, adaptive FOV, smoothing, distance, angle and speed limits, filters |
| Visual | Independent highlight, box, names, health and team filter |
| HUD | Crosshair styles, color and size, FOV opacity, FPS, frame time and placement |
| Misc | Configurable menu key, reset, automatic local configuration |

## Controls

- Right mouse button — aim assist (when enabled).
- Insert — menu (default; configurable).
- Close — unload and save settings.

## Configuration

Local per-account JSON (`verko_config_<UserId>.json`). Automatic restore, backup and session fallback. Compatible with v1.4 and v1.5 settings.

Release candidate · Runtime validation pending. Use only in authorized environments; review remote code before execution.

---

aunvek / verko.
