import Foundation

/// 【职责说明】：标识钟表擒纵机构在八百年机械计时演化史中的五大动力传递家族枚举。
/// 【设计模式】：机械动力学谱系分类枚举（Horological Escapement Lineage Enum）。
/// 【设计原则】：遵循开闭原则（OCP），按反冲摩擦、死点静摩擦、自由解脱棘爪、直接径向脉冲与硅柔顺屈曲恒力五代演进组织 24 套历史名擒纵。
public enum EscapementMechanicalLineage: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 早期反冲摩擦式（Verge & Foliot, Recoil Anchor：摆轮全程与轮齿接触，受发条力矩波动影响显著）
    case frictionalRecoil = "Frictional & Recoil"
    /// 死点休止静摩擦式（Graham Deadbeat, Tompion Cylinder：休止面同心无反冲，奠定天文台摆钟基石）
    case deadbeatFrictionalRest = "Deadbeat Frictional Rest"
    /// 自由解脱杠杆与天文钟棘爪式（Mudge/Swiss Lever, Earnshaw Spring Detent：摆轮绝大部分弧段完全自由摆动！）
    case detachedLeverAndDetent = "Detached Lever & Chronometer Detent"
    /// 零润滑双轮径向直接脉冲式（Breguet Natural, Daniels Co-Axial, AP Direct, Grand Seiko Dual-Impulse）
    case radialDirectImpulse = "Radial Direct-Impulse (Lubrication-Free)"
    /// 恒力蓄能芝麻链与单晶硅柔顺屈曲机构（Harrison Grasshopper/Remontoire, Riefler, GP Buckling Blade）
    case constantForceAndFlexure = "Constant-Force Remontoire & Silicon Flexure"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：承载 24 套里程碑级钟表擒纵机构的发明家、年代、物理升角、标称振频、机械传递效率与 C++17 极限环映射索引的百科档案值对象。
/// 【设计模式】：不可变钟表机构规格值对象（Historical Escapement Specification DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将历史计量文献数值与底层 `PolyEvaluateEscapementMetrologyC` 求解拓扑严格绑定。
public struct HorologicalEscapementAtlasEntry: Equatable, Codable, Sendable, Identifiable {
    /// 唯一编号（`"ESC01" .. "ESC24"`）
    public let id: String
    /// 英文规范擒纵机构名称
    public let englishName: String
    /// 发明家或制表工坊署名
    public let horologistInventor: String
    /// 历史发明年份标签
    public let yearLabel: String
    /// 机械动力学谱系
    public let lineage: EscapementMechanicalLineage
    /// 对应的底层 C++17 六类积分器拓扑编号（`0..5`）
    public let cppSolverTopologyIndex: UInt8
    /// 典型摆轮/钟摆脉冲升角（度 deg，如现代瑞士杠杆 `52.0°`，同轴 `36.0°`，天文台死点摆 `3.5°`）
    public let nominalLiftAngleDeg: Double
    /// 标称每小时振次（Vibrations Per Hour vph，如 `18,000`, `21,600`, `28,800`, `36,000`）
    public let nominalVibrationsPerHour: Int
    /// 宝玑/Phillips 游丝终端曲线推荐合规度（`0.0 ... 1.0`）
    public let recommendedPhillipsCompliance: Double
    /// 每次脉冲典型输入微焦耳能量（uJ）
    public let typicalImpulseMicroJoules: Double
    /// 摩擦学与 Airy 等时性机理学术评注（英文）
    public let tribologyAndIsochronismNotes: String

    /// 构造历史擒纵百科条目
    public init(
        catalogNumber: Int,
        englishName: String,
        horologistInventor: String,
        yearLabel: String,
        lineage: EscapementMechanicalLineage,
        cppSolverTopologyIndex: UInt8,
        nominalLiftAngleDeg: Double,
        nominalVibrationsPerHour: Int,
        recommendedPhillipsCompliance: Double,
        typicalImpulseMicroJoules: Double,
        tribologyAndIsochronismNotes: String
    ) {
        self.id = String(format: "ESC%02d", catalogNumber)
        self.englishName = englishName
        self.horologistInventor = horologistInventor
        self.yearLabel = yearLabel
        self.lineage = lineage
        self.cppSolverTopologyIndex = min(cppSolverTopologyIndex, 5)
        self.nominalLiftAngleDeg = nominalLiftAngleDeg
        self.nominalVibrationsPerHour = nominalVibrationsPerHour
        self.recommendedPhillipsCompliance = min(max(recommendedPhillipsCompliance, 0.0), 1.0)
        self.typicalImpulseMicroJoules = typicalImpulseMicroJoules
        self.tribologyAndIsochronismNotes = tribologyAndIsochronismNotes
    }

    /// 标称工作频率（Hz = `vph / 7200`）
    public var nominalFrequencyHz: Double {
        Double(nominalVibrationsPerHour) / 7200.0
    }
}

/// 【职责说明】：描述压电校表仪（Acoustic Watch Timegrapher，如 Witschi Chronoscope）采集单个滴答半周期内三段式撞击声脉冲（1: Unlocking 解锁撞击 -> 2: Impulse 冲面滑擦主峰 -> 3: Drop Lock 落锁撞击）的微秒时序与纸带斜率诊断报告。
/// 【设计模式】：声学校表仪微时序快照值对象（Acoustic Timegrapher Trace Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），利用三脉冲时间间隔 $\Delta t_{\text{lift}} = \frac{\theta_{\text{lift}}}{\theta_0 \cdot \omega_0}$ 反推真实摆幅（这正是物理校表仪无需打开表壳仅凭麦克风测出 `285°` 摆幅的精确声学原理！）。
public struct AcousticTimegrapherDiagnostic: Equatable, Codable, Sendable {
    /// 标称半周期理想时长（毫秒 ms，例如 28,800 vph = 8 ticks/sec -> `125.000 ms`）
    public let nominalTickIntervalMs: Double
    /// 偶数滴（Tick）与奇数答（Tock）实测半周期差（即拍频误差 Beat Error，毫秒 ms）
    public let beatErrorMilliseconds: Double
    /// 解锁声脉冲到落锁声脉冲之间的渡越时间（毫秒 ms，摆幅越高渡越速度越快、时间越短！）
    public let liftTransitDurationMs: Double
    /// 由声学升角渡越时间 $\arcsin(\theta_{\text{lift}} / (2\theta_0))$ 精确反演出的实测摆轮半摆幅（度 deg）
    public let acousticallyInferredAmplitudeDeg: Double
    /// 日差（秒/日 s/day，决定校表仪双平行点阵轨迹的上倾或下倾角度）
    public let dailyRateSecPerDay: Double
    /// 单次滴答窗口（12 ms 放大微时域）的 96 点声学包络波形（清晰呈现 Unlock / Impulse / Drop 三峰结构！）
    public let triplePeakAcousticEnvelope96: [Double]
    /// 32 拍校表仪纸带双轨点阵相位偏移序列（毫秒 ms，偶数点轨 A 与奇数点轨 B 间距即 Beat Error，斜率即 Daily Rate）
    public let paperTapeDualTraceOffsetsMs32: [Double]

    /// 构造声学校表仪诊断报告
    public init(
        nominalTickIntervalMs: Double,
        beatErrorMilliseconds: Double,
        liftTransitDurationMs: Double,
        acousticallyInferredAmplitudeDeg: Double,
        dailyRateSecPerDay: Double,
        triplePeakAcousticEnvelope96: [Double],
        paperTapeDualTraceOffsetsMs32: [Double]
    ) {
        self.nominalTickIntervalMs = nominalTickIntervalMs
        self.beatErrorMilliseconds = beatErrorMilliseconds
        self.liftTransitDurationMs = liftTransitDurationMs
        self.acousticallyInferredAmplitudeDeg = acousticallyInferredAmplitudeDeg
        self.dailyRateSecPerDay = dailyRateSecPerDay
        self.triplePeakAcousticEnvelope96 = triplePeakAcousticEnvelope96
        self.paperTapeDualTraceOffsetsMs32 = paperTapeDualTraceOffsetsMs32
    }
}

/// 【职责说明】：封装 Swift 6 对 C++17 `PolyEvaluateEscapementMetrologyC` 与 `PolyGeneratePhillipsHairspringSpiralC` 的强类型桥接快照，包含 64 点 `(θ, ω)` 极限环相图、128 点宝玑游丝坐标与 ISO 3159 COSC 认证判定。
/// 【设计模式】：跨语言计量快照值对象（Bridged Escapement & COSC Snapshot DTO）。
/// 【设计原则】：遵循值语义与并发安全（Sendable），完全隔离 C 指针与固定数组转换细节。
public struct EscapementMetrologyAndSpiralSnapshot: Equatable, Codable, Sendable {
    /// 擒纵条目 ID
    public let escapementID: String
    /// 实测标称本征频率（Hz）
    public let nominalFrequencyHz: Double
    /// RK4 收敛后的稳态极限环半摆幅（度 deg）
    public let steadyAmplitudeDeg: Double
    /// Airy 相位摄动日差（s/day）
    public let airyRateSecPerDay: Double
    /// 游丝终端曲线重心偏移日差（s/day）
    public let terminalCurveRateSecPerDay: Double
    /// 贝塞尔 $J_1(\theta_0)$ 立放静不平衡日差（s/day）
    public let poiseGravityRateSecPerDay: Double
    /// 合成总日差（s/day）
    public let combinedDailyRateSecPerDay: Double
    /// 拍频误差（ms）
    public let beatErrorMilliseconds: Double
    /// 机械脉冲传递效率（`0.0 ... 1.0`）
    public let mechanicalEfficiency: Double
    /// ISO 3159 COSC 五方位 10 日平均日差 $M$（门禁 `-4.0 ... +6.0 s/day`）
    public let coscMeanDailyRateM: Double
    /// ISO 3159 COSC 平均日差变差 $V$（门禁 `<= 2.0 s/day`）
    public let coscMeanVariationV: Double
    /// ISO 3159 COSC 热补偿系数 $C$（门禁 `|C| <= 0.60 s/day/°C`）
    public let coscThermalCoeffC: Double
    /// 是否全项通过瑞士官方天文台 ISO 3159 认证
    public let passesIso3159Chronometer: Bool
    /// 64 点稳态极限环相空间角位移 $\theta$（弧度 rad）
    public let phaseThetaRad64: [Double]
    /// 64 点稳态极限环相空间角速度 $\omega$（弧度/秒 rad/s）
    public let phaseOmegaRadPerSec64: [Double]
    /// 128 点宝玑 Phillips 终端曲线游丝归一化 X 坐标
    public let hairspringSpiralX128: [Double]
    /// 128 点宝玑 Phillips 终端曲线游丝归一化 Y 坐标
    public let hairspringSpiralY128: [Double]

    /// 构造完整桥接计量与游丝几何快照
    public init(
        escapementID: String,
        nominalFrequencyHz: Double,
        steadyAmplitudeDeg: Double,
        airyRateSecPerDay: Double,
        terminalCurveRateSecPerDay: Double,
        poiseGravityRateSecPerDay: Double,
        combinedDailyRateSecPerDay: Double,
        beatErrorMilliseconds: Double,
        mechanicalEfficiency: Double,
        coscMeanDailyRateM: Double,
        coscMeanVariationV: Double,
        coscThermalCoeffC: Double,
        passesIso3159Chronometer: Bool,
        phaseThetaRad64: [Double],
        phaseOmegaRadPerSec64: [Double],
        hairspringSpiralX128: [Double],
        hairspringSpiralY128: [Double]
    ) {
        self.escapementID = escapementID
        self.nominalFrequencyHz = nominalFrequencyHz
        self.steadyAmplitudeDeg = steadyAmplitudeDeg
        self.airyRateSecPerDay = airyRateSecPerDay
        self.terminalCurveRateSecPerDay = terminalCurveRateSecPerDay
        self.poiseGravityRateSecPerDay = poiseGravityRateSecPerDay
        self.combinedDailyRateSecPerDay = combinedDailyRateSecPerDay
        self.beatErrorMilliseconds = beatErrorMilliseconds
        self.mechanicalEfficiency = mechanicalEfficiency
        self.coscMeanDailyRateM = coscMeanDailyRateM
        self.coscMeanVariationV = coscMeanVariationV
        self.coscThermalCoeffC = coscThermalCoeffC
        self.passesIso3159Chronometer = passesIso3159Chronometer
        self.phaseThetaRad64 = phaseThetaRad64
        self.phaseOmegaRadPerSec64 = phaseOmegaRadPerSec64
        self.hairspringSpiralX128 = hairspringSpiralX128
        self.hairspringSpiralY128 = hairspringSpiralY128
    }
}

/// 【职责说明】：收录 24 套北宋苏颂水运仪象台至现代硅屈曲恒力擒纵的完整技术图鉴，并联合调用底层 C++17 `PolyMetrologicalBridge` 求解极限环相图、宝玑上绕游丝螺旋、贝塞尔 $J_1$ 方位曲线与声学校表仪三脉冲包络的精密时计工程引擎。
/// 【设计模式】：百科图鉴与 C++17 物理桥接外观引擎（Horological Escapement Atlas & Metrology Facade）。
/// 【设计原则】：遵循单一职责原则（SRP），确保 UI 层零物理微分运算，直接消费预烘焙不可变快照。
public struct HorologyEscapementHairspringAndCoscEngine: Sendable {

    /// 构造无状态钟表擒纵与天文台认证引擎
    public init() {}

    // MARK: - 1. 24 套里程碑级钟表擒纵机构权威技术图鉴 (ESC01 .. ESC24)

    /// 全部 24 套历史与现代高端钟表擒纵机构目录
    public static let all24Escapements: [HorologicalEscapementAtlasEntry] = [
        HorologicalEscapementAtlasEntry(
            catalogNumber: 1,
            englishName: "Tianheng Water-Wheel Linkwork",
            horologistInventor: "Su Song & Han Gonglian (Kaifeng)",
            yearLabel: "1088",
            lineage: .constantForceAndFlexure,
            cppSolverTopologyIndex: 5,
            nominalLiftAngleDeg: 28.0,
            nominalVibrationsPerHour: 300,
            recommendedPhillipsCompliance: 0.90,
            typicalImpulseMicroJoules: 8.5,
            tribologyAndIsochronismNotes: "First known mechanical discrete escapement: each scoop fills to an exact counterweight threshold before tripping the upper arrest lever."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 2,
            englishName: "Medieval Crown-Wheel Verge & Foliot",
            horologistInventor: " Villard de Honnecourt / Salisbury Guild",
            yearLabel: "c. 1285",
            lineage: .frictionalRecoil,
            cppSolverTopologyIndex: 0,
            nominalLiftAngleDeg: 64.0,
            nominalVibrationsPerHour: 3600,
            recommendedPhillipsCompliance: 0.15,
            typicalImpulseMicroJoules: 4.2,
            tribologyAndIsochronismNotes: "Aperiodic inertia bar without restoring hairspring; oscillation frequency scales directly with mainspring driving torque."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 3,
            englishName: "Galileo Pin-Wheel Pendulum Escapement",
            horologistInventor: "Galileo Galilei & Vincenzo Galilei",
            yearLabel: "1641",
            lineage: .detachedLeverAndDetent,
            cppSolverTopologyIndex: 2,
            nominalLiftAngleDeg: 24.0,
            nominalVibrationsPerHour: 7200,
            recommendedPhillipsCompliance: 0.88,
            typicalImpulseMicroJoules: 2.1,
            tribologyAndIsochronismNotes: "Pioneering hinged pawl unlatched near top of swing, anticipating the 18th-century marine chronometer detent."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 4,
            englishName: "Huygens Cycloidal Cheek Verge Pendulum",
            horologistInventor: "Christiaan Huygens",
            yearLabel: "1657",
            lineage: .frictionalRecoil,
            cppSolverTopologyIndex: 3,
            nominalLiftAngleDeg: 34.0,
            nominalVibrationsPerHour: 7200,
            recommendedPhillipsCompliance: 0.96,
            typicalImpulseMicroJoules: 1.9,
            tribologyAndIsochronismNotes: "Suspends the pendulum thread between cycloidal brass cheeks—the involute of a cycloid is an identical cycloid, curing circular error!"
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 5,
            englishName: "Anchor Recoil Longcase Escapement",
            horologistInventor: "Robert Hooke & William Clement",
            yearLabel: "1670",
            lineage: .frictionalRecoil,
            cppSolverTopologyIndex: 0,
            nominalLiftAngleDeg: 26.0,
            nominalVibrationsPerHour: 3600,
            recommendedPhillipsCompliance: 0.72,
            typicalImpulseMicroJoules: 1.6,
            tribologyAndIsochronismNotes: "Curved recoil pallets reverse the escape wheel slightly after drop, partially compensating circular pendulum error at wider arcs."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 6,
            englishName: "Horizontal Cylinder Frictional Rest",
            horologistInventor: "Thomas Tompion & George Graham",
            yearLabel: "1726",
            lineage: .deadbeatFrictionalRest,
            cppSolverTopologyIndex: 3,
            nominalLiftAngleDeg: 42.0,
            nominalVibrationsPerHour: 18000,
            recommendedPhillipsCompliance: 0.68,
            typicalImpulseMicroJoules: 1.3,
            tribologyAndIsochronismNotes: "Hollow cut-away steel balance staff receives wedge teeth directly, enabling ultra-slim 18th-century pocket watches."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 7,
            englishName: "Graham Deadbeat Regulator Escapement",
            horologistInventor: "George Graham (London)",
            yearLabel: "1715",
            lineage: .deadbeatFrictionalRest,
            cppSolverTopologyIndex: 3,
            nominalLiftAngleDeg: 24.0,
            nominalVibrationsPerHour: 3600,
            recommendedPhillipsCompliance: 0.95,
            typicalImpulseMicroJoules: 1.45,
            tribologyAndIsochronismNotes: "Concentric circular locking faces eliminate wheel recoil completely, delivering impulse symmetrically across the zero crossing (Airy null!)."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 8,
            englishName: "Grasshopper Twin-Pallet Frictionless",
            horologistInventor: "John Harrison (H1–H3 Sea Clocks)",
            yearLabel: "1722",
            lineage: .constantForceAndFlexure,
            cppSolverTopologyIndex: 4,
            nominalLiftAngleDeg: 32.0,
            nominalVibrationsPerHour: 3600,
            recommendedPhillipsCompliance: 0.94,
            typicalImpulseMicroJoules: 1.55,
            tribologyAndIsochronismNotes: "Lignum vitae self-lubricating Compound-hinged arms engage and release teeth with zero sliding friction and zero oil degradation at sea."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 9,
            englishName: "H4 Diamond-Pallet Remontoire Watch",
            horologistInventor: "John Harrison (Longitude Prize Winner)",
            yearLabel: "1759",
            lineage: .constantForceAndFlexure,
            cppSolverTopologyIndex: 5,
            nominalLiftAngleDeg: 54.0,
            nominalVibrationsPerHour: 18000,
            recommendedPhillipsCompliance: 0.92,
            typicalImpulseMicroJoules: 1.75,
            tribologyAndIsochronismNotes: "Rewinds a 7.5-second fourth-wheel helical remontoire spring 480 times per hour, conquering West Indies longitude within 5.1 seconds!"
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 10,
            englishName: "Thomas Mudge Queen Charlotte Free Lever",
            horologistInventor: "Thomas Mudge",
            yearLabel: "1755",
            lineage: .detachedLeverAndDetent,
            cppSolverTopologyIndex: 0,
            nominalLiftAngleDeg: 50.0,
            nominalVibrationsPerHour: 18000,
            recommendedPhillipsCompliance: 0.91,
            typicalImpulseMicroJoules: 1.48,
            tribologyAndIsochronismNotes: "First detached lever watch in history: balance swings totally free of the gear train outside the narrow central impulse arc."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 11,
            englishName: "Earnshaw Marine Spring Detent",
            horologistInventor: "Pierre Le Roy, John Arnold & Thomas Earnshaw",
            yearLabel: "1780",
            lineage: .detachedLeverAndDetent,
            cppSolverTopologyIndex: 2,
            nominalLiftAngleDeg: 38.0,
            nominalVibrationsPerHour: 14400,
            recommendedPhillipsCompliance: 0.98,
            typicalImpulseMicroJoules: 1.38,
            tribologyAndIsochronismNotes: "Gold passing spring trips a ruby locking stone once per full cycle for oil-free radial impulse and unmatched chronometric purity."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 12,
            englishName: "Breguet Echappement Naturel Twin-Wheel",
            horologistInventor: "Abraham-Louis Breguet",
            yearLabel: "1789",
            lineage: .radialDirectImpulse,
            cppSolverTopologyIndex: 1,
            nominalLiftAngleDeg: 36.0,
            nominalVibrationsPerHour: 18000,
            recommendedPhillipsCompliance: 0.96,
            typicalImpulseMicroJoules: 1.42,
            tribologyAndIsochronismNotes: "Two counter-rotating geared escape wheels deliver bidirectional tangential impulses without sliding lever friction or oil."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 13,
            englishName: "Breguet 1-Minute Gravity Tourbillon Cage",
            horologistInventor: "Abraham-Louis Breguet (Patent 9 Messidor IX)",
            yearLabel: "1801",
            lineage: .detachedLeverAndDetent,
            cppSolverTopologyIndex: 0,
            nominalLiftAngleDeg: 48.0,
            nominalVibrationsPerHour: 21600,
            recommendedPhillipsCompliance: 0.97,
            typicalImpulseMicroJoules: 1.52,
            tribologyAndIsochronismNotes: "Rotates the entire balance, overcoil, and escapement cage through 360 degrees every 60s to integrate vertical poise errors to zero!"
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 14,
            englishName: "Swiss Club-Tooth Detached Lever",
            horologistInventor: "Georges Auguste Leschot & Swiss Guilds",
            yearLabel: "1842",
            lineage: .detachedLeverAndDetent,
            cppSolverTopologyIndex: 0,
            nominalLiftAngleDeg: 52.0,
            nominalVibrationsPerHour: 28800,
            recommendedPhillipsCompliance: 0.94,
            typicalImpulseMicroJoules: 1.45,
            tribologyAndIsochronismNotes: "Splits impulse bevels across both ruby pallet stones and steel club teeth with 12-15 degree draw angle ensuring shockproof self-locking."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 15,
            englishName: "Wagner / Big Ben Double Three-Legged Gravity",
            horologistInventor: "Edmund Beckett Denison (Lord Grimthorpe)",
            yearLabel: "1854",
            lineage: .constantForceAndFlexure,
            cppSolverTopologyIndex: 5,
            nominalLiftAngleDeg: 25.0,
            nominalVibrationsPerHour: 1800,
            recommendedPhillipsCompliance: 0.98,
            typicalImpulseMicroJoules: 3.40,
            tribologyAndIsochronismNotes: "Lifts weighted gravity arms to constant height regardless of wind or snow loads on Westminster's 4.2-meter exterior hands."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 16,
            englishName: "Riefler Observatory Free-Spring Pendulum",
            horologistInventor: "Sigmund Riefler (Munich)",
            yearLabel: "1889",
            lineage: .constantForceAndFlexure,
            cppSolverTopologyIndex: 5,
            nominalLiftAngleDeg: 24.0,
            nominalVibrationsPerHour: 3600,
            recommendedPhillipsCompliance: 0.99,
            typicalImpulseMicroJoules: 1.25,
            tribologyAndIsochronismNotes: "Delivers micro-bend torsion exclusively through the top suspension leaf spring inside a partial-vacuum glass cylinder (< 0.01 s/day!)."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 17,
            englishName: "El Primero 5 Hz High-Beat Swiss Lever",
            horologistInventor: "Zenith Le Locle Manufacture",
            yearLabel: "1969",
            lineage: .detachedLeverAndDetent,
            cppSolverTopologyIndex: 0,
            nominalLiftAngleDeg: 51.0,
            nominalVibrationsPerHour: 36000,
            recommendedPhillipsCompliance: 0.95,
            typicalImpulseMicroJoules: 1.62,
            tribologyAndIsochronismNotes: "36,000 vph (10 ticks/sec) dry MoS2-treated silicon/steel escapement maximizing angular momentum against wrist-jerk perturbations."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 18,
            englishName: "George Daniels Co-Axial Radial Escapement",
            horologistInventor: "Dr. George Daniels (Isle of Man)",
            yearLabel: "1974",
            lineage: .radialDirectImpulse,
            cppSolverTopologyIndex: 1,
            nominalLiftAngleDeg: 38.0,
            nominalVibrationsPerHour: 25200,
            recommendedPhillipsCompliance: 0.97,
            typicalImpulseMicroJoules: 1.36,
            tribologyAndIsochronismNotes: "Combines lever shock safety with a coaxial double-tier wheel imparting dry radial impulse directly to the balance roller jewel."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 19,
            englishName: "Audemars Piguet Robin Direct-Impulse",
            horologistInventor: "Renaud & Papi / Le Brassus Lab",
            yearLabel: "2006",
            lineage: .radialDirectImpulse,
            cppSolverTopologyIndex: 2,
            nominalLiftAngleDeg: 40.0,
            nominalVibrationsPerHour: 43200,
            recommendedPhillipsCompliance: 0.98,
            typicalImpulseMicroJoules: 1.40,
            tribologyAndIsochronismNotes: "6 Hz (43,200 vph) hybrid of Robert Robin's 1791 chronometer escapement with twin anti-reversal safety guard fingers."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 20,
            englishName: "Constant-Force Buckling Silicon Blade",
            horologistInventor: "Nicolas Dehon / Girard-Perregaux",
            yearLabel: "2013",
            lineage: .constantForceAndFlexure,
            cppSolverTopologyIndex: 5,
            nominalLiftAngleDeg: 37.0,
            nominalVibrationsPerHour: 21600,
            recommendedPhillipsCompliance: 0.99,
            typicalImpulseMicroJoules: 1.32,
            tribologyAndIsochronismNotes: "DRIE-etched 14-micron monocrystalline silicon butterfly blade snaps across its bistable Euler buckling threshold with invariant energy!"
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 21,
            englishName: "Ulysse Dual Direct Silicon Escapement",
            horologistInventor: "Ludwig Oechslin (La Chaux-de-Fonds)",
            yearLabel: "2001",
            lineage: .radialDirectImpulse,
            cppSolverTopologyIndex: 1,
            nominalLiftAngleDeg: 34.0,
            nominalVibrationsPerHour: 28800,
            recommendedPhillipsCompliance: 0.97,
            typicalImpulseMicroJoules: 1.34,
            tribologyAndIsochronismNotes: "Pioneering low-inertia deep-reactive-ion-etched silicon twin escape wheels meshing directly across the balance axis."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 22,
            englishName: "Grand Seiko 9SA5 Dual-Impulse Escapement",
            horologistInventor: "Shizukuishi Studio",
            yearLabel: "2020",
            lineage: .radialDirectImpulse,
            cppSolverTopologyIndex: 1,
            nominalLiftAngleDeg: 40.0,
            nominalVibrationsPerHour: 36000,
            recommendedPhillipsCompliance: 0.98,
            typicalImpulseMicroJoules: 1.44,
            tribologyAndIsochronismNotes: "MEMS skeletonized star wheel delivers direct radial impulse clockwise and indirect lever impulse counter-clockwise at 36,000 vph."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 23,
            englishName: "F.P. Journe 1-Second Remontoire d'Egalite",
            horologistInventor: "Francois-Paul Journe (Geneva)",
            yearLabel: "1999",
            lineage: .constantForceAndFlexure,
            cppSolverTopologyIndex: 5,
            nominalLiftAngleDeg: 48.0,
            nominalVibrationsPerHour: 21600,
            recommendedPhillipsCompliance: 0.97,
            typicalImpulseMicroJoules: 1.40,
            tribologyAndIsochronismNotes: "Linear titanium blade spring re-armed once every deadbeat second so balance amplitude stays locked from Hour 0 to Hour 42."
        ),
        HorologicalEscapementAtlasEntry(
            catalogNumber: 24,
            englishName: "Monolithic Silicon Flexure Pivot Oscillator",
            horologistInventor: "EPFL Instant-Lab / Zenith Defy Lab",
            yearLabel: "2017",
            lineage: .constantForceAndFlexure,
            cppSolverTopologyIndex: 5,
            nominalLiftAngleDeg: 24.0,
            nominalVibrationsPerHour: 108000,
            recommendedPhillipsCompliance: 1.00,
            typicalImpulseMicroJoules: 0.85,
            tribologyAndIsochronismNotes: "15 Hz (108,000 vph) single-piece SiO2-coated compliant mechanism replacing 30 parts with zero pivots, zero wear, and ±6 deg micro-arc."
        )
    ]

    // MARK: - 2. C++17 极限环相图、宝玑游丝与 ISO 3159 COSC 认证桥接求解

    /// 调用底层 C++17 `PolyEvaluateEscapementMetrologyC` 与 `PolyGeneratePhillipsHairspringSpiralC` 为选定擒纵与实时调校参数生成全套天文台计量与几何快照
    public static func evaluateMetrologyAndHairspring(
        entry: HorologicalEscapementAtlasEntry,
        overridePhillipsCompliance: Double? = nil,
        overrideLiftAngleDeg: Double? = nil,
        overrideImpulseMicroJoules: Double? = nil,
        instantaneousBalanceDeflectionDeg: Double = 210.0
    ) -> EscapementMetrologyAndSpiralSnapshot {
        let compliance = overridePhillipsCompliance ?? entry.recommendedPhillipsCompliance
        let liftDeg = overrideLiftAngleDeg ?? entry.nominalLiftAngleDeg
        let impUj = overrideImpulseMicroJoules ?? entry.typicalImpulseMicroJoules

        var cSum = PolyEscapementMetrologySummaryC()
        PolyEvaluateEscapementMetrologyC(
            entry.cppSolverTopologyIndex,
            compliance,
            liftDeg,
            impUj,
            &cSum
        )

        var spiralX = Array(repeating: 0.0, count: 128)
        var spiralY = Array(repeating: 0.0, count: 128)
        spiralX.withUnsafeMutableBufferPointer { xPtr in
            spiralY.withUnsafeMutableBufferPointer { yPtr in
                PolyGeneratePhillipsHairspringSpiralC(
                    13.75,
                    compliance,
                    instantaneousBalanceDeflectionDeg,
                    xPtr.baseAddress,
                    yPtr.baseAddress
                )
            }
        }

        let thetaArr: [Double] = withUnsafeBytes(of: cSum.phaseThetaRad) { raw in
            Array(raw.bindMemory(to: Double.self))
        }
        let omegaArr: [Double] = withUnsafeBytes(of: cSum.phaseOmegaRadPerSec) { raw in
            Array(raw.bindMemory(to: Double.self))
        }

        return EscapementMetrologyAndSpiralSnapshot(
            escapementID: entry.id,
            nominalFrequencyHz: cSum.nominalFrequencyHz,
            steadyAmplitudeDeg: cSum.steadyAmplitudeDeg,
            airyRateSecPerDay: cSum.airyEscapementRateSecPerDay,
            terminalCurveRateSecPerDay: cSum.terminalCurveRateSecPerDay,
            poiseGravityRateSecPerDay: cSum.poiseGravityRateSecPerDay,
            combinedDailyRateSecPerDay: cSum.combinedDailyRateSecPerDay,
            beatErrorMilliseconds: cSum.beatErrorMilliseconds,
            mechanicalEfficiency: cSum.mechanicalEfficiency,
            coscMeanDailyRateM: cSum.coscMeanDailyRateM,
            coscMeanVariationV: cSum.coscMeanVariationV,
            coscThermalCoeffC: cSum.coscThermalCoeffC,
            passesIso3159Chronometer: cSum.passesIso3159Chronometer,
            phaseThetaRad64: thetaArr,
            phaseOmegaRadPerSec64: omegaArr,
            hairspringSpiralX128: spiralX,
            hairspringSpiralY128: spiralY
        )
    }

    // MARK: - 3. 压电声学校表仪 (Witschi Chronoscope Acoustic Timegrapher) 波形与摆幅反演器

    /// 根据擒纵升角、稳态摆幅、标称振次（vph）、日差与拍频误差，模拟压电麦克风采集的三脉冲（Unlock -> Impulse -> Drop）包络及双轨校表纸带轨迹，并用反三角运动学公式验证声学摆幅反演
    public static func synthesizeAcousticTimegrapherTrace(
        entry: HorologicalEscapementAtlasEntry,
        metrology: EscapementMetrologyAndSpiralSnapshot
    ) -> AcousticTimegrapherDiagnostic {
        let vph = Double(max(1800, entry.nominalVibrationsPerHour))
        let tickPeriodSec = 3600.0 / vph
        let tickPeriodMs = tickPeriodSec * 1000.0

        let omega0 = Double.pi / tickPeriodSec // f0 = vph / 7200 -> 2*pi*f0 = pi * vph / 3600 = pi / tickPeriodSec
        let ampDeg = min(max(metrology.steadyAmplitudeDeg, 90.0), 330.0)
        let liftDeg = min(max(entry.nominalLiftAngleDeg, 8.0), min(ampDeg * 1.6, 72.0))

        // 简谐运动跨越中心升角 [-lift/2, +lift/2] 的精确声学渡越时间：
        // theta(t) = theta0 * sin(omega0 * t) => t_half = (1 / omega0) * arcsin( (lift / 2) / theta0 )
        // => delta_t_lift = (2 / omega0) * arcsin( min(0.98, lift / (2 * theta0)) )
        let ratioArg = min(max(liftDeg / (2.0 * ampDeg), 0.02), 0.98)
        let transitSec = (2.0 / omega0) * Foundation.asin(ratioArg)
        let transitMs = transitSec * 1000.0

        // 由实测渡越时间反向解算声学校表仪屏幕显示的估算摆幅：theta0_inferred = lift / (2 * sin(omega0 * transit / 2))
        let sinBack = max(0.02, Foundation.sin(0.5 * omega0 * transitSec))
        let inferredAmpDeg = liftDeg / (2.0 * sinBack)

        // 构建 12.0 ms 微时域窗口内的 96 点三峰压电加速度计声学包络：
        // Peak 1 (t = 1.5 ms): 圆盘宝石撞击擒纵叉口（Unlocking Shock）
        // Peak 2 (t = 1.5 + 0.42 * transit): 擒纵轮齿滑过叉瓦冲面主能量峰（Impulse Sliding Peak）
        // Peak 3 (t = 1.5 + transit): 下一擒纵齿跨越落差撞击另一侧锁面（Drop Locking Ring）
        let windowMs = max(12.0, transitMs * 1.6)
        let tUnlock = 1.4
        let tImpulse = tUnlock + 0.44 * transitMs
        let tDrop = tUnlock + transitMs

        var envelope96: [Double] = []
        envelope96.reserveCapacity(96)
        for i in 0..<96 {
            let t = (Double(i) / 95.0) * windowMs
            func pulse(center: Double, width: Double, height: Double) -> Double {
                let d = (t - center) / max(0.08, width)
                return d >= -0.8 ? (height * Foundation.exp(-d * d) * (1.0 + 0.18 * Foundation.cos(9.0 * d))) : 0.0
            }
            let val = pulse(center: tUnlock, width: 0.24, height: 0.54)
                + pulse(center: tImpulse, width: 0.42, height: 0.98)
                + pulse(center: tDrop, width: 0.28, height: 0.76)
            envelope96.append(min(max(val, 0.0), 1.0))
        }

        // 构建 32 个连续滴答点的校表仪热敏纸带横向偏移轨迹（单位 ms）：
        // 累积斜率每拍漂移 = (dailyRate / 86400) * tickPeriodMs；奇偶拍之间叠加 ±0.5 * beatErrorMs 双线分裂！
        let driftPerTickMs = (metrology.combinedDailyRateSecPerDay / 86400.0) * tickPeriodMs
        let halfBeatErr = 0.5 * metrology.beatErrorMilliseconds
        let tape32: [Double] = (0..<32).map { idx in
            let linearDrift = Double(idx) * driftPerTickMs * 40.0 // 40x 视觉纸带时间放大倍率便于直观读斜率
            let paritySplit = ((idx % 2) == 0) ? -halfBeatErr : halfBeatErr
            return linearDrift + paritySplit
        }

        return AcousticTimegrapherDiagnostic(
            nominalTickIntervalMs: tickPeriodMs,
            beatErrorMilliseconds: metrology.beatErrorMilliseconds,
            liftTransitDurationMs: transitMs,
            acousticallyInferredAmplitudeDeg: inferredAmpDeg,
            dailyRateSecPerDay: metrology.combinedDailyRateSecPerDay,
            triplePeakAcousticEnvelope96: envelope96,
            paperTapeDualTraceOffsetsMs32: tape32
        )
    }
}
