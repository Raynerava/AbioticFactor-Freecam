# How Freecam works · 实现原理

[English guide](README.md) · [中文使用说明](README.zh-CN.md)

### Camera and input · 相机与输入

[Runtime](Scripts/runtime.lua) samples the local PlayerCameraManager's location, rotation and FOV on every activation. It spawns a non-replicated CameraActor with collision off and blends to it. Only the camera moves. [Controls](Scripts/controls.lua) pairs the controller's move and look locks with a high-priority blocking input component. Physical key states and analog axes remain readable. Menu events are forwarded after leaving the current blueprint callback.

每次开启都从本地玩家实际看到的位置、朝向和视野角起步。脚本检查新相机不参与网络复制，关闭碰撞，用 `SetViewTargetWithBlend` 切换视角。人物继续留在世界里，脚本只给相机写位置和旋转。高优先级输入组件隔离普通角色操作，鼠标和按键则从控制器读取。菜单按键延后到当前蓝图回调结束后再转发，避免在同一回调里重复进入蓝图。

### Flight · 飞行

[Flight](Scripts/flight.lua) rotates the direction vectors by yaw, optionally including pitch. It caps diagonal speed, integrates the velocity response over the frame and clamps pitch to ±89°. The normal mouse gain uses the character's two sensitivity settings and controller scales, with the vertical sign adjusted for LookUp.

默认只用偏航角决定前后左右，空格和左 Ctrl 沿世界 Z 轴升降。View 模式把俯仰也算进前进方向。移动按帧时长计算，阻尼为零时松键即停。鼠标读到的已经是当帧增量，无需再乘帧时长。测试环境两轴灵敏度均为 0.4，控制器倍率为 2.5 和 −2.5，校正纵轴方向后，默认倍率 1.0 与普通视角一致。

### HUD and recovery · 界面与恢复

[Display](Scripts/display.lua) traces HealthBar back through its parents, excludes menu branches, and snapshots sibling visibility. Status text is drawn during ReceiveDrawHUD without retaining the Canvas. [Session](Scripts/main.lua) handles entry, flight, pause, return and exit. Cleanup is split into independent steps so a missing widget does not prevent input restoration.

从 `PlayerHUDRef.HealthBar` 往上沿父控件找旁支，逐个记录原始 Visibility，再隐藏快捷栏等内容。退出时逐项恢复，找不到血条时保留原界面。底部文字在绘制回调内即时画出。死亡、倒地、切图或失去视角控制时尝试退出，飞行中发现本体偏移超过 5 厘米也会退出。脚本不会把角色传送回去。

### Hotkeys · 改键

[Bindings](Scripts/bindings.lua) normalizes names to UE4SS virtual keys and UE FKeys. [Settings](Scripts/settings.lua) validates a candidate before the session replaces its live config. Previously registered callbacks check the current bindings on every press, so retired keys stop toggling this mod. This has no effect on other mods' listeners.

改键时先用旧重载键读取文件，通过检查后才切换新配置。旧回调会重新核对当前键位，已换掉的键不再触发 Freecam。原版动作检查只覆盖能读取的动作与轴映射。其他模组可以单独监听同一按键，遇到冲突仍需手动错开。
