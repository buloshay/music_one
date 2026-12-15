# 02: 多拓扑行星齿轮/陀飞轮刚体运动学与 Hertzian 连续介质制琴模态内核

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 实现 C++17 `PolyKinematicsCore` 的上半部核心计算模块与 Swift 6 连续介质制琴/运动学解析引擎：32 采样亚帧多拓扑物理竞技场（支持 `ConcentricTourbillon` 三同心旋转腔、`PlanetaryGearTrain` 太阳轮+4行星多边形无滑移啮合旋转、Bjorklund 异形/星形多边形腔壁法线碰撞、`CoupledPendulumField` 双摆混沌重力调制、6 类 `MarbleMassProfile` 弹珠含马格努斯自旋力与珠间二维动量散射、5 态 `EdgeAcousticMode` 含静音橡皮边与移调触发边），以及物理制琴合成池 `ModalPercussionPool`（`HertzianMalletExciter` 非线性接触力学 $F = k\delta^{3/2}$ 脉冲积分 + `EulerBernoulliFreeBar` / `KirchhoffOrthotropicPlate` / `BesselCircularMembrane` 24 复音 × 8 阶本征模态求解与敲击/拾音二维节点耦合权重）及 Swift 6 `MaterialMechanicsCatalog`（24 种真实制琴材料 SI 常数）、`ChladniNodalFieldSolver`（Marching Squares 驻波节线提取）、`DimensionalLuthieryCalculator` 与 `EuclideanCavityForgeEngine`。

**Blocked by:** `01` (`01-cleanroom-architecture-seams-and-audit-gate.md`)

**Status:** implemented-pending-host-xcodebuild

## Acceptance Criteria

- [x] 在 `PlanetaryGearTrain` 模式下配置太阳轮 $N_0 = 5$ 与行星轮 $N_1 = 3, N_2 = 4, N_3 = 6, N_4 = 8$ 推进 `48,000` 帧：双精度无滑移啮合映射严格满足 $\omega_k = -\omega_0 (N_0 / N_k)$（误差 `< 1e-5`），且啮合相位零累积漂移（`Ticket02KinematicsAndModalCoreTests.testPlanetaryGearTrainExactNoSlipAngularVelocityRatiosAndZeroPhaseDrift`）。
- [x] 六类 `MarbleMassProfile` 行为全部可证伪实现：`TungstenCore` 与 `BorosilicateGlass` 碰撞二维总动量守恒（误差 `< 1e-4`）、带自旋弹珠在无重力场中产生预期方向的马格努斯横向偏转、`GhostDivider` 严格 2:1 分频、`TripletFission` 强冲量触发三连音次级脉冲、`MutedRubber` 边正常反弹且零声部激发零 MIDI。
- [x] `HertzianMalletExciter` 验证物理非线性特征：高撞击初速度（`velocity = 0.95`）相比低初速度（`velocity = 0.15`）接触脉冲持续采样数与微秒时长更短，且高频能量质心（Spectral Centroid）显著更高。
- [x] `ModalEigenSolverStrategy` 解算自由梁（`1 : 2.7565 : 5.4039 : 8.9330`）、正交各向异性板与圆膜（`1 : 1.5933 : 2.1356 : 2.2954`）的 8 阶频率比匹配声学解析基准；当 `StrikePositionX = 0.50`（中心敲击）时，偶次反对称弯曲模态激励幅度相比偏心敲击衰减 `> 35 dB`，且超过 `0.46 * sampleRate` 的高频模态自动消隐零混叠。
