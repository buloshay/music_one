import Foundation

/// 【职责说明】：标识传声器一阶压力梯度指向性图案（全指向、宽心形、标准心形、超心形、强指向与双指向 8 字形），给出梯度权重系数 alpha。
/// 【设计模式】：传声器指向性数学策略枚举（Microphone Polar Pattern Strategy）。
/// 【设计原则】：遵循开闭原则（OCP）与一阶声压-压差线性组合物理公式 `R(theta) = (1 - alpha) + alpha * cos(theta)`。
public enum MicrophonePolarPatternKind: String, CaseIterable, Identifiable, Sendable {
    /// 全指向（alpha = 0.00，纯声压换能器，无近讲效应）
    case omnidirectional = "Omnidirectional"
    /// 宽心形/亚心形（alpha = 0.30，温和压差与自然厅堂融合）
    case subcardioid = "Subcardioid (Wide)"
    /// 标准心形（alpha = 0.50，180° 处理论绝对零点）
    case cardioid = "Cardioid"
    /// 超心形（alpha = 0.63，126° 零点，最大随机入射效率）
    case supercardioid = "Supercardioid"
    /// 强超心形（alpha = 0.75，110° 零点，最大直达声距离因子 DSF = 2.0）
    case hypercardioid = "Hypercardioid"
    /// 双指向 8 字形（alpha = 1.00，纯压差铝带/双振膜，90° 绝对零点，最强近讲效应）
    case figureEightBidirectional = "Figure-8 Bidirectional"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 一阶指向性方程 `R(theta) = (1 - alpha) + alpha * cos(theta)` 中的压差梯度权重 alpha
    public var gradientWeightAlpha: Double {
        switch self {
        case .omnidirectional: return 0.0
        case .subcardioid: return 0.30
        case .cardioid: return 0.50
        case .supercardioid: return 0.63
        case .hypercardioid: return 0.75
        case .figureEightBidirectional: return 1.00
        }
    }

    /// 理论最大衰减零点方位角（度；全指向为 0 表示无零点）
    public var nullRejectionAngleDeg: Double {
        switch self {
        case .omnidirectional: return 0.0
        case .subcardioid: return 180.0
        case .cardioid: return 180.0
        case .supercardioid: return 126.0
        case .hypercardioid: return 110.0
        case .figureEightBidirectional: return 90.0
        }
    }
}

/// 【职责说明】：标识经典立体声传声器拾音制式（XY 同轴心形、ORTF 法国广播、NOS 荷兰广播、Blumlein 8 字同轴、Decca Tree 管弦乐三点与 AB 间距全指向）。
/// 【设计模式】：立体声拾音阵列枚举（Stereo Microphone Array Topology）。
/// 【设计原则】：保持纯不可变值语义，定义精准胶囊间距与夹角基准。
public enum StereoMicrophoneArrayKind: String, CaseIterable, Identifiable, Sendable {
    /// XY 90° 同轴心形（纯声级差 ILD，单声道 100% 相位兼容）
    case xyCoincident90 = "XY Coincident 90 deg"
    /// ORTF 17 cm / 110°（最贴近人耳间距与自然空间感）
    case ortf17cm110Deg = "ORTF (17 cm / 110 deg)"
    /// NOS 30 cm / 90°（荷兰广播经典宽广厅堂拾音）
    case nos30cm90Deg = "NOS (30 cm / 90 deg)"
    /// DIN 20 cm / 90°（德国工业标准近中距离室内乐）
    case din20cm90Deg = "DIN (20 cm / 90 deg)"
    /// Blumlein 90° 同轴双 8 字（Alan Blumlein 1931 黄金立体声深度）
    case blumleinFigureEight90 = "Blumlein Figure-8 90 deg"
    /// A-B 50 cm 间距全指向（纯时间差 ITD，零近讲低频浑厚）
    case abSpacedOmni50cm = "A-B Spaced Omni (50 cm)"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 胶囊物理间距（cm）
    public var capsuleSpacingCm: Double {
        switch self {
        case .xyCoincident90, .blumleinFigureEight90: return 0.0
        case .ortf17cm110Deg: return 17.0
        case .nos30cm90Deg: return 30.0
        case .din20cm90Deg: return 20.0
        case .abSpacedOmni50cm: return 50.0
        }
    }

    /// 胶囊对称外展夹角（度）
    public var splayedAngleDeg: Double {
        switch self {
        case .xyCoincident90, .nos30cm90Deg, .din20cm90Deg, .blumleinFigureEight90: return 90.0
        case .ortf17cm110Deg: return 110.0
        case .abSpacedOmni50cm: return 0.0
        }
    }

    /// 对应默认指向性图案
    public var capsulePolarPattern: MicrophonePolarPatternKind {
        switch self {
        case .blumleinFigureEight90: return .figureEightBidirectional
        case .abSpacedOmni50cm: return .omnidirectional
        default: return .cardioid
        }
    }
}

/// 【职责说明】：描述单支历史传奇录音棚传声器的完整电声参数档案（换能原理、振膜直径、默认指向性、本底噪声、最大声压级与高频临场峰）。
/// 【设计模式】：不可变历史传声器计量档案（Immutable Studio Microphone Entry）。
/// 【设计原则】：遵循值类型不可变性原则与纯英文工程术语规范。
public struct HistoricalStudioMicrophoneEntry: Identifiable, Sendable {
    /// 档案唯一编号（MIC-01 .. MIC-20）
    public let id: String
    /// 传声器型号英文全名
    public let modelTitle: String
    /// 制造厂商与问世年份
    public let makerAndYear: String
    /// 换能器声学类型（Tube Condenser / FET Condenser / Ribbon / Moving-Coil Dynamic）
    public let transducerType: String
    /// 默认出厂指向性
    public let defaultPolarPattern: MicrophonePolarPatternKind
    /// 振膜或铝带等效直径/长度（mm）
    public let diaphragmSizeMm: Double
    /// 自噪声本底声压级（dBA SPL）
    public let selfNoiseDba: Double
    /// 0.5% THD 最大承受声压级（dB SPL）
    public let maxSplDb: Double
    /// 特征高频临场共振峰中心频率（Hz）与增益（dB）
    public let presencePeakHz: Double
    /// 高频临场峰幅度（dB，复古铝带可为负值滚降）
    public let presencePeakDb: Double
    /// 纯英文录音史与声学签名注解
    public let studioHeritageNote: String

    /// 构造单支传奇录音棚传声器档案
    public init(
        id: String,
        modelTitle: String,
        makerAndYear: String,
        transducerType: String,
        defaultPolarPattern: MicrophonePolarPatternKind,
        diaphragmSizeMm: Double,
        selfNoiseDba: Double,
        maxSplDb: Double,
        presencePeakHz: Double,
        presencePeakDb: Double,
        studioHeritageNote: String
    ) {
        self.id = id
        self.modelTitle = modelTitle
        self.makerAndYear = makerAndYear
        self.transducerType = transducerType
        self.defaultPolarPattern = defaultPolarPattern
        self.diaphragmSizeMm = diaphragmSizeMm
        self.selfNoiseDba = selfNoiseDba
        self.maxSplDb = maxSplDb
        self.presencePeakHz = presencePeakHz
        self.presencePeakDb = presencePeakDb
        self.studioHeritageNote = studioHeritageNote
    }
}

/// 【职责说明】：汇总传声器 36 方位角极坐标响应、指向性指数（DI）、距离因子（DSF）、球面波近讲效应低频提升谱与立体声拾音阵列定位分析。
/// 【设计模式】：传声器声学求解只读快照（Microphone Polar & Proximity Report）。
/// 【设计原则】：保持纯值语义，供天文台极坐标图绘制与单元测试验证。
public struct MicrophonePolarAndProximityReport: Sendable {
    /// 对应的传声器档案编号
    public let microphoneID: String
    /// 当前求解使用的指向性图案
    public let polarPattern: MicrophonePolarPatternKind
    /// 声源距振膜物理距离（米）
    public let sourceDistanceMeters: Double
    /// 36 方位角（每 10°）归一化极坐标幅度响应 `|R(theta)|`
    public let polarResponse36: [Double]
    /// 理论随机入射效率（REE，全指向=1.0，心形=0.333，超心形=0.268）
    public let randomEnergyEfficiency: Double
    /// 指向性指数 DI（dB = -10*log10(REE)）
    public let directivityIndexDb: Double
    /// 等效直达声距离因子 DSF（= 1 / sqrt(REE)）
    public let distanceFactorDsf: Double
    /// 100 Hz 处球面波近讲效应低频提升量（dB）
    public let proximityBoostAt100HzDb: Double
    /// 16 频点（40 Hz .. 16 kHz）综合近讲效应与临场峰频响包络（dB）
    public let combinedFrequencyResponseDb16: [Double]

    /// 构造传声器指向性与近讲效应求解报告
    public init(
        microphoneID: String,
        polarPattern: MicrophonePolarPatternKind,
        sourceDistanceMeters: Double,
        polarResponse36: [Double],
        randomEnergyEfficiency: Double,
        directivityIndexDb: Double,
        distanceFactorDsf: Double,
        proximityBoostAt100HzDb: Double,
        combinedFrequencyResponseDb16: [Double]
    ) {
        self.microphoneID = microphoneID
        self.polarPattern = polarPattern
        self.sourceDistanceMeters = sourceDistanceMeters
        self.polarResponse36 = polarResponse36
        self.randomEnergyEfficiency = randomEnergyEfficiency
        self.directivityIndexDb = directivityIndexDb
        self.distanceFactorDsf = distanceFactorDsf
        self.proximityBoostAt100HzDb = proximityBoostAt100HzDb
        self.combinedFrequencyResponseDb16 = combinedFrequencyResponseDb16
    }
}

/// 【职责说明】：描述立体声拾音阵列在给定声源偏角下的双声道时间差（ITD）、声级差（ILD）与立体声记录角（SRA）。
/// 【设计模式】：立体声阵列定位快照（Stereo Array Localization Report）。
/// 【设计原则】：保持纯数学无状态表示，严格依据球面声波几何与 Williams 心理声学权衡曲线计算。
public struct StereoArrayLocalizationReport: Sendable {
    /// 所选立体声阵列制式
    public let arrayKind: StereoMicrophoneArrayKind
    /// 声源方位角（度，-60° .. +60°）
    public let sourceAzimuthDeg: Double
    /// 左右声道到达时间差 ITD（毫秒）
    public let interchannelTimeDiffMs: Double
    /// 左右声道电平差 ILD（dB）
    public let interchannelLevelDiffDb: Double
    /// 估计感知声像偏置百分比（-100% 极左 .. +100% 极右）
    public let perceivedStereoImagePercent: Double
    /// 单声道折叠相干性评估（0..1，同轴 XY/Blumlein 恒等于 1.0）
    public let monoFolddownCoherence: Double

    /// 构造立体声阵列定位报告
    public init(
        arrayKind: StereoMicrophoneArrayKind,
        sourceAzimuthDeg: Double,
        interchannelTimeDiffMs: Double,
        interchannelLevelDiffDb: Double,
        perceivedStereoImagePercent: Double,
        monoFolddownCoherence: Double
    ) {
        self.arrayKind = arrayKind
        self.sourceAzimuthDeg = sourceAzimuthDeg
        self.interchannelTimeDiffMs = interchannelTimeDiffMs
        self.interchannelLevelDiffDb = interchannelLevelDiffDb
        self.perceivedStereoImagePercent = perceivedStereoImagePercent
        self.monoFolddownCoherence = monoFolddownCoherence
    }
}

/// 【职责说明】：收录 20 支录音棚传奇传声器完整电声档案，提供一阶指向性极坐标、随机入射效率（DI/DSF）、球面波近讲低频提升与经典立体声阵列（XY/ORTF/NOS/Blumlein/AB）定位求解器。
/// 【设计模式】：传声器声学与立体声拾音求解门面（Microphone & Stereo Array Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性数值求解规范。
public enum MicrophonePolarPatternsAndProximityEffectEngine {
    /// 20 支历史传奇录音棚传声器完整档案（MIC-01 .. MIC-20）
    public static let all20LegendMicrophones: [HistoricalStudioMicrophoneEntry] = [
        HistoricalStudioMicrophoneEntry(
            id: "MIC-01", modelTitle: "Neumann U47 (VF14M Tube)", makerAndYear: "Georg Neumann, Berlin 1949",
            transducerType: "Tube Condenser", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 34.0, selfNoiseDba: 10.0, maxSplDb: 130.0, presencePeakHz: 7500.0, presencePeakDb: 3.5,
            studioHeritageNote: "M7 PVC capsule and VF14 steel pentode defining golden-age vocal authority and midrange density."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-02", modelTitle: "Neumann U67 (EF86 Tube)", makerAndYear: "Georg Neumann, Berlin 1960",
            transducerType: "Tube Condenser", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 34.0, selfNoiseDba: 17.0, maxSplDb: 124.0, presencePeakHz: 9500.0, presencePeakDb: 2.0,
            studioHeritageNote: "K67 dual-backplate capsule with de-emphasis network taming close-mic sibilance effortlessly."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-03", modelTitle: "Neumann U87 Vintage (FET)", makerAndYear: "Georg Neumann, Berlin 1967",
            transducerType: "FET Condenser", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 34.0, selfNoiseDba: 12.0, maxSplDb: 127.0, presencePeakHz: 8200.0, presencePeakDb: 2.4,
            studioHeritageNote: "Ubiquitous broadcast and orchestral spot benchmark combining solid-state reliability with K87 warmth."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-04", modelTitle: "Neumann M49 (AC701k Variable)", makerAndYear: "Georg Neumann, Berlin 1951",
            transducerType: "Tube Condenser", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 34.0, selfNoiseDba: 13.0, maxSplDb: 125.0, presencePeakHz: 7000.0, presencePeakDb: 2.2,
            studioHeritageNote: "First remotely variable-pattern studio condenser prized for lush symphony strings and jazz vocals."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-05", modelTitle: "Neumann KM84 Small-Diaphragm", makerAndYear: "Georg Neumann, Berlin 1966",
            transducerType: "FET Condenser", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 16.0, selfNoiseDba: 17.0, maxSplDb: 130.0, presencePeakHz: 11000.0, presencePeakDb: 1.0,
            studioHeritageNote: "Linear off-axis response and transformer-coupled warmth make it the acoustic guitar and hi-hat standard."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-06", modelTitle: "AKG C12 (CK12 Brass Edge)", makerAndYear: "AKG Acoustics, Vienna 1953",
            transducerType: "Tube Condenser", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 32.0, selfNoiseDba: 15.0, maxSplDb: 128.0, presencePeakHz: 11500.0, presencePeakDb: 4.0,
            studioHeritageNote: "Hand-machined brass CK12 capsule yielding airy top-end silkiness and nine remote polar patterns."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-07", modelTitle: "AKG C414 EB (Brass CK12)", makerAndYear: "AKG Acoustics, Vienna 1976",
            transducerType: "FET Condenser", defaultPolarPattern: .hypercardioid,
            diaphragmSizeMm: 32.0, selfNoiseDba: 14.0, maxSplDb: 140.0, presencePeakHz: 10500.0, presencePeakDb: 2.5,
            studioHeritageNote: "Four-pattern solid-state workhorse revered on grand piano hammers and drum overheads."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-08", modelTitle: "Telefunken ELA M 251E", makerAndYear: "AKG / Telefunken, Vienna 1959",
            transducerType: "Tube Condenser", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 32.0, selfNoiseDba: 14.0, maxSplDb: 130.0, presencePeakHz: 11200.0, presencePeakDb: 3.8,
            studioHeritageNote: "Open headbasket geometry minimizing internal reflections for crystalline vocal presence."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-09", modelTitle: "Sony C-800G Pacemaker", makerAndYear: "Sony Pro Audio, Tokyo 1992",
            transducerType: "Tube Condenser", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 34.0, selfNoiseDba: 18.0, maxSplDb: 131.0, presencePeakHz: 10000.0, presencePeakDb: 4.2,
            studioHeritageNote: "Peltier thermo-electric heat sink cools 6AU6 tube for ultra-low thermal noise and modern sheen."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-10", modelTitle: "RCA 44-BX Velocity Ribbon", makerAndYear: "RCA / Harry Olson, Camden 1938",
            transducerType: "Passive Ribbon", defaultPolarPattern: .figureEightBidirectional,
            diaphragmSizeMm: 50.0, selfNoiseDba: 16.0, maxSplDb: 145.0, presencePeakHz: 9000.0, presencePeakDb: -4.5,
            studioHeritageNote: "Corrugated 1.8-micron aluminum ribbon delivering velvety big-band brass smoothing and deep proximity."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-11", modelTitle: "RCA 77-DX Polydirectional Ribbon", makerAndYear: "RCA, Camden 1954",
            transducerType: "Passive Ribbon", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 45.0, selfNoiseDba: 18.0, maxSplDb: 140.0, presencePeakHz: 8500.0, presencePeakDb: -3.2,
            studioHeritageNote: "Mechanical acoustic labyrinth shutter continuously varies polar pattern from omni to figure-8."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-12", modelTitle: "Coles 4038 BBC Studio Ribbon", makerAndYear: "BBC / STC, London 1954",
            transducerType: "Passive Ribbon", defaultPolarPattern: .figureEightBidirectional,
            diaphragmSizeMm: 42.0, selfNoiseDba: 15.0, maxSplDb: 135.0, presencePeakHz: 10000.0, presencePeakDb: -3.8,
            studioHeritageNote: "Ultra-thin 0.6-micron ribbon famed for silky cymbal transient taming and Abbey Road drum rooms."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-13", modelTitle: "Royer R-121 Offset Ribbon", makerAndYear: "David Royer, Burbank 1998",
            transducerType: "Passive Ribbon", defaultPolarPattern: .figureEightBidirectional,
            diaphragmSizeMm: 44.0, selfNoiseDba: 14.0, maxSplDb: 135.0, presencePeakHz: 9200.0, presencePeakDb: -2.6,
            studioHeritageNote: "Offset neodymium ribbon element handles high-SPL guitar cabinets with slightly brighter rear lobe."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-14", modelTitle: "Shure SM57 Instrument Dynamic", makerAndYear: "Shure Brothers, Evanston 1965",
            transducerType: "Moving-Coil Dynamic", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 25.0, selfNoiseDba: 22.0, maxSplDb: 150.0, presencePeakHz: 5500.0, presencePeakDb: 5.0,
            studioHeritageNote: "Unidyne III pneumatic shock mount and assertive 5.5 kHz presence peak built for snare drums."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-15", modelTitle: "Shure SM7B Broadcast Dynamic", makerAndYear: "Shure, Niles 2001",
            transducerType: "Moving-Coil Dynamic", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 28.0, selfNoiseDba: 21.0, maxSplDb: 148.0, presencePeakHz: 4800.0, presencePeakDb: 2.2,
            studioHeritageNote: "Extended windscreen setback moderates extreme proximity while shielding against hum."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-16", modelTitle: "Electro-Voice RE20 Variable-D", makerAndYear: "Electro-Voice, Buchanan 1968",
            transducerType: "Moving-Coil Dynamic", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 30.0, selfNoiseDba: 20.0, maxSplDb: 150.0, presencePeakHz: 6000.0, presencePeakDb: 1.5,
            studioHeritageNote: "Slotted Variable-D acoustic interference ports virtually eliminate proximity bass buildup."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-17", modelTitle: "Sennheiser MD421-II Large Dynamic", makerAndYear: "Sennheiser, Wedemark 1960",
            transducerType: "Moving-Coil Dynamic", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 27.0, selfNoiseDba: 19.0, maxSplDb: 152.0, presencePeakHz: 5200.0, presencePeakDb: 4.0,
            studioHeritageNote: "Five-position bass roll-off ring and punchy tom-tom transient articulation."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-18", modelTitle: "Sennheiser MD441-U Supercardioid", makerAndYear: "Sennheiser, Wedemark 1971",
            transducerType: "Moving-Coil Dynamic", defaultPolarPattern: .supercardioid,
            diaphragmSizeMm: 26.0, selfNoiseDba: 18.0, maxSplDb: 146.0, presencePeakHz: 8000.0, presencePeakDb: 3.0,
            studioHeritageNote: "Condenser-like transient speed with spring-mounted capsule and tight supercardioid isolation."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-19", modelTitle: "Schoeps CMC6 / MK4 Colette", makerAndYear: "Schoeps, Karlsruhe 1973",
            transducerType: "FET Condenser", defaultPolarPattern: .cardioid,
            diaphragmSizeMm: 16.0, selfNoiseDba: 15.0, maxSplDb: 132.0, presencePeakHz: 12000.0, presencePeakDb: 0.6,
            studioHeritageNote: "Gold-standard classical ORTF capsule prized for textbook phase linearity and uncolored off-axis."
        ),
        HistoricalStudioMicrophoneEntry(
            id: "MIC-20", modelTitle: "DPA 4006A Measurement Omni", makerAndYear: "Bruel & Kjaer / DPA, Denmark 1982",
            transducerType: "FET Condenser", defaultPolarPattern: .omnidirectional,
            diaphragmSizeMm: 16.0, selfNoiseDba: 15.0, maxSplDb: 143.0, presencePeakHz: 14000.0, presencePeakDb: 0.4,
            studioHeritageNote: "True pressure-transducer reference omni with flat 10 Hz sub-bass extension and zero proximity."
        )
    ]

    /// 求解指定传声器的 36 方位角极坐标图、指向性指数（DI/DSF）及给定距离下的球面波近讲效应低频提升谱
    public static func analyzeMicrophonePolarAndProximity(
        entry: HistoricalStudioMicrophoneEntry,
        overridePolarPattern: MicrophonePolarPatternKind? = nil,
        sourceDistanceMeters: Double = 0.25
    ) -> MicrophonePolarAndProximityReport {
        let pattern = overridePolarPattern ?? entry.defaultPolarPattern
        let alpha = pattern.gradientWeightAlpha
        let distM = min(4.0, max(0.03, sourceDistanceMeters))

        // 1. 生成 36 个方位角（0°, 10°, ..., 350°）的一阶指向性幅度响应
        var polar36: [Double] = []
        polar36.reserveCapacity(36)
        for idx in 0..<36 {
            let thetaRad = Double(idx * 10) * (Double.pi / 180.0)
            let r = abs((1.0 - alpha) + alpha * cos(thetaRad))
            polar36.append(r)
        }

        // 2. 随机入射效率 REE = (1 - alpha)^2 + (1/3) * alpha^2（三维球面积分解析解）
        let ree = (1.0 - alpha) * (1.0 - alpha) + (alpha * alpha) / 3.0
        let diDb = -10.0 * log10(max(1e-6, ree))
        let dsf = 1.0 / sqrt(max(1e-6, ree))

        // 3. 球面波近讲效应：压差分量幅度随 1/(k*r) 增长，其中 k = 2*pi*f / c
        let cAir = 343.2
        // Variable-D 传声器（MIC-16）抑制约 82% 近讲效应
        let effectiveAlpha = (entry.id == "MIC-16") ? (alpha * 0.18) : alpha

        func proximityGainDb(freqHz: Double) -> Double {
            guard effectiveAlpha > 1e-4 else { return 0.0 }
            let kr = (2.0 * Double.pi * freqHz * distM) / cAir
            let gradientBoost = sqrt(1.0 + 1.0 / max(1e-4, kr * kr))
            let netLinear = (1.0 - effectiveAlpha) + effectiveAlpha * gradientBoost
            return min(18.0, 20.0 * log10(max(1e-4, netLinear)))
        }

        let boost100Hz = proximityGainDb(freqHz: 100.0)

        // 4. 合成 16 频点（40 Hz .. 16 kHz）综合频响（近讲低频提升 + 振膜临场共振峰）
        var curve16: [Double] = []
        curve16.reserveCapacity(16)
        for i in 0..<16 {
            let frac = Double(i) / 15.0
            let freq = 40.0 * pow(16000.0 / 40.0, frac)
            let proxDb = proximityGainDb(freqHz: freq)
            let logDist = log2(freq / max(1000.0, entry.presencePeakHz))
            let peakDb = entry.presencePeakDb * exp(-3.2 * logDist * logDist)
            curve16.append(proxDb + peakDb)
        }

        return MicrophonePolarAndProximityReport(
            microphoneID: entry.id,
            polarPattern: pattern,
            sourceDistanceMeters: distM,
            polarResponse36: polar36,
            randomEnergyEfficiency: ree,
            directivityIndexDb: diDb,
            distanceFactorDsf: dsf,
            proximityBoostAt100HzDb: boost100Hz,
            combinedFrequencyResponseDb16: curve16
        )
    }

    /// 求解指定经典立体声传声器阵列（XY / ORTF / NOS / DIN / Blumlein / A-B）在声源方位角下的 ITD、ILD 与立体声像偏置
    public static func evaluateStereoMicrophoneArray(
        arrayKind: StereoMicrophoneArrayKind,
        sourceAzimuthDeg: Double = 25.0
    ) -> StereoArrayLocalizationReport {
        let azClamped = min(65.0, max(-65.0, sourceAzimuthDeg))
        let azRad = azClamped * (Double.pi / 180.0)

        // 到达时间差 ITD = (d * sin(az)) / c（毫秒）
        let spacingMeters = arrayKind.capsuleSpacingCm * 0.01
        let itdMs = (spacingMeters * sin(azRad) / 343.2) * 1000.0

        // 左右胶囊相对偏角与一阶指向性声级差 ILD（dB）
        let halfSplayRad = (arrayKind.splayedAngleDeg * 0.5) * (Double.pi / 180.0)
        let alpha = arrayKind.capsulePolarPattern.gradientWeightAlpha
        let gainL = max(0.02, abs((1.0 - alpha) + alpha * cos(azRad + halfSplayRad)))
        let gainR = max(0.02, abs((1.0 - alpha) + alpha * cos(azRad - halfSplayRad)))
        let ildDb = 20.0 * log10(gainR / gainL)

        // Williams 心理声学综合定位近似：约 15 dB ILD 或 1.1 ms ITD 对应 100% 极边定位
        let imagePct = min(100.0, max(-100.0, (ildDb / 15.0 + itdMs / 1.1) * 100.0))
        // 同轴阵列单声道折叠相干度为 1.0，间距越大高频梳状滤波越明显
        let coherence = max(0.55, 1.0 - spacingMeters * 0.65)

        return StereoArrayLocalizationReport(
            arrayKind: arrayKind,
            sourceAzimuthDeg: azClamped,
            interchannelTimeDiffMs: itdMs,
            interchannelLevelDiffDb: ildDb,
            perceivedStereoImagePercent: imagePct,
            monoFolddownCoherence: coherence
        )
    }
}
