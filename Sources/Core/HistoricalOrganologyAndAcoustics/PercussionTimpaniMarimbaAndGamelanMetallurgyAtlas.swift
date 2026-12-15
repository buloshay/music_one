import Foundation

/// 【职责说明】定义世界定音打击乐器与体鸣乐器的振动体几何与材质分类。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分自由悬支音条、张力膜釜腔、铸造青铜键片与钢板调音薄壳。
public enum PitchedPercussionResonatorClass: String, CaseIterable, Sendable, Codable {
    /// 自由-自由拱形切削木条或铝条（Marimba / Xylophone / Vibraphone）。
    case freeFreeUndercutBar
    /// 铜釜空气耦合张力鼓膜（Orchestral Pedal Timpani）。
    case kettleCoupledMembrane
    /// 东南亚高锡铸造青铜厚键与凸脐锣（Javanese / Balinese Gamelan Bronze）。
    case castGamelanBronzePlate
    /// 自由悬臂钢片或钢叉（Celesta / Mbira / Music Box）。
    case cantileveredSteelLamella
    /// 锤锻凹面钢壳非线性多区膜壳（Trinidadian Steelpan）。
    case hammeredSteelpanShell

    /// 英文可读体鸣分类名称。
    public var displayName: String {
        switch self {
        case .freeFreeUndercutBar:
            return "Free-Free Undercut Tonebar"
        case .kettleCoupledMembrane:
            return "Kettle-Coupled Tension Membrane"
        case .castGamelanBronzePlate:
            return "Cast High-Tin Gamelan Bronze"
        case .cantileveredSteelLamella:
            return "Cantilevered Steel Lamella"
        case .hammeredSteelpanShell:
            return "Hammered Steelpan Shell"
        }
    }
}

/// 【职责说明】封装世界经典定音打击乐器的声学结构、泛音比例与共鸣器配置档案。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】器乐计量保真原则：精确记录音条/鼓膜材质、第一二三模态目标泛音比及共鸣管类型。
public struct PitchedPercussionInstrumentSpec: Identifiable, Sendable, Codable, Equatable {
    /// 乐器档案唯一标识。
    public let id: String
    /// 乐器英文名称。
    public let instrumentName: String
    /// 所属音乐传统或交响乐派。
    public let originTradition: String
    /// 振动体几何分类。
    public let resonatorClass: PitchedPercussionResonatorClass
    /// 主振动体材质（纯英文）。
    public let vibratingMaterial: String
    /// 目标第二模态与基频比（例如马林巴 4.0、木琴 3.0、定音鼓 1.50）。
    public let targetSecondPartialRatio: Double
    /// 目标第三模态与基频比（例如马林巴 10.0、木琴 6.0、定音鼓 1.98）。
    public let targetThirdPartialRatio: Double
    /// 是否配备四分之一波长闭管或葫芦共鸣器。
    public let hasQuarterWaveResonatorTube: Bool
    /// 典型演奏最低音频率（赫兹）。
    public let lowestPitchHz: Double

    /// 初始化定音打击乐器规格。
    public init(
        id: String,
        instrumentName: String,
        originTradition: String,
        resonatorClass: PitchedPercussionResonatorClass,
        vibratingMaterial: String,
        targetSecondPartialRatio: Double,
        targetThirdPartialRatio: Double,
        hasQuarterWaveResonatorTube: Bool,
        lowestPitchHz: Double
    ) {
        self.id = id
        self.instrumentName = instrumentName
        self.originTradition = originTradition
        self.resonatorClass = resonatorClass
        self.vibratingMaterial = vibratingMaterial
        self.targetSecondPartialRatio = targetSecondPartialRatio
        self.targetThirdPartialRatio = targetThirdPartialRatio
        self.hasQuarterWaveResonatorTube = hasQuarterWaveResonatorTube
        self.lowestPitchHz = lowestPitchHz
    }
}

/// 【职责说明】封装巴厘岛甘美兰成对乐器（Pengumbang 低调与 Pengisep 高调）产生的 Ombak 拍频闪烁声学报告。
/// 【设计模式】声学分析报告对象（Acoustic Report DTO）。
/// 【设计原则】民族音乐声学保真原则：定量描述恒定拍频（6–8 Hz）随音高升高对应音分差收窄的规律。
public struct BalineseOmbakShimmerReport: Sendable, Codable, Equatable {
    /// 标称中心音高（赫兹）。
    public let nominalCenterHz: Double
    /// 低调乐器（Pengumbang）精确频率（赫兹）。
    public let pengumbangLowerHz: Double
    /// 高调乐器（Pengisep）精确频率（赫兹）。
    public let pengisepUpperHz: Double
    /// 目标恒定 Ombak 闪烁拍频（赫兹）。
    public let ombakBeatRateHz: Double
    /// 两件乐器之间的微音程音分差（音分，低音区更宽、高音区更窄）。
    public let pairDetuningCents: Double

    /// 初始化巴厘岛 Ombak 拍频报告。
    public init(
        nominalCenterHz: Double,
        pengumbangLowerHz: Double,
        pengisepUpperHz: Double,
        ombakBeatRateHz: Double,
        pairDetuningCents: Double
    ) {
        self.nominalCenterHz = nominalCenterHz
        self.pengumbangLowerHz = pengumbangLowerHz
        self.pengisepUpperHz = pengisepUpperHz
        self.ombakBeatRateHz = ombakBeatRateHz
        self.pairDetuningCents = pairDetuningCents
    }
}

/// 【职责说明】封装马林巴/颤音琴四分之一波长共鸣管长度与环境温度失谐报告。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】声学耦合透明原则：包含端面开口修正 $0.61 r$ 与室温变化导致的共鸣管增益衰减估计。
public struct QuarterWaveResonatorTubeReport: Sendable, Codable, Equatable {
    /// 目标音条基频（赫兹）。
    public let barFundamentalHz: Double
    /// 理想无端面修正四分之一波长（毫米）。
    public let idealQuarterWaveMillimeters: Double
    /// 扣除开口端面辐射修正后的实际物理管长（毫米）。
    public let physicalTubeLengthMillimeters: Double
    /// 当环境温度偏离标定温度 20°C 时产生的共鸣管谐振频率漂移（赫兹）。
    public let temperatureDetuningHz: Double
    /// 失谐导致的基频声压增益损失（分贝，非正值）。
    public let detuningGainLossDecibels: Double

    /// 初始化四分之一波长共鸣管报告。
    public init(
        barFundamentalHz: Double,
        idealQuarterWaveMillimeters: Double,
        physicalTubeLengthMillimeters: Double,
        temperatureDetuningHz: Double,
        detuningGainLossDecibels: Double
    ) {
        self.barFundamentalHz = barFundamentalHz
        self.idealQuarterWaveMillimeters = idealQuarterWaveMillimeters
        self.physicalTubeLengthMillimeters = physicalTubeLengthMillimeters
        self.temperatureDetuningHz = temperatureDetuningHz
        self.detuningGainLossDecibels = detuningGainLossDecibels
    }
}

/// 【职责说明】世界定音打击乐器（定音鼓、马林巴、甘美兰青铜、钢鼓与钢片琴）声学档案及共鸣管/Ombak 拍频求解引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】声学与冶金数据高内聚原则：统一管理 14 件乐器档案与精确共振求解器。
public enum PercussionTimpaniMarimbaAndGamelanMetallurgyAtlas: Sendable {
    /// 14 件交响乐与世界传统定音打击乐器声学目录。
    public static let allPitchedPercussion: [PitchedPercussionInstrumentSpec] = [
        PitchedPercussionInstrumentSpec(
            id: "perc_dresden_timpani",
            instrumentName: "Dresden Hand-Hammered Copper Pedal Timpani",
            originTradition: "German Symphonic",
            resonatorClass: .kettleCoupledMembrane,
            vibratingMaterial: "Natural Calfskin on Cambered Copper Kettle",
            targetSecondPartialRatio: 1.50,
            targetThirdPartialRatio: 1.98,
            hasQuarterWaveResonatorTube: false,
            lowestPitchHz: 65.41
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_berlin_timpani",
            instrumentName: "Berlin Ring-Suspended Parabolic Timpani",
            originTradition: "German Symphonic",
            resonatorClass: .kettleCoupledMembrane,
            vibratingMaterial: "Goat/Calfskin on Deep Parabolic Copper",
            targetSecondPartialRatio: 1.50,
            targetThirdPartialRatio: 2.00,
            hasQuarterWaveResonatorTube: false,
            lowestPitchHz: 65.41
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_concert_marimba",
            instrumentName: "5-Octave Concert Honduran Rosewood Marimba",
            originTradition: "Central American / Orchestral",
            resonatorClass: .freeFreeUndercutBar,
            vibratingMaterial: "Dalbergia Stevensonii Rosewood (1:4:10 Arch)",
            targetSecondPartialRatio: 4.00,
            targetThirdPartialRatio: 10.00,
            hasQuarterWaveResonatorTube: true,
            lowestPitchHz: 65.41
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_orchestral_xylophone",
            instrumentName: "Orchestral Quint-Tuned Xylophone",
            originTradition: "European Symphonic",
            resonatorClass: .freeFreeUndercutBar,
            vibratingMaterial: "High-Density Rosewood / Kelon (1:3:6 Arch)",
            targetSecondPartialRatio: 3.00,
            targetThirdPartialRatio: 6.00,
            hasQuarterWaveResonatorTube: true,
            lowestPitchHz: 349.23
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_deagan_vibraphone",
            instrumentName: "Deagan / Musser Motor-Pulsed Vibraphone",
            originTradition: "American Jazz & Contemporary",
            resonatorClass: .freeFreeUndercutBar,
            vibratingMaterial: "6061-T6 Aluminum Alloy Bars (1:4:10)",
            targetSecondPartialRatio: 4.00,
            targetThirdPartialRatio: 10.00,
            hasQuarterWaveResonatorTube: true,
            lowestPitchHz: 174.61
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_mustel_celesta_1886",
            instrumentName: "Auguste Mustel 1886 Paris Celesta",
            originTradition: "French Symphonic",
            resonatorClass: .cantileveredSteelLamella,
            vibratingMaterial: "Hardened Steel Plates over Wooden Box Resonators",
            targetSecondPartialRatio: 2.76,
            targetThirdPartialRatio: 5.40,
            hasQuarterWaveResonatorTube: true,
            lowestPitchHz: 130.81
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_javanese_gender_barung",
            instrumentName: "Javanese Gender Barung (Slendro/Pelog)",
            originTradition: "Javanese Karawitan Gamelan",
            resonatorClass: .castGamelanBronzePlate,
            vibratingMaterial: "Forged 78% Cu / 22% Sn Perunggu Bronze",
            targetSecondPartialRatio: 2.82,
            targetThirdPartialRatio: 5.45,
            hasQuarterWaveResonatorTube: true,
            lowestPitchHz: 145.0
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_balinese_gangsa_ugal",
            instrumentName: "Balinese Gong Kebyar Gangsa Pemade Pair",
            originTradition: "Balinese Gamelan",
            resonatorClass: .castGamelanBronzePlate,
            vibratingMaterial: "Thick Trapezoidal High-Tin Bronze Keys",
            targetSecondPartialRatio: 2.74,
            targetThirdPartialRatio: 5.20,
            hasQuarterWaveResonatorTube: true,
            lowestPitchHz: 260.0
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_thai_ranat_ek",
            instrumentName: "Thai Piphat Ranat Ek Suspended Xylophone",
            originTradition: "Thai Classical Piphat",
            resonatorClass: .freeFreeUndercutBar,
            vibratingMaterial: "Mai Phai Bamboo / Hardwood with Beeswax-Lead Tuning",
            targetSecondPartialRatio: 2.75,
            targetThirdPartialRatio: 5.40,
            hasQuarterWaveResonatorTube: false,
            lowestPitchHz: 220.0
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_west_african_balafon",
            instrumentName: "Mande Sosso-Bala Gourd Balafon",
            originTradition: "West African Mande",
            resonatorClass: .freeFreeUndercutBar,
            vibratingMaterial: "Fire-Kilned Vene Wood over Mirliton Calabash Gourds",
            targetSecondPartialRatio: 3.10,
            targetThirdPartialRatio: 6.20,
            hasQuarterWaveResonatorTube: true,
            lowestPitchHz: 146.83
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_shona_mbira",
            instrumentName: "Shona Mbira Dzavadzimu (22-Key Lamellophone)",
            originTradition: "Zimbabwean Shona",
            resonatorClass: .cantileveredSteelLamella,
            vibratingMaterial: "Forged Spring-Steel Tines on Mubvamaropa Soundboard",
            targetSecondPartialRatio: 6.27,
            targetThirdPartialRatio: 17.55,
            hasQuarterWaveResonatorTube: false,
            lowestPitchHz: 98.0
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_trinidad_tenor_steelpan",
            instrumentName: "Trinidad & Tobago Tenor (Lead) Steelpan",
            originTradition: "Caribbean Steelband",
            resonatorClass: .hammeredSteelpanShell,
            vibratingMaterial: "Cold-Sunk 18-Gauge Oil Drum Mild Steel (1:2:3)",
            targetSecondPartialRatio: 2.00,
            targetThirdPartialRatio: 3.00,
            hasQuarterWaveResonatorTube: false,
            lowestPitchHz: 261.63
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_orchestral_chimes",
            instrumentName: "Symphonic Brass Tubular Bells (Chimes)",
            originTradition: "European Symphonic",
            resonatorClass: .freeFreeUndercutBar,
            vibratingMaterial: "Chrome-Plated 1.5-Inch Brass Cylinders (Modes 4,5,6)",
            targetSecondPartialRatio: 1.50,
            targetThirdPartialRatio: 2.00,
            hasQuarterWaveResonatorTube: false,
            lowestPitchHz: 261.63
        ),
        PitchedPercussionInstrumentSpec(
            id: "perc_burmese_pat_waing",
            instrumentName: "Burmese Hsaing Waing 21-Drum Circle (Pat Waing)",
            originTradition: "Myanmar Classical",
            resonatorClass: .kettleCoupledMembrane,
            vibratingMaterial: "Calfskin Loaded with Pa-Sa Rice-Ash Tuning Paste",
            targetSecondPartialRatio: 2.00,
            targetThirdPartialRatio: 3.00,
            hasQuarterWaveResonatorTube: false,
            lowestPitchHz: 110.0
        )
    ]

    /// 计算巴厘岛甘美兰成对青铜乐器（Pengumbang / Pengisep）在恒定拍频（Ombak，默认 7.0 Hz）下的双频与音分差。
    public static func solveBalineseOmbakPair(
        nominalCenterHz: Double,
        targetOmbakBeatHz: Double = 7.0
    ) -> BalineseOmbakShimmerReport {
        let fCenter = max(80.0, nominalCenterHz)
        let beatHz = max(1.0, min(14.0, targetOmbakBeatHz))
        let lowerHz = max(40.0, fCenter - 0.5 * beatHz)
        let upperHz = fCenter + 0.5 * beatHz
        let cents = 1200.0 * log2(upperHz / lowerHz)

        return BalineseOmbakShimmerReport(
            nominalCenterHz: fCenter,
            pengumbangLowerHz: lowerHz,
            pengisepUpperHz: upperHz,
            ombakBeatRateHz: beatHz,
            pairDetuningCents: cents
        )
    }

    /// 计算马林巴/颤音琴四分之一波长闭管共鸣器的精确物理长度（含端面修正）与室温偏移导致的增益损耗。
    public static func designQuarterWaveResonatorTube(
        barFundamentalHz: Double,
        tubeInnerDiameterMillimeters: Double = 42.0,
        ambientTemperatureCelsius: Double = 24.0
    ) -> QuarterWaveResonatorTubeReport {
        let f0 = max(55.0, min(3500.0, barFundamentalHz))
        let radiusMm = max(8.0, tubeInnerDiameterMillimeters * 0.5)

        let c20 = 331.45 * sqrt(1.0 + 20.0 / 273.15)
        let cAmbient = 331.45 * sqrt(1.0 + max(-5.0, min(45.0, ambientTemperatureCelsius)) / 273.15)

        let idealQuarterMm = (c20 / (4.0 * f0)) * 1000.0
        // 无凸缘圆管开口端面声辐射修正 delta = 0.61 * r
        let physicalLengthMm = max(15.0, idealQuarterMm - 0.61 * radiusMm)

        // 室温改变导致共鸣管实际共振频率漂移
        let actualResonantHz = f0 * (cAmbient / c20)
        let detuneHz = actualResonantHz - f0

        // 典型铝制共鸣管品质因数 Q ≈ 18
        let qTube = 18.0
        let detuneRatio = (actualResonantHz / f0) - (f0 / actualResonantHz)
        let gainLossDb = -10.0 * log10(1.0 + pow(qTube * detuneRatio, 2.0))

        return QuarterWaveResonatorTubeReport(
            barFundamentalHz: f0,
            idealQuarterWaveMillimeters: idealQuarterMm,
            physicalTubeLengthMillimeters: physicalLengthMm,
            temperatureDetuningHz: detuneHz,
            detuningGainLossDecibels: gainLossDb
        )
    }
}
