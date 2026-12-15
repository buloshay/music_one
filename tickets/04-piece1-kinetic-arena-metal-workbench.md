# 04: Piece 1 — 自适应机械凸轮机壳与 120Hz Metal 陀飞轮/行星齿轮主舞台

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 落地一体式自适应机械机壳（`HorologyCamModeRail` 六档凸轮导航、iPhone `.safeAreaInset(edge: .bottom)` 零遮挡悬浮轨、iPad 双栏精密仪表台、全局 Undo/Redo 栏与 `CommandPalette` 及 `-ui-theme` / `-ui-screen` 启动锁定）以及 **Piece 1：`KineticArena` 多腔物理主舞台**。实现 `KineticArenaFacade`、120Hz `ArenaMetalStageView`（`ArenaSDFShaders.metal`：实时渲染同心三腔陀飞轮、5 轮啮合行星多边形齿轮系、撞壁一维阻尼驻波弦颤动、静音橡皮双虚线缓冲垫及 6 类光学材质弹珠轨迹）、`ArenaGestureOverlay`（划动发射带马格努斯自旋弹珠、双击移除、单击边壁五态循环、外圈切向搓盘锁相）、`CoreMotionTiltDriver`（手持重力与平放桌面 `0.8s` 自动平滑切入 `MagneticVortexWell`）与 `HorologicalHapticEngine`。

**Blocked by:** `03` (`03-suikinkutsu-8x8-fdn-catalog-and-audio-bridge.md`)

**Status:** implemented-audit-verified

## Acceptance Criteria

- [x] 启动应用（或传入 `-ui-screen arena -ui-theme dark|light`）在 0.3 秒内即以 120Hz 满帧渲染 `#01 Kyoto Tourbillon`，一键切换 `Concentric Tourbillon` 与 `Planetary Gear Train` 时太阳轮与行星多边形齿轮啮合平滑过渡，零画面撕裂、零系统默认 `TabView` / `List` 控件。
- [x] 四大舞台直觉手势全部可证伪生效并接入 `HorologyCommandHistory`（支持 Undo/Redo）：划动投射 6 类 `MarbleMassProfile` 弹珠、双击移除、点边循环切换 5 种 `EdgeAcousticMode`（含静音橡皮边与移调边）、切向搓盘触发 `CoreHaptics` 棘轮脉冲并按锁相模式回归 `BPM`。
- [x] 注入手持倾角加速度与平放桌面加速度（`az < -0.92g` 持续 `0.8s`）时，`CoreMotionTiltDriver` 在真实重力与 `MagneticVortexWell` 之间无突变平滑过渡。
- [x] 在 `iPhone 17`（393pt）与 `iPad (A16)` 横竖屏及双主题下，所有遥测徽章、拓扑胶囊与底部 `HorologyCamModeRail` 零遮挡、零省略号截断，触控按钮全部 `>= 44×44pt`，`View.body` 内零物理积分计算。
