# verko.

![verko.](assets/verko.svg)

**by aunvek & GPT-6.2**

Luau client utilities. Combat, visuals & HUD.

## Loader

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/aunvek/verko/main/verko.lua"))()
```

## v1.4

- Combat — head / body targeting, adaptive FOV, distance and angular limits, rotation speed, smoothing, team and visibility filters.
- Visuals — ESP highlight, 2D box, name, health bar and independent team filter.
- HUD — crosshair, independent top-right FPS overlay, draggable panel and Insert shortcut.

- Config — per-account local JSON, automatic restore, session fallback and reset.

## Configuration

Preferences are saved automatically on changes to `verko_config_<UserId>.json` in the executor workspace. The file contains settings and panel layout only. If filesystem access is unavailable, preferences are retained in memory for the current session. Reset is available under `misc`.

## Status

v1.4 · Runtime validation pending. Use in authorized environments; review remote code before execution.

---

aunvek / verko.
