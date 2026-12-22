-- Abiotic Factor Freecam 0.1 | UTF-8 | Mods/Freecam/Scripts/config.lua
-- KEY CONFLICT? Change the two values inside Keys below, e.g. Toggle = "F9", Reload = "F10".
-- Use two unused single keys. Other mods may still receive the same keypress.
-- Turn Freecam OFF first. Save and press the OLD reload key (default F8) once.
-- If either old key conflicts, quit the game, edit here, then restart. Avoid Ctrl+R.
-- 键位冲突时，直接替换下方 Keys 里的两项，例如 Toggle = "F9", Reload = "F10"。
-- 请选游戏和其他模组都没用的单键，保留英文引号和逗号。不要重复添加字段。
-- 先关 Freecam，保存后按一次原重载键（默认 F8）。旧键有冲突时，退出游戏再改。
-- More names / 更多键名见 bindings.lua。滚轮仅限调速。Wheel keys are for speed only.
return {
    Keys = {
        Toggle = "]",           -- On/off | 开关。RightBracket 和 OEM_SIX 是同一个键
        Reload = "F8",          -- Reload config | 重载本配置，勿用全局 Ctrl+R
        Forward = "W", Back = "S", Left = "A", Right = "D",
        Up = "Space", Down = "LeftCtrl",
        Boost = "LeftShift", Slow = "LeftAlt", -- Slow = false 可关闭
        Faster = "WheelUp", Slower = "WheelDown",
    },
    MovementMode = "Horizontal", -- Horizontal = level / 水平，View = follow aim / 沿视线
    BaseSpeed = 600,             -- cm/s，每次开启重置
    WheelStep = 100,             -- cm/s 每格
    MinSpeed = 50, MaxSpeed = 6000, -- 限制基础速度，临时倍率另算
    BoostMultiplier = 2.5, SlowMultiplier = 0.35,
    Damping = 0.09,              -- 秒，速度趋近目标的时间常数，0 瞬停
    EnterSeconds = 0.12, ReturnSeconds = 0.25,
    Sensitivity = 1.0,           -- 1.0 = normal look speed / 跟随游戏，0.8 慢 20%
    InvertY = false,             -- true 时额外反转游戏的 Y 轴设置
    HealthOnly = true,           -- false 保留原 HUD
    ShowStatus = true,
    StatusOffSeconds = 1.5,
    AutoExitOnDamage = false,
    DebugLog = false,
}
