# 06: Piece 3 — 欧几里得异形腔锻造、纯律 Tonnetz 晶格与 Sethares 拍频协和度实验台

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 落地 **Piece 3：`EuclideanMicrotonal` 欧几里得几何锻造与世界微音律实验台**。实现 `Sources/Core/MicrotonalEngine/`（Bjorklund $E(k, n)$ 异形/星形多边形顶点与外法线闭合构造器、11 种历史与世界微音律 `TemperamentTuningStrategy` 策略簇、基于当前制琴 8 阶泛音谱的 Plomp-Levelt / Sethares 连续粗糙度积分引擎 `SensoryDissonanceAnalyzer` 及局部协和凹槽自动寻优器）与 `Sources/Features/EuclideanMicrotonal/`（`MicrotonalForgeFacade`、`EuclideanPolygonForgeCanvas` 异形腔交互锻造盘、`TonnetzLatticeCanvas` 二维 5-Limit/7-Limit 纯律和声晶格点按试听画布、`SensoryDissonanceCurveCanvas` 实时粗糙度与音阶刻度对齐图谱）。

**Blocked by:** `03` (`03-suikinkutsu-8x8-fdn-catalog-and-audio-bridge.md`)

**Status:** implemented-audit-verified

## Acceptance Criteria

- [x] 调节欧几里得脉冲 $k \in [2, 12]$、步数 $n \in [3, 16]$ 与星形凹陷系数时，`EuclideanPolygonForgeCanvas` 实时生成闭合无自交异形谐振腔并支持一键注入主舞台任意转子（`Rotor 0..4`），边法线单位长度误差 `< 1e-6`。
- [x] 当制琴泛音谱设为理想谐波列时，`SensoryDissonanceAnalyzer` 产出的粗糙度曲线在 `1.250 (5/4)`、`1.333 (4/3)`、`1.500 (3/2)` 与 `2.000 (2/1)` 精确命中局部极小值；当切换至拉伸非谐青铜/甘美兰板材模态时，曲线极小值凹槽自动向拉伸倍频偏移，且支持一键“Snap Scale to Minima Valleys”生成零拍频定制音阶。
- [x] 在 `TonnetzLatticeCanvas` 上点按任意晶格节点或和弦三角形，立即触发纯律整数比模态和弦试听并高亮纯五度/大三度/自然七度连接边，无标签越界裁切。
- [x] 11 种 `TemperamentTuningStrategy` 全部采用 OCP 协议多态注册（零硬编码巨型 `switch`），双模拟器双主题 UI 与静态无菌审计全绿。
