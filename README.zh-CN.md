# 《非生物因素》自由视角 Freecam

[English](README.md) · [实现原理](IMPLEMENTATION.md) · **v0.1** · Windows / Steam · UE4SS Lua

从当前第一人称视角出发，穿过墙壁观察地图。人物留在原地，画面保留血条，再按一次开关键平滑回到本体。

> **刚装上就和别的模组撞键？** 先退出游戏，在 `Freecam\Scripts\config.lua` 中把 `Toggle` 和 `Reload` 换成两个空闲单键，例如 `F9`、`F10`。这两个键也可能被占用，请按自己的环境选择。

## 安装

1. 先安装适用于《非生物因素》的 UE4SS。模组不含加载器或 DLL。测试环境为 Steam Build 27221829、UE4SS d4aebbf0。
2. 退出游戏，从 Steam 打开的游戏安装目录进入 `AbioticFactor\Binaries\Win64\ue4ss\Mods`。
3. 把 **AbioticFactor-Freecam-v0.1.zip** 解压到这里，确认有 `Freecam\enabled.txt` 和 `Freecam\Scripts\main.lua`。避免多套一层 Freecam。无需修改 mods.txt。
4. 进世界后站稳，松开移动和动作键，关掉菜单。按 **`]`** 后应看到 **Freecam: ON**，再按一次返回。

## 改键和冲突排查

打开安装目录中的 `Win64\ue4ss\Mods\Freecam\Scripts\config.lua`。在 `Keys` 内找到 `Toggle` 和 `Reload`，替换原有两行。保留英文双引号和行尾逗号，不要重复添加键名。

```lua
        Toggle = "F9",
        Reload = "F10",
```

- **已知有冲突**时先退出游戏，改完用 UTF-8 保存，确认文件没有多出 .txt 后缀。下次启动直接用 F9 开关、F10 重载。
- **旧键可以安全使用**时，先关 Freecam，保存后按一次**旧的重载键**（初始 F8）。生效后才用 F10。避免使用 UE4SS 全局 Ctrl+R，尤其在飞行中。
- 只改开关键时只需换 `Toggle`。`Forward`、`Back`、`Left`、`Right`、`Up`、`Down`、`Boost`、`Slow`、`Faster`、`Slower` 也能单独改。
- 可用 `A`–`Z`、`F1`–`F24`、`Insert`、`Home`、`Num0`、`Mouse4`、`Mouse5` 等，忽略大小写。详见 [bindings.lua](Scripts/bindings.lua)。美式布局下 `]`、`RightBracket`、`OEM_SIX` 是同一键。不能重复，不能写 `Ctrl+F9` 等组合键。滚轮只可用于调速。
- 游戏或其他模组仍可能收到同一次按键。Freecam 只能检查部分游戏原生映射，无法枚举所有模组热键。遇到两个功能一起触发时，换一个游戏、其他模组和覆盖层都没用的键。
- 在 `ue4ss\UE4SS.log` 搜 `[Freecam]`。`config loaded toggle=F9` 表示示例已生效。`config retained` 表示本次保留了旧配置，请检查拼写和重复键并在重启前修好。`native key conflict` 表示开关键撞上了游戏动作。启动时加载失败可还原包内 [config.lua](Scripts/config.lua)。

## 默认操作

| 按键 | 功能 |
| --- | --- |
| `]` / F8 | 开关相机 / 关闭时重载配置 |
| 鼠标 / WASD | 转向 / 水平飞行 |
| 空格 / 左 Ctrl | 上升 / 下降 |
| 左 Shift / 左 Alt | 加速至 2.5 倍 / 减速至 0.35 倍 |
| 滚轮上下 | 每格增减 100 cm/s，初始 600 cm/s |
| Esc / Tab / Enter | 菜单、背包、聊天，打开时暂停飞行 |

`Sensitivity = 1.0` 跟随人物普通转速。`MovementMode = "View"` 沿视线飞行。`Damping = 0` 松键瞬停。`Slow = false` 关闭慢速。`HealthOnly = false` 保留全部 HUD。`ShowStatus = false` 隐藏状态提示。`AutoExitOnDamage = true` 掉血自动回位。

## 兼容性和卸载

已在单人世界测试。联机客机、全部持物动作、其他相机或 HUD 模组组合尚未完整验证。联机请先征得房主同意。角色仍会受伤或被击退，远处场景也可能尚未加载。使用默认开关键时，模组会在内存中临时移除游戏绑定到 `]` 的无修饰键调试动作 `DebugCycleCultureBack`，不会主动保存原版输入配置。

升级前请在模组目录外备份配置，再把需要的改动迁入新文件。卸载时退出游戏，将 `Freecam` 整个文件夹移出 `Mods`。

在仓库根目录用 Lua 5.4 运行 `lua tests/test.lua`，用 Python 3.10+ 运行 `python tools/build.py` 即可在 `dist/` 生成玩家安装包。
