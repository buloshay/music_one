import Foundation

/// 【职责说明】定义航海天文钟与精密时计摆轮的温度补偿架构，区分单金属、双金属切口、Guillaume 镍钢与现代硅游丝无卡度摆轮。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分热弹性系数（Thermoelastic Coefficient）抵消机理与中温误差特征。
public enum BalanceThermalCompensationType: String, CaseIterable, Sendable, Codable {
    /// 未补偿黄铜摆轮与碳钢游丝（每升温 1°C 约慢 10.8 秒/日）。
    case uncompensatedBrassSteel
    /// 传统双金属切口摆轮（黄铜-钢层压，存在典型二次中温误差约 +2.0 秒/日）。
    case bimetallicSplitBrassSteel
    /// 纪尧姆积分双金属摆轮（Guillaume Anibal 镍钢-黄铜，几乎消除二次中温误差）。
    case guillaumeNickelSteelIntegral
    /// 殷钢/艾林瓦合金等弹性游丝配单金属摆轮（Elinvar / Nivarox-1）。
    case elinvarNivaroxMonometallic
    /// 现代微机电硅游丝配二氧化硅热氧化补偿层（DRIE Silicon + SiO2）。
    case thermalOxideSiliconBalance

    /// 英文可读补偿体系名称。
    public var displayName: String {
        switch self {
        case .uncompensatedBrassSteel:
            return "Uncompensated Brass & Carbon Steel"
        case .bimetallicSplitBrassSteel:
            return "Bimetallic Split Rim (Earnshaw/Arnold)"
        case .guillaumeNickelSteelIntegral:
            return "Guillaume Anibal Integral Balance"
        case .elinvarNivaroxMonometallic:
            return "Nivarox-1 / Elinvar Monometallic"
        case .thermalOxideSiliconBalance:
            return "Thermal-Oxide DRIE Silicon"
        }
    }
}

/// 【职责说明】封装历史著名航海天文钟与天文台竞赛机芯的文献档案规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】历史计量保真原则：精确记录发明年代、擒纵机构、振频、温补结构与经度测算日差。
public struct HistoricalMarineChronometerRecord: Identifiable, Sendable, Codable, Equatable {
    /// 航海钟档案唯一标识。
    public let id: String
    /// 航海钟名称与编号（纯英文）。
    public let chronometerTitle: String
    /// 制表大师或工坊名称。
    public let makerName: String
    /// 制造或首次航海试航年份。
    public let yearCompleted: Int
    /// 擒纵机构英文描述。
    public let escapementArchitecture: String
    /// 温度补偿体系类型。
    public let thermalCompensation: BalanceThermalCompensationType
    /// 振频（赫兹，传统航海钟多为 2.0 Hz 即每半秒一跳）。
    public let frequencyHz: Double
    /// 标称动力储存（小时）。
    public let powerReserveHours: Double
    /// 历史实测平均日差绝对值（秒/日）。
    public let historicalDailyRateSecPerDay: Double
    /// 30 天远洋航行累积赤道经度定位误差（海里，1 秒 ≈ 0.25 海里）。
    public let thirtyDayEquatorialDriftNauticalMiles: Double

    /// 初始化历史航海天文钟档案记录。
    public init(
        id: String,
        chronometerTitle: String,
        makerName: String,
        yearCompleted: Int,
        escapementArchitecture: String,
        thermalCompensation: BalanceThermalCompensationType,
        frequencyHz: Double,
        powerReserveHours: Double,
        historicalDailyRateSecPerDay: Double,
        thirtyDayEquatorialDriftNauticalMiles: Double
    ) {
        self.id = id
        self.chronometerTitle = chronometerTitle
        self.makerName = makerName
        self.yearCompleted = yearCompleted
        self.escapementArchitecture = escapementArchitecture
        self.thermalCompensation = thermalCompensation
        self.frequencyHz = frequencyHz
        self.powerReserveHours = powerReserveHours
        self.historicalDailyRateSecPerDay = historicalDailyRateSecPerDay
        self.thirtyDayEquatorialDriftNauticalMiles = thirtyDayEquatorialDriftNauticalMiles
    }
}

/// 【职责说明】封装摆轮-游丝系统在宽温域（4°C 至 38°C）下的中温误差（Middle Temperature Error）与热走时曲线报告。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】热力学可解释性原则：分离一次线性热漂移、二次抛物线中温误差与赤道经度导航偏差。
public struct ThermalRateCurveReport: Sendable, Codable, Equatable {
    /// 所评估的温度补偿架构。
    public let compensationType: BalanceThermalCompensationType
    /// 当前环境温度（摄氏度）。
    public let ambientTemperatureCelsius: Double
    /// 一次线性热走时误差（秒/日）。
    public let linearThermalRateSecPerDay: Double
    /// 二次中温误差分量（Middle Temperature Error，秒/日）。
    public let secondaryMiddleTempErrorSecPerDay: Double
    /// 合成净温度日差（秒/日）。
    public let netThermalRateSecPerDay: Double
    /// 格林尼治天文台标准温差区间（4°C–32°C）内的极差跨度（秒/日）。
    public let observatoryThermalSpanSecPerDay: Double
    /// 经过 60 天远洋航行后的累计赤道经度定位误差（海里）。
    public let sixtyDayLongitudeErrorNauticalMiles: Double

    /// 初始化热走时曲线评估报告。
    public init(
        compensationType: BalanceThermalCompensationType,
        ambientTemperatureCelsius: Double,
        linearThermalRateSecPerDay: Double,
        secondaryMiddleTempErrorSecPerDay: Double,
        netThermalRateSecPerDay: Double,
        observatoryThermalSpanSecPerDay: Double,
        sixtyDayLongitudeErrorNauticalMiles: Double
    ) {
        self.compensationType = compensationType
        self.ambientTemperatureCelsius = ambientTemperatureCelsius
        self.linearThermalRateSecPerDay = linearThermalRateSecPerDay
        self.secondaryMiddleTempErrorSecPerDay = secondaryMiddleTempErrorSecPerDay
        self.netThermalRateSecPerDay = netThermalRateSecPerDay
        self.observatoryThermalSpanSecPerDay = observatoryThermalSpanSecPerDay
        self.sixtyDayLongitudeErrorNauticalMiles = sixtyDayLongitudeErrorNauticalMiles
    }
}

/// 【职责说明】封装航海天文钟双轴常平架（Cardan Gimbal）在舰船横摇/纵摇加速下的姿态误差抑制分析报告。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】动力学分离原则：量化常平架阻尼对摆轮静偏心重力误差的衰减效果。
public struct MarineGimbalStabilityReport: Sendable, Codable, Equatable {
    /// 舰船横摇最大倾角（度）。
    public let shipRollAngleDegrees: Double
    /// 常平架阻尼稳定后的机芯残余倾斜角（度）。
    public let residualChronometerTiltDegrees: Double
    /// 固定安装无常平架时的倾斜重力日差（秒/日）。
    public let unstabilizedTiltRateSecPerDay: Double
    /// 常平架稳定后的残余倾斜日差（秒/日）。
    public let gimbalStabilizedRateSecPerDay: Double
    /// 误差抑制倍率。
    public let attenuationFactor: Double

    /// 初始化常平架稳定性分析报告。
    public init(
        shipRollAngleDegrees: Double,
        residualChronometerTiltDegrees: Double,
        unstabilizedTiltRateSecPerDay: Double,
        gimbalStabilizedRateSecPerDay: Double,
        attenuationFactor: Double
    ) {
        self.shipRollAngleDegrees = shipRollAngleDegrees
        self.residualChronometerTiltDegrees = residualChronometerTiltDegrees
        self.unstabilizedTiltRateSecPerDay = unstabilizedTiltRateSecPerDay
        self.gimbalStabilizedRateSecPerDay = gimbalStabilizedRateSecPerDay
        self.attenuationFactor = attenuationFactor
    }
}

/// 【职责说明】航海天文钟温度补偿、二次中温误差、常平架姿态稳定与大航海经度导航误差计算引擎。
/// 【设计模式】无状态领域计量引擎（Stateless Metrological Engine）。
/// 【设计原则】物理严谨性原则：精确建模游丝热弹性模量温度漂移与 Guillaume 镍钢积分摆轮二次误差抵消。
public enum MarineChronometerTemperatureCompensationAndIsochronismEngine: Sendable {
    /// 14 座载入航海与天文台史册的经典航海天文钟与甲板表档案库。
    public static let historicalChronometers: [HistoricalMarineChronometerRecord] = [
        HistoricalMarineChronometerRecord(
            id: "mc_harrison_h1_1735",
            chronometerTitle: "Harrison H1 Sea Clock",
            makerName: "John Harrison",
            yearCompleted: 1735,
            escapementArchitecture: "Grasshopper Dual Bar-Balance",
            thermalCompensation: .bimetallicSplitBrassSteel,
            frequencyHz: 0.5,
            powerReserveHours: 36.0,
            historicalDailyRateSecPerDay: 2.8,
            thirtyDayEquatorialDriftNauticalMiles: 21.0
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_harrison_h4_1759",
            chronometerTitle: "Harrison H4 Marine Watch",
            makerName: "John Harrison",
            yearCompleted: 1759,
            escapementArchitecture: "Diamond-Pallet Verge with Remontoire",
            thermalCompensation: .bimetallicSplitBrassSteel,
            frequencyHz: 2.5,
            powerReserveHours: 30.0,
            historicalDailyRateSecPerDay: 0.06,
            thirtyDayEquatorialDriftNauticalMiles: 0.45
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_kendall_k1_1769",
            chronometerTitle: "Kendall K1 (Cook's Resolution)",
            makerName: "Larcum Kendall",
            yearCompleted: 1769,
            escapementArchitecture: "H4 Remontoire Replica",
            thermalCompensation: .bimetallicSplitBrassSteel,
            frequencyHz: 2.5,
            powerReserveHours: 30.0,
            historicalDailyRateSecPerDay: 0.12,
            thirtyDayEquatorialDriftNauticalMiles: 0.90
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_leroy_montre_marine_1766",
            chronometerTitle: "Pierre Le Roy Montre Marine",
            makerName: "Pierre Le Roy",
            yearCompleted: 1766,
            escapementArchitecture: "Detached Pivot Detent & Free Balance",
            thermalCompensation: .bimetallicSplitBrassSteel,
            frequencyHz: 2.0,
            powerReserveHours: 38.0,
            historicalDailyRateSecPerDay: 0.25,
            thirtyDayEquatorialDriftNauticalMiles: 1.88
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_berthoud_no8_1768",
            chronometerTitle: "Ferdinand Berthoud Marine No. 8",
            makerName: "Ferdinand Berthoud",
            yearCompleted: 1768,
            escapementArchitecture: "Pivoted Detent with Gridiron Compensation",
            thermalCompensation: .bimetallicSplitBrassSteel,
            frequencyHz: 2.0,
            powerReserveHours: 48.0,
            historicalDailyRateSecPerDay: 0.32,
            thirtyDayEquatorialDriftNauticalMiles: 2.40
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_arnold_no36_1778",
            chronometerTitle: "John Arnold Pocket Chronometer No. 36",
            makerName: "John Arnold",
            yearCompleted: 1778,
            escapementArchitecture: "Spring Detent & Helical Overcoil",
            thermalCompensation: .bimetallicSplitBrassSteel,
            frequencyHz: 2.5,
            powerReserveHours: 36.0,
            historicalDailyRateSecPerDay: 0.14,
            thirtyDayEquatorialDriftNauticalMiles: 1.05
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_earnshaw_no520_1795",
            chronometerTitle: "Thomas Earnshaw Box Chronometer No. 520",
            makerName: "Thomas Earnshaw",
            yearCompleted: 1795,
            escapementArchitecture: "Classic English Spring Detent & Fusee",
            thermalCompensation: .bimetallicSplitBrassSteel,
            frequencyHz: 2.0,
            powerReserveHours: 56.0,
            historicalDailyRateSecPerDay: 0.11,
            thirtyDayEquatorialDriftNauticalMiles: 0.83
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_breguet_marine_3196_1818",
            chronometerTitle: "Breguet Horloge Marine No. 3196",
            makerName: "Abraham-Louis Breguet",
            yearCompleted: 1818,
            escapementArchitecture: "Double-Barrel Spring Detent",
            thermalCompensation: .bimetallicSplitBrassSteel,
            frequencyHz: 2.0,
            powerReserveHours: 56.0,
            historicalDailyRateSecPerDay: 0.09,
            thirtyDayEquatorialDriftNauticalMiles: 0.68
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_kullberg_auxiliary_1881",
            chronometerTitle: "Victor Kullberg Greenwich Winner No. 3942",
            makerName: "Victor Kullberg",
            yearCompleted: 1881,
            escapementArchitecture: "Spring Detent with Auxiliary Reverse Balance",
            thermalCompensation: .guillaumeNickelSteelIntegral,
            frequencyHz: 2.0,
            powerReserveHours: 56.0,
            historicalDailyRateSecPerDay: 0.04,
            thirtyDayEquatorialDriftNauticalMiles: 0.30
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_ulysse_nardin_deck_1905",
            chronometerTitle: "Ulysse Nardin Cal. 22 Torpedo Boat Chronometer",
            makerName: "Ulysse Nardin Le Locle",
            yearCompleted: 1905,
            escapementArchitecture: "Guillaume Balance & Palladium Helical Spring",
            thermalCompensation: .guillaumeNickelSteelIntegral,
            frequencyHz: 2.0,
            powerReserveHours: 56.0,
            historicalDailyRateSecPerDay: 0.03,
            thirtyDayEquatorialDriftNauticalMiles: 0.23
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_hamilton_model21_1942",
            chronometerTitle: "Hamilton Model 21 US Navy Chronometer",
            makerName: "Hamilton Watch Co. Lancaster",
            yearCompleted: 1942,
            escapementArchitecture: "Elinvar Extra Helical Spring Detent & Fusee",
            thermalCompensation: .elinvarNivaroxMonometallic,
            frequencyHz: 2.0,
            powerReserveHours: 56.0,
            historicalDailyRateSecPerDay: 0.05,
            thirtyDayEquatorialDriftNauticalMiles: 0.38
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_glashutte_lange_marine_1943",
            chronometerTitle: "A. Lange & Sohne Glashutte Marine Cal. 100",
            makerName: "A. Lange & Sohne",
            yearCompleted: 1943,
            escapementArchitecture: "Spring Detent with Chain Fusee",
            thermalCompensation: .guillaumeNickelSteelIntegral,
            frequencyHz: 2.0,
            powerReserveHours: 56.0,
            historicalDailyRateSecPerDay: 0.04,
            thirtyDayEquatorialDriftNauticalMiles: 0.30
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_zenith_cal135_observatory_1949",
            chronometerTitle: "Zenith Calibre 135 Neuchatel Record",
            makerName: "Ephrem Jobin / Zenith",
            yearCompleted: 1949,
            escapementArchitecture: "Oversized 14mm Guillaume Balance & Breguet Overcoil",
            thermalCompensation: .guillaumeNickelSteelIntegral,
            frequencyHz: 2.5,
            powerReserveHours: 40.0,
            historicalDailyRateSecPerDay: 0.08,
            thirtyDayEquatorialDriftNauticalMiles: 0.60
        ),
        HistoricalMarineChronometerRecord(
            id: "mc_modern_silicon_chronometer_2022",
            chronometerTitle: "Modern Master Chronometer Silicon Calibre",
            makerName: "Swiss Chronometry Laboratory",
            yearCompleted: 2022,
            escapementArchitecture: "Co-Axial / Silicon Free-Sprung Balance",
            thermalCompensation: .thermalOxideSiliconBalance,
            frequencyHz: 3.5,
            powerReserveHours: 72.0,
            historicalDailyRateSecPerDay: 0.02,
            thirtyDayEquatorialDriftNauticalMiles: 0.15
        )
    ]

    /// 计算摆轮-游丝系统在指定工作温度下的线性热漂移、二次中温误差与 60 天航行赤道经度偏差。
    public static func evaluateThermalRateCurve(
        compensationType: BalanceThermalCompensationType,
        ambientTemperatureCelsius: Double,
        lowAdjustmentTempCelsius: Double = 6.0,
        highAdjustmentTempCelsius: Double = 30.0
    ) -> ThermalRateCurveReport {
        let temp = max(-10.0, min(55.0, ambientTemperatureCelsius))
        let midTemp = 0.5 * (lowAdjustmentTempCelsius + highAdjustmentTempCelsius)
        let halfSpan = max(4.0, 0.5 * (highAdjustmentTempCelsius - lowAdjustmentTempCelsius))
        let dtFromMid = temp - midTemp

        let linearCoeffSecPerDayPerC: Double
        let quadraticMiddleTempPeakSecPerDay: Double

        switch compensationType {
        case .uncompensatedBrassSteel:
            // 碳钢游丝热弹性系数主导：约 -10.8 秒/日/°C
            linearCoeffSecPerDayPerC = -10.8
            quadraticMiddleTempPeakSecPerDay = 0.0
        case .bimetallicSplitBrassSteel:
            // 6°C 与 30°C 两点精确校平，但 18°C 中温处出现约 +2.1 秒/日经典拱形误差
            linearCoeffSecPerDayPerC = 0.02
            quadraticMiddleTempPeakSecPerDay = 2.10
        case .guillaumeNickelSteelIntegral:
            // Guillaume 镍钢将二次中温误差压缩至 0.12 秒/日以下
            linearCoeffSecPerDayPerC = 0.008
            quadraticMiddleTempPeakSecPerDay = 0.12
        case .elinvarNivaroxMonometallic:
            linearCoeffSecPerDayPerC = 0.015
            quadraticMiddleTempPeakSecPerDay = 0.28
        case .thermalOxideSiliconBalance:
            linearCoeffSecPerDayPerC = 0.004
            quadraticMiddleTempPeakSecPerDay = 0.04
        }

        let linearTerm = linearCoeffSecPerDayPerC * (temp - 20.0)
        // 二次中温误差在两点校温温度处归零，在中温处达峰值：E_2(T) = Peak * (1 - ((T - T_mid) / halfSpan)^2)
        let normalizedOffset = dtFromMid / halfSpan
        let secondaryTerm = quadraticMiddleTempPeakSecPerDay * (1.0 - normalizedOffset * normalizedOffset)
        let netRate = linearTerm + secondaryTerm

        // 估算 4°C 至 32°C 区间最大走时跨度
        let obsSpan = abs(linearCoeffSecPerDayPerC) * 28.0 + abs(quadraticMiddleTempPeakSecPerDay)
        // 赤道经度换算：地球 24 小时自转 21,600 海里 -> 1 秒误差 = 0.25 海里
        let sixtyDayDriftNm = abs(netRate) * 60.0 * 0.25

        return ThermalRateCurveReport(
            compensationType: compensationType,
            ambientTemperatureCelsius: temp,
            linearThermalRateSecPerDay: linearTerm,
            secondaryMiddleTempErrorSecPerDay: secondaryTerm,
            netThermalRateSecPerDay: netRate,
            observatoryThermalSpanSecPerDay: obsSpan,
            sixtyDayLongitudeErrorNauticalMiles: sixtyDayDriftNm
        )
    }

    /// 评估航海天文钟双轴常平架（Cardan Gimbal）在舰船横摇角下的倾斜姿态隔离与日差抑制效果。
    public static func evaluateMarineGimbalStability(
        shipRollAngleDegrees: Double,
        gimbalPivotFrictionCoeff: Double = 0.04,
        balancePoiseErrorSecPerDayAt90Deg: Double = 6.5
    ) -> MarineGimbalStabilityReport {
        let rollDeg = max(0.0, min(45.0, shipRollAngleDegrees))
        let mu = max(0.005, min(0.25, gimbalPivotFrictionCoeff))
        let poise90 = max(0.1, balancePoiseErrorSecPerDayAt90Deg)

        // 常平架轴承静摩擦与横摇惯性耦合产生的残余倾斜角
        let residualTiltDeg = min(rollDeg, max(0.25, rollDeg * (mu * 1.85)))
        let unstabilizedRate = poise90 * sin(rollDeg * Double.pi / 180.0)
        let stabilizedRate = poise90 * sin(residualTiltDeg * Double.pi / 180.0)
        let attenuation = unstabilizedRate / max(1e-4, stabilizedRate)

        return MarineGimbalStabilityReport(
            shipRollAngleDegrees: rollDeg,
            residualChronometerTiltDegrees: residualTiltDeg,
            unstabilizedTiltRateSecPerDay: unstabilizedRate,
            gimbalStabilizedRateSecPerDay: stabilizedRate,
            attenuationFactor: attenuation
        )
    }
}
