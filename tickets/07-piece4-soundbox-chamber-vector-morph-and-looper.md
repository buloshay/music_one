# 07: Piece 4 — 水琴窟/8x8 FDN 空间声学舱、Schroeder RT60 谱仪、XY 矢量变形垫与无缝磁带台

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 落地 **Piece 4：`SoundboxLooper` 空间共鸣箱与无缝循环磁带工作台**。实现 `Sources/Core/ChamberEngine/`（`SchroederDecayAnalyzer` 反向累积积分 `RT60` / `EDT` / 清晰度 $C_{80}$ 计算器、`VectorSceneMorphEngine` 四象限机芯参数双线性平滑插值引擎、`TapeLooperStateMachine` 循环录音状态机）及 `Sources/Features/SoundboxLooper/`（`SoundboxLooperFacade`、`SuikinkutsuCavityCanvas` 陶瓮水位空腔与上浮啁啾气泡动态剖面画布、`SchroederDecayCurveCanvas` 分频段能量衰减谱、`VectorMorphPadCanvas` 四角场景实时插值触控垫，以及支持 `1 / 2 / 4 / 8 Bars` 离线超高速导出与实时内录的 24-bit/32-bit WAV + Format-1 多轨 `.mid` 循环磁带机及系统分享抽屉）。

**Blocked by:** `03` (`03-suikinkutsu-8x8-fdn-catalog-and-audio-bridge.md`)

**Status:** implemented-audit-verified

## Acceptance Criteria

- [x] 调节箱体容积、水琴窟水位与木质/石材高频阻尼系数时，`SchroederDecayAnalyzer` 基于 8x8 FDN 脉冲响应精确解出单调递减的 Schroeder 衰减分贝曲线及 `EDT` / `RT60 (s)` 读数，与实际听感尾音时长误差 `< 8%`。
- [x] 在 `VectorMorphPadCanvas` 四角绑定 4 套不同机芯快照并快速拖拽光标时，`VectorSceneMorphEngine` 以无拉链噪声的平滑插值实时驱动底层 `SpscCommandQueue`，松手后自动记录一条可 Undo/Redo 的场景变形命令。
- [x] 点击离线或实时导出 `4 Bars` 循环后，1 秒内生成过零对齐无缝立体声 WAV 与按转子分轨的 Format-1 `.mid` 文件并展示双声道波形包络与过零衔接误差读数，支持通过系统分享面板导出。
- [x] 双模拟器（`iPhone 17` & `iPad (A16)`）双主题首屏构图紧凑清晰，磁带导出主 CTA 按钮绝不被底部导航轨遮挡，`audit_codebase.py` 零违规。
