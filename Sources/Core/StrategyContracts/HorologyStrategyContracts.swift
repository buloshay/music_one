import Foundation

/// 【职责说明】：描述连续介质制琴求解器输出的 8 阶固有模态频率倍率、相对空间激励振幅与阻尼衰减权重包。
/// 【设计模式】：不可变物理本征解值对象（Modal Eigen-Solution DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），作为制琴工坊、拍频粗糙度分析器与实时音频内核之间的共享纯值契约。
public struct ModalEigenSpectrum: Sendable, Equatable, Codable {
    /// 谐振体几何类型标识（0=FreeBar, 1=OrthotropicPlate, 2=CircularMembrane）
    public let bodyKindRaw: Int
    /// 基频赫兹数
    public let fundamentalHz: Double
    /// 8 阶归一化频率倍率（第 0 阶恒为 1.0）
    public let partialRatios: [Double]
    /// 经敲击点与拾音点二维空间振型耦合后的 8 阶归一化振幅权重 [0.0, 1.0]
    public let spatialCouplingAmplitudes: [Double]
    /// 8 阶相对阻尼衰减时长倍率
    public let decayMultipliers: [Double]

    /// 【业务意图】：构造经过有限数校验的 8 阶模态本征频谱值对象。
    /// 【边界条件】：基频钳位在 [20.0, 8000.0] Hz，数组保持非空。
    /// 【副作用说明】：纯值初始化。
    public init(
        bodyKindRaw: Int,
        fundamentalHz: Double,
        partialRatios: [Double],
        spatialCouplingAmplitudes: [Double],
        decayMultipliers: [Double]
    ) {
        self.bodyKindRaw = bodyKindRaw
        self.fundamentalHz = fundamentalHz.isFinite ? min(max(fundamentalHz, 20.0), 8000.0) : 261.6256
        self.partialRatios = partialRatios.isEmpty ? [1.0] : partialRatios
        self.spatialCouplingAmplitudes = spatialCouplingAmplitudes.isEmpty ? [1.0] : spatialCouplingAmplitudes
        self.decayMultipliers = decayMultipliers.isEmpty ? [1.0] : decayMultipliers
    }
}

/// 【职责说明】：定义连续介质谐振体（自由梁、正交各向异性板、贝塞尔圆膜）本征模态求解策略接口。
/// 【设计模式】：策略模式（GoF Strategy Pattern — Luthiery Eigen-Solver）。
/// 【设计原则】：遵循开闭原则（OCP），新增谐振体几何（如环形钟壳或阿基米德螺旋簧）仅需新增策略实现类。
public protocol ModalEigenSolverStrategy: Sendable {
    /// 策略唯一英文标识名
    var solverTitle: String { get }

    /// 【业务意图】：根据归一化弹性模量、几何长宽/张力比及二维敲击/拾音坐标求解 8 阶模态本征谱。
    /// 【边界条件】：所有输入参数超出定义域时内部自动安全钳位，保证输出零 NaN/Inf。
    /// 【副作用说明】：纯函数计算，不触碰 I/O 或 UI。
    func solveEigenSpectrum(
        fundamentalHz: Double,
        youngsModulusNormalized: Double,
        aspectOrTension: Double,
        strikePoint: CGPoint,
        pickupPoint: CGPoint
    ) -> ModalEigenSpectrum
}

/// 【职责说明】：定义微音律与历史/世界律制频率量化策略接口。
/// 【设计模式】：策略模式（GoF Strategy Pattern — Microtonal Quantizer）。
/// 【设计原则】：遵循开闭原则（OCP）与里氏替换原则（LSP），11 种历史/世界微音律与定制凹槽吸附音阶均通过多态协议注册，彻底消除硬编码巨型 switch。
public protocol TemperamentTuningStrategy: Sendable {
    /// 对应的枚举元数据描述符
    var descriptor: MicrotonalTemperamentDescriptor { get }
    /// 倍频周期比（常规八度律为 2.0，甘美兰拉伸律为 2.028/2.035，Bohlen-Pierce 奇异律为 3.0）
    var periodRatio: Double { get }
    /// 一个周期内的音级总数
    var degreesPerPeriod: Int { get }
    /// 音乐史学与器乐声学渊源英文短述
    var historicalOriginSummary: String { get }
    /// 单周期内各音级的纯律整数比或音分英文标记序列（如 `["1/1", "9/8", "5/4", ...]`）
    var stepRatioLabels: [String] { get }
    /// 单周期内各音级相对同度（1/1）的标称音分序列
    var nominalStepCents: [Double] { get }
    /// 该律制是否原生包含 7-Limit 自然七度（7:4 或 7:6）谐波关系
    var supportsSeptimalHarmony: Bool { get }

    /// 【业务意图】：计算给定音级与周期偏移下的精确目标赫兹频率及相对 12-TET 的音分差。
    /// 【边界条件】：支持任意正负音级折算，频率严格限制在 [24.0, 12500.0] Hz。
    /// 【副作用说明】：纯函数无状态计算。
    func quantizePitch(
        degreeIndex: Int,
        periodShift: Int,
        rootMidi: Int,
        referenceA4Hz: Double
    ) -> (frequencyHz: Double, nearestMidi: UInt8, centsDelta: Double)
}

/// 【职责说明】：委托 `TemperamentStrategyRegistry` 多态策略表执行音律量化的兼容外观适配器（零硬编码 switch）。
/// 【设计模式】：策略委托适配器模式（Polymorphic Registry-Backed Strategy Adapter）。
/// 【设计原则】：遵循开闭原则（OCP）与干爽原则（DRY），通过多态注册表分发全部 11 种微音律而不在适配器内编写任何条件分支。
public struct NativeBridgedTemperamentStrategy: TemperamentTuningStrategy, Sendable {
    /// 绑定的微音律枚举描述符
    public let descriptor: MicrotonalTemperamentDescriptor
    private let underlyingStrategy: any TemperamentTuningStrategy

    /// 当前微音律的倍频周期比（由具体多态策略实例提供）
    public var periodRatio: Double { underlyingStrategy.periodRatio }
    /// 当前微音律单周期内的离散音级数量（由具体多态策略实例提供）
    public var degreesPerPeriod: Int { underlyingStrategy.degreesPerPeriod }
    /// 历史与声学渊源摘要
    public var historicalOriginSummary: String { underlyingStrategy.historicalOriginSummary }
    /// 各音级比例或音分标签
    public var stepRatioLabels: [String] { underlyingStrategy.stepRatioLabels }
    /// 单周期标称音分数组
    public var nominalStepCents: [Double] { underlyingStrategy.nominalStepCents }
    /// 是否包含 7-Limit 七次泛音关系
    public var supportsSeptimalHarmony: Bool { underlyingStrategy.supportsSeptimalHarmony }

    /// 【业务意图】：通过 `TemperamentStrategyRegistry` 多态查找构造对应微音律策略。
    /// 【边界条件】：零 switch 分支，直接命中已注册具体策略实例。
    /// 【副作用说明】：纯值构造。
    public init(descriptor: MicrotonalTemperamentDescriptor) {
        self.descriptor = descriptor
        self.underlyingStrategy = TemperamentStrategyRegistry.shared.strategy(for: descriptor)
    }

    /// 【业务意图】：多态委派给注册表中的具体微音律策略计算目标频率与音分差。
    /// 【边界条件】：支持正负跨周期音级安全折算。
    /// 【副作用说明】：纯无状态函数调用。
    public func quantizePitch(
        degreeIndex: Int,
        periodShift: Int,
        rootMidi: Int,
        referenceA4Hz: Double
    ) -> (frequencyHz: Double, nearestMidi: UInt8, centsDelta: Double) {
        underlyingStrategy.quantizePitch(
            degreeIndex: degreeIndex,
            periodShift: periodShift,
            rootMidi: rootMidi,
            referenceA4Hz: referenceA4Hz
        )
    }
}

/// 【职责说明】：定义 FSRS v4.5 间隔记忆与节奏精熟度排程策略接口。
/// 【设计模式】：策略模式（GoF Strategy Pattern — Spaced Mastery Scheduler）。
/// 【设计原则】：遵循开闭原则（OCP）与依赖倒置原则（DIP），允许节奏道场与单测独立验证排程单调性。
public protocol SpacedMasteryStrategy: Sendable {
    /// 【业务意图】：根据当前卡片稳定度（天）、难度 [1, 10]、距上次复习间隔天数与本次评分（1..4）计算新稳定度与下次复习间隔。
    /// 【边界条件】：首次学习（stabilityDays <= 0）自动走冷启动锚点初始化；输出稳定度恒 >= 0.1 天。
    /// 【副作用说明】：纯函数值计算。
    func scheduleNextReview(
        currentStabilityDays: Double,
        currentDifficulty: Double,
        elapsedDays: Double,
        grade: Int
    ) -> (nextStabilityDays: Double, nextDifficulty: Double, nextIntervalDays: Double)
}

/// 【职责说明】：定义六大硬件工作舱各自遵守的接口隔离窄外观契约（供 Ticket 04 ~ 09 并行开发直接实现而零头文件冲突）。
/// 【设计模式】：外观模式与接口隔离契约簇（ISP Workbench Facade Contracts）。
/// 【设计原则】：遵循接口隔离原则（ISP）与迪米特法则（LoD），每个工作舱 ViewModel 仅依赖自身窄协议。
@MainActor
public protocol KineticArenaFacadeProtocol: AnyObject {
    /// 当前多腔拓扑模式（0=Concentric, 1=Planetary, 2=Pendulum）
    var topologyModeIndex: Int { get }
    /// 切换多腔传动拓扑并记录可撤销命令
    func selectTopologyMode(_ modeIndex: Int) throws
    /// 在指定音腔发射声学弹珠
    func launchMarble(inRotor rotorIndex: Int, profileIndex: Int, position: CGPoint, velocity: CGVector) throws
    /// 循环切换某条腔壁边的五态声学响应
    func cycleEdgeAcousticMode(rotorIndex: Int, edgeIndex: Int) throws
}

/// 【职责说明】：物理模态制琴工坊（Piece 2）窄外观协议。
/// 【设计模式】：外观模式（Luthiery Workbench Facade Contract）。
/// 【设计原则】：遵循接口隔离原则（ISP），封装克拉尼节线预计算与琴槌赫兹接触参数更新。
@MainActor
public protocol ModalLuthieryFacadeProtocol: AnyObject {
    /// 最新预计算的 8 阶模态本征频谱
    var currentEigenSpectrum: ModalEigenSpectrum { get }
    /// 更新二维敲击点与拾音点归一化坐标并刷新克拉尼节线快照
    func updateStrikeAndPickupNodes(strike: CGPoint, pickup: CGPoint) throws
}

/// 【职责说明】：欧几里得异形锻造与微音律协和度实验台（Piece 3）窄外观协议。
/// 【设计模式】：外观模式（Microtonal Workbench Facade Contract）。
/// 【设计原则】：遵循接口隔离原则（ISP），隔离 Bjorklund 几何生成与 Sethares 粗糙度寻优。
@MainActor
public protocol MicrotonalForgeFacadeProtocol: AnyObject {
    /// 当前激活的微音律描述符
    var activeTemperament: MicrotonalTemperamentDescriptor { get }
    /// 切换微音律并同步底层无锁引擎参数
    func applyTemperament(_ temperament: MicrotonalTemperamentDescriptor) throws
    /// 生成欧几里得 $E(k, n)$ 异形顶点角序列（弧度）
    func forgeEuclideanVertexAngles(pulses: Int, steps: Int) throws -> [Double]
}

/// 【职责说明】：水琴窟 / 8x8 FDN 共鸣箱与无缝磁带循环导出台（Piece 4）窄外观协议。
/// 【设计模式】：外观模式（Soundbox & Looper Facade Contract）。
/// 【设计原则】：遵循接口隔离原则（ISP），解耦 Schroeder RT60 测量、XY 矢量插值与 WAV/MIDI 离线导出。
@MainActor
public protocol SoundboxLooperFacadeProtocol: AnyObject {
    /// 当前估算的箱体 RT60 混响衰减秒数
    var estimatedRT60Seconds: Double { get }
    /// 更新 XY 四象限矢量变形坐标 [0, 1] x [0, 1]
    func scrubVectorMorphPad(normalizedPoint: CGPoint, commitToHistory: Bool) throws
}

/// 【职责说明】：复合律动听觉内化与双垫敲击校准道场（Piece 5）窄外观协议。
/// 【设计模式】：外观模式（Polyrhythm Dojo Facade Contract）。
/// 【设计原则】：遵循接口隔离原则（ISP），管理受保护五阶状态机、玫瑰相位统计与 FSRS/Brier 提交。
@MainActor
public protocol PolyrhythmDojoFacadeProtocol: AnyObject {
    /// 当前所处的五阶精熟状态
    var activeDrillStage: PolyrhythmDrillStage { get }
    /// 尝试推进五阶训练状态机（不满足守卫条件时抛出 `PolyBoxError.stateTransitionDenied`）
    func advanceDrillStage(to target: PolyrhythmDrillStage) throws
}

/// 【职责说明】：48 机芯典藏馆、SHA-256 备份舱与 5 通道 CoreMIDI 矩阵（Piece 6）窄外观协议。
/// 【设计模式】：外观模式（Horology Vault Facade Contract）。
/// 【设计原则】：遵循接口隔离原则（ISP），封装机芯检索载入与完整性校验备份导入导出。
@MainActor
public protocol HorologyVaultFacadeProtocol: AnyObject {
    /// 当前已载入的机芯唯一 ID
    var activeMechanismID: String { get }
    /// 按唯一标识符原子载入指定机芯预设
    func activateMechanism(withID mechanismID: String) throws
}
