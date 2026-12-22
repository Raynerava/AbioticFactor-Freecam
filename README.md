# Freecam for Abiotic Factor

[简体中文](README.zh-CN.md) · [How it works / 实现原理](IMPLEMENTATION.md) · **v0.1** · Windows / Steam · UE4SS Lua

Fly through walls from your current first-person view. Keep an eye on your health while your character stays behind, then glide back with one key.

> **Another mod uses `]` or F8?** Before starting the game, edit `Freecam\Scripts\config.lua`. Set `Toggle = "F9",` and `Reload = "F10",` if both keys are free. [See the full steps](#change-the-hotkeys).

## Install

1. Install a working UE4SS build for Abiotic Factor. This mod includes no loader or DLLs. Tested on Steam build 27221829 with UE4SS d4aebbf0.
2. Close the game. From Steam's game folder, open `AbioticFactor\Binaries\Win64\ue4ss\Mods`.
3. Extract **AbioticFactor-Freecam-v0.1.zip** there. Check for `Freecam\enabled.txt` and `Freecam\Scripts\main.lua`. Avoid `Freecam\Freecam`. Leave other mods and `mods.txt` alone.
4. Load a world. Stand still in first person, release movement and action keys and close any menus. Tap **`]`** to fly. Look for **Freecam: ON**. Tap again to return.

## Change the hotkeys

Edit the **installed** `Win64\ue4ss\Mods\Freecam\Scripts\config.lua` in a text editor. If a key already triggers another mod, close the game before editing. Replace only these two lines inside `Keys`. Keep the quotes and commas.

```lua
        Toggle = "F9",
        Reload = "F10",
```

- **Game closed** — save as UTF-8 and launch. With this example, F9 toggles the camera and F10 reloads settings.
- **Game running and the old keys are safe** — turn Freecam off first. Save and press the **old** reload key once (F8 by default). Use F10 from then on. Avoid UE4SS global Ctrl+R, especially in flight.
- **Choose two unused single keys.** F9 and F10 are examples. Check the game and other mods, including overlay shortcuts. UE4SS listeners can share a key. Freecam checks some native mappings, but cannot discover every mod hotkey.
- Names are case-insensitive. Examples include `F1`–`F24`, `A`–`Z`, `Num0`, `Insert`, `Home`, `Mouse4` and `Mouse5`. `]`, `RightBracket` and `OEM_SIX` mean the same key on US layouts. No chords such as `Ctrl+F9`. No duplicate keys. `WheelUp` and `WheelDown` are speed controls only. See [bindings.lua](Scripts/bindings.lua).
- **If it fails**, check `ue4ss\UE4SS.log` for `[Freecam]`. `config loaded toggle=F9` confirms the example. `config retained` keeps the previous settings for this session. Fix the file before restarting. `native key conflict` means choose a different toggle. Restore the original [config.lua](Scripts/config.lua) if the mod fails to start.

## Controls

| Default | Action |
| --- | --- |
| `]` / F8 | Toggle / reload settings while off |
| Mouse / WASD | Look / move horizontally |
| Space / Left Ctrl | Ascend / descend |
| Left Shift / Left Alt | Boost ×2.5 / slow ×0.35 |
| Wheel up / down | Adjust speed by 100 cm/s, starting at 600 cm/s |
| Esc / Tab / Enter | Menu, inventory or chat. Flight pauses while the UI is active. |

[Settings](Scripts/config.lua) include `Sensitivity = 1.0` for normal look speed, `MovementMode = "View"` for pitch-relative flight, `Damping = 0` for instant stops and `Slow = false` to disable precision mode. Set `HealthOnly = false` to keep the full HUD, `ShowStatus = false` to hide the indicator or `AutoExitOnDamage = true` to return on health loss.

## Compatibility

Tested in single player. Multiplayer clients, all items, game updates and other camera or HUD mods have not been fully tested. Use in private sessions with the host's consent. Your character can still take damage or be moved by the game. Distant areas may be unloaded. The default toggle temporarily removes the game's unmodified `DebugCycleCultureBack` binding on `]` in memory. It does not save input settings.

**Update** — back up your config outside the mod folder and copy your changes into the new file. **Remove** — close the game and move the `Freecam` folder outside `Mods`.

## Build from source

Run `lua tests/test.lua` from the repository root with Lua 5.4. Run `python tools/build.py` with Python 3.10+ to generate the player ZIP in `dist/`. No game installation is needed for these steps. Use the player ZIP for installation.
