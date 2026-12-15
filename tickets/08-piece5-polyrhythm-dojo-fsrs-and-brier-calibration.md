# 08: Piece 5 — 复合律动双垫敲击校准道场、圆形玫瑰相位图、FSRS v4.5 与 Murphy-Brier 仪表

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 落地 **Piece 5：`PolyrhythmDojo` 复合律动听觉内化与双手相位校准道场**。实现 `Sources/Core/RhythmPedagogyEngine/`（支持 `3:2, 4:3, 5:4, 7:4, 5:3, 7:5, 9:8` 的亚毫秒级双垫敲击相位异步分析器、圆统计矢量集中度 $R$ 求解器、受保护五阶状态机 `PolyrhythmDrillStateMachine` [`Preview -> Synchronize -> GapAudiation -> PhaseAudit -> Calibrated`]、完整 **FSRS v4.5** 间隔记忆调度器与 **Murphy-Brier** 可靠性/区分度/不确定度分解及 Wilson 95% 置信区间计算器）与 `Sources/Features/PolyrhythmDojo/`（`PolyrhythmDojoFacade`、双黄铜压感触觉敲击靶垫、`CircularPhaseRoseCanvas` 360° 极坐标相位误差玫瑰直方图、课前把握度投注胶囊 [`25% / 50% / 75% / 95%`] 与 `BrierReliabilityCurveCanvas` 校准对角线图）。

**Blocked by:** `03` (`03-suikinkutsu-8x8-fdn-catalog-and-audio-bridge.md`)

**Status:** implemented-audit-verified

## Acceptance Criteria

- [x] `PolyrhythmDrillStateMachine` 严格守护五阶流转（未完成 `GapAudiation` 静音盲敲小节或未选择把握度投注前禁止跳入 `Calibrated` 提交态，状态非法跳转返回类型化错误而非崩溃）。
- [x] 注入模拟左右手敲击时间戳后，精确算出左右手平均异步偏差（`ms`）、圆形矢量集中度 $R \in [0, 1]$ 及 `GapAudiation` 静音遮蔽段速度漂移率，`CircularPhaseRoseCanvas` 极坐标扇区无溢出或标签碰撞。
- [x] 完成挑战后原子更新 FSRS v4.5 卡片稳定度/下次复习时间与 Murphy-Brier 校准账本（严格满足 $\text{BS} = \text{REL} - \text{RES} + \text{UNC}$），并异步通知 `WidgetSnapshotBridge` 刷新待练队列；`actor` 持久化方法无重入丢更新竞态。
- [x] 在 `iPhone 17`（393pt）竖屏下，五阶进度指示、玫瑰相位仪表、把握度投注胶囊与左右手双敲击靶垫在首屏紧凑协调排布，核心敲击垫与主操作按钮绝不被挤出折叠线以下。
