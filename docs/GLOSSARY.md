# GLOSSARY.md — PolyBox 旗舰工程统一领域词典 (Ubiquitous Language v2.0)

本词典定义 **PolyBox**（`100,000 ~ 120,000` 行生产代码规模）全栈唯一合法的领域模型命名。所有 C++17 内核、Metal 着色器、Swift 6 引擎、视图外观层与测试工单必须严格使用以下术语：

| 领域标识符 (Code Identifier) | 中文概念定义 | 精确语义与数学/业务约束 |
| :--- | :--- | :--- |
| **`PolyEngineCore`** | 实时物理声学总引擎 | `polybox::engine` 顶层无锁音频渲染核心，统一调度多腔运动学、制琴模态池、水琴窟/8x8 FDN 共鸣箱与无缝循环内录器。 |
| **`ArenaTopologyStrategy`** | 多腔几何传动拓扑策略 | 控制主舞台几何结构的策略簇：含 `ConcentricTourbillon`（3 同心嵌套旋转腔）、`PlanetaryGearTrain`（1 太阳轮 + 至多 4 行星从动多边形齿轮按齿数比反向啮合旋转）与 `CoupledPendulumField`（双摆混沌重力调制）。 |
| **`PolygonChamber`** | 多边形声学谐振腔 | 支持正 $N$ 边形（$N \in [3, 12]$）及由 Bjorklund 欧几里得节奏 $E(k, n)$ 锻造的非对称异形凸/星形谐振腔。 |
| **`KineticMarble`** | 声学刚体弹珠 | 具备二维位置、线速度、自旋角速度 $\omega_s$（触发马格努斯弧线力 $\mathbf{F}_M \propto \boldsymbol{\omega}_s \times \mathbf{v}$）与质量属性的刚体粒子（总池上限 `16` 颗）。 |
| **`MarbleMassProfile`** | 弹珠物理声学类别 | 六类物理弹珠：`BorosilicateGlass`（轻脆高泛音）、`TungstenCore`（2.6倍质量重低音）、`GhostDivider`（偶数次撞壁二分频发声）、`TripletFission`（强冲量撞击分裂出短命三连音子脉冲）、`DipoleMagnet`（珠间库仑/磁偶极排斥偏转轨道）、`FeltDamper`（毛毡吸音珠，撞壁抑制高频泛音并柔和衰减活跃声部）。 |
| **`EdgeAcousticMode`** | 腔壁边五态声学属性 | 每条多边形边的独立触发模式：`ResonantBase`（基频发音）、`HarmonicOctave`（高八度 `+12st`）、`HarmonicFifth`（纯五度泛音 `3/2`）、`MutedRubber`（静音橡皮反弹休止边）、`RootTransposeTrigger`（撞击时按预设音程步进移调全局根音）。 |
| **`ModalEigenSolverStrategy`** | 制琴本征模态求解策略 | 根据几何与正交各向异性杨氏模量 $E_x, E_y$、泊松比 $\nu$、厚度 $h$ 求解 8 阶固有模态频率比与阻尼系数的策略簇：含 `EulerBernoulliFreeBar`（马林巴/颤音琴自由梁）、`KirchhoffOrthotropicPlate`（木/玻璃/青铜矩形薄板）、`BesselCircularMembrane`（手碟/定音鼓圆膜贝塞尔零点 $j_{mn}$）。 |
| **`HertzianMalletExciter`** | 赫兹接触力学琴槌激励器 | 基于非线性接触力 $F(\delta) = k_H \delta^{3/2}(1 + \alpha \dot{\delta})$ 实时积分微秒级琴槌-板材接触脉冲波形，并根据二维敲击点 $(x_s, y_s)$ 与拾音点 $(x_p, y_p)$ 计算空间振型耦合权重 $\Phi_m(x_s, y_s)\Phi_m(x_p, y_p)$。 |
| **`ChladniNodalSolver`** | 克拉尼二维驻波节线求解器 | 在二维网格上计算叠加振型位移场并采用 Marching Squares 提取零振幅等值节线路径，供 `ChladniNodalPlateCanvas` 实时绘制沙纹图形。 |
| **`TemperamentTuningStrategy`** | 微音律与历史律制策略 | 音高频率量化策略簇：覆盖 `FiveLimitJust`、`SevenLimitJust`、`Pythagorean`、`WerckmeisterIII`、`JapaneseInSen`、`JapaneseIwato`、`GamelanSlendroStretched`、`GamelanPelog`、`ArabicMaqamRast`、`BohlenPierceTritave`（`3:1` 奇异倍频程）与 `Equal12TET`。 |
| **`SensoryDissonanceAnalyzer`** | 感觉拍频粗糙度分析器 | 基于 Plomp-Levelt 临界频带拍频模型与 Sethares 泛音谱粗糙度积分，针对当前 `ModalEigenSolverStrategy` 产出的真实非谐泛音列，计算 `[1.0, 2.2]` 音程区间内的连续粗糙度曲线并自动定位协和极小值凹槽。 |
| **`SuikinkutsuBubbleEngine`** | 水琴窟亥姆霍兹气泡引擎 | 模拟日本庭院埋地倒置陶瓮滴水声学：水滴撞击水面激发 Minnaert 气泡空腔共振 $f_0 = \frac{1}{2\pi R_b}\sqrt{3\gamma P_0 / \rho}$ 及表面张力坍缩向上频率啁啾（Upward Pitch Chirp），馈入陶瓮腔体模态共鸣。 |
| **`Soundbox8x8FDNReverb`** | 8x8 正交延迟共鸣箱 | 8 条互质长度环形延迟线 + Hadamard/Householder 无损正交散射矩阵 + 双频段木质/石材吸收滤波器的实时箱体声学处理器，支持离线导出脉冲响应供 `SchroederDecayAnalyzer` 计算 `RT60` 与早期衰变时间 `EDT`。 |
| **`VectorSceneMorphEngine`** | 四象限物理场景矢量变形器 | 在 `A / B / C / D` 四个完整机芯参数快照之间执行双线性平滑插值（连续材质、阻尼、箱体、重力与角速度无拉链噪声过渡）。 |
| **`SeamlessLoopTapeRecorder`** | 采样级无缝磁带内录导出器 | 按当前主 `BPM` 与复合拍最小公倍数周期自动对齐起止帧、执行过零点微淡入淡出（Zero-Crossing Crossfade）的离线/实时立体声 WAV（16/24-bit PCM, 32-bit Float）与多轨 MIDI Type-1（`.mid`）生成引擎。 |
| **`PolyrhythmDrillStateMachine`** | 复合律动五阶精熟状态机 | 节奏道场受保护状态流转：`Preview`（声光示范）➔ `Synchronize`（跟拍同步）➔ `GapAudiation`（静音遮蔽内化盲敲）➔ `PhaseAudit`（亚毫秒玫瑰相位诊断）➔ `Calibrated`（结合置信度投注写入 FSRS v4.5 与 Murphy-Brier 校准账本）。 |
| **`HorologyCamModeRail`** | 机械凸轮六档工作舱切换轨 | 替代系统 `TabView` 的原创硬件档位导航组件，控制 `KineticArena`、`ModalLuthiery`、`EuclideanMicrotonal`、`SoundboxLooper`、`PolyrhythmDojo`、`HorologyVault` 六舱切换。 |
| **`PolyPresetCodec`** | `.pbx` 二进制机芯编解码器 | 带 `PBX2` 魔数、CRC32 帧校验与 `CryptoKit` SHA-256 备份清单签名的确定性二进制序列化器。 |
