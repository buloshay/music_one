import Foundation

/// 【职责说明】定义历史大型音乐厅管风琴的风箱供风与传动机械拓扑，区分纯机械连杆、巴克气动杠杆与电控风箱。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分触键延迟、风压稳定性与键感耦合特性。
public enum OrganActionTopology: String, CaseIterable, Sendable, Codable {
    /// 纯机械拉杆风箱（Mechanical Tracker Action，触键直连风阀）。
    case mechanicalTracker
    /// 巴克气动杠杆助推（Barker Lever Pneumatic Assist，1839 发明，极大降低多音栓耦合键重）。
    case barkerPneumaticLever
    /// 管状纯气动传动（Tubular Pneumatic Action）。
    case tubularPneumatic
    /// 电磁直动或电控气动传动（Electro-Pneumatic Action，支持大型交响管风琴多音区遥控）。
    case electroPneumatic

    /// 英文可读传动类型名称。
    public var displayName: String {
        switch self {
        case .mechanicalTracker:
            return "Mechanical Tracker Action"
        case .barkerPneumaticLever:
            return "Barker Pneumatic Lever"
        case .tubularPneumatic:
            return "Tubular Pneumatic Action"
        case .electroPneumatic:
            return "Electro-Pneumatic Action"
        }
    }
}

/// 【职责说明】封装世界著名历史管风琴与钟楼铸造编钟（Carillon）的声学档案规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】历史文献保真原则：保留准确的建成年代、音栓总数、最高风压（毫米水柱）与最低音管长度。
public struct HistoricalOrganAndCarillonMonument: Identifiable, Sendable, Codable, Equatable {
    /// 乐器档案唯一代码。
    public let id: String
    /// 乐器与教堂/音乐厅英文名称。
    public let monumentName: String
    /// 制琴师或铸钟厂名称。
    public let builderOrFoundry: String
    /// 建成或大修年份。
    public let yearCompleted: Int
    /// 所在城市与国家（纯英文）。
    public let cityAndCountry: String
    /// 机械传动拓扑类型。
    public let actionTopology: OrganActionTopology
    /// 键盘层数（含脚键盘统计或手键盘层数）。
    public let manualCount: Int
    /// 独立音栓数（或编钟青铜钟口总数）。
    public let speakingStopOrBellCount: Int
    /// 音管总数（编钟条目中与钟口数一致）。
    public let totalPipeCount: Int
    /// 主风箱静压（毫米水柱 mmWG，典型巴洛克 65–85 mmWG，交响浪漫派可达 120–380 mmWG）。
    public let mainWindPressureMmWg: Double
    /// 最低音管标称英尺长度（例如 16.0、32.0 或 64.0 英尺）。
    public let lowestPedalRankFeet: Double
    /// 基准调律音高 A4（赫兹，覆盖 Chorton 465 Hz、French Diapason 435 Hz 与现代 440 Hz）。
    public let referenceA4Hz: Double

    /// 初始化历史管风琴或编钟档案条目。
    public init(
        id: String,
        monumentName: String,
        builderOrFoundry: String,
        yearCompleted: Int,
        cityAndCountry: String,
        actionTopology: OrganActionTopology,
        manualCount: Int,
        speakingStopOrBellCount: Int,
        totalPipeCount: Int,
        mainWindPressureMmWg: Double,
        lowestPedalRankFeet: Double,
        referenceA4Hz: Double
    ) {
        self.id = id
        self.monumentName = monumentName
        self.builderOrFoundry = builderOrFoundry
        self.yearCompleted = yearCompleted
        self.cityAndCountry = cityAndCountry
        self.actionTopology = actionTopology
        self.manualCount = manualCount
        self.speakingStopOrBellCount = speakingStopOrBellCount
        self.totalPipeCount = totalPipeCount
        self.mainWindPressureMmWg = mainWindPressureMmWg
        self.lowestPedalRankFeet = lowestPedalRankFeet
        self.referenceA4Hz = referenceA4Hz
    }
}

/// 【职责说明】封装哨管（Flue Pipe）管口吹气射流速度、斯托哈尔数（Strouhal Number）与过吹泛音区分析结果。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】流体声学严谨性原则：基于伯努利射流方程与风口切口高度比（Cutup Ratio）判定起振稳定性。
public struct FluePipeJetAndOverblowAnalysis: Sendable, Codable, Equatable {
    /// 风箱压力（帕斯卡 Pa，1 mmWG ≈ 9.80665 Pa）。
    public let windPressurePascals: Double
    /// 管口缝隙气动射流速度 $v_j = \sqrt{2 P / \rho}$（米/秒）。
    public let jetVelocityMetersPerSecond: Double
    /// 无量纲射流-风口高度渡越数（Jet Drive Parameter $I_j$）。
    public let jetDriveParameter: Double
    /// 边棱音斯托哈尔频率（赫兹）。
    public let edgeToneFrequencyHz: Double
    /// 当前激励状态标签（"Underblown", "Fundamental Lock", "Octave Overblow"）。
    public let voicingRegimeLabel: String
    /// 全和弦齐奏时的风压跌落（Wind Sag，毫米水柱）与音高微降（音分）。
    public let tuttiWindSagCents: Double

    /// 初始化哨管射流与过吹分析结果。
    public init(
        windPressurePascals: Double,
        jetVelocityMetersPerSecond: Double,
        jetDriveParameter: Double,
        edgeToneFrequencyHz: Double,
        voicingRegimeLabel: String,
        tuttiWindSagCents: Double
    ) {
        self.windPressurePascals = windPressurePascals
        self.jetVelocityMetersPerSecond = jetVelocityMetersPerSecond
        self.jetDriveParameter = jetDriveParameter
        self.edgeToneFrequencyHz = edgeToneFrequencyHz
        self.voicingRegimeLabel = voicingRegimeLabel
        self.tuttiWindSagCents = tuttiWindSagCents
    }
}

/// 【职责说明】封装钟楼编钟（Carillon）高锡响铜（78% Cu / 22% Sn）五声部内律（Hum, Prime, Minor 3rd, 5th, Nominal）评估结果。
/// 【设计模式】声学调律报告对象（Tuning Report DTO）。
/// 【设计原则】铸钟声学保真原则：精确呈现佛兰德斯 Hemony/Taylor 钟形五音齐谐关系及敲击虚拟音高。
public struct CarillonBellHarmonicTuningReport: Sendable, Codable, Equatable {
    /// 钟体质量（千克）。
    public let bellMassKilograms: Double
    /// 钟口最大直径（毫米）。
    public let lipDiameterMillimeters: Double
    /// 嗡音（Hum Tone，低于名义音高一八度，赫兹）。
    public let humFrequencyHz: Double
    /// 基音（Prime / Fundamental，赫兹）。
    public let primeFrequencyHz: Double
    /// 小三度泛音（Tierce，经典西洋钟特征小三度 6:5，赫兹）。
    public let minorThirdTierceHz: Double
    /// 纯五度泛音（Quint，3:2，赫兹）。
    public let fifthQuintHz: Double
    /// 名义敲击高八度（Nominal，2:1，赫兹）。
    public let nominalOctaveHz: Double
    /// 响铜锡含量偏差导致的声速与音高漂移（音分）。
    public let alloyTinDeviationCents: Double

    /// 初始化编钟五声部内律报告。
    public init(
        bellMassKilograms: Double,
        lipDiameterMillimeters: Double,
        humFrequencyHz: Double,
        primeFrequencyHz: Double,
        minorThirdTierceHz: Double,
        fifthQuintHz: Double,
        nominalOctaveHz: Double,
        alloyTinDeviationCents: Double
    ) {
        self.bellMassKilograms = bellMassKilograms
        self.lipDiameterMillimeters = lipDiameterMillimeters
        self.humFrequencyHz = humFrequencyHz
        self.primeFrequencyHz = primeFrequencyHz
        self.minorThirdTierceHz = minorThirdTierceHz
        self.fifthQuintHz = fifthQuintHz
        self.nominalOctaveHz = nominalOctaveHz
        self.alloyTinDeviationCents = alloyTinDeviationCents
    }
}

/// 【职责说明】历史大型音乐厅管风琴与世界铸钟厂编钟（Carillon）物理档案与流体/冶金声学计算引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】单一职责原则（SRP）与高保真历史数据建模。
public enum ConcertPipeOrganAndCarillonFoundryAtlas: Sendable {
    /// 16 座世界级历史管风琴与钟楼编钟档案库。
    public static let allMonuments: [HistoricalOrganAndCarillonMonument] = [
        HistoricalOrganAndCarillonMonument(
            id: "org_schnitger_st_jacobi_1693",
            monumentName: "St. Jacobi Hauptorgel",
            builderOrFoundry: "Arp Schnitger",
            yearCompleted: 1693,
            cityAndCountry: "Hamburg, Germany",
            actionTopology: .mechanicalTracker,
            manualCount: 4,
            speakingStopOrBellCount: 60,
            totalPipeCount: 3992,
            mainWindPressureMmWg: 78.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 489.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_silbermann_freiberg_1714",
            monumentName: "Freiberg Cathedral Great Organ",
            builderOrFoundry: "Gottfried Silbermann",
            yearCompleted: 1714,
            cityAndCountry: "Freiberg, Germany",
            actionTopology: .mechanicalTracker,
            manualCount: 3,
            speakingStopOrBellCount: 45,
            totalPipeCount: 2674,
            mainWindPressureMmWg: 84.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 476.3
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_muller_haarlem_1738",
            monumentName: "St. Bavo Grote Kerk Organ",
            builderOrFoundry: "Christian Muller",
            yearCompleted: 1738,
            cityAndCountry: "Haarlem, Netherlands",
            actionTopology: .mechanicalTracker,
            manualCount: 3,
            speakingStopOrBellCount: 62,
            totalPipeCount: 5068,
            mainWindPressureMmWg: 86.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 435.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_cavaille_coll_st_sulpice_1862",
            monumentName: "Saint-Sulpice Grand Orgue",
            builderOrFoundry: "Aristide Cavaille-Coll",
            yearCompleted: 1862,
            cityAndCountry: "Paris, France",
            actionTopology: .barkerPneumaticLever,
            manualCount: 5,
            speakingStopOrBellCount: 102,
            totalPipeCount: 6588,
            mainWindPressureMmWg: 118.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 435.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_cavaille_coll_notre_dame_1868",
            monumentName: "Notre-Dame de Paris Grand Orgue",
            builderOrFoundry: "Aristide Cavaille-Coll",
            yearCompleted: 1868,
            cityAndCountry: "Paris, France",
            actionTopology: .barkerPneumaticLever,
            manualCount: 5,
            speakingStopOrBellCount: 115,
            totalPipeCount: 7952,
            mainWindPressureMmWg: 122.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 440.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_willis_royal_albert_hall_1871",
            monumentName: "Royal Albert Hall Voice of Jupiter",
            builderOrFoundry: "Henry Willis & Sons",
            yearCompleted: 1871,
            cityAndCountry: "London, United Kingdom",
            actionTopology: .electroPneumatic,
            manualCount: 4,
            speakingStopOrBellCount: 147,
            totalPipeCount: 9997,
            mainWindPressureMmWg: 254.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 440.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_hill_sydney_town_hall_1890",
            monumentName: "Sydney Town Hall Grand Organ",
            builderOrFoundry: "William Hill & Son",
            yearCompleted: 1890,
            cityAndCountry: "Sydney, Australia",
            actionTopology: .tubularPneumatic,
            manualCount: 5,
            speakingStopOrBellCount: 127,
            totalPipeCount: 8756,
            mainWindPressureMmWg: 220.0,
            lowestPedalRankFeet: 64.0,
            referenceA4Hz: 440.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_wanamaker_philadelphia_1904",
            monumentName: "Wanamaker Grand Court Organ",
            builderOrFoundry: "Los Angeles Art Organ / Wanamaker",
            yearCompleted: 1904,
            cityAndCountry: "Philadelphia, USA",
            actionTopology: .electroPneumatic,
            manualCount: 6,
            speakingStopOrBellCount: 463,
            totalPipeCount: 28750,
            mainWindPressureMmWg: 380.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 440.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_midmer_losh_boardwalk_1932",
            monumentName: "Boardwalk Hall Auditorium Organ",
            builderOrFoundry: "Midmer-Losh",
            yearCompleted: 1932,
            cityAndCountry: "Atlantic City, USA",
            actionTopology: .electroPneumatic,
            manualCount: 7,
            speakingStopOrBellCount: 337,
            totalPipeCount: 33112,
            mainWindPressureMmWg: 2540.0,
            lowestPedalRankFeet: 64.0,
            referenceA4Hz: 440.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_klais_passau_1928",
            monumentName: "St. Stephen Cathedral Organ Complex",
            builderOrFoundry: "Steinmeyer / Eisenbarth",
            yearCompleted: 1928,
            cityAndCountry: "Passau, Germany",
            actionTopology: .electroPneumatic,
            manualCount: 5,
            speakingStopOrBellCount: 233,
            totalPipeCount: 17974,
            mainWindPressureMmWg: 110.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 440.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_glatter_gotz_disney_hall_2004",
            monumentName: "Walt Disney Concert Hall Organ",
            builderOrFoundry: "Glatter-Gotz / Rosales",
            yearCompleted: 2004,
            cityAndCountry: "Los Angeles, USA",
            actionTopology: .mechanicalTracker,
            manualCount: 4,
            speakingStopOrBellCount: 72,
            totalPipeCount: 6134,
            mainWindPressureMmWg: 105.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 442.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "org_rieger_musikverein_2011",
            monumentName: "Musikverein Golden Hall Organ",
            builderOrFoundry: "Rieger Orgelbau",
            yearCompleted: 2011,
            cityAndCountry: "Vienna, Austria",
            actionTopology: .mechanicalTracker,
            manualCount: 4,
            speakingStopOrBellCount: 86,
            totalPipeCount: 6000,
            mainWindPressureMmWg: 95.0,
            lowestPedalRankFeet: 32.0,
            referenceA4Hz: 443.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "car_hemony_amsterdam_1658",
            monumentName: "Westerkerk Carillon",
            builderOrFoundry: "Francois & Pieter Hemony",
            yearCompleted: 1658,
            cityAndCountry: "Amsterdam, Netherlands",
            actionTopology: .mechanicalTracker,
            manualCount: 1,
            speakingStopOrBellCount: 51,
            totalPipeCount: 51,
            mainWindPressureMmWg: 0.0,
            lowestPedalRankFeet: 8.0,
            referenceA4Hz: 440.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "car_taylor_bok_tower_1928",
            monumentName: "Bok Tower Singing Tower Carillon",
            builderOrFoundry: "John Taylor & Co. Loughborough",
            yearCompleted: 1928,
            cityAndCountry: "Lake Wales, USA",
            actionTopology: .mechanicalTracker,
            manualCount: 1,
            speakingStopOrBellCount: 60,
            totalPipeCount: 60,
            mainWindPressureMmWg: 0.0,
            lowestPedalRankFeet: 16.0,
            referenceA4Hz: 440.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "car_gillett_riverside_1930",
            monumentName: "Laura Spelman Rockefeller Carillon",
            builderOrFoundry: "Gillett & Johnston / Whitechapel",
            yearCompleted: 1930,
            cityAndCountry: "New York, USA",
            actionTopology: .mechanicalTracker,
            manualCount: 1,
            speakingStopOrBellCount: 74,
            totalPipeCount: 74,
            mainWindPressureMmWg: 0.0,
            lowestPedalRankFeet: 16.0,
            referenceA4Hz: 440.0
        ),
        HistoricalOrganAndCarillonMonument(
            id: "car_eijsbouts_mechelen_1981",
            monumentName: "St. Rumbold Cathedral Carillon",
            builderOrFoundry: "Royal Eijsbouts / Hemony",
            yearCompleted: 1981,
            cityAndCountry: "Mechelen, Belgium",
            actionTopology: .mechanicalTracker,
            manualCount: 1,
            speakingStopOrBellCount: 49,
            totalPipeCount: 49,
            mainWindPressureMmWg: 0.0,
            lowestPedalRankFeet: 16.0,
            referenceA4Hz: 440.0
        )
    ]

    /// 评估哨管风口射流速度、斯托哈尔边棱音频率与全和弦风压跌落（Wind Sag）。
    public static func analyzeFluePipeVoicing(
        windPressureMmWg: Double,
        mouthCutupMillimeters: Double,
        pipeFundamentalHz: Double,
        activeTuttiLoadRatio: Double = 0.75,
        hasSchwimmerRegulator: Bool = false
    ) -> FluePipeJetAndOverblowAnalysis {
        let pMmWg = max(25.0, windPressureMmWg)
        let pressurePa = pMmWg * 9.80665
        let airDensity = 1.204
        // 伯努利射流速度 v_j = sqrt(2 * P / rho)
        let jetVelMps = sqrt((2.0 * pressurePa) / airDensity)
        let cutupMeters = max(0.002, mouthCutupMillimeters / 1000.0)
        let safeF0 = max(16.0, pipeFundamentalHz)

        // Fletcher / Verge 无量纲射流驱动数 I_j = v_j / (f0 * W)
        let jetDrive = jetVelMps / (safeF0 * cutupMeters)
        // 典型边棱音斯托哈尔数 St ≈ 0.22
        let edgeToneHz = 0.22 * (jetVelMps / cutupMeters)

        let regime: String
        if jetDrive < 1.35 {
            regime = "Underblown"
        } else if jetDrive <= 3.15 {
            regime = "Fundamental Lock"
        } else {
            regime = "Octave Overblow"
        }

        // 传统楔形风箱在齐奏时风压跌落可达 6–10%，配备现代 Schwimmer 稳压器可压缩至 < 1%
        let load = max(0.0, min(1.0, activeTuttiLoadRatio))
        let sagFraction = hasSchwimmerRegulator ? (0.008 * load) : (0.068 * load)
        // 哨管音高随风压下降约 Δf/f ≈ 0.15 * ΔP/P
        let sagCents = -1200.0 * log2(1.0 + 0.15 * sagFraction)

        return FluePipeJetAndOverblowAnalysis(
            windPressurePascals: pressurePa,
            jetVelocityMetersPerSecond: jetVelMps,
            jetDriveParameter: jetDrive,
            edgeToneFrequencyHz: edgeToneHz,
            voicingRegimeLabel: regime,
            tuttiWindSagCents: sagCents
        )
    }

    /// 依据经典佛兰德斯钟形相似定律与高锡青铜（78% Cu / 22% Sn）声速方程计算编钟五音齐谐表。
    public static func analyzeCarillonBellTuning(
        nominalPitchHz: Double,
        tinMassPercent: Double = 22.0
    ) -> CarillonBellHarmonicTuningReport {
        let fNominal = max(65.0, min(3200.0, nominalPitchHz))
        // 经验相似律：f_nom * D ≈ 400 m·Hz（高锡响铜经典钟形常数）
        let tinDelta = tinMassPercent - 22.0
        // 锡含量偏离 22% 时，青铜杨氏模量与密度变化引发约 +14 音分/% 漂移
        let alloyDriftCents = tinDelta * 14.0
        let speedMultiplier = pow(2.0, alloyDriftCents / 1200.0)

        let diameterMeters = (400.0 * speedMultiplier) / fNominal
        let diameterMm = diameterMeters * 1000.0
        // 质量与直径立方成正比：D = 1.0 m 约重 620 kg
        let massKg = 620.0 * pow(diameterMeters, 3.0)

        let humHz = fNominal * 0.25
        let primeHz = fNominal * 0.50
        let tierceHz = fNominal * 0.60
        let quintHz = fNominal * 0.75

        return CarillonBellHarmonicTuningReport(
            bellMassKilograms: massKg,
            lipDiameterMillimeters: diameterMm,
            humFrequencyHz: humHz,
            primeFrequencyHz: primeHz,
            minorThirdTierceHz: tierceHz,
            fifthQuintHz: quintHz,
            nominalOctaveHz: fNominal,
            alloyTinDeviationCents: alloyDriftCents
        )
    }
}
