import Foundation

/// 【职责说明】定义精密天文台摆钟的摆杆温度补偿与低气压隔离架构分类。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分水银补偿、双金属栅格、因瓦合金真空罐与主从自由摆机构。
public enum PrecisionPendulumCompensationKind: String, CaseIterable, Sendable, Codable {
    /// 格雷厄姆水银容器向上膨胀补偿摆（Graham Mercury Jar, 1721）。
    case grahamMercuryCompensation
    /// 哈里森黄铜-钢栅格温度补偿摆（Harrison Gridiron, 1726）。
    case harrisonBrassSteelGridiron
    /// 纪尧姆因瓦低膨胀铁镍合金真空罐摆（Invar Vacuum Tank, Riefler）。
    case invarVacuumTank
    /// 肖特主从机电分离自由摆（Shortt-Synchronome Free Pendulum, 1921）。
    case shorttFreePendulumMasterSlave
    /// 费琴科等时悬丝自由摆（Fedchenko Isochronous Suspension, 1957）。
    case fedchenkoIsochronousSuspension

    /// 英文可读摆杆补偿体系名称。
    public var displayName: String {
        switch self {
        case .grahamMercuryCompensation:
            return "Graham Mercury Compensation"
        case .harrisonBrassSteelGridiron:
            return "Harrison Brass-Steel Gridiron"
        case .invarVacuumTank:
            return "Invar Alloy Vacuum Tank"
        case .shorttFreePendulumMasterSlave:
            return "Shortt Master-Slave Free Pendulum"
        case .fedchenkoIsochronousSuspension:
            return "Fedchenko Isochronous Suspension"
        }
    }
}

/// 【职责说明】封装世界著名天文台精密摆钟与大气压驱动空气钟的计量档案规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】历史计量保真原则：记录年代、补偿架构、真空罐气压、摆动半弧度与实测天文台年漂移。
public struct PrecisionPendulumRegulatorRecord: Identifiable, Sendable, Codable, Equatable {
    /// 摆钟档案唯一标识。
    public let id: String
    /// 摆钟英文名称。
    public let regulatorTitle: String
    /// 发明人或制钟厂名称。
    public let makerName: String
    /// 建成或投入天文台服役年份。
    public let yearCompleted: Int
    /// 摆杆补偿架构类型。
    public let compensationKind: PrecisionPendulumCompensationKind
    /// 标称摆动半振幅（度，例如 1.0° 至 2.5°）。
    public let semiArcAmplitudeDegrees: Double
    /// 摆锤质量（千克）。
    public let bobMassKilograms: Double
    /// 密封罐内工作气压（毫米汞柱 mmHg，常压为 760，真空罐约 30–600）。
    public let enclosurePressureMmHg: Double
    /// 历史实测日差精度（秒/日）。
    public let documentedDailyAccuracySeconds: Double
    /// 历史实测年误差（秒/年）。
    public let documentedAnnualErrorSeconds: Double

    /// 初始化精密摆钟档案条目。
    public init(
        id: String,
        regulatorTitle: String,
        makerName: String,
        yearCompleted: Int,
        compensationKind: PrecisionPendulumCompensationKind,
        semiArcAmplitudeDegrees: Double,
        bobMassKilograms: Double,
        enclosurePressureMmHg: Double,
        documentedDailyAccuracySeconds: Double,
        documentedAnnualErrorSeconds: Double
    ) {
        self.id = id
        self.regulatorTitle = regulatorTitle
        self.makerName = makerName
        self.yearCompleted = yearCompleted
        self.compensationKind = compensationKind
        self.semiArcAmplitudeDegrees = semiArcAmplitudeDegrees
        self.bobMassKilograms = bobMassKilograms
        self.enclosurePressureMmHg = enclosurePressureMmHg
        self.documentedDailyAccuracySeconds = documentedDailyAccuracySeconds
        self.documentedAnnualErrorSeconds = documentedAnnualErrorSeconds
    }
}

/// 【职责说明】封装单摆圆弧误差（Circular Error）、气压浮力效应与 WGS-84 纬度海拔重力变化引发的综合日差报告。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】误差预算分解原则：将圆弧非线性、大气压浮力、热膨胀与重力加速度四个误差源独立量化。
public struct PendulumErrorBudgetReport: Sendable, Codable, Equatable {
    /// 椭圆积分圆弧误差导致的走慢量（秒/日，正值表示偏慢）。
    public let circularErrorLossSecPerDay: Double
    /// 大气压偏离参考值引起浮力与空气附加质量导致的日差（秒/日）。
    public let barometricRateDriftSecPerDay: Double
    /// 摆杆热膨胀导致的日差（秒/日）。
    public let thermalExpansionRateSecPerDay: Double
    /// 当地纬度与海拔重力加速度 $g(\phi, h)$（米/秒²）。
    public let localGravityMps2: Double
    /// 相对标准重力 $g_0 = 9.80665$ 导致的重力日差（秒/日）。
    public let gravityRateOffsetSecPerDay: Double
    /// 在当地重力下实现精确 1.0 秒半周期所需的理论单摆等效摆长（毫米）。
    public let exactSecondsPendulumLengthMm: Double

    /// 初始化单摆误差预算报告。
    public init(
        circularErrorLossSecPerDay: Double,
        barometricRateDriftSecPerDay: Double,
        thermalExpansionRateSecPerDay: Double,
        localGravityMps2: Double,
        gravityRateOffsetSecPerDay: Double,
        exactSecondsPendulumLengthMm: Double
    ) {
        self.circularErrorLossSecPerDay = circularErrorLossSecPerDay
        self.barometricRateDriftSecPerDay = barometricRateDriftSecPerDay
        self.thermalExpansionRateSecPerDay = thermalExpansionRateSecPerDay
        self.localGravityMps2 = localGravityMps2
        self.gravityRateOffsetSecPerDay = gravityRateOffsetSecPerDay
        self.exactSecondsPendulumLengthMm = exactSecondsPendulumLengthMm
    }
}

/// 【职责说明】封装积家 Atmos 空气钟氯乙烷（Ethyl Chloride）波纹管温差储能热力学评估结果。
/// 【设计模式】热力学分析对象（Thermodynamics DTO）。
/// 【设计原则】能量守恒原则：估算 1°C 环境温差引起的饱和蒸汽压变化与等效发条上链小时数。
public struct AtmosBellowsHarvestReport: Sendable, Codable, Equatable {
    /// 环境日温差幅度（摄氏度）。
    public let temperatureSwingCelsius: Double
    /// 氯乙烷密闭腔饱和蒸汽压变化量（帕斯卡）。
    public let vaporPressureDeltaPascals: Double
    /// 波纹管主链条产生的净机械上链功（毫焦耳）。
    public let harvestedMechanicalWorkMilliJoules: Double
    /// 单次温差循环换算的等效持续运行时间（小时）。
    public let equivalentAutonomyHours: Double

    /// 初始化空气钟温差储能报告。
    public init(
        temperatureSwingCelsius: Double,
        vaporPressureDeltaPascals: Double,
        harvestedMechanicalWorkMilliJoules: Double,
        equivalentAutonomyHours: Double
    ) {
        self.temperatureSwingCelsius = temperatureSwingCelsius
        self.vaporPressureDeltaPascals = vaporPressureDeltaPascals
        self.harvestedMechanicalWorkMilliJoules = harvestedMechanicalWorkMilliJoules
        self.equivalentAutonomyHours = equivalentAutonomyHours
    }
}

/// 【职责说明】精密天文台摆钟档案、椭圆积分圆弧误差、气压浮力、WGS-84 重力摆长与 Atmos 温差储能引擎。
/// 【设计模式】无状态领域计量引擎（Stateless Metrological Engine）。
/// 【设计原则】物理第一性原理：采用完整一阶/二阶圆弧级数、Somigliana 正常重力公式与热膨胀线系数。
public enum PendulumPrecisionClocksShorttRieflerAndAtmosphericEngine: Sendable {
    /// 标准重力加速度 $g_0$（米/秒²）。
    public static let standardGravityMps2: Double = 9.80665

    /// 10 座精密天文台与博物馆级摆钟档案库。
    public static let historicalRegulators: [PrecisionPendulumRegulatorRecord] = [
        PrecisionPendulumRegulatorRecord(
            id: "pend_huygens_cycloidal_1657",
            regulatorTitle: "Christiaan Huygens Cycloidal Cheek Clock",
            makerName: "Christiaan Huygens & Salomon Coster",
            yearCompleted: 1657,
            compensationKind: .harrisonBrassSteelGridiron,
            semiArcAmplitudeDegrees: 14.0,
            bobMassKilograms: 0.45,
            enclosurePressureMmHg: 760.0,
            documentedDailyAccuracySeconds: 12.0,
            documentedAnnualErrorSeconds: 4380.0
        ),
        PrecisionPendulumRegulatorRecord(
            id: "pend_graham_deadbeat_1721",
            regulatorTitle: "George Graham Greenwich Transit Regulator",
            makerName: "George Graham",
            yearCompleted: 1721,
            compensationKind: .grahamMercuryCompensation,
            semiArcAmplitudeDegrees: 2.2,
            bobMassKilograms: 4.8,
            enclosurePressureMmHg: 760.0,
            documentedDailyAccuracySeconds: 0.35,
            documentedAnnualErrorSeconds: 128.0
        ),
        PrecisionPendulumRegulatorRecord(
            id: "pend_harrison_gridiron_1726",
            regulatorTitle: "John Harrison Lignum-Vitae Gridiron Regulator",
            makerName: "John Harrison",
            yearCompleted: 1726,
            compensationKind: .harrisonBrassSteelGridiron,
            semiArcAmplitudeDegrees: 4.5,
            bobMassKilograms: 2.1,
            enclosurePressureMmHg: 760.0,
            documentedDailyAccuracySeconds: 0.08,
            documentedAnnualErrorSeconds: 29.0
        ),
        PrecisionPendulumRegulatorRecord(
            id: "pend_shelton_royal_society_1760",
            regulatorTitle: "John Shelton Royal Society Expedition Regulator",
            makerName: "John Shelton",
            yearCompleted: 1760,
            compensationKind: .grahamMercuryCompensation,
            semiArcAmplitudeDegrees: 1.8,
            bobMassKilograms: 5.2,
            enclosurePressureMmHg: 760.0,
            documentedDailyAccuracySeconds: 0.18,
            documentedAnnualErrorSeconds: 65.0
        ),
        PrecisionPendulumRegulatorRecord(
            id: "pend_breguet_double_1820",
            regulatorTitle: "Breguet Double-Pendulum Sympathetic Regulator",
            makerName: "Abraham-Louis Breguet",
            yearCompleted: 1820,
            compensationKind: .harrisonBrassSteelGridiron,
            semiArcAmplitudeDegrees: 2.0,
            bobMassKilograms: 6.4,
            enclosurePressureMmHg: 760.0,
            documentedDailyAccuracySeconds: 0.12,
            documentedAnnualErrorSeconds: 44.0
        ),
        PrecisionPendulumRegulatorRecord(
            id: "pend_riefler_type_a_1893",
            regulatorTitle: "Sigmund Riefler Type A Vacuum Observatory Clock",
            makerName: "Clemens Riefler Munich",
            yearCompleted: 1893,
            compensationKind: .invarVacuumTank,
            semiArcAmplitudeDegrees: 1.5,
            bobMassKilograms: 7.2,
            enclosurePressureMmHg: 600.0,
            documentedDailyAccuracySeconds: 0.01,
            documentedAnnualErrorSeconds: 3.65
        ),
        PrecisionPendulumRegulatorRecord(
            id: "pend_leroy_no1185_paris_1908",
            regulatorTitle: "Leroy No. 1185 Paris Observatory Master Clock",
            makerName: "L. Leroy & Cie Paris",
            yearCompleted: 1908,
            compensationKind: .invarVacuumTank,
            semiArcAmplitudeDegrees: 1.4,
            bobMassKilograms: 6.8,
            enclosurePressureMmHg: 620.0,
            documentedDailyAccuracySeconds: 0.008,
            documentedAnnualErrorSeconds: 2.9
        ),
        PrecisionPendulumRegulatorRecord(
            id: "pend_shortt_no3_greenwich_1924",
            regulatorTitle: "Shortt-Synchronome No. 3 Free Pendulum (Greenwich)",
            makerName: "William Hamilton Shortt & Frank Hope-Jones",
            yearCompleted: 1924,
            compensationKind: .shorttFreePendulumMasterSlave,
            semiArcAmplitudeDegrees: 0.85,
            bobMassKilograms: 6.35,
            enclosurePressureMmHg: 30.0,
            documentedDailyAccuracySeconds: 0.002,
            documentedAnnualErrorSeconds: 0.73
        ),
        PrecisionPendulumRegulatorRecord(
            id: "pend_fedchenko_achf3_1957",
            regulatorTitle: "Fedchenko AChF-3 Isochronous Observatory Clock",
            makerName: "Feodosy M. Fedchenko",
            yearCompleted: 1957,
            compensationKind: .fedchenkoIsochronousSuspension,
            semiArcAmplitudeDegrees: 1.2,
            bobMassKilograms: 5.5,
            enclosurePressureMmHg: 25.0,
            documentedDailyAccuracySeconds: 0.0005,
            documentedAnnualErrorSeconds: 0.18
        ),
        PrecisionPendulumRegulatorRecord(
            id: "pend_jlc_atmos_561_1928",
            regulatorTitle: "Jaeger-LeCoultre Atmos Torsion Pendulum",
            makerName: "Jean-Leon Reutter & Jaeger-LeCoultre",
            yearCompleted: 1928,
            compensationKind: .invarVacuumTank,
            semiArcAmplitudeDegrees: 270.0,
            bobMassKilograms: 0.24,
            enclosurePressureMmHg: 760.0,
            documentedDailyAccuracySeconds: 1.5,
            documentedAnnualErrorSeconds: 547.0
        )
    ]

    /// 计算精密单摆在指定半振幅、气压偏差、温差与地理纬度/海拔下的四维误差预算与秒摆理论长度。
    public static func evaluatePendulumErrorBudget(
        semiArcDegrees: Double,
        barometricDeltaMmHg: Double,
        temperatureDeltaCelsius: Double,
        rodThermalCoeffPpmPerC: Double = 1.2,
        latitudeDegrees: Double = 51.4769,
        altitudeMeters: Double = 46.0
    ) -> PendulumErrorBudgetReport {
        let thetaRad = max(0.0, min(35.0, semiArcDegrees)) * Double.pi / 180.0
        // 椭圆积分展开：ΔT/T ≈ (theta^2 / 16) + (11 * theta^4 / 3072)
        let fracLoss = (thetaRad * thetaRad) / 16.0 + (11.0 * pow(thetaRad, 4.0)) / 3072.0
        let circularLossSecPerDay = fracLoss * 86_400.0

        // 气压升高 1 mmHg 使黄铜/因瓦摆锤浮力与附加空气质量增加，走慢约 0.014 秒/日
        let baroDriftSecPerDay = -0.014 * barometricDeltaMmHg

        // 热膨胀 ΔL/L = alpha * ΔT -> ΔT_period / T = 0.5 * alpha * ΔT（走慢为负）
        let thermalRateSecPerDay = -0.5 * (rodThermalCoeffPpmPerC * 1e-6) * temperatureDeltaCelsius * 86_400.0

        // Somigliana WGS-84 正常重力公式 + 自由空气海拔梯度 (-3.086e-6 m/s^2 per m)
        let latRad = max(-90.0, min(90.0, latitudeDegrees)) * Double.pi / 180.0
        let sinLat = sin(latRad)
        let sin2Lat = sin(2.0 * latRad)
        let gSeaLevel = 9.780327 * (1.0 + 0.0053024 * sinLat * sinLat - 0.0000058 * sin2Lat * sin2Lat)
        let gLocal = max(9.70, gSeaLevel - 3.086e-6 * max(0.0, altitudeMeters))

        // 重力变化引起日差：ΔRate ≈ 0.5 * ((gLocal - g0) / g0) * 86400
        let gravRateSecPerDay = 0.5 * ((gLocal - standardGravityMps2) / standardGravityMps2) * 86_400.0

        // 秒摆（半周期 1.0 秒，全周期 2.0 秒）等效摆长 L = g / pi^2（毫米）
        let secondsLengthMm = (gLocal / (Double.pi * Double.pi)) * 1000.0

        return PendulumErrorBudgetReport(
            circularErrorLossSecPerDay: circularLossSecPerDay,
            barometricRateDriftSecPerDay: baroDriftSecPerDay,
            thermalExpansionRateSecPerDay: thermalRateSecPerDay,
            localGravityMps2: gLocal,
            gravityRateOffsetSecPerDay: gravRateSecPerDay,
            exactSecondsPendulumLengthMm: secondsLengthMm
        )
    }

    /// 评估积家 Atmos 空气钟在给定环境温差（15°C 至 30°C 区间）下的氯乙烷蒸汽压机械储能与续航小时数。
    public static func evaluateAtmosBellowsHarvest(
        temperatureSwingCelsius: Double,
        meanAmbientCelsius: Double = 20.0
    ) -> AtmosBellowsHarvestReport {
        let dT = max(0.0, min(15.0, temperatureSwingCelsius))
        let baseTemp = max(10.0, min(32.0, meanAmbientCelsius))
        // 氯乙烷在 20°C 附近饱和蒸汽压斜率约 dP/dT ≈ 4.6 kPa/°C
        let slopePaPerC = 4600.0 * (1.0 + 0.032 * (baseTemp - 20.0))
        let deltaPressurePa = slopePaPerC * dT

        // 波纹管有效截面与行程综合机械储能（1°C 约储备 48 小时运行所需微瓦级机械功 ≈ 2.2 mJ）
        let workMilliJoules = 2.2 * dT * (slopePaPerC / 4600.0)
        let autonomyHours = workMilliJoules * (48.0 / 2.2)

        return AtmosBellowsHarvestReport(
            temperatureSwingCelsius: dT,
            vaporPressureDeltaPascals: deltaPressurePa,
            harvestedMechanicalWorkMilliJoules: workMilliJoules,
            equivalentAutonomyHours: autonomyHours
        )
    }
}
