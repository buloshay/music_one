import Foundation

/// 【职责说明】定义机械钟表润滑油与润滑脂的应用工位分类，涵盖摆轮微轴、擒纵叉瓦、快慢轮系、发条盒与计时离合器。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：依据接触载荷（赫兹接触应力）与滑动线速度划分工位。
public enum HorologicalLubricationZone: String, CaseIterable, Sendable, Codable {
    /// 摆轮防震托钻（高速低载、极低粘度合成油，如 Moebius 9010）。
    case balanceShockJewel
    /// 擒纵叉瓦冲面（间歇高频冲击、触变性润滑脂，如 Moebius 9415）。
    case palletStoneImpulse
    /// 中心轮至四轮传动轴榫（中低速中高载，如 Moebius HP-1300）。
    case goingTrainPivot
    /// 发条盒壁与自动上链副发条滑移层（极高压边界润滑，如 Moebius 8217）。
    case mainspringBarrelWall
    /// 拔针拨历与计时杠杆（高静压重载脂，如 Moebius 9504）。
    case keylessWorksAndChronograph

    /// 英文可读工位名称。
    public var displayName: String {
        switch self {
        case .balanceShockJewel:
            return "Balance Cap & Hole Jewel"
        case .palletStoneImpulse:
            return "Pallet Stone Impulse Plane"
        case .goingTrainPivot:
            return "Going Train Pivot & Arbor"
        case .mainspringBarrelWall:
            return "Mainspring Barrel Braking Wall"
        case .keylessWorksAndChronograph:
            return "Keyless Works & Chrono Levers"
        }
    }
}

/// 【职责说明】描述微机械摩擦副的斯特里贝克（Stribeck）润滑状态区间。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】物理状态显式化原则：精确标识边界摩擦、混合润滑与全流体动压膜状态。
public enum StribeckLubricationRegime: String, CaseIterable, Sendable, Codable {
    /// 边界润滑（膜厚比 $\Lambda < 1$，微凸体直接接触，摩擦系数最高）。
    case boundaryLubrication
    /// 混合润滑（$1 \le \Lambda < 3$，载荷由微凸体与油膜共同承担）。
    case mixedLubrication
    /// 弹性流体动压润滑（$\Lambda \ge 3$，全油膜隔离，摩擦极低）。
    case elastohydrodynamicFilm

    /// 英文可读状态标签。
    public var displayName: String {
        switch self {
        case .boundaryLubrication:
            return "Boundary Contact (Lambda < 1)"
        case .mixedLubrication:
            return "Mixed Film (1 <= Lambda < 3)"
        case .elastohydrodynamicFilm:
            return "Elastohydrodynamic Film (Lambda >= 3)"
        }
    }
}

/// 【职责说明】封装标准瑞士精密钟表润滑油（Moebius 系列与历史动物油对照）的物性参数条目。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】数据与物理求解解耦原则：提供经实测标定的 20°C 运动粘度、倾点与触变性参数。
public struct HorologicalLubricantSpec: Identifiable, Sendable, Codable, Equatable {
    /// 润滑剂唯一代码。
    public let id: String
    /// 型号英文名称（例如 "Moebius 9010 Synt-A-Lube"）。
    public let designation: String
    /// 适用工位分类。
    public let primaryZone: HorologicalLubricationZone
    /// 20 摄氏度参考运动粘度（厘斯 cSt）。
    public let kinematicViscosity20C_cSt: Double
    /// 密度（克/立方厘米）。
    public let densityGramsPerCc: Double
    /// 倾点温度（摄氏度，低于该温度油膜凝固）。
    public let pourPointCelsius: Double
    /// 活化能温度系数 $B_{\text{VFT}}$（开尔文，用于 Vogel-Fulcher-Tammann 粘温曲线）。
    public let vftActivationKelvin: Double
    /// 参考基础摩擦系数（钢-合成红宝石接触）。
    public let baseSteelRubyFrictionCoeff: Double
    /// 是否需要配合防扩散镀膜（Epilame / Fixodrop）使用。
    public let requiresEpilameCoating: Bool
    /// 是否具备剪切稀化触变特性（Thixotropic，如 9415 叉瓦脂）。
    public let isThixotropic: Bool

    /// 初始化钟表润滑剂规格。
    public init(
        id: String,
        designation: String,
        primaryZone: HorologicalLubricationZone,
        kinematicViscosity20C_cSt: Double,
        densityGramsPerCc: Double,
        pourPointCelsius: Double,
        vftActivationKelvin: Double,
        baseSteelRubyFrictionCoeff: Double,
        requiresEpilameCoating: Bool,
        isThixotropic: Bool
    ) {
        self.id = id
        self.designation = designation
        self.primaryZone = primaryZone
        self.kinematicViscosity20C_cSt = kinematicViscosity20C_cSt
        self.densityGramsPerCc = densityGramsPerCc
        self.pourPointCelsius = pourPointCelsius
        self.vftActivationKelvin = vftActivationKelvin
        self.baseSteelRubyFrictionCoeff = baseSteelRubyFrictionCoeff
        self.requiresEpilameCoating = requiresEpilameCoating
        self.isThixotropic = isThixotropic
    }
}

/// 【职责说明】封装机械钟表防震器（Incabloc、KIF、Paraflex、Diashock、Nivachoc）的几何与力学规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】单一职责原则（SRP）：聚焦摆轴防震簧片刚度、轴向行程与抗冲击极限。
public struct HorologicalShockAbsorberSpec: Identifiable, Sendable, Codable, Equatable {
    /// 防震器唯一标识。
    public let id: String
    /// 英文型号名称。
    public let systemName: String
    /// 发明或量产年份。
    public let yearIntroduced: Int
    /// 簧片几何结构描述（纯英文）。
    public let springGeometry: String
    /// 轴向防震簧片等效刚度（牛/毫米）。
    public let axialSpringStiffnessNPerMm: Double
    /// 允许最大径向缓冲位移（微米）。
    public let maxRadialDisplacementMicrons: Double
    /// 允许最大轴向缓冲位移（微米）。
    public let maxAxialDisplacementMicrons: Double
    /// ISO 1413 标准下可安全承受的峰值冲击加速度（g）。
    public let ratedPeakShockG: Double

    /// 初始化防震器规格。
    public init(
        id: String,
        systemName: String,
        yearIntroduced: Int,
        springGeometry: String,
        axialSpringStiffnessNPerMm: Double,
        maxRadialDisplacementMicrons: Double,
        maxAxialDisplacementMicrons: Double,
        ratedPeakShockG: Double
    ) {
        self.id = id
        self.systemName = systemName
        self.yearIntroduced = yearIntroduced
        self.springGeometry = springGeometry
        self.axialSpringStiffnessNPerMm = axialSpringStiffnessNPerMm
        self.maxRadialDisplacementMicrons = maxRadialDisplacementMicrons
        self.maxAxialDisplacementMicrons = maxAxialDisplacementMicrons
        self.ratedPeakShockG = ratedPeakShockG
    }
}

/// 【职责说明】封装摆轮轴榫与合成红宝石（刚玉 $\alpha\text{-Al}_2\text{O}_3$）轴承的赫兹接触应力与摩擦力矩评估报告。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】量纲显式化原则：清晰区分水平表盘朝上与垂直表冠朝下两种姿态的摩擦功耗差异。
public struct PivotHertzContactAndFrictionReport: Sendable, Codable, Equatable {
    /// 评估环境温度（摄氏度）。
    public let temperatureCelsius: Double
    /// 当前温度下润滑油动态粘度（毫帕·秒 mPa·s）。
    public let dynamicViscosityMilliPaSec: Double
    /// 赫兹最大接触压应力 $p_0$（兆帕 MPa）。
    public let hertzPeakPressureMPa: Double
    /// 赫兹接触圆斑半径（微米）。
    public let contactRadiusMicrons: Double
    /// 水平姿态（表盘朝上，端部点接触）摩擦力矩（微牛·毫米）。
    public let dialUpFrictionTorqueMicroNm: Double
    /// 垂直姿态（表冠朝下，圆柱轴颈侧壁接触）摩擦力矩（微牛·毫米）。
    public let crownDownFrictionTorqueMicroNm: Double
    /// 垂直姿态相对水平姿态的摆幅衰减预测（度）。
    public let verticalAmplitudeDropDegrees: Double
    /// 当前斯特里贝克润滑区间。
    public let lubricationRegime: StribeckLubricationRegime
    /// 估计有效保养周期（年，受氧化蒸发与爬油损耗制约）。
    public let estimatedServiceIntervalYears: Double

    /// 初始化轴榫赫兹接触与摩擦报告。
    public init(
        temperatureCelsius: Double,
        dynamicViscosityMilliPaSec: Double,
        hertzPeakPressureMPa: Double,
        contactRadiusMicrons: Double,
        dialUpFrictionTorqueMicroNm: Double,
        crownDownFrictionTorqueMicroNm: Double,
        verticalAmplitudeDropDegrees: Double,
        lubricationRegime: StribeckLubricationRegime,
        estimatedServiceIntervalYears: Double
    ) {
        self.temperatureCelsius = temperatureCelsius
        self.dynamicViscosityMilliPaSec = dynamicViscosityMilliPaSec
        self.hertzPeakPressureMPa = hertzPeakPressureMPa
        self.contactRadiusMicrons = contactRadiusMicrons
        self.dialUpFrictionTorqueMicroNm = dialUpFrictionTorqueMicroNm
        self.crownDownFrictionTorqueMicroNm = crownDownFrictionTorqueMicroNm
        self.verticalAmplitudeDropDegrees = verticalAmplitudeDropDegrees
        self.lubricationRegime = lubricationRegime
        self.estimatedServiceIntervalYears = estimatedServiceIntervalYears
    }
}

/// 【职责说明】封装防震器在给定跌落高度或瞬时加速度冲击下的安全裕度分析报告。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】失效边界透明原则：明确输出摆轴颈是否触及止挡肩部及枢轴弯曲安全系数。
public struct ShockImpactSurvivalReport: Sendable, Codable, Equatable {
    /// 防震器型号名称。
    public let systemName: String
    /// 施加的冲击峰值加速度（g）。
    public let appliedShockG: Double
    /// 摆轮组件惯性冲击力（牛顿）。
    public let inertialImpactForceNewtons: Double
    /// 防震托钻产生的弹性让位位移（微米）。
    public let jewelDeflectionMicrons: Double
    /// 冲击时摆轴粗肩部是否已接管载荷（保护 0.07mm 细轴榫不断裂）。
    public let shoulderStopEngaged: Bool
    /// 细轴榫抗弯安全系数（大于 1.0 表示未发生塑性弯曲或断裂）。
    public let pivotBendingSafetyFactor: Double

    /// 初始化冲击生存分析报告。
    public init(
        systemName: String,
        appliedShockG: Double,
        inertialImpactForceNewtons: Double,
        jewelDeflectionMicrons: Double,
        shoulderStopEngaged: Bool,
        pivotBendingSafetyFactor: Double
    ) {
        self.systemName = systemName
        self.appliedShockG = appliedShockG
        self.inertialImpactForceNewtons = inertialImpactForceNewtons
        self.jewelDeflectionMicrons = jewelDeflectionMicrons
        self.shoulderStopEngaged = shoulderStopEngaged
        self.pivotBendingSafetyFactor = pivotBendingSafetyFactor
    }
}

/// 【职责说明】钟表宝石轴承摩擦学、Moebius 润滑油粘温特性与防震器冲击力学引擎。
/// 【设计模式】无状态领域物理引擎（Stateless Domain Physics Engine）。
/// 【设计原则】物理第一性原理：采用赫兹弹性接触力学、VFT 粘温方程与斯特里贝克膜厚比判定精密机芯摆幅损耗。
public enum HorologicalJewelBearingTribologyAndLubricationEngine: Sendable {
    /// 碳钢摆轴弹性模量（210 GPa）。
    public static let hardenedSteelYoungsModulusGPa: Double = 210.0
    /// 合成红宝石（刚玉 $\alpha\text{-Al}_2\text{O}_3$）弹性模量（345 GPa）。
    public static let syntheticRubyYoungsModulusGPa: Double = 345.0
    /// 钢-刚玉组合等效弹性模量 $E^*$（GPa）。
    public static let combinedSteelRubyModulusGPa: Double = 143.6

    /// 12 种经典现代与历史钟表润滑剂物性目录。
    public static let lubricantCatalog: [HorologicalLubricantSpec] = [
        HorologicalLubricantSpec(
            id: "lub_moebius_9010",
            designation: "Moebius 9010 Synt-A-Lube",
            primaryZone: .balanceShockJewel,
            kinematicViscosity20C_cSt: 150.0,
            densityGramsPerCc: 0.905,
            pourPointCelsius: -42.0,
            vftActivationKelvin: 920.0,
            baseSteelRubyFrictionCoeff: 0.115,
            requiresEpilameCoating: true,
            isThixotropic: false
        ),
        HorologicalLubricantSpec(
            id: "lub_moebius_9020",
            designation: "Moebius 9020 Medium Synthetic",
            primaryZone: .goingTrainPivot,
            kinematicViscosity20C_cSt: 270.0,
            densityGramsPerCc: 0.912,
            pourPointCelsius: -36.0,
            vftActivationKelvin: 1010.0,
            baseSteelRubyFrictionCoeff: 0.122,
            requiresEpilameCoating: true,
            isThixotropic: false
        ),
        HorologicalLubricantSpec(
            id: "lub_moebius_9415",
            designation: "Moebius 9415 Thixotropic Pallet Grease",
            primaryZone: .palletStoneImpulse,
            kinematicViscosity20C_cSt: 1150.0,
            densityGramsPerCc: 0.945,
            pourPointCelsius: -32.0,
            vftActivationKelvin: 1180.0,
            baseSteelRubyFrictionCoeff: 0.095,
            requiresEpilameCoating: true,
            isThixotropic: true
        ),
        HorologicalLubricantSpec(
            id: "lub_moebius_941",
            designation: "Moebius 941 Classic Escapement Oil",
            primaryZone: .palletStoneImpulse,
            kinematicViscosity20C_cSt: 108.0,
            densityGramsPerCc: 0.896,
            pourPointCelsius: -40.0,
            vftActivationKelvin: 880.0,
            baseSteelRubyFrictionCoeff: 0.118,
            requiresEpilameCoating: true,
            isThixotropic: false
        ),
        HorologicalLubricantSpec(
            id: "lub_moebius_hp1300",
            designation: "Moebius HP-1300 High-Pressure Synthetic",
            primaryZone: .goingTrainPivot,
            kinematicViscosity20C_cSt: 1260.0,
            densityGramsPerCc: 0.928,
            pourPointCelsius: -35.0,
            vftActivationKelvin: 1240.0,
            baseSteelRubyFrictionCoeff: 0.108,
            requiresEpilameCoating: true,
            isThixotropic: false
        ),
        HorologicalLubricantSpec(
            id: "lub_moebius_9104",
            designation: "Moebius 9104 HP-1300 Micro-Drop",
            primaryZone: .goingTrainPivot,
            kinematicViscosity20C_cSt: 1280.0,
            densityGramsPerCc: 0.929,
            pourPointCelsius: -35.0,
            vftActivationKelvin: 1245.0,
            baseSteelRubyFrictionCoeff: 0.106,
            requiresEpilameCoating: true,
            isThixotropic: false
        ),
        HorologicalLubricantSpec(
            id: "lub_moebius_8200",
            designation: "Moebius 8200 Natural Mainspring Grease",
            primaryZone: .mainspringBarrelWall,
            kinematicViscosity20C_cSt: 2400.0,
            densityGramsPerCc: 0.940,
            pourPointCelsius: -22.0,
            vftActivationKelvin: 1380.0,
            baseSteelRubyFrictionCoeff: 0.132,
            requiresEpilameCoating: false,
            isThixotropic: false
        ),
        HorologicalLubricantSpec(
            id: "lub_moebius_8217",
            designation: "Moebius 8217 Automatic Braking Grease",
            primaryZone: .mainspringBarrelWall,
            kinematicViscosity20C_cSt: 3100.0,
            densityGramsPerCc: 0.955,
            pourPointCelsius: -26.0,
            vftActivationKelvin: 1420.0,
            baseSteelRubyFrictionCoeff: 0.155,
            requiresEpilameCoating: false,
            isThixotropic: true
        ),
        HorologicalLubricantSpec(
            id: "lub_moebius_9504",
            designation: "Moebius 9504 Synthetic High-Load Grease",
            primaryZone: .keylessWorksAndChronograph,
            kinematicViscosity20C_cSt: 4200.0,
            densityGramsPerCc: 0.962,
            pourPointCelsius: -38.0,
            vftActivationKelvin: 1490.0,
            baseSteelRubyFrictionCoeff: 0.102,
            requiresEpilameCoating: false,
            isThixotropic: true
        ),
        HorologicalLubricantSpec(
            id: "lub_moebius_9501",
            designation: "Moebius 9501 Precision Setting Grease",
            primaryZone: .keylessWorksAndChronograph,
            kinematicViscosity20C_cSt: 3600.0,
            densityGramsPerCc: 0.950,
            pourPointCelsius: -40.0,
            vftActivationKelvin: 1410.0,
            baseSteelRubyFrictionCoeff: 0.109,
            requiresEpilameCoating: false,
            isThixotropic: true
        ),
        HorologicalLubricantSpec(
            id: "lub_dry_silicon_escapement",
            designation: "Dry DRIE Silicon-on-Ruby (Oil-Free)",
            primaryZone: .palletStoneImpulse,
            kinematicViscosity20C_cSt: 0.0,
            densityGramsPerCc: 0.0,
            pourPointCelsius: -120.0,
            vftActivationKelvin: 0.0,
            baseSteelRubyFrictionCoeff: 0.072,
            requiresEpilameCoating: false,
            isThixotropic: false
        ),
        HorologicalLubricantSpec(
            id: "lub_historical_porpoise_jaw",
            designation: "1890s Chronometer Porpoise-Jaw Oil (Historical)",
            primaryZone: .balanceShockJewel,
            kinematicViscosity20C_cSt: 185.0,
            densityGramsPerCc: 0.918,
            pourPointCelsius: -14.0,
            vftActivationKelvin: 1320.0,
            baseSteelRubyFrictionCoeff: 0.138,
            requiresEpilameCoating: false,
            isThixotropic: false
        )
    ]

    /// 6 种经典机械钟表防震系统规格库。
    public static let shockAbsorberCatalog: [HorologicalShockAbsorberSpec] = [
        HorologicalShockAbsorberSpec(
            id: "shock_incabloc_1934",
            systemName: "Incabloc Lyre-Spring (1934)",
            yearIntroduced: 1934,
            springGeometry: "Brass Lyre Double-Arm Hinge",
            axialSpringStiffnessNPerMm: 3.8,
            maxRadialDisplacementMicrons: 65.0,
            maxAxialDisplacementMicrons: 90.0,
            ratedPeakShockG: 5000.0
        ),
        HorologicalShockAbsorberSpec(
            id: "shock_kif_elastor",
            systemName: "KIF Elastor Three-Point (1944)",
            yearIntroduced: 1944,
            springGeometry: "Tri-Lobe Self-Centering Spring",
            axialSpringStiffnessNPerMm: 4.1,
            maxRadialDisplacementMicrons: 62.0,
            maxAxialDisplacementMicrons: 85.0,
            ratedPeakShockG: 5200.0
        ),
        HorologicalShockAbsorberSpec(
            id: "shock_seiko_diashock",
            systemName: "Seiko Diashock Three-Prong (1956)",
            yearIntroduced: 1956,
            springGeometry: "Open Three-Prong Leaf Spring",
            axialSpringStiffnessNPerMm: 3.9,
            maxRadialDisplacementMicrons: 60.0,
            maxAxialDisplacementMicrons: 82.0,
            ratedPeakShockG: 5000.0
        ),
        HorologicalShockAbsorberSpec(
            id: "shock_rolex_paraflex",
            systemName: "Rolex Paraflex High-Resistance (2005)",
            yearIntroduced: 2005,
            springGeometry: "Asymmetric Finite-Element Clip",
            axialSpringStiffnessNPerMm: 4.9,
            maxRadialDisplacementMicrons: 78.0,
            maxAxialDisplacementMicrons: 105.0,
            ratedPeakShockG: 7500.0
        ),
        HorologicalShockAbsorberSpec(
            id: "shock_omega_nivachoc",
            systemName: "Breguet / Omega Nivachoc T-Spring (2006)",
            yearIntroduced: 2006,
            springGeometry: "Double-Cone T-Shaped Centering Spring",
            axialSpringStiffnessNPerMm: 4.5,
            maxRadialDisplacementMicrons: 70.0,
            maxAxialDisplacementMicrons: 95.0,
            ratedPeakShockG: 6500.0
        ),
        HorologicalShockAbsorberSpec(
            id: "shock_breguet_parechute_1790",
            systemName: "Breguet Pare-Chute Blade (1790)",
            yearIntroduced: 1790,
            springGeometry: "Conical Pivot on Cantilever Steel Blade",
            axialSpringStiffnessNPerMm: 2.9,
            maxRadialDisplacementMicrons: 55.0,
            maxAxialDisplacementMicrons: 110.0,
            ratedPeakShockG: 3200.0
        )
    ]

    /// 计算润滑油在任意工作温度下的动态粘度（毫帕·秒），采用 Vogel-Fulcher-Tammann（VFT）近似方程。
    public static func dynamicViscosityMilliPaSec(
        lubricant: HorologicalLubricantSpec,
        temperatureCelsius: Double
    ) -> Double {
        if lubricant.kinematicViscosity20C_cSt <= 0.0 {
            return 0.0
        }
        let tempK = max(210.0, min(370.0, temperatureCelsius + 273.15))
        let refK = 293.15
        let t0 = max(140.0, (lubricant.pourPointCelsius + 273.15) - 45.0)

        let exponent = lubricant.vftActivationKelvin * ((1.0 / max(15.0, tempK - t0)) - (1.0 / max(15.0, refK - t0)))
        let clampedExp = max(-6.0, min(8.0, exponent))
        let nuAtTemp_cSt = lubricant.kinematicViscosity20C_cSt * exp(clampedExp)
        // 动态粘度 mu (mPa·s) = nu (cSt) * rho (g/cm^3)
        return nuAtTemp_cSt * lubricant.densityGramsPerCc
    }

    /// 评估摆轮轴榫与合成红宝石轴承在指定温度与表位姿态下的赫兹接触压力、摩擦力矩与垂直摆幅跌落。
    public static func evaluatePivotHertzContactAndFriction(
        lubricant: HorologicalLubricantSpec,
        temperatureCelsius: Double,
        balanceMassGrams: Double = 0.28,
        pivotDiameterMicrons: Double = 75.0,
        pivotEndRadiusMicrons: Double = 60.0,
        beatFrequencyHz: Double = 4.0,
        hasEpilameTreatment: Bool = true
    ) -> PivotHertzContactAndFrictionReport {
        let massKg = max(0.05, balanceMassGrams) / 1000.0
        let normalForceN = massKg * 9.80665
        let rPivotMeters = max(20.0, pivotDiameterMicrons * 0.5) * 1e-6
        let rEndMeters = max(25.0, pivotEndRadiusMicrons) * 1e-6
        let eStarPa = combinedSteelRubyModulusGPa * 1e9

        // 球-平面赫兹接触半径 a = (3 F R / (4 E*))^(1/3)
        let contactRadiusM = pow((3.0 * normalForceN * rEndMeters) / (4.0 * eStarPa), 1.0 / 3.0)
        let peakPressurePa = (3.0 * normalForceN) / (2.0 * Double.pi * max(1e-15, contactRadiusM * contactRadiusM))
        let peakPressureMPa = peakPressurePa / 1e6

        let muMilliPaSec = dynamicViscosityMilliPaSec(lubricant: lubricant, temperatureCelsius: temperatureCelsius)
        let slidingSpeedMps = 2.0 * Double.pi * beatFrequencyHz * rPivotMeters * 4.5
        // Sommerfeld / Hersey 膜厚代理因子
        let herseyNumber = (muMilliPaSec * 1e-3 * slidingSpeedMps) / max(1e-6, normalForceN)
        let lambdaRatio = lubricant.kinematicViscosity20C_cSt <= 0.0
            ? 0.0
            : min(6.0, sqrt(herseyNumber * 4.2e6))

        let regime: StribeckLubricationRegime
        let effectiveMu: Double
        if lambdaRatio < 1.0 {
            regime = .boundaryLubrication
            effectiveMu = lubricant.baseSteelRubyFrictionCoeff * (temperatureCelsius < lubricant.pourPointCelsius + 10.0 ? 1.45 : 1.05)
        } else if lambdaRatio < 3.0 {
            regime = .mixedLubrication
            effectiveMu = lubricant.baseSteelRubyFrictionCoeff * (0.72 + 0.14 * (3.0 - lambdaRatio))
        } else {
            regime = .elastohydrodynamicFilm
            effectiveMu = lubricant.baseSteelRubyFrictionCoeff * 0.58 + min(0.04, muMilliPaSec * 1.2e-5)
        }

        // 水平表盘朝上：枢轴球端与托钻点接触（等效摩擦臂 ≈ 0.67 * contactRadius）
        let dialUpTorqueNm = effectiveMu * normalForceN * (0.67 * contactRadiusM)
        // 垂直表冠朝下：圆柱轴榫侧壁与孔钻线接触（摩擦臂 = rPivot）
        let crownDownTorqueNm = effectiveMu * normalForceN * rPivotMeters

        // 垂直位额外摩擦导致摆幅跌落（典型优良机芯约 18° 至 35°）
        let torqueRatio = crownDownTorqueNm / max(1e-15, dialUpTorqueNm)
        let amplitudeDropDeg = min(75.0, max(8.0, 12.5 * log2(max(1.2, torqueRatio)) * (effectiveMu / 0.11)))

        let epilameFactor = (lubricant.requiresEpilameCoating && !hasEpilameTreatment) ? 0.45 : 1.0
        let baseYears = lubricant.id == "lub_historical_porpoise_jaw" ? 1.5 : (lubricant.kinematicViscosity20C_cSt == 0.0 ? 12.0 : 6.5)
        let serviceYears = max(1.0, baseYears * epilameFactor)

        return PivotHertzContactAndFrictionReport(
            temperatureCelsius: temperatureCelsius,
            dynamicViscosityMilliPaSec: muMilliPaSec,
            hertzPeakPressureMPa: peakPressureMPa,
            contactRadiusMicrons: contactRadiusM * 1e6,
            dialUpFrictionTorqueMicroNm: dialUpTorqueNm * 1e9,
            crownDownFrictionTorqueMicroNm: crownDownTorqueNm * 1e9,
            verticalAmplitudeDropDegrees: amplitudeDropDeg,
            lubricationRegime: regime,
            estimatedServiceIntervalYears: serviceYears
        )
    }

    /// 评估防震器在给定峰值冲击加速度（ISO 1413 标准测试为 5000 g）下的托钻让位与细轴榫安全裕度。
    public static func evaluateShockImpactSurvival(
        absorber: HorologicalShockAbsorberSpec,
        appliedShockG: Double,
        balanceMassGrams: Double = 0.28
    ) -> ShockImpactSurvivalReport {
        let gForce = max(10.0, appliedShockG)
        let massKg = max(0.05, balanceMassGrams) / 1000.0
        let impactForceN = massKg * gForce * 9.80665

        // F = k * x => 位移（微米）
        let rawDeflectionMicrons = (impactForceN / max(0.5, absorber.axialSpringStiffnessNPerMm)) * 1000.0
        let clampedDeflection = min(absorber.maxAxialDisplacementMicrons, rawDeflectionMicrons)
        let shoulderEngaged = rawDeflectionMicrons >= (absorber.maxAxialDisplacementMicrons * 0.55)

        let safetyFactor = absorber.ratedPeakShockG / max(1.0, gForce)
        return ShockImpactSurvivalReport(
            systemName: absorber.systemName,
            appliedShockG: gForce,
            inertialImpactForceNewtons: impactForceN,
            jewelDeflectionMicrons: clampedDeflection,
            shoulderStopEngaged: shoulderEngaged,
            pivotBendingSafetyFactor: safetyFactor
        )
    }
}
