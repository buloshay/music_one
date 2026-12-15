import Foundation

/// 表壳防水认证标准枚举，区分日常 ISO 22810 与专业潜水 ISO 6425 规范。
/// 【职责说明】定义不同防水等级对应的静水压测试倍系数、冷凝检验要求与最低水深门槛。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】单一职责原则（SRP），将国际钟表防水认证规范结构化封装。
public enum WatchWaterResistanceStandard: String, CaseIterable, Sendable, Equatable, Hashable {
    /// ISO 22810 日常防水表标准（30 m / 50 m / 100 m，抽样检测）。
    case iso22810Everyday = "ISO_22810"
    /// ISO 6425 专业潜水表标准（>= 100 m，每枚表须经 125% 过压测试、热冲击与防磁检验）。
    case iso6425Divers = "ISO_6425"
    /// 饱和潜水深海标准（>= 300 m，须配置氦气排阀或全封闭抗氦表壳）。
    case saturationDeepSea = "SATURATION_DEEP_SEA"

    /// 返回用户界面可读英文标准名称。
    public var displayName: String {
        switch self {
        case .iso22810Everyday: return "ISO 22810 Everyday WR"
        case .iso6425Divers: return "ISO 6425 Certified Diver"
        case .saturationDeepSea: return "Saturation Deep-Sea (He-Safe)"
        }
    }

    /// 返回认证测试所需的静水压安全过压倍数。
    public var testOverpressureMultiplier: Double {
        switch self {
        case .iso22810Everyday: return 1.0
        case .iso6425Divers: return 1.25
        case .saturationDeepSea: return 1.25
        }
    }
}

/// 密封圈弹性体材料枚举，涵盖丁腈橡胶 NBR、氟橡胶 FKM/Viton 与聚四氟乙烯 PTFE。
/// 【职责说明】描述常见钟表底盖与表冠密封圈的硬度、压缩永久变形率、耐温上限与氦气渗透率。
/// 【设计模式】值类型枚举（Value Enum），提供只读材料力学属性。
/// 【设计原则】开闭原则（OCP），新弹性体配方可独立扩展。
public enum WatchGasketElastomer: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 丁腈橡胶（NBR 70 Shore A），成本低但抗臭氧老化能力有限。
    case nitrileNBR = "NITRILE_NBR"
    /// 氟橡胶（FKM / Viton 75 Shore A），耐海水、耐汗液与高低温性能优异。
    case fluoroelastomerFKM = "FLUOROELASTOMER_FKM"
    /// 全氟醚橡胶（FFKM），顶级耐化学腐蚀与超低压缩永久变形。
    case perfluoroelastomerFFKM = "PERFLUOROELASTOMER_FFKM"
    /// 聚四氟乙烯（PTFE / Hytrel），常用于蓝宝石表镜高压硬质压装密封圈。
    case ptfeCrystalRing = "PTFE_CRYSTAL_RING"

    /// 返回英文材料名称。
    public var displayName: String {
        switch self {
        case .nitrileNBR: return "Nitrile Rubber (NBR 70A)"
        case .fluoroelastomerFKM: return "Fluoroelastomer (FKM / Viton)"
        case .perfluoroelastomerFFKM: return "Perfluoroelastomer (FFKM)"
        case .ptfeCrystalRing: return "PTFE / Hytrel Crystal Gasket"
        }
    }

    /// 返回标称杨氏模量（MPa）。
    public var youngsModulusMPa: Double {
        switch self {
        case .nitrileNBR: return 6.8
        case .fluoroelastomerFKM: return 8.9
        case .perfluoroelastomerFFKM: return 11.4
        case .ptfeCrystalRing: return 420.0
        }
    }

    /// 返回建议更换保养周期（年）。
    public var serviceIntervalYears: Double {
        switch self {
        case .nitrileNBR: return 2.5
        case .fluoroelastomerFKM: return 5.0
        case .perfluoroelastomerFFKM: return 8.0
        case .ptfeCrystalRing: return 10.0
        }
    }

    /// 返回氦气相对渗透系数（无量纲，数值越低越抗饱和潜水氦气渗入）。
    public var heliumPermeabilityIndex: Double {
        switch self {
        case .nitrileNBR: return 1.0
        case .fluoroelastomerFKM: return 0.58
        case .perfluoroelastomerFFKM: return 0.42
        case .ptfeCrystalRing: return 0.25
        }
    }
}

/// 抗磁架构枚举，区分传统软铁法拉第笼与现代非铁磁硅游丝方案。
/// 【职责说明】定义不同抗磁表壳与机芯方案的屏蔽原理、磁饱和上限与典型认证等级。
/// 【设计模式】策略枚举（Strategy Enum）。
/// 【设计原则】单一职责原则（SRP），将物理屏蔽模型与机芯材料耐磁限度解耦。
public enum WatchAntimagneticArchitecture: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 标准不锈钢表壳 + Nivarox 合金游丝（ISO 764 基础防磁约 60 Gauss / 4,800 A/m）。
    case standardNivarox = "STANDARD_NIVAROX"
    /// 软铁内壳法拉第笼（如 Milgauss / Ingenieur，约 1,000 Gauss / 80,000 A/m）。
    case softIronFaradayCage = "SOFT_IRON_FARADAY_CAGE"
    /// 高镍坡莫合金（Mu-Metal）双层磁屏蔽内壳（约 2,000 Gauss）。
    case muMetalDualShield = "MU_METAL_DUAL_SHIELD"
    /// 非铁磁硅游丝（Si14）+ Nivagauss 钛合金摆轴（METAS Master Chronometer 15,000 Gauss / 1.5 Tesla）。
    case siliconNonFerromagnetic = "SILICON_NON_FERROMAGNETIC"

    /// 返回英文架构名称。
    public var displayName: String {
        switch self {
        case .standardNivarox: return "Standard Nivarox (ISO 764)"
        case .softIronFaradayCage: return "Soft-Iron Faraday Cage"
        case .muMetalDualShield: return "Mu-Metal Dual Shield"
        case .siliconNonFerromagnetic: return "Silicon + Non-Ferromagnetic (METAS)"
        }
    }

    /// 返回机芯本征日差失效临界磁场强度（高斯 Gauss）。
    public var movementFailureThresholdGauss: Double {
        switch self {
        case .standardNivarox: return 65.0
        case .softIronFaradayCage: return 65.0
        case .muMetalDualShield: return 65.0
        case .siliconNonFerromagnetic: return 16000.0
        }
    }
}

/// 表壳静水压、蓝宝石表镜挠度与密封圈压缩力学评估报告结构体。
/// 【职责说明】汇总深度静水压、过压试验载荷、蓝宝石圆形薄板中心挠度与弯曲应力、O-ring 压缩比与安全余量。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】接口隔离原则（ISP），输出清晰的分项力学指标与认证通过结论。
public struct WatchCaseHydrostaticAudit: Sendable, Equatable {
    /// 目标标称水深（米）。
    public let ratedDepthMeters: Double
    /// 静水表压（巴 bar）。
    public let hydrostaticGaugePressureBar: Double
    /// 按标准过压倍数折算的试验表压（巴 bar）。
    public let testPressureBar: Double
    /// 蓝宝石表镜中心弹性挠度（微米）。
    public let crystalCenterDeflectionMicrons: Double
    /// 蓝宝石表镜最大拉应力（MPa，合成蓝宝石弯曲断裂模量约 400–550 MPa）。
    public let crystalMaxBendingStressMPa: Double
    /// 表镜断裂安全系数（安全建议 >= 3.0）。
    public let crystalSafetyFactor: Double
    /// O-ring 截面压缩比（%，最佳工程区间 15%–30%）。
    public let gasketCompressionRatioPercent: Double
    /// 密封圈在试验压力下是否满足无挤出且处于最佳压缩窗口。
    public let passesSealIntegrityGate: Bool

    /// 初始化表壳静水压评估报告。
    public init(
        ratedDepthMeters: Double,
        hydrostaticGaugePressureBar: Double,
        testPressureBar: Double,
        crystalCenterDeflectionMicrons: Double,
        crystalMaxBendingStressMPa: Double,
        crystalSafetyFactor: Double,
        gasketCompressionRatioPercent: Double,
        passesSealIntegrityGate: Bool
    ) {
        self.ratedDepthMeters = ratedDepthMeters
        self.hydrostaticGaugePressureBar = hydrostaticGaugePressureBar
        self.testPressureBar = testPressureBar
        self.crystalCenterDeflectionMicrons = crystalCenterDeflectionMicrons
        self.crystalMaxBendingStressMPa = crystalMaxBendingStressMPa
        self.crystalSafetyFactor = crystalSafetyFactor
        self.gasketCompressionRatioPercent = gasketCompressionRatioPercent
        self.passesSealIntegrityGate = passesSealIntegrityGate
    }
}

/// 磁场屏蔽与机芯日差漂移评估报告结构体。
/// 【职责说明】报告外部磁场强度、表壳屏蔽因子、机芯内部残余磁场、预估磁化日差漂移与是否满足 ISO 764 / METAS 标准。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），聚焦磁屏蔽物理衰减与走时稳定性评估。
public struct WatchMagnetismShieldingAudit: Sendable, Equatable {
    /// 抗磁架构类型。
    public let architecture: WatchAntimagneticArchitecture
    /// 外部施加磁场强度（高斯 Gauss）。
    public let externalFieldGauss: Double
    /// 屏蔽内壳磁衰减因子（无量纲，>= 1.0）。
    public let shieldingAttenuationFactor: Double
    /// 穿透至摆轮游丝处的内部残余磁场（高斯 Gauss）。
    public let internalResidualFieldGauss: Double
    /// 是否发生软铁屏蔽壳磁饱和。
    public let isShieldSaturated: Bool
    /// 暴露后预估残余日差漂移（秒/天）。
    public let estimatedResidualRateDriftSecPerDay: Double
    /// 是否通过 METAS 15,000 Gauss（暴露后日差 0...+5 s/d）或 ISO 764 基准要求。
    public let passesToleranceGate: Bool

    /// 初始化磁场屏蔽评估报告。
    public init(
        architecture: WatchAntimagneticArchitecture,
        externalFieldGauss: Double,
        shieldingAttenuationFactor: Double,
        internalResidualFieldGauss: Double,
        isShieldSaturated: Bool,
        estimatedResidualRateDriftSecPerDay: Double,
        passesToleranceGate: Bool
    ) {
        self.architecture = architecture
        self.externalFieldGauss = externalFieldGauss
        self.shieldingAttenuationFactor = shieldingAttenuationFactor
        self.internalResidualFieldGauss = internalResidualFieldGauss
        self.isShieldSaturated = isShieldSaturated
        self.estimatedResidualRateDriftSecPerDay = estimatedResidualRateDriftSecPerDay
        self.passesToleranceGate = passesToleranceGate
    }
}

/// 钟表表壳防水力学、氦气排阀与磁场屏蔽物理引擎。
/// 【职责说明】基于 Roark 圆形固支薄板理论、海水静水压公式、O-ring 压缩准则、Fick 氦气渗透压力差模型与圆柱形软铁磁屏蔽方程，提供专业潜水表与抗磁表工程验证。
/// 【设计模式】无状态纯函数工程服务（Stateless Engineering Solver）。
/// 【设计原则】高内聚低耦合原则（High Cohesion / Low Coupling），纯值类型输入输出，严格符合 Swift 6 并发安全。
public enum WatchCaseWaterResistanceGasketAndMagnetismShieldingEngine: Sendable {
    /// 合成蓝宝石（Al2O3 刚玉）典型杨氏模量（MPa）。
    public static let sapphireYoungsModulusMPa: Double = 345_000.0
    /// 合成蓝宝石泊松比。
    public static let sapphirePoissonsRatio: Double = 0.29
    /// 合成蓝宝石保守弯曲断裂模量（MPa）。
    public static let sapphireModulusOfRuptureMPa: Double = 450.0
    /// 海水标准密度（kg/m^3）。
    public static let seawaterDensityKgPerM3: Double = 1025.0
    /// 标准重力加速度（m/s^2）。
    public static let standardGravityMetersPerSec2: Double = 9.80665

    /// 计算表壳在标称水深与认证标准下的静水压、蓝宝石表镜中心挠度、最大弯曲应力及 O-ring 压缩完整性。
    /// - Parameters:
    ///   - ratedDepthMeters: 表壳标称防水深度（米）。
    ///   - standard: 防水测试认证标准。
    ///   - crystalUnsupportedDiameterMm: 蓝宝石表镜无支撑净口径（毫米，典型 28–36 mm）。
    ///   - crystalThicknessMm: 蓝宝石表镜厚度（毫米，典型 1.8–5.5 mm）。
    ///   - gasketCrossSectionMm: O-ring 自由截面直径（毫米，典型 0.6–1.2 mm）。
    ///   - grooveDepthMm: 底盖或表冠密封槽深度（毫米）。
    ///   - elastomer: 密封圈材料。
    /// - Returns: `WatchCaseHydrostaticAudit` 综合力学评估。
    public static func evaluateHydrostaticCaseIntegrity(
        ratedDepthMeters: Double,
        standard: WatchWaterResistanceStandard,
        crystalUnsupportedDiameterMm: Double,
        crystalThicknessMm: Double,
        gasketCrossSectionMm: Double,
        grooveDepthMm: Double,
        elastomer: WatchGasketElastomer
    ) -> WatchCaseHydrostaticAudit {
        let depth = max(0.0, ratedDepthMeters)
        // P = rho * g * h (Pa -> bar: 除以 1e5)
        let gaugePressureBar = (seawaterDensityKgPerM3 * standardGravityMetersPerSec2 * depth) / 100_000.0
        let testPressureBar = gaugePressureBar * standard.testOverpressureMultiplier
        let testPressureMPa = testPressureBar * 0.1

        // Roark 周边固支均布载荷圆形薄板公式：
        // y_max = (3 * (1 - nu^2) * p * a^4) / (16 * E * t^3)
        // sigma_max = (3 * p * a^2) / (4 * t^2)
        let radiusMm = max(5.0, crystalUnsupportedDiameterMm * 0.5)
        let thicknessMm = max(0.6, crystalThicknessMm)
        let nu = sapphirePoissonsRatio
        let deflectionMm = (3.0 * (1.0 - nu * nu) * testPressureMPa * pow(radiusMm, 4.0))
            / (16.0 * sapphireYoungsModulusMPa * pow(thicknessMm, 3.0))
        let deflectionMicrons = deflectionMm * 1000.0
        let maxStressMPa = (3.0 * testPressureMPa * radiusMm * radiusMm) / (4.0 * thicknessMm * thicknessMm)
        let safetyFactor = maxStressMPa > 1e-6 ? (sapphireModulusOfRuptureMPa / maxStressMPa) : 999.0

        // O-ring 压缩比 = (d0 - h_groove) / d0 * 100%
        let d0 = max(0.2, gasketCrossSectionMm)
        let groove = max(0.05, min(d0, grooveDepthMm))
        let compressionPercent = ((d0 - groove) / d0) * 100.0

        // 柔性橡胶最优压缩窗 15%–32%；硬质 PTFE 压装窗 8%–22%
        let compressionWindow: ClosedRange<Double> = (elastomer == .ptfeCrystalRing) ? 8.0...22.0 : 15.0...32.0
        let passesSeal = compressionWindow.contains(compressionPercent) && safetyFactor >= 2.5

        return WatchCaseHydrostaticAudit(
            ratedDepthMeters: depth,
            hydrostaticGaugePressureBar: gaugePressureBar,
            testPressureBar: testPressureBar,
            crystalCenterDeflectionMicrons: deflectionMicrons,
            crystalMaxBendingStressMPa: maxStressMPa,
            crystalSafetyFactor: safetyFactor,
            gasketCompressionRatioPercent: compressionPercent,
            passesSealIntegrityGate: passesSeal
        )
    }

    /// 模拟饱和潜水减压期间表壳内部渗入氦气的过压积聚，判断是否会顶出表镜以及氦气排阀开启时机。
    /// - Parameters:
    ///   - habitatDepthMeters: 饱和潜水居住舱等效水深（米，典型 150–300 m）。
    ///   - exposureDays: 在高压氦氧混合气舱内停留天数。
    ///   - elastomer: 表壳密封圈材料。
    ///   - heliumValveCrackingPressureBar: 氦气排阀弹簧开启压差（bar，典型 2.5–3.5 bar；`nil` 表示无排阀）。
    /// - Returns: 元组（舱内达到的内部氦气压 `accumulatedInternalHeliumBar`、减压至常压时的净外推压差 `decompressionDifferentialBar`、表镜是否存在顶出风险 `crystalPopOutRisk`）。
    public static func simulateSaturationDivingHeliumBuildup(
        habitatDepthMeters: Double,
        exposureDays: Double,
        elastomer: WatchGasketElastomer,
        heliumValveCrackingPressureBar: Double?
    ) -> (accumulatedInternalHeliumBar: Double, decompressionDifferentialBar: Double, crystalPopOutRisk: Bool) {
        let ambientBar = 1.0 + (seawaterDensityKgPerM3 * standardGravityMetersPerSec2 * max(0.0, habitatDepthMeters)) / 100_000.0
        // 饱和潜水呼吸气中氦气分压占比约 92%–96%
        let externalHeliumPartialBar = ambientBar * 0.94
        let tauDays = 4.2 / max(0.15, elastomer.heliumPermeabilityIndex)
        let internalBar = externalHeliumPartialBar * (1.0 - exp(-max(0.0, exposureDays) / tauDays))

        let residualDifferential: Double
        if let crackingPressure = heliumValveCrackingPressureBar {
            residualDifferential = min(internalBar, max(0.5, crackingPressure))
        } else {
            residualDifferential = internalBar
        }
        // 典型无排阀表镜内向外抗推压差临界值约 5.5 bar
        let popOutRisk = residualDifferential > 5.5
        return (internalBar, residualDifferential, popOutRisk)
    }

    /// 计算表壳抗磁屏蔽衰减因子与暴露于外部磁场后的机芯残余日差漂移。
    /// - Parameters:
    ///   - architecture: 抗磁表壳与机芯架构。
    ///   - externalFieldGauss: 外部均匀磁场强度（高斯 Gauss，10,000 Gauss = 1 Tesla）。
    ///   - shieldWallThicknessMm: 软铁/坡莫合金内屏蔽壳壁厚（毫米，仅对屏蔽架构有效，典型 0.6–1.2 mm）。
    ///   - shieldOuterRadiusMm: 屏蔽内壳外半径（毫米，典型 15–17 mm）。
    /// - Returns: `WatchMagnetismShieldingAudit` 评估结果。
    public static func evaluateMagnetismShielding(
        architecture: WatchAntimagneticArchitecture,
        externalFieldGauss: Double,
        shieldWallThicknessMm: Double = 0.85,
        shieldOuterRadiusMm: Double = 16.0
    ) -> WatchMagnetismShieldingAudit {
        let extField = max(0.0, externalFieldGauss)
        let t = max(0.1, shieldWallThicknessMm)
        let r = max(8.0, shieldOuterRadiusMm)

        let muRel: Double
        let saturationFluxGauss: Double
        switch architecture {
        case .standardNivarox, .siliconNonFerromagnetic:
            muRel = 1.0
            saturationFluxGauss = Double.infinity
        case .softIronFaradayCage:
            muRel = 1800.0
            // 纯铁/低碳软铁饱和磁感应强度约 21,000 Gauss，对应几何有效外部饱和场约 1,100 Gauss
            saturationFluxGauss = 21_000.0 * (t / r)
        case .muMetalDualShield:
            muRel = 12_000.0
            // 坡莫合金高导磁率但饱和磁感较低（约 7,800 Gauss），双层叠加后有效饱和阈值约 2,100 Gauss
            saturationFluxGauss = 2.0 * 7_800.0 * (t / r) * 2.5
        }

        // 圆柱壳横向磁场经典屏蔽因子：S = 1 + (mu_r * t) / (2 * R)
        let linearShieldFactor = (muRel > 1.0) ? (1.0 + (muRel * t) / (2.0 * r)) : 1.0
        let isSaturated = extField > saturationFluxGauss

        let internalField: Double
        let effectiveShieldFactor: Double
        if !isSaturated {
            internalField = extField / linearShieldFactor
            effectiveShieldFactor = linearShieldFactor
        } else {
            // 饱和后超出饱和阈值的磁通几乎直接穿透至机芯腔内
            let saturatedInternal = saturationFluxGauss / linearShieldFactor
            let excessPenetration = (extField - saturationFluxGauss) * 0.88
            internalField = saturatedInternal + excessPenetration
            effectiveShieldFactor = extField / max(1e-6, internalField)
        }

        let threshold = architecture.movementFailureThresholdGauss
        let driftSecPerDay: Double
        if architecture == .siliconNonFerromagnetic {
            // 非铁磁硅游丝机芯在 15,000 Gauss 下残余日差极微（< 1.5 s/d）
            driftSecPerDay = (extField / 15_000.0) * 1.15
        } else if internalField <= threshold * 0.5 {
            driftSecPerDay = 0.4 * (internalField / max(1.0, threshold))
        } else {
            // 铁磁游丝局部粘连磁化导致走时显著加快
            let excess = internalField - threshold * 0.5
            driftSecPerDay = 0.2 + 28.0 * (excess / max(1.0, threshold))
        }

        let passesGate: Bool
        switch architecture {
        case .siliconNonFerromagnetic:
            passesGate = driftSecPerDay <= 5.0
        default:
            passesGate = driftSecPerDay <= 30.0
        }

        return WatchMagnetismShieldingAudit(
            architecture: architecture,
            externalFieldGauss: extField,
            shieldingAttenuationFactor: effectiveShieldFactor,
            internalResidualFieldGauss: internalField,
            isShieldSaturated: isSaturated,
            estimatedResidualRateDriftSecPerDay: driftSecPerDay,
            passesToleranceGate: passesGate
        )
    }

    /// 评估不同防水等级表壳在冷热冲击（40°C 至 18°C 浸泡）下的内部结露风险露点温度。
    /// - Parameters:
    ///   - assemblyAmbientTempCelsius: 表壳合盖装配时的室内温度（°C）。
    ///   - assemblyRelativeHumidityPercent: 装配时相对湿度（%，如 45%）。
    /// - Returns: 表壳内部空气的 Magnus-Tetens 露点温度（°C）。
    public static func calculateInternalCaseDewPointCelsius(
        assemblyAmbientTempCelsius: Double,
        assemblyRelativeHumidityPercent: Double
    ) -> Double {
        let rh = max(1.0, min(100.0, assemblyRelativeHumidityPercent))
        let a = 17.625
        let b = 243.04
        let gamma = log(rh / 100.0) + (a * assemblyAmbientTempCelsius) / (b + assemblyAmbientTempCelsius)
        return (b * gamma) / (a - gamma)
    }
}
