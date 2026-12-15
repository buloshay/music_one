import Foundation

/// 【职责说明】定义电子与原子精密时计的谐振子物理机制，涵盖音叉机电、XY 切音叉石英、AT 切高频石英、铷气室、铯喷泉与光晶格原子钟。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分压电谐振、电磁音叉与超精细量子跃迁的稳定度数量级。
public enum ElectronicAndAtomicOscillatorType: String, CaseIterable, Sendable, Codable {
    /// 电磁驱动金属音叉（Bulova Accutron 360 Hz）。
    case electromagneticTuningFork
    /// 32,768 Hz XY 切弯曲音叉石英晶体（标准石英表）。
    case xyCutTuningForkQuartz
    /// 高频 AT 切厚度剪切温补石英晶体（例如 Citizen Cal. 0100 的 8.388 MHz）。
    case atCutThermocompensatedQuartz
    /// 铯-133 超精细微波跃迁原子钟（9,192,631,770 Hz，国际秒定义基准）。
    case cesium133MicrowaveStandard
    /// 氢脉泽主动型微波原子钟（1.420 GHz，极佳中短期阿伦稳定度）。
    case activeHydrogenMaser
    /// 锶-87 光学晶格原子钟（429 THz，百亿年误差不足 1 秒）。
    case strontium87OpticalLattice

    /// 英文可读谐振子类型名称。
    public var displayName: String {
        switch self {
        case .electromagneticTuningFork:
            return "Electromagnetic Tuning Fork (360 Hz)"
        case .xyCutTuningForkQuartz:
            return "XY-Cut Quartz Tuning Fork (32.768 kHz)"
        case .atCutThermocompensatedQuartz:
            return "AT-Cut Thermocompensated Quartz (MHz)"
        case .cesium133MicrowaveStandard:
            return "Cesium-133 Microwave Atomic Standard"
        case .activeHydrogenMaser:
            return "Active Hydrogen Maser (1.42 GHz)"
        case .strontium87OpticalLattice:
            return "Strontium-87 Optical Lattice Clock"
        }
    }
}

/// 【职责说明】封装历史上里程碑式的音叉、石英与原子钟时频计量基准档案规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】时频计量保真原则：精确记录谐振频率、品质因数 $Q$、年误差秒数与代表年份。
public struct ElectronicAndAtomicClockRecord: Identifiable, Sendable, Codable, Equatable {
    /// 档案唯一标识。
    public let id: String
    /// 时计或原子钟英文名称。
    public let instrumentTitle: String
    /// 研发机构或制表商。
    public let developerOrMaker: String
    /// 问世或投入国家计量院年份。
    public let yearIntroduced: Int
    /// 谐振子物理类型。
    public let oscillatorType: ElectronicAndAtomicOscillatorType
    /// 标称谐振频率（赫兹）。
    public let nominalFrequencyHz: Double
    /// 谐振子品质因数 $Q$（音叉约 $10^3$，石英约 $10^5$，光晶格可达 $10^{15}$）。
    public let qualityFactorQ: Double
    /// 标称年走时误差（秒/年）。
    public let ratedAnnualErrorSeconds: Double

    /// 初始化电子与原子钟档案条目。
    public init(
        id: String,
        instrumentTitle: String,
        developerOrMaker: String,
        yearIntroduced: Int,
        oscillatorType: ElectronicAndAtomicOscillatorType,
        nominalFrequencyHz: Double,
        qualityFactorQ: Double,
        ratedAnnualErrorSeconds: Double
    ) {
        self.id = id
        self.instrumentTitle = instrumentTitle
        self.developerOrMaker = developerOrMaker
        self.yearIntroduced = yearIntroduced
        self.oscillatorType = oscillatorType
        self.nominalFrequencyHz = nominalFrequencyHz
        self.qualityFactorQ = qualityFactorQ
        self.ratedAnnualErrorSeconds = ratedAnnualErrorSeconds
    }
}

/// 【职责说明】封装 32,768 Hz 音叉石英与 AT 切高频石英晶体在不同环境温度下的抛物线/三次温漂曲线报告。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】晶体热力学准确原则：精确区分 XY 切 25°C 拐点二次抛物线与 AT 切宽温三次 S 曲线。
public struct QuartzThermalFrequencyDriftReport: Sendable, Codable, Equatable {
    /// 评估环境温度（摄氏度）。
    public let temperatureCelsius: Double
    /// 相对标称频率的频偏（百万分率 ppm）。
    public let frequencyOffsetPpm: Double
    /// 换算后的日差（秒/日）。
    public let dailyRateOffsetSecPerDay: Double
    /// 换算后的年差（秒/年）。
    public let annualRateOffsetSecPerYear: Double
    /// 启用数字温补（TCXO 抑制计数脉冲）后的残余年差（秒/年）。
    public let thermocompensatedAnnualErrorSeconds: Double

    /// 初始化石英晶体温漂报告。
    public init(
        temperatureCelsius: Double,
        frequencyOffsetPpm: Double,
        dailyRateOffsetSecPerDay: Double,
        annualRateOffsetSecPerYear: Double,
        thermocompensatedAnnualErrorSeconds: Double
    ) {
        self.temperatureCelsius = temperatureCelsius
        self.frequencyOffsetPpm = frequencyOffsetPpm
        self.dailyRateOffsetSecPerDay = dailyRateOffsetSecPerDay
        self.annualRateOffsetSecPerYear = annualRateOffsetSecPerYear
        self.thermocompensatedAnnualErrorSeconds = thermocompensatedAnnualErrorSeconds
    }
}

/// 【职责说明】封装广义相对论引力红移（Gravitational Redshift）在海拔高度差下对光晶格与铯喷泉原子钟造成的相对论走时差异。
/// 【设计模式】相对论计量结果对象（Relativistic Metrology DTO）。
/// 【设计原则】物理常数精确原则：基于 $\Delta f / f = g \Delta h / c^2 \approx 1.09 \times 10^{-16}\text{ per meter}$ 计算精确纳秒级漂移。
public struct GravitationalRedshiftClockReport: Sendable, Codable, Equatable {
    /// 两台原子钟之间的海拔高度差 $\Delta h$（米，正值表示高处时钟走得更快）。
    public let altitudeDifferenceMeters: Double
    /// 相对论相对频率偏移 $\Delta f / f$（无量纲）。
    public let fractionalFrequencyShift: Double
    /// 每日高处时钟相对海平面快出的时间（纳秒/日）。
    public let dailyTimeGainNanoseconds: Double
    /// 每年高处时钟相对海平面快出的时间（微秒/年）。
    public let annualTimeGainMicroseconds: Double
    /// 锶-87 光晶格钟是否可在 1 小时积分内分辨该海拔高度差。
    public let resolvableByOpticalLatticeClock: Bool

    /// 初始化广义相对论引力红移报告。
    public init(
        altitudeDifferenceMeters: Double,
        fractionalFrequencyShift: Double,
        dailyTimeGainNanoseconds: Double,
        annualTimeGainMicroseconds: Double,
        resolvableByOpticalLatticeClock: Bool
    ) {
        self.altitudeDifferenceMeters = altitudeDifferenceMeters
        self.fractionalFrequencyShift = fractionalFrequencyShift
        self.dailyTimeGainNanoseconds = dailyTimeGainNanoseconds
        self.annualTimeGainMicroseconds = annualTimeGainMicroseconds
        self.resolvableByOpticalLatticeClock = resolvableByOpticalLatticeClock
    }
}

/// 【职责说明】音叉表、温补石英晶体与原子钟物理档案及引力红移/温漂曲线计算引擎。
/// 【设计模式】无状态领域计量引擎（Stateless Metrological Engine）。
/// 【设计原则】跨尺度时频统一原则：从 360 Hz 音叉棘轮到 $4.29 \times 10^{14}$ Hz 光晶格钟提供一致的计量分析。
public enum QuartzCrystalTuningForkAndAtomicClockPhysicsEngine: Sendable {
    /// 真空光速 $c$（米/秒，精确定义值）。
    public static let speedOfLightMps: Double = 299_792_458.0
    /// 国际单位制铯-133 超精细跃迁定义频率（赫兹）。
    public static let cesium133HyperFineHz: Double = 9_192_631_770.0

    /// 10 座电子、石英与原子时频计量里程碑档案库。
    public static let landmarkClocks: [ElectronicAndAtomicClockRecord] = [
        ElectronicAndAtomicClockRecord(
            id: "qa_marrison_bell_1927",
            instrumentTitle: "Warren Marrison Bell Labs Ring-Quartz Clock",
            developerOrMaker: "Bell Telephone Laboratories",
            yearIntroduced: 1927,
            oscillatorType: .atCutThermocompensatedQuartz,
            nominalFrequencyHz: 100_000.0,
            qualityFactorQ: 250_000.0,
            ratedAnnualErrorSeconds: 0.36
        ),
        ElectronicAndAtomicClockRecord(
            id: "qa_bulova_accutron_214",
            instrumentTitle: "Bulova Accutron Calibre 214 Tuning Fork",
            developerOrMaker: "Max Hetzel / Bulova",
            yearIntroduced: 1960,
            oscillatorType: .electromagneticTuningFork,
            nominalFrequencyHz: 360.0,
            qualityFactorQ: 1_800.0,
            ratedAnnualErrorSeconds: 730.0
        ),
        ElectronicAndAtomicClockRecord(
            id: "qa_seiko_astron_35sq",
            instrumentTitle: "Seiko Quartz Astron 35SQ (First Wrist Quartz)",
            developerOrMaker: "Suwa Seikosha (Seiko)",
            yearIntroduced: 1969,
            oscillatorType: .xyCutTuningForkQuartz,
            nominalFrequencyHz: 8_192.0,
            qualityFactorQ: 42_000.0,
            ratedAnnualErrorSeconds: 60.0
        ),
        ElectronicAndAtomicClockRecord(
            id: "qa_omega_megaquartz_2400",
            instrumentTitle: "Omega Marine Chronometer Megaquartz 2.4 MHz",
            developerOrMaker: "Omega / SSIH",
            yearIntroduced: 1974,
            oscillatorType: .atCutThermocompensatedQuartz,
            nominalFrequencyHz: 2_359_296.0,
            qualityFactorQ: 180_000.0,
            ratedAnnualErrorSeconds: 12.0
        ),
        ElectronicAndAtomicClockRecord(
            id: "qa_grand_seiko_9f85",
            instrumentTitle: "Grand Seiko Calibre 9F85 Thermocompensated Quartz",
            developerOrMaker: "Seiko Epson Shiojiri",
            yearIntroduced: 1993,
            oscillatorType: .xyCutTuningForkQuartz,
            nominalFrequencyHz: 32_768.0,
            qualityFactorQ: 75_000.0,
            ratedAnnualErrorSeconds: 10.0
        ),
        ElectronicAndAtomicClockRecord(
            id: "qa_citizen_cal0100",
            instrumentTitle: "Citizen Eco-Drive Calibre 0100 Autonomous AT-Cut",
            developerOrMaker: "Citizen Watch Co. Tokyo",
            yearIntroduced: 2019,
            oscillatorType: .atCutThermocompensatedQuartz,
            nominalFrequencyHz: 8_388_608.0,
            qualityFactorQ: 240_000.0,
            ratedAnnualErrorSeconds: 1.0
        ),
        ElectronicAndAtomicClockRecord(
            id: "qa_essen_caesium_1955",
            instrumentTitle: "Louis Essen Caesium I Beam Atomic Clock (NPL)",
            developerOrMaker: "National Physical Laboratory UK",
            yearIntroduced: 1955,
            oscillatorType: .cesium133MicrowaveStandard,
            nominalFrequencyHz: cesium133HyperFineHz,
            qualityFactorQ: 1.0e8,
            ratedAnnualErrorSeconds: 3.0e-3
        ),
        ElectronicAndAtomicClockRecord(
            id: "qa_nist_f1_fountain",
            instrumentTitle: "NIST-F1 Laser-Cooled Cesium Fountain",
            developerOrMaker: "NIST Boulder, USA",
            yearIntroduced: 1999,
            oscillatorType: .cesium133MicrowaveStandard,
            nominalFrequencyHz: cesium133HyperFineHz,
            qualityFactorQ: 1.0e10,
            ratedAnnualErrorSeconds: 1.0e-8
        ),
        ElectronicAndAtomicClockRecord(
            id: "qa_hydrogen_maser_vlg12",
            instrumentTitle: "Active Cavity Hydrogen Maser (VLBI Standard)",
            developerOrMaker: "Smithsonian Astrophysical / T4Science",
            yearIntroduced: 1960,
            oscillatorType: .activeHydrogenMaser,
            nominalFrequencyHz: 1_420_405_751.768,
            qualityFactorQ: 1.5e9,
            ratedAnnualErrorSeconds: 3.0e-8
        ),
        ElectronicAndAtomicClockRecord(
            id: "qa_jila_sr87_optical",
            instrumentTitle: "JILA Strontium-87 3D Optical Lattice Clock",
            developerOrMaker: "JILA / University of Colorado Boulder",
            yearIntroduced: 2018,
            oscillatorType: .strontium87OpticalLattice,
            nominalFrequencyHz: 4.29228004229873e14,
            qualityFactorQ: 5.0e15,
            ratedAnnualErrorSeconds: 1.0e-11
        )
    ]

    /// 计算 XY 切 32.768 kHz 音叉石英或 AT 切高频石英在指定环境温度下的频率漂移与日/年走时偏差。
    public static func evaluateQuartzThermalDrift(
        isAtCutCrystal: Bool,
        temperatureCelsius: Double,
        turnoverTemperatureCelsius: Double = 25.0
    ) -> QuartzThermalFrequencyDriftReport {
        let t = max(-30.0, min(75.0, temperatureCelsius))
        let dt = t - turnoverTemperatureCelsius

        let ppmOffset: Double
        let tcxoResidualAnnualSec: Double

        if !isAtCutCrystal {
            // 32,768 Hz 弯曲音叉石英典型抛物线系数：-0.035 ppm / °C^2（恒为走慢）
            ppmOffset = -0.035 * dt * dt
            tcxoResidualAnnualSec = max(2.0, min(10.0, abs(dt) * 0.18 + 3.5))
        } else {
            // AT 切高频石英呈极平缓三次 Bechmann 曲线，在 0°C–50°C 内频偏极小
            ppmOffset = 0.000018 * dt * dt * dt - 0.004 * dt
            tcxoResidualAnnualSec = max(0.35, min(1.5, abs(dt) * 0.025 + 0.5))
        }

        let dailySec = (ppmOffset * 1.0e-6) * 86_400.0
        let annualSec = dailySec * 365.2425

        return QuartzThermalFrequencyDriftReport(
            temperatureCelsius: t,
            frequencyOffsetPpm: ppmOffset,
            dailyRateOffsetSecPerDay: dailySec,
            annualRateOffsetSecPerYear: annualSec,
            thermocompensatedAnnualErrorSeconds: tcxoResidualAnnualSec
        )
    }

    /// 计算广义相对论引力势差（海拔高度差 $\Delta h$）导致的高精度原子钟时间膨胀/引力蓝移。
    public static func evaluateGravitationalRedshift(
        altitudeDifferenceMeters: Double,
        localGravityMps2: Double = 9.80665
    ) -> GravitationalRedshiftClockReport {
        let dh = altitudeDifferenceMeters
        let fracShift = (localGravityMps2 * dh) / (speedOfLightMps * speedOfLightMps)
        let dailyNs = fracShift * 86_400.0 * 1.0e9
        let annualUs = fracShift * 365.2425 * 86_400.0 * 1.0e6
        // 现代 Sr-87 光晶格钟可分辨低至 ~1 毫米（10^-19 级别）的引力红移
        let resolvable = abs(dh) >= 0.01

        return GravitationalRedshiftClockReport(
            altitudeDifferenceMeters: dh,
            fractionalFrequencyShift: fracShift,
            dailyTimeGainNanoseconds: dailyNs,
            annualTimeGainMicroseconds: annualUs,
            resolvableByOpticalLatticeClock: resolvable
        )
    }
}
