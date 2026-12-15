# 05: Piece 2 — 物理模态制琴工坊、二维克拉尼驻波节线画布与琴槌接触力学台

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 落地 **Piece 2：`ModalLuthiery` 物理模态制琴工坊**。实现 `Sources/Core/LuthieryEngine/`（`ChladniNodalSolver` 二维网格振型场与 Marching Squares 零振幅节线提取器、正交各向异性木材/硼硅玻璃/磷青铜/氮化手碟钢材料力学数据库、Hertzian 琴槌接触力滞回曲线预计算器与 8 阶模态频响包络分析器）及 `Sources/Features/ModalLuthiery/`（`ModalLuthieryFacade`、`ChladniNodalPlateCanvas` 交互式沙纹驻波画布——支持直接拖拽 `Strike Point` 与 `Pickup Point` 十字准星并实时高亮被抑制或激活的泛音阶次、`ModalDecayWaterfallCanvas` 三维等轴测模态衰减瀑布谱、`MalletHysteresisCurveCanvas` 及制琴故障诊断修复抽屉）。

**Blocked by:** `03` (`03-suikinkutsu-8x8-fdn-catalog-and-audio-bridge.md`)

**Status:** implemented-audit-verified

## Acceptance Criteria

- [x] 在 `ChladniNodalPlateCanvas` 上切换自由梁、正交各向异性薄板与圆膜或调节长宽比/各向异性刚度比时，预计算线程实时刷新零振幅克拉尼沙纹等值线，`Canvas` 绘制闭包内零特征值求根计算，帧率稳定无卡顿。
- [x] 拖拽敲击十字准星压在某阶模态的克拉尼节线上时，`ModalDecayWaterfallCanvas` 中该阶泛音柱实时下跌超过 `35 dB`，同时底层 `PolyEngineCore` 听感同步消除该阶泛音，所有操作支持 `Command` 多步 Undo/Redo。
- [x] 调节琴槌毛毡刚度与撞击力度时，`MalletHysteresisCurveCanvas` 准确绘制 $F(\delta) = k_H \delta^{3/2}(1 + \alpha \dot{\delta})$ 加载-卸载滞回环面积与接触时长（微秒读数）。
- [x] 双模拟器（`iPhone 17` & `iPad (A16)`）双主题渲染零标签碰撞、零坐标轴刻度重叠、零 CJK 字符泄漏，`audit_codebase.py` 静态检查 100% 通过。
