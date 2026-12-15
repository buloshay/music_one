# SPEC-001：PolyBox — 旗舰级物理复合律动、模态制琴与微音律声学工作站工程规格书 (v2.0)

- **文档状态**：Settled & Ready for Implementation (Heavyweight Flagship Edition · `100,000 ~ 120,000` Production LOC)
- **适用平台**：Universal Native **iOS 17.0+ & iPadOS 17.0+**（`PolyBoxHost` 主工作站 + `PolyBoxAUv3` 宿主乐器/MIDI 插件 + `PolyBoxWidgetExtension` 桌面小组件 + `AppIntents`）
- **界面与源码注释语言**：**100% 纯地道美英声学英文 UI（0 CJK 泄漏）** + **100% 简体中文三段式 `///` 文档注释**
- **质量与视觉验收体系**：Gauntlet Loop 盲评对决（对标 `Fugue Machine / Patterning` 与 `Moog Animoog Z`，6 Pieces × 4 视口主题 = `24/24` 盲评胜出）+ 双模拟器（`iPhone 17` + `iPad (A16)`）全量测试通过
- **关联宪章与词典**：[`AGENTS.md`](../AGENTS.md)、[`DESIGN.md`](../DESIGN.md)、[`docs/GLOSSARY.md`](./GLOSSARY.md)、[`docs/ADR_001_CLEANROOM_POLYRHYTHM_MUSICBOX.md`](./ADR_001_CLEANROOM_POLYRHYTHM_MUSICBOX.md)

---

## 0. 测试接缝声明（Primary Test Seams）

所有自动化单元与集成验收均直接穿过以下 **5 条最高层级确定性公共测试接缝**，断言外部可观测物理声学、算法精度与持久化契约：

1. **实时物理运动学与模态声学离线渲染接缝（`polybox::engine::PolyEngineCore`）**
   - 直接推入 `SpscCommandQueue<1024>` 指令驱动同心陀飞轮（`ConcentricTourbillon`）、行星齿轮啮合阵列（`PlanetaryGearTrain`）与双摆引力场，在 `44.1 / 48 / 96kHz` 下调用 `renderFrames()`，定量断言：冷启动 `#01 Kyoto Tourbillon` 0.3s 内立体声非零发声且峰值 `<= 1.0`、行星啮合齿轮角速度严格满足齿数反比 $\omega_i / \omega_0 = -N_0 / N_i$、`MutedRubber` 休止边零发声零 MIDI、`GhostDivider` 二分频与 `TripletFission` 三连音分裂计数精确、珠间质量加权动量守恒，以及无缝 WAV / Format-1 MIDI 循环导出的帧长与过零点连续性。
2. **连续介质模态制琴与克拉尼驻波求解接缝（`ModalLuthieryFacadeProtocol` + `ChladniNodalSolver`）**
   - 给定梁（`EulerBernoulliFreeBar`）、正交各向异性板（`KirchhoffOrthotropicPlate`）与圆膜（`BesselCircularMembrane`）物理参数，断言解出的 8 阶模态频率比匹配经典声学解析解（如理想自由梁前四阶比 `1 : 2.756 : 5.404 : 8.933`，圆膜贝塞尔零点比 `1 : 1.593 : 2.136`），敲击点置于某阶节线上时该阶模态耦合激励增益衰减 `> 35 dB`，且 `ChladniNodalSolver` 提取的非空闭合/贯穿等值节线坐标全部落在归一化板域 `[0, 1]²` 内。
3. **欧几里得几何锻造与泛音谱耦合拍频粗糙度接缝（`MicrotonalForgeFacadeProtocol` + `SensoryDissonanceAnalyzer`）**
   - 验证 Bjorklund $E(k, n)$ 顶点分布对称性与凸包/星形法线闭合性；验证当泛音列为严格整数谐波（`1, 2, 3, 4, 5, 6`）时，`SensoryDissonanceAnalyzer` 计算的 Plomp-Levelt 粗糙度曲线在纯八度 `2.000`、纯五度 `1.500`、纯四度 `1.333` 与纯大三度 `1.250` 处精确出现局部极小值凹槽；当切换至拉伸泛音列（如 `2.1` 倍伪八度）时，极小值凹槽自动同步迁移至 `2.100`。
4. **复合律动双垫相位分析、FSRS v4.5 与 Murphy-Brier 校准接缝（`PolyrhythmDojoFacadeProtocol`）**
   - 向 `PolyrhythmDrillStateMachine` 注入确定性左右手毫秒级敲击时间戳序列与置信度投注（`25% / 50% / 75% / 95%`），验证亚毫秒平均相位异步误差（Mean Asynchrony）、矢量集中度 $R \in [0, 1]$（Circular Vector Strength）、`GapAudiation` 静音段掉拍惩罚、FSRS v4.5 稳定度/难度单调演化，以及 Murphy-Brier 分解恒等式 $\text{BS} = \text{REL} - \text{RES} + \text{UNC}$（误差 `< 1e-6`）。
5. **机芯归档、SHA-256 备份与静态无菌门禁接缝（`HorologyVaultFacadeProtocol` + `audit_codebase.py`）**
   - 验证 48 套出厂机芯与自定义 `.pbx` 二进制及 JSON 备份包的 `CRC32` + `CryptoKit SHA-256` 往返一致性与篡改拒止；运行 `.gauntlet/scripts/audit_codebase.py` 强制校验：`>= 100,000` 行非注水生产代码、`< 2.0%` 8 行重复率、`0` 空壳文件、`0` UI 中文字符泄漏、`100%` 中文三段式 `///` 注释、`0` `@unchecked Sendable`、`0` `try?` 及双主题 WCAG AA `>= 4.5:1`。

---

## 1. Problem Statement（问题陈述）

欧美市场的独立音乐人、打击乐手、声音设计师与声学/节奏深度爱好者面临四大核心痛点：
1. **几何/欧几里得音序器缺乏真实物理力学与连续介质声学因果**：现有环形音序器仅按死板角度触发静态采样，既没有旋转腔体切向带动、行星齿轮啮合传动、弹珠质量散射与马格努斯弧线带来的有机微时值呼吸感，也无法从板材杨氏模量、琴槌赫兹接触力与敲击节点位置出发去亲手“锻造”一件物理打击乐器。
2. **非谐打击乐音色与十二平均律强行绑定导致拍频浑浊**：钟板、手碟、玻璃风铃与圆膜具有天然的非整数倍拉伸泛音列，在传统 12-TET 音序器中叠加和声会产生刺耳差音拍频，用户缺少可视化 **Tonnetz 纯律晶格** 与 **Sethares 感觉协和度曲线** 来为自制模态乐器匹配零拍频微音律（如纯律、都节、甘美兰或 Bohlen-Pierce）。
3. **移动音乐玩具无法无缝进入专业 DAW 工作流**：绝大多数物理声音应用不支持采样级小节过零对齐的无缝 WAV / 多轨 MIDI 导出，不支持多通道 `CoreMIDI` 独立声部路由，也缺乏低内存沙盒安全的 `AUv3` 插件扩展。
4. **“听见复合律动”与“双手演奏复合律动”脱节**：用户能在机器上播放 `5:4` 或 `7:4` 复合节拍，却缺乏带静音遮蔽听觉内化（Gap-Click Audiation）、亚毫秒圆形玫瑰相位直方图、FSRS v4.5 间隔记忆与元认知校准的系统化双手训练道场。

---

## 2. Solution（解决方案）

在 `/Users/xia/mobile_project/music_one` 构建生产代码量达 **`100,000 ~ 120,000` 行** 的旗舰级原生工作站 **PolyBox**：
- **底层 C++17 无锁物理声学内核（`PolyKinematicsCore`）**：以 32 采样亚帧精度运行 `ConcentricTourbillon`（三同心陀飞轮）与 `PlanetaryGearTrain`（5 轮啮合多边形齿轮）双几何拓扑、6 类 `MarbleMassProfile` 弹珠碰撞与 5 态 `EdgeAcousticMode` 腔壁；耦合 `HertzianMalletExciter` 与 24 复音 × 8 阶梁/板/膜 `ModalPercussionPool`，后接 `SuikinkutsuBubbleEngine`（水琴窟气泡啁啾）、`Soundbox8x8FDNReverb`（8x8 正交延迟共鸣箱）与 `SeamlessLoopTapeRecorder`。
- **一体式机械机壳与六大深度硬件工作舱（`Sources/Features/*`）**：摒弃系统 `TabView`，通过原创 `HorologyCamModeRail` 在同一台「钟表黄铜 × 暗曜玻璃 / 日光白瓷」双主题仪器机壳上无缝切换：**① `KineticArena`（120Hz Metal 多腔物理舞台）**、**② `ModalLuthiery`（物理模态制琴与克拉尼驻波节线工坊）**、**③ `EuclideanMicrotonal`（欧几里得异形腔锻造、Tonnetz 晶格与 Sethares 协和度实验台）**、**④ `SoundboxLooper`（水琴窟/8x8 箱体声学、Schroeder RT60 谱仪、XY 四象限矢量变形垫与无缝 WAV/MIDI 磁带台）**、**⑤ `PolyrhythmDojo`（双垫亚毫秒相位校准、FSRS v4.5 与 Murphy-Brier 节奏道场）**、**⑥ `HorologyVault`（48 套精调机芯典藏馆、36 节交互课程、CoreMIDI 矩阵与 SHA-256 备份舱）**。
- **全系统专业生态扩展**：同步交付 `PolyBoxAUv3`（24 参数宿主自动化 + `< 360pt` 自适应双栏插件 UI）、`PolyBoxWidgetExtension`（桌面双小组件）与 `AppIntents`。

---

## 3. User Stories（用户故事）

1. **冷启动 0.3s 开箱即响**：作为首次启动的用户（或飞行模式零权限审核员），我希望在 0.3 秒内无需登录或任何弹窗即看到 120Hz Metal 黄铜三同心陀飞轮旋转并听到 `#01 Kyoto Tourbillon (3:4:5)` 的清脆复合律动。
2. **同心陀飞轮与 5 轮行星齿轮啮合切换**：作为节奏设计师，我希望在 `ConcentricTourbillon` 与 `PlanetaryGearTrain` 之间一键切换，观察中央太阳多边形驱动周围 4 个行星多边形按精确齿数比反向啮合旋转，编织出严丝合缝的多声部复调织体。
3. **六类物理弹珠投射与马格努斯弧线运动**：作为演奏者，我希望在舞台划动发射 `BorosilicateGlass`、`TungstenCore`、`GhostDivider`（二分频）、`TripletFission`（强击分裂三连音）、`DipoleMagnet`（磁偶极排斥偏转）或 `FeltDamper`（毛毡阻尼吸音珠），观察带自旋弹珠划出马格努斯微弧线并与同腔弹珠发生真实动量交换。
4. **五态腔壁点按编曲（休止符与自动移调）**：作为作曲者，我希望单击任意多边形边壁在 `ResonantBase`、`HarmonicOctave`、`HarmonicFifth`、`MutedRubber`（哑光双虚线静音橡皮垫，制造切分休止符）与 `RootTransposeTrigger`（撞击即按五度圈推进根音）之间切换。
5. **搓盘棘轮阻尼与陀螺仪/桌面磁井融合**：作为把玩玩家，我希望切向拨动外环感受 `CoreHaptics` 钟表棘轮震动并搓碟变速，拿起设备倾斜用真实重力控重音，平放桌面 0.8s 后自动平滑切入 `MagneticVortexWell` 保持永动。
6. **物理制琴与二维克拉尼驻波节线交互**：作为声音设计师，我希望在 `ModalLuthiery` 选择自由梁、正交各向异性薄板或圆膜，调节板材杨氏模量（红木、紫檀、硼硅玻璃、磷青铜、氮化手碟钢）与琴槌毛毡刚度，并在实时渲染的 **Chladni 二维沙纹节线图** 上拖拽敲击点与拾音点，直观抑制或突出特定泛音阶次。
7. **欧几里得异形星形谐振腔锻造**：作为实验乐手，我希望在 `EuclideanMicrotonal` 调整脉冲数 $k$ 与步数 $n$（如 $E(5, 8)$、$E(7, 12)$）及星形凹陷度，锻造非对称异形谐振腔并一键应用至主舞台任一转子。
8. **泛音谱耦合拍频粗糙度曲线与 Tonnetz 纯律演奏**：作为微音音乐探索者，我希望在二维 **Tonnetz 纯律晶格** 上点按三和弦/七和弦节点试听，同时观察底部 **Plomp-Levelt / Sethares 拍频粗糙度曲线** 随当前制琴泛音谱实时变形，并一键将音阶吸附至曲线极小值凹槽（或切换至 In-Sen、Gamelan Slendro/Pelog、Bohlen-Pierce 律制）。
9. **水琴窟气泡啁啾与 8x8 FDN 共鸣箱 RT60 测量**：作为空间声学控，我希望在 `SoundboxLooper` 调节陶瓮水琴窟水位空腔容积与气泡滴落密度，听见清冽的 Minnaert 气泡向上微啁啾共鸣，并通过 **Schroeder 反向积分衰减谱仪** 实时观测 `RT60` 与 `EDT` 秒数。
10. **A/B/C/D 四象限 XY 矢量场景变形与多步撤销重做**：作为现场表演者，我希望将 4 套不同几何/材质/箱体快照绑定至 XY 变形垫四角并单指滑动无缝过渡，所有参数、腔壁与制琴编辑均可通过顶部 `Undo / Redo` 命令栈无损回退。
11. **采样级过零对齐无缝 WAV 与多轨 MIDI 循环导出**：作为 DAW 编曲人，我希望选定循环小节数（`1 / 2 / 4 / 8 Bars`）后一键离线高速渲染或实时内录出首尾零咔嗒声的立体声 WAV（24-bit / 32-bit Float）及按转子分轨的标准 `.mid` 文件，直接分享至 Logic Pro 或「文件」App。
12. **复合律动五阶内化训练与圆形玫瑰相位诊断**：作为打击乐学习者，我希望在 `PolyrhythmDojo` 选择 `4:3`、`5:4` 或 `7:4` 课题，经历示范、同步跟敲与 `GapAudiation`（静音 2 小节盲敲保持内化脉冲），在 **360° 圆形玫瑰相位直方图** 上查看左右手提前/滞后毫秒偏差与矢量集中度。
13. **FSRS v4.5 间隔排程与 Murphy-Brier 节奏把握度校准**：作为严谨练习者，我希望在每次盲敲挑战前投注把握度（`25% ~ 95%`），由系统更新 FSRS 记忆稳定度并在可靠性校准曲线上暴露“盲目自信”或“低估实力”的节奏型盲区。
14. **48 套大师出厂机芯与 36 节声学故障修复交互课程**：作为深度学习者，我希望浏览按声学家族分类的 48 套精调机芯，并体验 36 节交互式声学/律动故障排查课（如“消除青铜钟板小三度拍频杂音”、“修复节线拾音导致的基频丢失”）。
15. **5 通道 CoreMIDI 矩阵、24 参数 AUv3 插件与桌面小组件**：作为移动工作室用户，我希望在 GarageBand / Logic Pro 中挂载 `PolyBoxAUv3` 录制 24 项参数自动化，通过 5 通道 `CoreMIDI` 驱动外部硬件合成器，并从 iOS 桌面 Widget 一键唤醒今日机芯或待复习复合律动。
16. **双主题 WCAG AA 高对比度与全尺寸零截断**：作为 iPhone SE / iPhone 17 / iPad Pro 用户，我希望在 `Smoked Obsidian` 与 `Ceramic Daylight` 双主题及系统动态字号下均获得 `>= 4.5:1` 清晰对比度与 `0` 处文字截断。

---

## 4. Implementation Decisions（实现决策与模块契约）

### 4.1 五 Target 工程拓扑与签名隔离（`Config/SigningConfig.xcconfig` & `project.yml`）
- **Bundle IDs & App Group**：
  - `PolyBoxHost`：`com.polybox.horology`
  - `PolyBoxAUv3`：`com.polybox.horology.auv3`（`aumu / pbxm / PyBx`, `sandboxSafe = YES`）
  - `PolyBoxWidgetExtension`：`com.polybox.horology.widget`
  - `PolyBoxTests` / `PolyBoxUITests`：单元与双端 UI 自动化测试套件
  - App Group：`group.com.polybox.horology.shared`；URL Scheme：`polybox://open?workbench=<arena|luthiery|microtonal|soundbox|dojo|vault>&preset=<id>`

### 4.2 24 参数统一寻址表（`PolyParameterID` — 1:1 绑定主工作站与 `AUParameterTree`）

```cpp
namespace polybox::engine {

enum class PolyParameterID : uint16_t {
    MasterTempoBpm          = 0,  // [30.0, 220.0] 默认 96.0
    RootNoteMidi            = 1,  // [36.0, 84.0] 默认 60.0 (C4)
    TemperamentIndex        = 2,  // [0..10] 11 种历史与世界微音律
    ArenaTopologyMode       = 3,  // {0: ConcentricTourbillon, 1: PlanetaryGearTrain, 2: CoupledPendulum}
    Rotor0Sides             = 4,  // {0=OFF, 3..12} 太阳轮 / 外腔边数
    Rotor1Sides             = 5,  // {0=OFF, 3..12} 行星轮1 / 中腔边数
    Rotor2Sides             = 6,  // {0=OFF, 3..12} 行星轮2 / 内腔边数
    Rotor3Sides             = 7,  // {0=OFF, 3..12} 行星轮3 边数
    Rotor4Sides             = 8,  // {0=OFF, 3..12} 行星轮4 边数
    MotionRateMultiplier    = 9,  // [0.0, 2.5] 全局齿轮转速倍率
    GravityTiltX            = 10, // [-1.0, 1.0]
    GravityTiltY            = 11, // [-1.0, 1.0]
    MagneticWellBlend       = 12, // [0.0, 1.0] 手持倾角 vs 桌面涡旋磁井融合比
    ResonatorBodyKind       = 13, // {0: FreeBar, 1: OrthotropicPlate, 2: CircularMembrane}
    YoungsModulusNormalized = 14, // [0.0, 1.0] 红木 -> 硼硅玻璃 -> 磷青铜 -> 氮化钛钢
    PlateAspectOrTension    = 15, // [0.5, 2.5] 板材长宽比或膜张力非谐拉伸系数
    MalletHardness          = 16, // [0.0, 1.0] Hertzian 琴槌接触刚度 k_H
    StrikePositionX         = 17, // [0.05, 0.95] 归一化敲击点 X（影响奇偶模态节点抑制）
    StrikePositionY         = 18, // [0.05, 0.95] 归一化敲击点 Y
    ModalDecaySeconds       = 19, // [0.05, 8.0] 模态基准阻尼衰减时间
    SuikinkutsuBubbleMix    = 20, // [0.0, 1.0] 水琴窟气泡空腔啁啾激励混入度
    SoundboxFDNSize         = 21, // [0.05, 1.0] 怀表盒 -> 胡桃木音板 -> 石窟大堂尺寸
    SoundboxFDNWetMix       = 22, // [0.0, 1.0] 8x8 FDN 干湿等功率混合比
    MasterOutputGain        = 23, // [0.0, 1.2] 默认 0.85
    Count                   = 24
};

} // namespace polybox::engine
```

### 4.3 核心计算引擎技术细节
1. **行星齿轮与异形欧几里得运动学**：
   - 在 `PlanetaryGearTrain` 拓扑下，中心太阳腔半径 $R_0$、角速度 $\omega_0$，周围 $M \le 4$ 个行星腔中心均匀分布在节圆轨道上，行星腔自转角速度严格满足无滑移啮合约束 $\omega_k = -\omega_0 (N_0 / N_k)$；每个多边形腔均支持由 Bjorklund $E(k, n)$ 生成的任意非等角顶点序列 $\{\alpha_0, \dots, \alpha_{k-1}\}$，按有向线段法线执行精确半平面/线段最近点碰撞、旋转壁切向速度耦合与马格努斯侧向力 $\mathbf{a}_M = c_M \omega_s (-v_y, v_x)$。
2. **连续介质本征模态与 Hertzian 琴槌激励**：
   - `EulerBernoulliFreeBar` 采用两端自由梁特征方程 $\cos(\beta_m L)\cosh(\beta_m L) = 1$ 数值根计算弯曲模态频率并支持拱形底切调音（Arch Undercut Tuning：`1 : 4 : 10` 马林巴谐波化 vs 原生金属棒非谐态）；
   - `KirchhoffOrthotropicPlate` 按正交各向异性板刚度 $D_x, D_y, D_{xy}$ 计算二维模态 $(m, n)$ 频率与二维振型权重 $\Phi_{mn}(x_s, y_s)\Phi_{mn}(x_p, y_p)$；
   - `HertzianMalletExciter` 在每次撞击触发的前 `64 ~ 192` 个音频采样内以四阶 Runge-Kutta / 半隐式 Euler 积分琴槌压陷量 $\delta(t)$，实时生成随撞击初速度 $v_0$ 非线性变窄变亮（高力度撞击接触时间更短 $t_c \propto v_0^{-1/5}$、高频泛音更丰富！）的物理脉冲。
3. **Sethares 泛音粗糙度积分**：
   - 给定当前模态求解器产出的 8 阶频率与幅值 $(f_i, a_i)$，对测试音程比 $\alpha \in [1.00, 2.25]$（步长 `0.002`）累加所有泛音对 $(f_i, \alpha f_j)$ 的 Plomp-Levelt 粗糙度核 $d(f_1, f_2) = a_1 a_2 [e^{-3.5 s |f_2 - f_1|} - e^{-5.75 s |f_2 - f_1|}]$，预计算至 `@MainActor` 状态快照供 `SensoryDissonanceCurveCanvas` 零卡顿绘制。
4. **体量分配契约（总生产代码 `100,000 ~ 120,000` 行，重复率 `< 2.0%`）**：
   - `PolyKinematicsCore/`（C++17 / ObjC++ 物理、制琴、水琴窟、8x8 FDN、WAV/MIDI 导出器）：`~22,000 LOC`
   - `Sources/Core/`（SOLID 架构底座、Chladni/Microtonal/Chamber/Pedagogy/FSRS 引擎、48 机芯 + 36 交互故障课程库、持久化与感官引擎）：`~34,000 LOC`
   - `Sources/DesignSystem/`（双主题抽象工厂、装饰器、120Hz Metal 着色器与 8 大科学/声学自定义矢量画布）：`~16,000 LOC`
   - `Sources/Features/` + `Sources/App/`（六大深度硬件工作舱、自适应机壳、命令面板、AppIntents）：`~32,000 LOC`
   - `PolyBoxAUv3/` + `WidgetExtension/`（完整宿主插件 UI/参数树与双桌面小组件）：`~8,000 LOC`

---

## 5. Testing & Gauntlet Decisions（测试与盲评验收决策）

1. **确定性科学/声学单元测试（`Tests/PolyBoxTests`）**：
   - 覆盖全部 5 条公共测试接缝：无锁队列容量与三缓冲零撕裂、行星齿轮齿数角速度守恒、马格努斯偏转方向、Hertzian 琴槌“力度越大接触时间越短高频越亮”物理单调性、克拉尼节线敲击泛音抑制、Sethares 纯律/拉伸律极小值对齐、水琴窟向上啁啾频移、无缝 WAV 过零点跳变 `< 1e-4`、FSRS v4.5 与 Murphy-Brier 恒等式、SHA-256/CRC32 防篡改。
2. **双模拟器 UI 与响应式无截断测试（`Tests/PolyBoxUITests`）**：
   - 支持 `-ui-theme dark|light` 与 `-ui-screen arena|luthiery|microtonal|soundbox|dojo|vault` 启动参数锁定；在 `iPhone 17` 与 `iPad (A16)` 双模拟器遍历全部 6 大工作舱与双主题，断言核心画布、主按钮与遥测读数首屏可见、零崩溃。
3. **Gauntlet Loop 盲评毕业门禁（`.gauntlet/`）**：
   - 每个 Piece 必须在 `iphone_dark`、`iphone_light`、`ipad_dark`、`ipad_light` 四组盲评对决中击败商业标杆基准（`4/4` 盲评胜出）且 `audit_codebase.py` 报告 `0` 阻断缺陷后方可标记 `GRADUATED (PASS)`。

---

## 6. Out of Scope（明确排除范围）

- **不引入** 麦克风实时人声录音、LPC 元音共振峰追踪或 10 秒颗粒采样冻结（与 `AetherForge` 保持 100% 品类与代码物理隔离，全应用零麦克风权限弹窗）。
- **不引入** 服务端 API、在线账号、内购订阅墙、第三方分析/广告 SDK 或 `WKWebView`（`v1.0` 定位 `$12.99 ~ $14.99 USD` 纯离线一次性买断专业工作室）。
- **不使用** 系统默认 `TabView`、`List`、`Form` 或任何中文/多语混杂 UI 文案（100% 纯英文专业界面）。

---

## 7. Further Notes（性能预算与合规基线）

- **实时音频性能**：`48kHz / 128 Frames` 下，5 齿轮腔 16 弹珠 + Hertzian 琴槌 + 24×8 模态池 + 水琴窟气泡 + 8x8 FDN 单核 CPU 占用 `< 9%`；`PolyEngineCore` 静态内存占用 `< 512 KB`（满足 iPad Logic Pro / GarageBand 多轨并发挂载 `PolyBoxAUv3` 严苛内存限制）；音频回调动态堆分配严格为 `0`。
- **图形帧率**：ProMotion 设备 `120 FPS` 满帧运行，所有 `Canvas` 绘制前均在 Facade / Engine 层预计算几何快照，确保 `View.body` 与 `Canvas` 闭包零重型数学求根阻塞。
