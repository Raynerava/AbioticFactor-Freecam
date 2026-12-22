Freecam for Abiotic Factor v0.1  |  English / 简体中文

Fly through walls, scout the facility and return to your character with one key. The camera starts from your eyes and follows your normal look sensitivity. Your health bar stays on screen.

HOTKEY CONFLICT? CHANGE THE KEYS BEFORE PLAYING

The defaults are ] (right bracket) to toggle and F8 to reload. If another mod uses either one, close the game first. Open the following installed file in a text editor.

Win64\ue4ss\Mods\Freecam\Scripts\config.lua

In Keys, replace the existing Toggle and Reload lines. This example uses F9 and F10.

    Toggle = "F9",
    Reload = "F10",

Save as UTF-8 and start the game. F9 now toggles Freecam and F10 reloads the config. If you only want a new toggle, change just Toggle.

If the old keys are safe to press, you can edit while playing. Turn Freecam OFF, save and press the OLD reload key once (default F8). Then use the new key. Avoid Ctrl+R. It reloads all UE4SS mods.

Choose distinct single keys unused by the game and other mods. More than one mod can react to the same key. F9 and F10 are examples. Other choices include Insert, Home, Mouse4 and Mouse5. See bindings.lua for the full list. No chords or duplicate keys. RightBracket and OEM_SIX are aliases for ] on US keyboards.

INSTALL AND PLAY

1. Install UE4SS for Abiotic Factor separately. Tested on Windows, Steam build 27221829 with UE4SS d4aebbf0.
2. With the game closed, open the Steam game folder. Extract the player ZIP into AbioticFactor\Binaries\Win64\ue4ss\Mods. Check for Freecam\enabled.txt and Freecam\Scripts\main.lua. Avoid a second Freecam folder.
3. Load a world, close menus, stand still and release movement and action keys. Tap ] for Freecam: ON. Tap again to return.

WASD moves, the mouse turns, Space rises and Left Ctrl descends. Hold Left Shift to boost or Left Alt to slow down. Scroll to change speed. Flight pauses for menus, inventory and chat.

Set Sensitivity = 1.0 for normal look speed, MovementMode = "View" to fly along your aim or HealthOnly = false for the full HUD. AutoExitOnDamage = true returns you on health loss.

If a key fails, search UE4SS.log for [Freecam]. A native key conflict calls for a new toggle. If you see config retained, check spelling, quotes, commas and duplicate keys. Restore the packaged config.lua if the mod fails to load.

Tested in single player. Multiplayer compatibility is unverified. Use with the host's consent. You can still take damage or be pushed, and distant areas may not load. With the default toggle, Freecam temporarily removes the game's unmodified RightBracket debug action in memory. Back up your config before updating. To uninstall, close the game and move Freecam out of Mods.

────────────────────────────────────────

《非生物因素》自由视角 Freecam v0.1

从人物眼前起飞，穿墙观察设施，按同一个键返回。鼠标跟随普通第一人称转速，飞行时保留血条。

【与其他模组撞键时，建议在首次启动前改键】

默认按 ]（右方括号）开关，F8 重载配置。若其中任一按键已被占用，先退出游戏。用文本编辑器打开安装目录中的以下文件。

Win64\ue4ss\Mods\Freecam\Scripts\config.lua

在 Keys 里替换原有的 Toggle 和 Reload 两行，保留英文引号和逗号。下例假设 F9、F10 都空闲。

    Toggle = "F9",
    Reload = "F10",

用 UTF-8 保存，启动游戏后按 F9 开关，按 F10 重载。只改开关时只需修改 Toggle。

如果旧键可以安全使用，也可在游戏中改。先关闭 Freecam，保存后按一次旧重载键（默认 F8），此后再用新键。请勿使用会重载所有模组的 Ctrl+R。

多个模组可能同时响应同一次按键。F9、F10 仅为示例，请选游戏和其他模组都未使用的两个单键。也可尝试 Insert、Home、Mouse4、Mouse5 等，详见 bindings.lua。不支持组合键和重复键。美式布局的 RightBracket 和 OEM_SIX 都是 ] 的别名，换成别名无法解决冲突。

【安装与操作】

1. 单独安装适用于本游戏的 UE4SS。测试环境为 Windows、Steam Build 27221829、UE4SS d4aebbf0。
2. 退出游戏，从 Steam 游戏目录进入 AbioticFactor\Binaries\Win64\ue4ss\Mods，将玩家安装包解压到这里。确认有 Freecam\enabled.txt、Freecam\Scripts\main.lua，不要多套一层 Freecam。
3. 进入世界后，关掉菜单，站稳并松开移动和动作键。按 ] 看到 Freecam: ON 即为成功，再按一次回位。

WASD 飞行，鼠标转向，空格上升，左 Ctrl 下降，左 Shift 加速，左 Alt 减速，滚轮调速。进入菜单、背包和聊天时暂停飞行。

Sensitivity = 1.0 跟随人物转速。MovementMode = "View" 沿视线飞行。HealthOnly = false 保留完整 HUD。AutoExitOnDamage = true 掉血回位。

按键无效时在 UE4SS.log 搜索 [Freecam]。看到 native key conflict 请换开关键。看到 config retained 请检查拼写、引号、逗号和重复键。若启动时加载失败，可还原压缩包里的 config.lua。

已在单人世界测试，联机兼容性待验证。联机前请征得房主同意。本体仍会受伤或被击退，远处可能未加载。使用默认键时，Freecam 在内存中暂时移除原版右方括号的无修饰键调试动作。更新前备份个人配置。卸载时退出游戏，将 Freecam 文件夹移出 Mods。
