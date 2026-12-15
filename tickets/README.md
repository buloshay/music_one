# PolyBox v2.0（`103,576` 生产行 / `268` 文件）— 纵向切片工单总览与并行拓扑

所有工单严格依据 [`docs/SPEC_001_POLYBOX_V1.md`](../docs/SPEC_001_POLYBOX_V1.md)、[`AGENTS.md`](../AGENTS.md) 与 [`DESIGN.md`](../DESIGN.md) 拆分为 **10 张端到端可验证垂直切片（Tracer-Bullet Vertical Slices）**。在基础引擎（`01` ➔ `02` ➔ `03`）就位后，**五大核心工作舱（`04`、`05`、`06`、`07`、`08`）完全解耦，支持最多 5 路并行开发会话同时推进**；经 Wave 1–3D 终审强化与 16 翼科学天文台建设后，全库以 **`268` 个生产文件 / `103,576` 生产行（`82,939` 纯代码行）**、含测试合计 **`287` 文件 / `107,175` 行**、`1.56%` 重复率与 `100.0%` 中文文档覆盖率通过 `--release-gate` 终审封版：

| 工单编号 | 工单文件 | 端到端交付模块与验收口径 | 前置依赖 (`Blocked by`) | 当前状态 |
| :--- | :--- | :--- | :--- | :--- |
| **01** | [`01-cleanroom-architecture-seams-and-audit-gate.md`](./01-cleanroom-architecture-seams-and-audit-gate.md) | 5-Target 骨架、SOLID+6 GoF 架构核（EventBus/Command/State）、双主题抽象工厂与 `.gauntlet/scripts/audit_codebase.py` 门禁 | None (can start immediately) | `implemented-audit-verified` |
| **02** | [`02-planetary-and-concentric-kinematics-modal-core.md`](./02-planetary-and-concentric-kinematics-modal-core.md) | C++17 多拓扑运动学（同心陀飞轮 + 5 轮行星齿轮 + 6 类弹珠马格努斯碰撞）+ Hertzian 琴槌与梁/板/膜 24×8 模态合成核 | `01` | `implemented-audit-verified` |
| **03** | [`03-suikinkutsu-8x8-fdn-catalog-and-audio-bridge.md`](./03-suikinkutsu-8x8-fdn-catalog-and-audio-bridge.md) | 水琴窟气泡引擎 + 8x8 FDN 共鸣箱 + 无缝 WAV/MIDI 内录器 + 零 ARC 音频桥 + 48 精调机芯与 36 节声学/律动交互课程库 | `02` | `implemented-audit-verified` |
| **04** | [`04-piece1-kinetic-arena-metal-workbench.md`](./04-piece1-kinetic-arena-metal-workbench.md) | **Piece 1**：`HorologyCamModeRail` 自适应机壳 + 120Hz Metal SDF 多腔/行星齿轮舞台、全手势投珠/搓盘、`CoreMotion` 重力与 `CoreHaptics` | `03` | `implemented-audit-verified` |
| **05** | [`05-piece2-modal-luthiery-and-chladni-workbench.md`](./05-piece2-modal-luthiery-and-chladni-workbench.md) | **Piece 2**：物理模态制琴工坊、`ChladniNodalSolver` 二维克拉尼驻波节线交互画布、敲击/拾音节点抑制与模态衰减瀑布谱仪 | `03` | `implemented-audit-verified` |
| **06** | [`06-piece3-euclidean-forge-and-microtonal-tonnetz.md`](./06-piece3-euclidean-forge-and-microtonal-tonnetz.md) | **Piece 3**：Bjorklund 欧几里得异形腔锻造盘、二维纯律 `Tonnetz` 交互晶格、11 种世界微音律与 Sethares 拍频粗糙度曲线台 | `03` | `implemented-audit-verified` |
| **07** | [`07-piece4-soundbox-chamber-vector-morph-and-looper.md`](./07-piece4-soundbox-chamber-vector-morph-and-looper.md) | **Piece 4**：水琴窟与 8x8 FDN 腔体设计台、Schroeder `RT60/EDT` 谱仪、A/B/C/D 四象限 XY 矢量变形垫与无缝 WAV/MIDI 导出台 | `03` | `implemented-audit-verified` |
| **08** | [`08-piece5-polyrhythm-dojo-fsrs-and-brier-calibration.md`](./08-piece5-polyrhythm-dojo-fsrs-and-brier-calibration.md) | **Piece 5**：复合律动双垫敲击道场、360° 玫瑰相位直方图、`GapAudiation` 内化状态机、FSRS v4.5 排程与 Murphy-Brier 校准仪表 | `03` | `implemented-audit-verified` |
| **09** | [`09-piece6-horology-vault-auv3-widgets-and-coremidi.md`](./09-piece6-horology-vault-auv3-widgets-and-coremidi.md) | **Piece 6 & Extensions**：48 机芯典藏馆、SHA-256 `.pbx` 备份舱、5 通道 `CoreMIDI` 矩阵、`PolyBoxAUv3`、`PolyBoxWidgetExtension`（`systemSmall`/`systemMedium`）+ `AppIntents` 及统一 3 级深链主题契约（`R8 4/4` + 双模拟器 `58/58` & `9/9` + Release `.xcarchive` 嵌入验证） | `04`, `05`, `06`, `07`, `08` | `verified-release-ready` |
| **10** | [`10-holistic-gauntlet-loop-100k-audit-and-release-gate.md`](./10-holistic-gauntlet-loop-100k-audit-and-release-gate.md) | **Gauntlet 终审毕业门禁（Wave 1–3D）**：Round 8 `24/24` 盲评全胜 + **`4/4` Observatory QA PASS（`22/22 BENCH`）**；`--release-gate` 通过（**`268` 生产文件 / `103,576` 行 / `82,939` 纯代码行**，`19` 测试文件 / `3,599` 行，合计 **`287` 文件 / `107,175` 行**，`1.56%` 重复率，`100.0%` CN 文档）；双模拟器（iPhone 17 & iPad A16）**`58/58` 单测 + `9/9` UI 测试 PASS**、`12/12` 商店截图与无签名 Release `.xcarchive` 验证通过 | `09` | `verified-release-ready` |

## 依赖拓扑（支持 5 路并行会话加速）

`01` ➔ `02` ➔ `03` ➔ (`04` ∥ `05` ∥ `06` ∥ `07` ∥ `08`) ➔ `09` ➔ `10`
