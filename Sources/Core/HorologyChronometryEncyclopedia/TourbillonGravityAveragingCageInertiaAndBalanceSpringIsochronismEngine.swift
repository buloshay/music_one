import Foundation

/// 陀飞轮旋转拓扑构型枚举，涵盖宝玑传统单轴、倾斜 30° 单轴、双轴与三轴球形陀飞轮。
/// 【职责说明】定义不同陀飞轮架构的旋转轴数、主框架旋转周期、笼架质量因子及对静态六方位重力位差的消除能力。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】单一职责原则（SRP），将复杂陀飞轮机械拓扑特征封装为只读物理常量。
public enum TourbillonTopologyArchitecture: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 传统 60 秒单轴水平陀飞轮（Abraham-Louis Breguet 1801，仅消除垂直四方位偏心误差）。
    case singleAxis60Sec = "SINGLE_AXIS_60S"
    /// 倾斜 30° 单轴高速陀飞轮（如 Greubel Forsey 24s / 30° 倾角，兼顾水平与垂直方位）。
    case inclined30DegFast = "INCLINED_30_DEG"
    /// 双轴立体陀飞轮（外框 60s + 内框 24s，三维全空间重力匀化）。
    case biAxialSpherical = "BI_AXIAL_SPHERICAL"
    /// 三轴球形陀飞轮（3 组独立周期框架，全姿态零净重力偏心矢量）。
    case triAxialGyrotourbillon = "TRI_AXIAL_GYRO"

    /// 返回用户界面可读英文架构名称。
    public var displayName: String {
        switch self {
        case .singleAxis60Sec: return "Breguet Single-Axis (60s)"
        case .inclined30DegFast: return "Inclined 30-Deg Fast (24s)"
        case .biAxialSpherical: return "Bi-Axial Spherical (60s/24s)"
        case .triAxialGyrotourbillon: return "Tri-Axial Gyrotourbillon"
        }
    }

    /// 返回主旋转框架完整公转一圈周期（秒）。
    public var primaryCagePeriodSeconds: Double {
        switch self {
        case .singleAxis60Sec: return 60.0
        case .inclined30DegFast: return 24.0
        case .biAxialSpherical: return 60.0
        case .triAxialGyrotourbillon: return 60.0
        }
    }

    /// 返回典型框架倾斜角度（度）。
    public var cageInclinationDegrees: Double {
        switch self {
        case .singleAxis60Sec: return 0.0
        case .inclined30DegFast: return 30.0
        case .biAxialSpherical: return 90.0
        case .triAxialGyrotourbillon: return 90.0
        }
    }
}

/// 陀飞轮框架材料枚举，对比传统精钢、5 级钛合金、轻质铝镁合金与碳纤维复合材料。
/// 【职责说明】提供密度与相对转动惯量系数，用于量化每半拍框架启停消耗的主发条能量占比。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】开闭原则（OCP），新航空材料可直接追加枚举成员。
public enum TourbillonCageMaterial: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 传统手工倒角精钢框架（密度 7.85 g/cm³，惯量最高但抛光视觉典雅）。
    case hardenedSteel = "HARDENED_STEEL"
    /// 5 级钛合金框架（Grade 5 Titanium，密度 4.43 g/cm³，现代高振频首选）。
    case grade5Titanium = "GRADE_5_TITANIUM"
    /// 航空铝锂合金框架（密度 2.70 g/cm³，超低启动惯量）。
    case aerospaceAluminum = "AEROSPACE_ALUMINUM"
    /// 高模量锻造碳纤维框架（密度 1.55 g/cm³，极限减重）。
    case forgedCarbonComposite = "FORGED_CARBON"

    /// 返回英文材料名称。
    public var displayName: String {
        switch self {
        case .hardenedSteel: return "Hand-Beveled Steel (7.85 g/cm3)"
        case .grade5Titanium: return "Grade 5 Titanium (4.43 g/cm3)"
        case .aerospaceAluminum: return "Aerospace Aluminum (2.70 g/cm3)"
        case .forgedCarbonComposite: return "Forged Carbon (1.55 g/cm3)"
        }
    }

    /// 返回材料体积密度（g/cm³）。
    public var densityGramsPerCubicCm: Double {
        switch self {
        case .hardenedSteel: return 7.85
        case .grade5Titanium: return 4.43
        case .aerospaceAluminum: return 2.70
        case .forgedCarbonComposite: return 1.55
        }
    }
}

/// 陀飞轮重力位差匀化与框架惯量能耗综合评估报告结构体。
/// 【职责说明】报告静态摆轮在 6 方位下的原始最大位差、开启陀飞轮后的残余平均位差、重力匀化效率、框架启停瞬时惯量功耗占比及预测动力储存折减。
/// 【设计模式】数据传输对象（DTO）。
/// 【设计原则】接口隔离原则（ISP），同时量化精度收益与能量代价，揭示陀飞轮真实物理权衡。
public struct TourbillonGravityAndInertiaAudit: Sendable, Equatable {
    /// 陀飞轮拓扑架构。
    public let architecture: TourbillonTopologyArchitecture
    /// 陀飞轮框架材料。
    public let cageMaterial: TourbillonCageMaterial
    /// 无陀飞轮时的最大静态垂直位差（秒/天）。
    public let baselineVerticalPoiseErrorSecPerDay: Double
    /// 启用陀飞轮后全空间 6 方位平均残余日差极差（秒/天）。
    public let residualPoiseErrorSecPerDay: Double
    /// 重力位差消除效率（%，0...100%）。
    public let gravityAveragingEfficiencyPercent: Double
    /// 框架单次步进加速转动惯量（mg·mm²）。
    public let cageMomentOfInertiaMgMm2: Double
    /// 每次擒纵解锁带动框架启停消耗的能量占总发条冲量的百分比（%）。
    public let cageAccelerationEnergyTaxPercent: Double
    /// 相对同等发条盒非陀飞轮机芯的等效动力储存保持率（%）。
    public let powerReserveRetentionPercent: Double

    /// 初始化陀飞轮重力位差与惯量能耗评估报告。
    public init(
        architecture: TourbillonTopologyArchitecture,
        cageMaterial: TourbillonCageMaterial,
        baselineVerticalPoiseErrorSecPerDay: Double,
        residualPoiseErrorSecPerDay: Double,
        gravityAveragingEfficiencyPercent: Double,
        cageMomentOfInertiaMgMm2: Double,
        cageAccelerationEnergyTaxPercent: Double,
        powerReserveRetentionPercent: Double
    ) {
        self.architecture = architecture
        self.cageMaterial = cageMaterial
        self.baselineVerticalPoiseErrorSecPerDay = baselineVerticalPoiseErrorSecPerDay
        self.residualPoiseErrorSecPerDay = residualPoiseErrorSecPerDay
        self.gravityAveragingEfficiencyPercent = gravityAveragingEfficiencyPercent
        self.cageMomentOfInertiaMgMm2 = cageMomentOfInertiaMgMm2
        self.cageAccelerationEnergyTaxPercent = cageAccelerationEnergyTaxPercent
        self.powerReserveRetentionPercent = powerReserveRetentionPercent
    }
}

/// 陀飞轮重力位差匀化、框架转动惯量与摆轮游丝等时性物理引擎。
/// 【职责说明】基于 Grossmann 摆轮质心偏心位差方程、单/双/三轴陀飞轮方位积分衰减模型以及步进式框架角加速度动能方程，评估不同陀飞轮结构与轻量化材料在 18,000–36,000 vph 振频下的走时收益与动储代价。
/// 【设计模式】无状态纯函数钟表力学引擎（Stateless Horological Mechanics Solver）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），逻辑可严格复现。
public enum TourbillonGravityAveragingCageInertiaAndBalanceSpringIsochronismEngine: Sendable {
    /// 评估指定陀飞轮构型、框架材料、摆轮质心偏心量与振频下的重力位差消除效果与启停惯量能耗。
    /// - Parameters:
    ///   - architecture: 陀飞轮旋转拓扑构型。
    ///   - cageMaterial: 框架制造材料。
    ///   - balancePoiseEccentricityMicrons: 摆轮质心偏离轴心的静态偏心距（微米，精密微调通常 0.5–3.0 µm）。
    ///   - balanceAmplitudeDegrees: 摆轮半振幅（度，经典 270°–310°；Grossmann 理论指出 220° 处一阶贝塞尔函数 $J_1(\theta_0)$ 为零点）。
    ///   - frequencyVph: 机芯每小时摆动次数（18,000 / 21,600 / 28,800 / 36,000 vph）。
    /// - Returns: `TourbillonGravityAndInertiaAudit` 综合力学评估报告。
    public static func evaluateTourbillonMechanics(
        architecture: TourbillonTopologyArchitecture,
        cageMaterial: TourbillonCageMaterial,
        balancePoiseEccentricityMicrons: Double = 1.5,
        balanceAmplitudeDegrees: Double = 285.0,
        frequencyVph: Double = 21_600.0
    ) -> TourbillonGravityAndInertiaAudit {
        let ecc = max(0.05, balancePoiseEccentricityMicrons)
        let ampRad = max(120.0, min(330.0, balanceAmplitudeDegrees)) * Double.pi / 180.0
        let beatsPerSec = max(2.0, frequencyVph / 3600.0)

        // Grossmann 垂直方位偏心日差近似模型：proportional to ecc * J1(theta0) / theta0
        // 220° (3.8317 rad) 为第一零点，此处静偏心灵敏度趋近 0
        let j1Approx = besselJ1Approximation(ampRad)
        let baselineVerticalSecPerDay = abs(14.8 * ecc * (j1Approx / ampRad) * (5.0 / beatsPerSec))

        // 不同陀飞轮拓扑在 6 方位平均后的残余重力误差抑制比
        let residualMultiplier: Double
        let structuralComplexityInertiaFactor: Double
        switch architecture {
        case .singleAxis60Sec:
            // 单轴仅彻底匀化 4 个垂直方位，对水平两方位与斜向姿态仍保留约 18% 残余分量
            residualMultiplier = 0.18
            structuralComplexityInertiaFactor = 1.00
        case .inclined30DegFast:
            residualMultiplier = 0.08
            structuralComplexityInertiaFactor = 1.25
        case .biAxialSpherical:
            residualMultiplier = 0.03
            structuralComplexityInertiaFactor = 1.85
        case .triAxialGyrotourbillon:
            residualMultiplier = 0.01
            structuralComplexityInertiaFactor = 2.45
        }

        let residualErr = baselineVerticalSecPerDay * residualMultiplier
        let efficiencyPct = (1.0 - residualMultiplier) * 100.0

        // 标准 12 mm 精钢单轴框架转动惯量约 9.2 mg·mm²，按密度比与多轴嵌套因子缩放
        let densityRatio = cageMaterial.densityGramsPerCubicCm / TourbillonCageMaterial.hardenedSteel.densityGramsPerCubicCm
        let cageInertiaMgMm2 = 9.2 * densityRatio * structuralComplexityInertiaFactor

        // 每次擒纵脉冲推进框架步进角 deltaTheta = 2*pi / (period * beatsPerSec)
        // 启动动能正比于 J * (omega_step)^2 * beatsPerSec
        let freqRatio = beatsPerSec / 6.0 // 以 21,600 vph (6 bps) 为基准
        let speedMultiplier = 60.0 / max(12.0, architecture.primaryCagePeriodSeconds)
        let rawTaxPct = 6.5 * (cageInertiaMgMm2 / 9.2) * pow(freqRatio, 1.35) * sqrt(speedMultiplier)
        let clampedTaxPct = max(1.2, min(48.0, rawTaxPct))
        let retentionPct = max(45.0, 100.0 - clampedTaxPct)

        return TourbillonGravityAndInertiaAudit(
            architecture: architecture,
            cageMaterial: cageMaterial,
            baselineVerticalPoiseErrorSecPerDay: baselineVerticalSecPerDay,
            residualPoiseErrorSecPerDay: residualErr,
            gravityAveragingEfficiencyPercent: efficiencyPct,
            cageMomentOfInertiaMgMm2: cageInertiaMgMm2,
            cageAccelerationEnergyTaxPercent: clampedTaxPct,
            powerReserveRetentionPercent: retentionPct
        )
    }

    /// 计算摆轮游丝在给定半振幅下的 Caspari 游丝刚度等时性误差与 Grossmann 220° 零点偏离量。
    /// - Parameters:
    ///   - amplitudeDegrees: 当前摆轮半振幅（度，180°...320°）。
    ///   - isBreguetOvercoil: 是否采用宝玑 Phillips 终端曲线上绕游丝（大幅抑制同心呼吸偏心）。
    /// - Returns: 元组（等时性日差偏移 `isochronismRateErrorSecPerDay`、相对 Grossmann 220° 最佳零点偏离 `grossmannOffsetDegrees`）。
    public static func evaluateBalanceSpringIsochronism(
        amplitudeDegrees: Double,
        isBreguetOvercoil: Bool
    ) -> (isochronismRateErrorSecPerDay: Double, grossmannOffsetDegrees: Double) {
        let amp = max(120.0, min(340.0, amplitudeDegrees))
        let grossmannZeroDeg = 219.54 // 3.8317 rad
        let offset = amp - grossmannZeroDeg
        // 平游丝在低振幅（< 220°）与高振幅（> 300°）间呈现更陡峭的二次等时性漂移
        let curvatureCoeff = isBreguetOvercoil ? 0.00028 : 0.00145
        let rateErr = curvatureCoeff * (amp - 270.0) * (amp - 270.0) - (isBreguetOvercoil ? 0.15 : 0.85)
        return (rateErr, offset)
    }

    /// 计算一阶第一类贝塞尔函数 $J_1(x)$ 的高精度多项式展开近似（适用于 $0 \le x \le 6.5$）。
    private static func besselJ1Approximation(_ x: Double) -> Double {
        let halfX = x * 0.5
        var term = halfX
        var sum = term
        let negHalfX2 = -(halfX * halfX)
        for k in 1...10 {
            term *= negHalfX2 / Double(k * (k + 1))
            sum += term
        }
        return sum
    }
}
