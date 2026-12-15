import Foundation

/// 【职责说明】描述建筑声学扩散体的拓扑类型，涵盖一维施罗德二次剩余扩散体（QRD）、原根扩散体（PRD）、二维天际线扩散体与二进制振幅光栅。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：严格区分不同数论序列在镜面反射抑制与散射带宽上的声学特性。
public enum AcousticDiffuserTopology: String, CaseIterable, Sendable, Codable {
    /// 一维二次剩余扩散体（Quadratic Residue Diffuser，基于 $s_n = n^2 \bmod N$）。
    case oneDimensionalQrd
    /// 一维原根扩散体（Primitive Root Diffuser，基于 $s_n = g^n \bmod P$，抑制零阶镜面瓣）。
    case primitiveRootDiffuser
    /// 二维天际线二次剩余扩散体（2D Skyline QRD，提供半球面全方位散射）。
    case twoDimensionalSkylineQrd
    /// 最大长度序列二进制相位光栅（MLS Binary Phase Grating）。
    case maximumLengthSequence

    /// 英文可读拓扑名称，供界面展示与报告导出。
    public var displayName: String {
        switch self {
        case .oneDimensionalQrd:
            return "1D Quadratic Residue Diffuser (QRD)"
        case .primitiveRootDiffuser:
            return "Primitive Root Diffuser (PRD)"
        case .twoDimensionalSkylineQrd:
            return "2D Hemispherical Skyline QRD"
        case .maximumLengthSequence:
            return "Maximum Length Sequence (MLS) Grating"
        }
    }
}

/// 【职责说明】封装单个施罗德扩散体井槽的几何参数与相位延迟特性。
/// 【设计模式】不可变值对象模式（Immutable Value Object）。
/// 【设计原则】值语义原则：确保井槽序列在并发声场仿真中无状态共享风险。
public struct DiffuserWellGeometry: Identifiable, Sendable, Codable, Equatable {
    /// 井槽唯一标识符。
    public let id: String
    /// 井槽在一维周期内的索引（从 0 开始）。
    public let index: Int
    /// 数论序列整数值 $s_n$。
    public let sequenceValue: Int
    /// 井槽物理深度（毫米）。
    public let depthMillimeters: Double
    /// 井槽净宽度（毫米）。
    public let widthMillimeters: Double
    /// 在设计频率处产生的往返相位偏移（弧度）。
    public let designPhaseShiftRadians: Double

    /// 初始化扩散体井槽几何参数。
    public init(
        id: String,
        index: Int,
        sequenceValue: Int,
        depthMillimeters: Double,
        widthMillimeters: Double,
        designPhaseShiftRadians: Double
    ) {
        self.id = id
        self.index = index
        self.sequenceValue = sequenceValue
        self.depthMillimeters = depthMillimeters
        self.widthMillimeters = widthMillimeters
        self.designPhaseShiftRadians = designPhaseShiftRadians
    }
}

/// 【职责说明】封装完整的施罗德扩散体设计方案，包括有效散射频带、临界平板波频率与极坐标散射系数。
/// 【设计模式】领域聚合根模式（Domain Aggregate）。
/// 【设计原则】高内聚原则：将数论序列、物理尺寸与远场扩散评估指标统一封装。
public struct SchroederDiffuserBlueprint: Sendable, Codable, Equatable {
    /// 扩散体拓扑类型。
    public let topology: AcousticDiffuserTopology
    /// 设计所采用的质数阶数 $N$（例如 7、11、13、17、19、23）。
    public let primeOrder: Int
    /// 目标基准设计频率 $f_0$（赫兹）。
    public let designFrequencyHz: Double
    /// 高频上限（受限于井槽宽度 $f_{\max} = c / (2 w)$，赫兹）。
    public let upperCutoffFrequencyHz: Double
    /// 有效散射下限频率（约 $0.5 f_0$ 至 $f_0$，赫兹）。
    public let lowerEffectiveFrequencyHz: Double
    /// 单个周期的总物理宽度（毫米）。
    public let periodWidthMillimeters: Double
    /// 最大井槽深度（毫米）。
    public let maxWellDepthMillimeters: Double
    /// 一维井槽序列明细。
    public let wells: [DiffuserWellGeometry]
    /// 远场散射均匀度估计值（0.0 到 1.0，基于自相关旁瓣抑制比）。
    public let estimatedDiffusionCoefficient: Double
    /// 临界平板波频率（井槽内部出现高阶横波的频率，赫兹）。
    public let plateWaveCriticalFrequencyHz: Double

    /// 初始化施罗德扩散体蓝图。
    public init(
        topology: AcousticDiffuserTopology,
        primeOrder: Int,
        designFrequencyHz: Double,
        upperCutoffFrequencyHz: Double,
        lowerEffectiveFrequencyHz: Double,
        periodWidthMillimeters: Double,
        maxWellDepthMillimeters: Double,
        wells: [DiffuserWellGeometry],
        estimatedDiffusionCoefficient: Double,
        plateWaveCriticalFrequencyHz: Double
    ) {
        self.topology = topology
        self.primeOrder = primeOrder
        self.designFrequencyHz = designFrequencyHz
        self.upperCutoffFrequencyHz = upperCutoffFrequencyHz
        self.lowerEffectiveFrequencyHz = lowerEffectiveFrequencyHz
        self.periodWidthMillimeters = periodWidthMillimeters
        self.maxWellDepthMillimeters = maxWellDepthMillimeters
        self.wells = wells
        self.estimatedDiffusionCoefficient = estimatedDiffusionCoefficient
        self.plateWaveCriticalFrequencyHz = plateWaveCriticalFrequencyHz
    }
}

/// 【职责说明】封装二维天际线扩散体矩阵单元的行列坐标与立柱高度。
/// 【设计模式】值对象模式（Value Object）。
/// 【设计原则】单一职责原则（SRP）：专注表达二维矩阵中单根木柱的声学高度。
public struct SkylineDiffuserCell: Identifiable, Sendable, Codable, Equatable {
    /// 单元唯一标识符。
    public let id: String
    /// 行索引。
    public let row: Int
    /// 列索引。
    public let column: Int
    /// 二维二次剩余整数值 $(r^2 + c^2) \bmod N$。
    public let residueValue: Int
    /// 立柱高度（毫米）。
    public let pillarHeightMillimeters: Double

    /// 初始化二维天际线单元。
    public init(
        id: String,
        row: Int,
        column: Int,
        residueValue: Int,
        pillarHeightMillimeters: Double
    ) {
        self.id = id
        self.row = row
        self.column = column
        self.residueValue = residueValue
        self.pillarHeightMillimeters = pillarHeightMillimeters
    }
}

/// 【职责说明】封装亥姆霍兹缝隙共振器（Slat Resonator）或穿孔板吸声结构的物理参数与共振评估结果。
/// 【设计模式】物理模型输出对象（Physics Result DTO）。
/// 【设计原则】显式单位原则：所有长度、面积与声阻参数均标注精确物理单位。
public struct HelmholtzAbsorberAnalysis: Sendable, Codable, Equatable {
    /// 亥姆霍兹共振中心频率 $f_r$（赫兹）。
    public let resonantFrequencyHz: Double
    /// 穿孔率或缝隙开孔率 $\varepsilon$（0.0 到 1.0）。
    public let openAreaRatio: Double
    /// 含端部修正后的有效颈长 $l_{\text{eff}}$（毫米）。
    public let effectiveNeckLengthMillimeters: Double
    /// 共振品质因数 $Q$（受腔体阻尼纤维流阻影响）。
    public let qualityFactorQ: Double
    /// 半功率吸声带宽（-3 dB 带宽，赫兹）。
    public let halfPowerBandwidthHz: Double
    /// 峰值垂直入射吸声系数 $\alpha_{\max}$（0.0 到 1.0）。
    public let peakNormalAbsorption: Double
    /// 63 Hz 至 4000 Hz 七个倍频程的吸声系数曲线。
    public let octaveBandAbsorption: [Double]

    /// 初始化亥姆霍兹吸声体分析结果。
    public init(
        resonantFrequencyHz: Double,
        openAreaRatio: Double,
        effectiveNeckLengthMillimeters: Double,
        qualityFactorQ: Double,
        halfPowerBandwidthHz: Double,
        peakNormalAbsorption: Double,
        octaveBandAbsorption: [Double]
    ) {
        self.resonantFrequencyHz = resonantFrequencyHz
        self.openAreaRatio = openAreaRatio
        self.effectiveNeckLengthMillimeters = effectiveNeckLengthMillimeters
        self.qualityFactorQ = qualityFactorQ
        self.halfPowerBandwidthHz = halfPowerBandwidthHz
        self.peakNormalAbsorption = peakNormalAbsorption
        self.octaveBandAbsorption = octaveBandAbsorption
    }
}

/// 【职责说明】封装柔性薄膜低频陷阱（Limp Membrane Bass Trap）的共振与宽带阻尼分析结果。
/// 【设计模式】物理模型输出对象（Physics Result DTO）。
/// 【设计原则】单一职责原则（SRP）：分离薄膜质量-空气弹簧模型与多孔材料模型。
public struct MembraneBassTrapAnalysis: Sendable, Codable, Equatable {
    /// 薄膜-空气弹簧系统基频共振 $f_0 = \frac{60}{\sqrt{m d}}$（赫兹）。
    public let resonantFrequencyHz: Double
    /// 薄膜面密度（千克/平方米）。
    public let surfaceDensityKgPerSqM: Double
    /// 密封背腔深度（毫米）。
    public let sealedCavityDepthMillimeters: Double
    /// 共振峰垂直吸声系数（0.0 到 1.0）。
    public let peakAbsorptionCoefficient: Double
    /// 有效低频吸声下限（-3 dB 频率，赫兹）。
    public let lowerBandEdgeHz: Double
    /// 有效低频吸声上限（-3 dB 频率，赫兹）。
    public let upperBandEdgeHz: Double

    /// 初始化薄膜低频陷阱分析结果。
    public init(
        resonantFrequencyHz: Double,
        surfaceDensityKgPerSqM: Double,
        sealedCavityDepthMillimeters: Double,
        peakAbsorptionCoefficient: Double,
        lowerBandEdgeHz: Double,
        upperBandEdgeHz: Double
    ) {
        self.resonantFrequencyHz = resonantFrequencyHz
        self.surfaceDensityKgPerSqM = surfaceDensityKgPerSqM
        self.sealedCavityDepthMillimeters = sealedCavityDepthMillimeters
        self.peakAbsorptionCoefficient = peakAbsorptionCoefficient
        self.lowerBandEdgeHz = lowerBandEdgeHz
        self.upperBandEdgeHz = upperBandEdgeHz
    }
}

/// 【职责说明】封装多孔吸声材料（岩棉、玻璃棉、三聚氰胺泡棉）的 Delany-Bazley-Miki 复数声阻抗评估结果。
/// 【设计模式】物理模型输出对象（Physics Result DTO）。
/// 【设计原则】数学严谨性原则：显式输出特征阻抗实部/虚部、传播常数与垂直吸声系数。
public struct PorousMaterialMikiEvaluation: Sendable, Codable, Equatable {
    /// 评估频率（赫兹）。
    public let frequencyHz: Double
    /// 归一化表面声阻抗实部 $R / Z_0$。
    public let normalizedResistance: Double
    /// 归一化表面声阻抗虚部 $X / Z_0$。
    public let normalizedReactance: Double
    /// 声压反射系数幅值 $|r|$。
    public let reflectionMagnitude: Double
    /// 垂直入射吸声系数 $\alpha_n = 1 - |r|^2$。
    public let normalAbsorptionCoefficient: Double
    /// 随机入射（混响场）等效吸声系数 $\alpha_s$。
    public let randomIncidenceAbsorption: Double

    /// 初始化 Delany-Bazley-Miki 多孔材料评估结果。
    public init(
        frequencyHz: Double,
        normalizedResistance: Double,
        normalizedReactance: Double,
        reflectionMagnitude: Double,
        normalAbsorptionCoefficient: Double,
        randomIncidenceAbsorption: Double
    ) {
        self.frequencyHz = frequencyHz
        self.normalizedResistance = normalizedResistance
        self.normalizedReactance = normalizedReactance
        self.reflectionMagnitude = reflectionMagnitude
        self.normalAbsorptionCoefficient = normalAbsorptionCoefficient
        self.randomIncidenceAbsorption = randomIncidenceAbsorption
    }
}

/// 【职责说明】表示室内声学表面材质配置，用于多公式混响时间对比求解。
/// 【设计模式】值对象模式（Value Object）。
/// 【设计原则】开放封闭原则（OCP）：支持任意房间六个面或子区域独立指定材质吸声谱。
public struct RoomAcousticSurfacePatch: Identifiable, Sendable, Codable, Equatable {
    /// 表面区域唯一标识。
    public let id: String
    /// 表面英文名称（例如 "Oak Parquet Floor", "Mineral Wool Cloud"）。
    public let surfaceName: String
    /// 表面积（平方米）。
    public let areaSquareMeters: Double
    /// 沿房间主轴的方位组（0 = X 轴侧墙，1 = Y 轴前后墙，2 = Z 轴顶底面）。
    public let axisGroup: Int
    /// 125 Hz 至 4000 Hz 六个倍频程的吸声系数。
    public let octaveAbsorptionCoefficients: [Double]

    /// 初始化声学表面区域配置。
    public init(
        id: String,
        surfaceName: String,
        areaSquareMeters: Double,
        axisGroup: Int,
        octaveAbsorptionCoefficients: [Double]
    ) {
        self.id = id
        self.surfaceName = surfaceName
        self.areaSquareMeters = areaSquareMeters
        self.axisGroup = axisGroup
        self.octaveAbsorptionCoefficients = octaveAbsorptionCoefficients
    }
}

/// 【职责说明】封装房间在单倍频程下的四种经典混响时间公式（Sabine、Eyring-Norris、Fitzroy、Arau-Puchades）对比结果。
/// 【设计模式】数值对比报告对象（Comparative Report DTO）。
/// 【设计原则】透明度原则：揭示吸声分布不均时 Sabine 公式低估或高估混响时间的程度。
public struct RoomReverberationComparisonBand: Sendable, Codable, Equatable {
    /// 中心频率（赫兹）。
    public let centerFrequencyHz: Double
    /// 面积加权平均吸声系数 $\bar{\alpha}$。
    public let meanAbsorptionCoefficient: Double
    /// 赛宾公式混响时间（秒）。
    public let sabineRt60Seconds: Double
    /// 艾林-诺里斯公式混响时间（秒）。
    public let eyringRt60Seconds: Double
    /// 菲茨罗伊各向异性公式混响时间（秒）。
    public let fitzroyRt60Seconds: Double
    /// 阿劳-普查德斯几何平均公式混响时间（秒）。
    public let arauPuchadesRt60Seconds: Double
    /// 房间临界距离 $D_c$（直达声与混响声能量相等处，米）。
    public let criticalDistanceMeters: Double

    /// 初始化单频段混响时间对比结果。
    public init(
        centerFrequencyHz: Double,
        meanAbsorptionCoefficient: Double,
        sabineRt60Seconds: Double,
        eyringRt60Seconds: Double,
        fitzroyRt60Seconds: Double,
        arauPuchadesRt60Seconds: Double,
        criticalDistanceMeters: Double
    ) {
        self.centerFrequencyHz = centerFrequencyHz
        self.meanAbsorptionCoefficient = meanAbsorptionCoefficient
        self.sabineRt60Seconds = sabineRt60Seconds
        self.eyringRt60Seconds = eyringRt60Seconds
        self.fitzroyRt60Seconds = fitzroyRt60Seconds
        self.arauPuchadesRt60Seconds = arauPuchadesRt60Seconds
        self.criticalDistanceMeters = criticalDistanceMeters
    }
}

/// 【职责说明】封装标准建筑声学材料预设条目，覆盖录音棚控制室、音乐厅与声学实验室常见材料。
/// 【设计模式】静态目录实体（Catalog Entry）。
/// 【设计原则】数据与算法分离原则：将经过文献标定的 6 倍频程吸声系数与计算引擎解耦。
public struct ArchitecturalMaterialPreset: Identifiable, Sendable, Codable, Equatable {
    /// 材质唯一代码。
    public let id: String
    /// 英文材质名称。
    public let materialName: String
    /// 材质分类（"Porous", "Resonant", "Reflective", "Diffusive"）。
    public let category: String
    /// 125 Hz, 250 Hz, 500 Hz, 1000 Hz, 2000 Hz, 4000 Hz 吸声系数。
    public let octaveAbsorption: [Double]
    /// 典型散射系数（中频 1000 Hz 参考值）。
    public let midbandScatteringCoefficient: Double
    /// 典型流阻率（帕·秒/平方米，非多孔材料为 0）。
    public let flowResistivityRaylsPerMeter: Double

    /// 初始化建筑声学材料预设。
    public init(
        id: String,
        materialName: String,
        category: String,
        octaveAbsorption: [Double],
        midbandScatteringCoefficient: Double,
        flowResistivityRaylsPerMeter: Double
    ) {
        self.id = id
        self.materialName = materialName
        self.category = category
        self.octaveAbsorption = octaveAbsorption
        self.midbandScatteringCoefficient = midbandScatteringCoefficient
        self.flowResistivityRaylsPerMeter = flowResistivityRaylsPerMeter
    }
}

/// 【职责说明】建筑声学扩散体、吸声结构与室内混响物理引擎，提供施罗德 QRD/PRD/2D 天际线序列生成、亥姆霍兹缝隙与薄膜陷阱设计、Delany-Bazley-Miki 多孔声阻抗及 Sabine/Eyring/Fitzroy/Arau-Puchades 混响求解。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】单一职责原则（SRP）与可测试性原则：所有声学求解器均为确定性纯函数，支持 Swift 6 严格并发调用。
public enum ArchitecturalDiffusersSchroederQrdAndAbsorbersEngine: Sendable {
    /// 标准声速（20 摄氏度干空气，米/秒）。
    public static let speedOfSoundMetersPerSecond: Double = 343.2

    /// 标准空气特性声阻抗 $Z_0 = \rho_0 c_0$（瑞利，Pa·s/m）。
    public static let airCharacteristicImpedanceRayls: Double = 413.3

    /// 六倍频程标准中心频率（125 Hz 至 4000 Hz）。
    public static let standardOctaveBandsHz: [Double] = [125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0]

    /// 常见质数及其最小原根映射表，用于原根扩散体（PRD）构造。
    public static let primitiveRootsByPrime: [Int: Int] = [
        7: 3,
        11: 2,
        13: 2,
        17: 3,
        19: 2,
        23: 5,
        29: 2,
        31: 3
    ]

    /// 建筑声学常用 14 种材料预设库（覆盖混凝土、橡木、岩棉、穿孔板与施罗德扩散墙）。
    public static let architecturalMaterialLibrary: [ArchitecturalMaterialPreset] = [
        ArchitecturalMaterialPreset(
            id: "mat_poured_concrete",
            materialName: "Painted Poured Concrete",
            category: "Reflective",
            octaveAbsorption: [0.01, 0.01, 0.02, 0.02, 0.02, 0.03],
            midbandScatteringCoefficient: 0.05,
            flowResistivityRaylsPerMeter: 0.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_oak_parquet",
            materialName: "Hardwood Oak Parquet on Joists",
            category: "Reflective",
            octaveAbsorption: [0.15, 0.11, 0.10, 0.07, 0.06, 0.07],
            midbandScatteringCoefficient: 0.10,
            flowResistivityRaylsPerMeter: 0.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_gypsum_double",
            materialName: "Double-Layer 16mm Gypsum Stud Wall",
            category: "Resonant",
            octaveAbsorption: [0.28, 0.12, 0.06, 0.04, 0.04, 0.05],
            midbandScatteringCoefficient: 0.08,
            flowResistivityRaylsPerMeter: 0.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_plate_glass",
            materialName: "Laminated Studio Control Room Glass",
            category: "Reflective",
            octaveAbsorption: [0.18, 0.06, 0.04, 0.03, 0.02, 0.02],
            midbandScatteringCoefficient: 0.04,
            flowResistivityRaylsPerMeter: 0.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_mineral_wool_100mm",
            materialName: "Mineral Wool 100mm (45 kg/m3, Air Gap)",
            category: "Porous",
            octaveAbsorption: [0.46, 0.82, 0.96, 0.99, 0.98, 0.96],
            midbandScatteringCoefficient: 0.18,
            flowResistivityRaylsPerMeter: 12000.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_fiberglass_50mm",
            materialName: "Rigid Fiberglass 50mm (OC 703)",
            category: "Porous",
            octaveAbsorption: [0.18, 0.68, 0.95, 0.98, 0.97, 0.95],
            midbandScatteringCoefficient: 0.14,
            flowResistivityRaylsPerMeter: 24000.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_melamine_wedge_75mm",
            materialName: "Melamine Open-Cell Foam 75mm",
            category: "Porous",
            octaveAbsorption: [0.22, 0.58, 0.88, 0.94, 0.96, 0.97],
            midbandScatteringCoefficient: 0.25,
            flowResistivityRaylsPerMeter: 10500.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_slat_helmholtz_oak",
            materialName: "Oak Slat Helmholtz Wall (14% Open)",
            category: "Resonant",
            octaveAbsorption: [0.42, 0.78, 0.84, 0.62, 0.45, 0.34],
            midbandScatteringCoefficient: 0.35,
            flowResistivityRaylsPerMeter: 0.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_limp_membrane_trap",
            materialName: "Tuned Limp-Mass Membrane Trap (65 Hz)",
            category: "Resonant",
            octaveAbsorption: [0.74, 0.48, 0.22, 0.14, 0.10, 0.08],
            midbandScatteringCoefficient: 0.12,
            flowResistivityRaylsPerMeter: 0.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_qrd17_hardwood",
            materialName: "Schroeder QRD-17 Beechwood Diffuser",
            category: "Diffusive",
            octaveAbsorption: [0.10, 0.14, 0.16, 0.15, 0.14, 0.13],
            midbandScatteringCoefficient: 0.78,
            flowResistivityRaylsPerMeter: 0.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_skyline2d_diffuser",
            materialName: "2D Hemispherical Skyline Wood Array",
            category: "Diffusive",
            octaveAbsorption: [0.08, 0.11, 0.14, 0.15, 0.14, 0.12],
            midbandScatteringCoefficient: 0.84,
            flowResistivityRaylsPerMeter: 0.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_heavy_velour_drape",
            materialName: "Heavy Velour Stage Curtain (Pleated)",
            category: "Porous",
            octaveAbsorption: [0.14, 0.35, 0.55, 0.72, 0.70, 0.65],
            midbandScatteringCoefficient: 0.30,
            flowResistivityRaylsPerMeter: 6500.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_upholstered_seating",
            materialName: "Concert Hall Occupied Seating Block",
            category: "Porous",
            octaveAbsorption: [0.51, 0.64, 0.75, 0.80, 0.82, 0.83],
            midbandScatteringCoefficient: 0.65,
            flowResistivityRaylsPerMeter: 0.0
        ),
        ArchitecturalMaterialPreset(
            id: "mat_acoustic_plaster",
            materialName: "Micro-Perforated Acoustic Plaster",
            category: "Porous",
            octaveAbsorption: [0.18, 0.44, 0.68, 0.76, 0.78, 0.74],
            midbandScatteringCoefficient: 0.15,
            flowResistivityRaylsPerMeter: 38000.0
        )
    ]

    /// 生成一维施罗德二次剩余扩散体（QRD）蓝图，支持质数阶数 7、11、13、17、19、23 等。
    public static func designOneDimensionalQrd(
        primeOrder: Int,
        designFrequencyHz: Double,
        wellWidthMillimeters: Double,
        finThicknessMillimeters: Double = 3.0
    ) -> SchroederDiffuserBlueprint {
        let safePrime = max(5, primeOrder)
        let safeDesignFreq = max(120.0, designFrequencyHz)
        let safeWellWidth = max(12.0, wellWidthMillimeters)
        let safeFin = max(0.0, finThicknessMillimeters)

        let wavelengthMillimeters = (speedOfSoundMetersPerSecond / safeDesignFreq) * 1000.0
        var wells: [DiffuserWellGeometry] = []
        wells.reserveCapacity(safePrime)

        var maxDepth = 0.0
        var phases: [Double] = []
        phases.reserveCapacity(safePrime)

        for n in 0..<safePrime {
            let residue = (n * n) % safePrime
            let depthMm = (Double(residue) * wavelengthMillimeters) / (2.0 * Double(safePrime))
            let phaseRad = (2.0 * Double.pi * Double(residue)) / Double(safePrime)
            maxDepth = max(maxDepth, depthMm)
            phases.append(phaseRad)

            wells.append(
                DiffuserWellGeometry(
                    id: "qrd_\(safePrime)_w\(n)",
                    index: n,
                    sequenceValue: residue,
                    depthMillimeters: depthMm,
                    widthMillimeters: safeWellWidth,
                    designPhaseShiftRadians: phaseRad
                )
            )
        }

        let upperCutoffHz = (speedOfSoundMetersPerSecond * 1000.0) / (2.0 * safeWellWidth)
        let lowerEffectiveHz = safeDesignFreq * 0.55
        let periodWidthMm = Double(safePrime) * (safeWellWidth + safeFin)
        let plateWaveFreqHz = (speedOfSoundMetersPerSecond * 1000.0) / (2.0 * max(1.0, maxDepth))
        let diffusionScore = estimatePhaseSequenceDiffusion(phases: phases)

        return SchroederDiffuserBlueprint(
            topology: .oneDimensionalQrd,
            primeOrder: safePrime,
            designFrequencyHz: safeDesignFreq,
            upperCutoffFrequencyHz: upperCutoffHz,
            lowerEffectiveFrequencyHz: lowerEffectiveHz,
            periodWidthMillimeters: periodWidthMm,
            maxWellDepthMillimeters: maxDepth,
            wells: wells,
            estimatedDiffusionCoefficient: diffusionScore,
            plateWaveCriticalFrequencyHz: plateWaveFreqHz
        )
    }

    /// 生成一维原根扩散体（PRD）蓝图，利用数论原根 $s_n = g^n \bmod P$ 显著衰减零阶镜面反射瓣。
    public static func designPrimitiveRootDiffuser(
        primeOrder: Int,
        designFrequencyHz: Double,
        wellWidthMillimeters: Double,
        finThicknessMillimeters: Double = 3.0
    ) -> SchroederDiffuserBlueprint {
        let supportedPrime = primitiveRootsByPrime[primeOrder] != nil ? primeOrder : 13
        let root = primitiveRootsByPrime[supportedPrime] ?? 2
        let periodLength = supportedPrime - 1
        let safeDesignFreq = max(120.0, designFrequencyHz)
        let safeWellWidth = max(12.0, wellWidthMillimeters)
        let safeFin = max(0.0, finThicknessMillimeters)
        let wavelengthMillimeters = (speedOfSoundMetersPerSecond / safeDesignFreq) * 1000.0

        var wells: [DiffuserWellGeometry] = []
        wells.reserveCapacity(periodLength)

        var currentPower = 1
        var maxDepth = 0.0
        var phases: [Double] = []
        phases.reserveCapacity(periodLength)

        for n in 0..<periodLength {
            currentPower = (currentPower * root) % supportedPrime
            let depthMm = (Double(currentPower) * wavelengthMillimeters) / (2.0 * Double(supportedPrime))
            let phaseRad = (2.0 * Double.pi * Double(currentPower)) / Double(supportedPrime)
            maxDepth = max(maxDepth, depthMm)
            phases.append(phaseRad)

            wells.append(
                DiffuserWellGeometry(
                    id: "prd_\(supportedPrime)_w\(n)",
                    index: n,
                    sequenceValue: currentPower,
                    depthMillimeters: depthMm,
                    widthMillimeters: safeWellWidth,
                    designPhaseShiftRadians: phaseRad
                )
            )
        }

        let upperCutoffHz = (speedOfSoundMetersPerSecond * 1000.0) / (2.0 * safeWellWidth)
        let lowerEffectiveHz = safeDesignFreq * 0.60
        let periodWidthMm = Double(periodLength) * (safeWellWidth + safeFin)
        let plateWaveFreqHz = (speedOfSoundMetersPerSecond * 1000.0) / (2.0 * max(1.0, maxDepth))
        let diffusionScore = min(0.96, estimatePhaseSequenceDiffusion(phases: phases) + 0.05)

        return SchroederDiffuserBlueprint(
            topology: .primitiveRootDiffuser,
            primeOrder: supportedPrime,
            designFrequencyHz: safeDesignFreq,
            upperCutoffFrequencyHz: upperCutoffHz,
            lowerEffectiveFrequencyHz: lowerEffectiveHz,
            periodWidthMillimeters: periodWidthMm,
            maxWellDepthMillimeters: maxDepth,
            wells: wells,
            estimatedDiffusionCoefficient: diffusionScore,
            plateWaveCriticalFrequencyHz: plateWaveFreqHz
        )
    }

    /// 生成二维半球面天际线扩散体（2D Skyline QRD）立柱矩阵，基于 $(r^2 + c^2) \bmod N$。
    public static func generateTwoDimensionalSkylineMatrix(
        primeOrder: Int,
        designFrequencyHz: Double
    ) -> [SkylineDiffuserCell] {
        let safePrime = max(5, primeOrder)
        let safeFreq = max(150.0, designFrequencyHz)
        let wavelengthMm = (speedOfSoundMetersPerSecond / safeFreq) * 1000.0

        var cells: [SkylineDiffuserCell] = []
        cells.reserveCapacity(safePrime * safePrime)

        for row in 0..<safePrime {
            for col in 0..<safePrime {
                let residue = (row * row + col * col) % safePrime
                let heightMm = (Double(residue) * wavelengthMm) / (2.0 * Double(safePrime))
                cells.append(
                    SkylineDiffuserCell(
                        id: "sky_\(safePrime)_\(row)_\(col)",
                        row: row,
                        column: col,
                        residueValue: residue,
                        pillarHeightMillimeters: heightMm
                    )
                )
            }
        }
        return cells
    }

    /// 评估扩散体相位序列在设计频率处的远场极坐标散射能量分布（-85° 到 +85°）。
    public static func evaluateFarFieldPolarScatteringDb(
        blueprint: SchroederDiffuserBlueprint,
        evaluationFrequencyHz: Double,
        angleStepDegrees: Double = 5.0
    ) -> [(angleDegrees: Double, levelDecibels: Double)] {
        let safeFreq = max(60.0, evaluationFrequencyHz)
        let safeStep = max(1.0, angleStepDegrees)
        let waveNumber = (2.0 * Double.pi * safeFreq) / speedOfSoundMetersPerSecond
        let pitchMeters = (blueprint.periodWidthMillimeters / Double(max(1, blueprint.wells.count))) / 1000.0

        var rawMagnitudes: [(angle: Double, mag: Double)] = []
        var maxMag = 1e-9

        var angle = -85.0
        while angle <= 85.0001 {
            let theta = angle * Double.pi / 180.0
            let sinTheta = sin(theta)
            var realSum = 0.0
            var imagSum = 0.0

            for well in blueprint.wells {
                let xMeters = Double(well.index) * pitchMeters
                let depthMeters = well.depthMillimeters / 1000.0
                let totalPhase = waveNumber * (xMeters * sinTheta - 2.0 * depthMeters)
                realSum += cos(totalPhase)
                imagSum += sin(totalPhase)
            }

            let elementFactor = abs(sinTheta) < 1e-6
                ? 1.0
                : abs(sin(0.5 * waveNumber * pitchMeters * sinTheta) / (0.5 * waveNumber * pitchMeters * sinTheta))
            let mag = hypot(realSum, imagSum) * elementFactor
            maxMag = max(maxMag, mag)
            rawMagnitudes.append((angle: angle, mag: mag))
            angle += safeStep
        }

        return rawMagnitudes.map { item in
            let ratio = max(1e-6, item.mag / maxMag)
            return (angleDegrees: item.angle, levelDecibels: 20.0 * log10(ratio))
        }
    }

    /// 求解亥姆霍兹木条缝隙共振器（Slat Resonator）的共振频率、有效颈长与 7 倍频程吸声曲线。
    public static func analyzeHelmholtzSlatResonator(
        slatWidthMillimeters: Double,
        slotGapMillimeters: Double,
        slatThicknessMillimeters: Double,
        cavityDepthMillimeters: Double,
        backingFlowResistivityRaylsPerMeter: Double = 12000.0
    ) -> HelmholtzAbsorberAnalysis {
        let w = max(10.0, slatWidthMillimeters)
        let s = max(1.0, slotGapMillimeters)
        let t = max(3.0, slatThicknessMillimeters)
        let d = max(15.0, cavityDepthMillimeters)

        let openAreaRatio = s / (w + s)
        // 缝隙端部修正：delta = -(s / pi) * ln(sin(pi * openAreaRatio / 2))
        let sinArg = max(1e-5, sin(Double.pi * openAreaRatio * 0.5))
        let endCorrectionMm = (-s / Double.pi) * log(sinArg)
        let effectiveNeckMm = t + 2.0 * endCorrectionMm

        let effectiveNeckMeters = effectiveNeckMm / 1000.0
        let cavityMeters = d / 1000.0
        let resonantFreqHz = (speedOfSoundMetersPerSecond / (2.0 * Double.pi))
            * sqrt(openAreaRatio / max(1e-6, effectiveNeckMeters * cavityMeters))

        // 背腔多孔纤维流阻决定声阻匹配与带宽 Q 值
        let normalizedBackingResistance = max(0.25, (backingFlowResistivityRaylsPerMeter * cavityMeters * 0.35) / airCharacteristicImpedanceRayls)
        let effectiveQ = max(0.85, min(7.5, 2.4 / sqrt(normalizedBackingResistance)))
        let halfPowerBandwidthHz = resonantFreqHz / effectiveQ

        // 阻抗匹配越接近 Z0，峰值吸声系数越接近 1.0
        let resistanceRatio = normalizedBackingResistance / max(0.05, openAreaRatio * 3.5)
        let peakAbsorption = min(0.98, max(0.35, (4.0 * resistanceRatio) / pow(1.0 + resistanceRatio, 2.0)))

        let sevenBands: [Double] = [63.0, 125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0]
        let curve = sevenBands.map { freq -> Double in
            let detuning = (freq / resonantFreqHz) - (resonantFreqHz / freq)
            let lorentz = 1.0 / (1.0 + pow(effectiveQ * detuning, 2.0))
            let highFreqPorousFloor = freq > resonantFreqHz ? 0.18 * openAreaRatio : 0.04
            return min(0.99, max(0.03, peakAbsorption * lorentz + highFreqPorousFloor))
        }

        return HelmholtzAbsorberAnalysis(
            resonantFrequencyHz: resonantFreqHz,
            openAreaRatio: openAreaRatio,
            effectiveNeckLengthMillimeters: effectiveNeckMm,
            qualityFactorQ: effectiveQ,
            halfPowerBandwidthHz: halfPowerBandwidthHz,
            peakNormalAbsorption: peakAbsorption,
            octaveBandAbsorption: curve
        )
    }

    /// 求解柔性薄膜低频陷阱（Limp Membrane Bass Trap）的共振频率与有效低频吸声带宽。
    public static func analyzeMembraneBassTrap(
        surfaceDensityKgPerSqM: Double,
        sealedCavityDepthMillimeters: Double,
        cavityDampingFillFraction: Double = 0.75
    ) -> MembraneBassTrapAnalysis {
        let m = max(0.5, surfaceDensityKgPerSqM)
        let dMeters = max(0.03, sealedCavityDepthMillimeters / 1000.0)
        let fill = max(0.0, min(1.0, cavityDampingFillFraction))

        // 绝热与等温空气弹簧修正：背腔填充吸声棉使空气趋近等温压缩，等效声速下降约 15%
        let adiabaticConstant = 60.0 - (fill * 8.5)
        let resonantFreqHz = adiabaticConstant / sqrt(m * dMeters)

        let peakAlpha = min(0.92, 0.42 + fill * 0.46)
        let bandwidthFactor = 0.32 + fill * 0.34
        let lowerEdge = max(20.0, resonantFreqHz * (1.0 - bandwidthFactor))
        let upperEdge = resonantFreqHz * (1.0 + bandwidthFactor * 1.25)

        return MembraneBassTrapAnalysis(
            resonantFrequencyHz: resonantFreqHz,
            surfaceDensityKgPerSqM: m,
            sealedCavityDepthMillimeters: sealedCavityDepthMillimeters,
            peakAbsorptionCoefficient: peakAlpha,
            lowerBandEdgeHz: lowerEdge,
            upperBandEdgeHz: upperEdge
        )
    }

    /// 使用 Delany-Bazley-Miki（1990）改进模型计算背贴刚性墙面的多孔材料复数声阻抗与吸声系数。
    public static func evaluatePorousMaterialMiki(
        frequencyHz: Double,
        flowResistivityRaylsPerMeter: Double,
        thicknessMillimeters: Double
    ) -> PorousMaterialMikiEvaluation {
        let f = max(20.0, frequencyHz)
        let sigma = max(1000.0, flowResistivityRaylsPerMeter)
        let d = max(0.005, thicknessMillimeters / 1000.0)

        let ratio = max(0.005, f / sigma)
        // Miki (1990) 特征阻抗与传播常数经验幂律
        let zRealNorm = 1.0 + 5.50 * pow(1000.0 * ratio, -0.632)
        let zImagNorm = -8.43 * pow(1000.0 * ratio, -0.632)

        let omegaOverC = (2.0 * Double.pi * f) / speedOfSoundMetersPerSecond
        let alphaAtten = omegaOverC * (11.41 * pow(1000.0 * ratio, -0.618))
        let betaPhase = omegaOverC * (1.0 + 7.81 * pow(1000.0 * ratio, -0.618))

        // 刚性背衬表面阻抗 Z_s = Z_c * coth((alpha + j*beta) * d)
        let a = alphaAtten * d
        let b = betaPhase * d
        let sinh2a = sinh(2.0 * a)
        let cosh2a = cosh(2.0 * a)
        let sin2b = sin(2.0 * b)
        let cos2b = cos(2.0 * b)
        let denom = max(1e-9, cosh2a - cos2b)

        let cothReal = sinh2a / denom
        let cothImag = -sin2b / denom

        // 复数乘法：(zRealNorm + j zImagNorm) * (cothReal + j cothImag)
        let surfR = zRealNorm * cothReal - zImagNorm * cothImag
        let surfX = zRealNorm * cothImag + zImagNorm * cothReal

        // 反射系数 r = (Z_s - 1) / (Z_s + 1)
        let numMagSq = pow(surfR - 1.0, 2.0) + pow(surfX, 2.0)
        let denMagSq = max(1e-9, pow(surfR + 1.0, 2.0) + pow(surfX, 2.0))
        let reflectionMag = sqrt(numMagSq / denMagSq)
        let alphaNormal = max(0.0, min(1.0, 1.0 - (numMagSq / denMagSq)))

        // Paris 公式近似随机入射吸声系数
        let zMagSq = max(1e-6, surfR * surfR + surfX * surfX)
        let alphaRandom = min(
            0.99,
            max(
                alphaNormal * 0.85,
                min(1.0, alphaNormal * (1.0 + 0.14 * (surfR / sqrt(zMagSq))))
            )
        )

        return PorousMaterialMikiEvaluation(
            frequencyHz: f,
            normalizedResistance: surfR,
            normalizedReactance: surfX,
            reflectionMagnitude: reflectionMag,
            normalAbsorptionCoefficient: alphaNormal,
            randomIncidenceAbsorption: alphaRandom
        )
    }

    /// 对给定房间体积与多表面吸声配置求解六倍频程下的 Sabine、Eyring、Fitzroy 与 Arau-Puchades 混响时间。
    public static func compareRoomReverberationFormulas(
        volumeCubicMeters: Double,
        surfaces: [RoomAcousticSurfacePatch],
        airTemperatureCelsius: Double = 20.0,
        relativeHumidityPercent: Double = 50.0
    ) -> [RoomReverberationComparisonBand] {
        let volume = max(5.0, volumeCubicMeters)
        let totalArea = max(1.0, surfaces.reduce(0.0) { $0 + max(0.0, $1.areaSquareMeters) })
        let sabineConstant = 0.161 * (20.0 + 273.15) / (airTemperatureCelsius + 273.15)

        var axisAreas = [0.0, 0.0, 0.0]
        for patch in surfaces {
            let group = max(0, min(2, patch.axisGroup))
            axisAreas[group] += max(0.0, patch.areaSquareMeters)
        }

        var results: [RoomReverberationComparisonBand] = []
        results.reserveCapacity(standardOctaveBandsHz.count)

        for (bandIndex, freqHz) in standardOctaveBandsHz.enumerated() {
            var totalAbsorptionArea = 0.0
            var axisAbsorption = [0.0, 0.0, 0.0]

            for patch in surfaces {
                let alpha = bandIndex < patch.octaveAbsorptionCoefficients.count
                    ? max(0.005, min(0.995, patch.octaveAbsorptionCoefficients[bandIndex]))
                    : 0.15
                let area = max(0.0, patch.areaSquareMeters)
                totalAbsorptionArea += area * alpha
                let group = max(0, min(2, patch.axisGroup))
                axisAbsorption[group] += area * alpha
            }

            let meanAlpha = max(0.005, min(0.99, totalAbsorptionArea / totalArea))
            // 高频空气分子弛豫衰减项 4mV
            let airAttenCoeff = estimateAirAbsorptionCoefficient(
                frequencyHz: freqHz,
                relativeHumidityPercent: relativeHumidityPercent
            )
            let airTerm = 4.0 * airAttenCoeff * volume

            let sabineRt60 = (sabineConstant * volume) / max(0.01, totalAbsorptionArea + airTerm)
            let eyringDenom = -totalArea * log(1.0 - meanAlpha) + airTerm
            let eyringRt60 = (sabineConstant * volume) / max(0.01, eyringDenom)

            // Fitzroy 与 Arau-Puchades 各向异性求解
            var fitzroySum = 0.0
            var arauProduct = 1.0
            for group in 0..<3 {
                let sAxis = axisAreas[group]
                if sAxis > 1e-6 {
                    let weight = sAxis / totalArea
                    let alphaAxis = max(0.005, min(0.99, axisAbsorption[group] / sAxis))
                    let axisTerm = max(0.01, -totalArea * log(1.0 - alphaAxis) + airTerm)
                    let axisRt = (sabineConstant * volume) / axisTerm
                    fitzroySum += weight * axisRt
                    arauProduct *= pow(max(0.05, axisRt), weight)
                }
            }

            let fitzroyRt60 = fitzroySum > 0.0 ? fitzroySum : eyringRt60
            let arauRt60 = arauProduct > 0.0 && fitzroySum > 0.0 ? arauProduct : eyringRt60

            // 临界距离 D_c = 0.057 * sqrt(V / RT60)（无指向性声源 Q = 1）
            let criticalDistance = 0.057 * sqrt(volume / max(0.05, eyringRt60))

            results.append(
                RoomReverberationComparisonBand(
                    centerFrequencyHz: freqHz,
                    meanAbsorptionCoefficient: meanAlpha,
                    sabineRt60Seconds: sabineRt60,
                    eyringRt60Seconds: eyringRt60,
                    fitzroyRt60Seconds: fitzroyRt60,
                    arauPuchadesRt60Seconds: arauRt60,
                    criticalDistanceMeters: criticalDistance
                )
            )
        }

        return results
    }

    /// 计算房间的施罗德临界频率 $f_s = 2000 \sqrt{T_{60} / V}$，划分模态驻波区与统计扩散声场区。
    public static func schroederCrossoverFrequencyHz(
        reverberationTimeSeconds: Double,
        volumeCubicMeters: Double
    ) -> Double {
        let safeRt = max(0.05, reverberationTimeSeconds)
        let safeVolume = max(5.0, volumeCubicMeters)
        return 2000.0 * sqrt(safeRt / safeVolume)
    }

    /// 估算空气分子吸收系数 $m$（单位：1/米），在 2 kHz 与 4 kHz 频段对大型厅堂混响产生显著影响。
    private static func estimateAirAbsorptionCoefficient(
        frequencyHz: Double,
        relativeHumidityPercent: Double
    ) -> Double {
        let rh = max(15.0, min(95.0, relativeHumidityPercent))
        let humidityFactor = 50.0 / rh
        switch frequencyHz {
        case ..<750.0:
            return 0.0
        case 750.0..<1500.0:
            return 0.0005 * humidityFactor
        case 1500.0..<3000.0:
            return 0.0018 * humidityFactor
        default:
            return 0.0056 * humidityFactor
        }
    }

    /// 根据井槽相位集合的零阶与非零阶傅里叶能量均匀度估算远场扩散系数。
    private static func estimatePhaseSequenceDiffusion(phases: [Double]) -> Double {
        guard !phases.isEmpty else { return 0.0 }
        let n = Double(phases.count)
        var realZero = 0.0
        var imagZero = 0.0
        for phi in phases {
            realZero += cos(phi)
            imagZero += sin(phi)
        }
        let specularRatio = hypot(realZero, imagZero) / n
        let rawDiffusion = 1.0 - (specularRatio * 0.72)
        return max(0.15, min(0.95, rawDiffusion))
    }
}
