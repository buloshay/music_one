import Foundation

/// 【职责说明】：标识历史建筑声学厅堂、教堂地下蓄水池与日式水琴窟陶瓮的五大空间尺度与几何扩散门类。
/// 【设计模式】：建筑声学拓扑分类枚举（Architectural Acoustic Space Classifier）。
/// 【设计原则】：遵循开闭原则（OCP），供六倍频程混响公式对比器、Bonello 简正驻波模态检验器与正交 FDN 延迟网络设计器统一路由。
public enum ArchitecturalAcousticCategory: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 鞋盒形与梯田葡萄园式交响音乐厅（维也纳金色大厅、阿姆斯特丹皇家音乐厅、柏林爱乐大厅）
    case concertShoeboxAndVineyard = "Concert Shoebox & Vineyard Hall"
    /// 拜占庭穹顶大教堂、哥特石拱与地下回音蓄水池（圣马可大教堂、比萨洗礼堂、Inchindown 储油石窟）
    case cathedralCisternAndCavern = "Cathedral Dome & Subterranean Cistern"
    /// 江户庭院倒置埋地水琴窟陶瓮与维特鲁威青铜共鸣瓮（圆光寺信乐烧、宝泉院双竹筒、古希腊剧场铜瓮）
    case suikinkutsuAndResonatorJar = "Suikinkutsu Jar & Vitruvian Echeia"
    /// 室内乐沙龙、可变声学实验厅与电影配乐录音棚（Abbey Road Studio 2、IRCAM 可变棱柱厅）
    case chamberSalonAndScoringStage = "Chamber Salon & Variable Scoring Stage"
    /// 自由场消声尖劈暗室与精密钟表三问报时测音金库（贝尔实验室消声室、宝玑日内瓦测音室）
    case anechoicAndHorologyTestVault = "Anechoic Wedge & Horology Test Vault"

    /// Identifiable 协议唯一标识符
    public var id: String { rawValue }
}

/// 【职责说明】：承载一座真实历史厅堂、石窟或水琴窟腔体的三维等效几何尺度、三正交轴向六倍频程吸声系数矩阵与温湿度大气参数的完整建筑声学档案。
/// 【设计模式】：不可变建筑声学空间规格值对象（Architectural Acoustic Space Specification DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式分离 X/Y/Z 三对平行壁面的频段吸声系数以支撑 Fitzroy 与 Arau-Puchades 非均匀扩散混响模型。
public struct ArchitecturalSpaceAcousticSpec: Equatable, Codable, Sendable, Identifiable {
    /// 标准空间编号（`"SPC01" .. "SPC28"`）
    public let id: String
    /// 建筑空间英文全称
    public let spaceTitle: String
    /// 所在城市与落成/测定年份说明
    public let cityAndYear: String
    /// 建筑声学门类
    public let category: ArchitecturalAcousticCategory
    /// 净空气有效容积 $V$（立方米 $\text{m}^3$；水琴窟陶瓮可低至 `0.085 m^3`，大教堂可达 `160,000 m^3`）
    public let volumeCubicMeters: Double
    /// 等效主包络长 $L_x$（米）
    public let lengthXMeters: Double
    /// 等效主包络宽 $L_y$（米）
    public let widthYMeters: Double
    /// 等效主包络高 $L_z$（米）
    public let heightZMeters: Double
    /// 前后端壁（垂直于 X 轴，面积 $2 L_y L_z$）在 `125, 250, 500, 1000, 2000, 4000 Hz` 六个倍频程的平均吸声系数 $\alpha_x(f)$
    public let absorptionX6Octaves: [Double]
    /// 左右侧墙（垂直于 Y 轴，面积 $2 L_x L_z$）在六个倍频程的平均吸声系数 $\alpha_y(f)$
    public let absorptionY6Octaves: [Double]
    /// 天花板与地面/水面（垂直于 Z 轴，面积 $2 L_x L_y$）在六个倍频程的平均吸声系数 $\alpha_z(f)$
    public let absorptionZ6Octaves: [Double]
    /// 典型室内环境摄氏温度（°C）
    public let ambientTempCelsius: Double
    /// 典型室内相对湿度（% RH）
    public let relativeHumidityPercent: Double
    /// 建筑声学特征与扩散机理英文考证注释
    public let acousticProvenance: String

    /// 构造建筑声学空间物理规格并执行吸声系数与尺度安全钳位
    public init(
        catalogNumber: Int,
        spaceTitle: String,
        cityAndYear: String,
        category: ArchitecturalAcousticCategory,
        volumeCubicMeters: Double,
        dimensionsLxWxH: (Double, Double, Double),
        absorptionX: [Double],
        absorptionY: [Double],
        absorptionZ: [Double],
        ambientTempCelsius: Double,
        relativeHumidityPercent: Double,
        acousticProvenance: String
    ) {
        self.id = String(format: "SPC%02d", catalogNumber)
        self.spaceTitle = spaceTitle
        self.cityAndYear = cityAndYear
        self.category = category
        self.volumeCubicMeters = max(0.01, volumeCubicMeters)
        self.lengthXMeters = max(0.15, dimensionsLxWxH.0)
        self.widthYMeters = max(0.15, dimensionsLxWxH.1)
        self.heightZMeters = max(0.15, dimensionsLxWxH.2)
        self.absorptionX6Octaves = Self.normalizeSixBands(absorptionX)
        self.absorptionY6Octaves = Self.normalizeSixBands(absorptionY)
        self.absorptionZ6Octaves = Self.normalizeSixBands(absorptionZ)
        self.ambientTempCelsius = min(max(ambientTempCelsius, -5.0), 45.0)
        self.relativeHumidityPercent = min(max(relativeHumidityPercent, 5.0), 99.0)
        self.acousticProvenance = acousticProvenance
    }

    /// 边界面总表面积 $S = 2 (L_y L_z + L_x L_z + L_x L_y)$（平方米 $\text{m}^2$）
    public var totalBoundaryAreaM2: Double {
        let sx = 2.0 * widthYMeters * heightZMeters
        let sy = 2.0 * lengthXMeters * heightZMeters
        let sz = 2.0 * lengthXMeters * widthYMeters
        return sx + sy + sz
    }

    /// 经典统计声学平均自由程 $\bar{\ell} = \frac{4 V}{S}$（米）
    public var meanFreePathMeters: Double {
        (4.0 * volumeCubicMeters) / max(0.01, totalBoundaryAreaM2)
    }

    private static func normalizeSixBands(_ raw: [Double]) -> [Double] {
        var result: [Double] = []
        result.reserveCapacity(6)
        for idx in 0..<6 {
            let v = idx < raw.count ? raw[idx] : (raw.last ?? 0.15)
            result.append(min(max(v.isFinite ? v : 0.15, 0.004), 0.996))
        }
        return result
    }
}

/// 【职责说明】：封装单个倍频程中心频率下四大经典建筑混响公式（Sabine、Eyring、Fitzroy、Arau-Puchades）及 ISO 9613-1 空气分子弛豫衰减修正的定量对比读数。
/// 【设计模式】：多模型混响预测对比值对象（Octave Band Reverberation Model Comparison DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），清晰揭示非均匀吸声空间中 Fitzroy 颤动回声抬升效应与 Eyring 强吸声修正差异。
public struct OctaveReverberationComparisonPoint: Equatable, Codable, Sendable, Identifiable {
    /// 倍频程索引（`0..5`）
    public var id: Int { bandIndex }
    /// 倍频程索引（`0..5`）
    public let bandIndex: Int
    /// 倍频程中心频率（`125, 250, 500, 1000, 2000, 4000 Hz`）
    public let centerFrequencyHz: Double
    /// 面积加权平均边界面吸声系数 $\bar{\alpha}$
    public let areaWeightedMeanAbsorption: Double
    /// ISO 9613-1 氧气与氮气分子振动弛豫能量衰减系数 $m_{\text{air}}$（$\text{Np/m}$ 转换后用于 $4 m V$ 项，$\text{m}^{-1}$）
    public let airAttenuationPowerCoeffPerM: Double
    /// Wallace Sabine (1900) 混响时间 $RT_{60,\text{Sabine}}$（秒）
    public let sabineRt60Seconds: Double
    /// Carl Eyring (1930) 离散反射对数混响时间 $RT_{60,\text{Eyring}}$（秒）
    public let eyringRt60Seconds: Double
    /// Dariel Fitzroy (1959) 三轴向非均匀吸声算术加权混响时间 $RT_{60,\text{Fitzroy}}$（秒）
    public let fitzroyRt60Seconds: Double
    /// Higini Arau-Puchades (1988) 三轴向几何平均张量混响时间 $RT_{60,\text{Arau}}$（秒）
    public let arauPuchadesRt60Seconds: Double

    /// 构造单倍频程四模型混响对比点
    public init(
        bandIndex: Int,
        centerFrequencyHz: Double,
        areaWeightedMeanAbsorption: Double,
        airAttenuationPowerCoeffPerM: Double,
        sabineRt60Seconds: Double,
        eyringRt60Seconds: Double,
        fitzroyRt60Seconds: Double,
        arauPuchadesRt60Seconds: Double
    ) {
        self.bandIndex = bandIndex
        self.centerFrequencyHz = centerFrequencyHz
        self.areaWeightedMeanAbsorption = areaWeightedMeanAbsorption
        self.airAttenuationPowerCoeffPerM = airAttenuationPowerCoeffPerM
        self.sabineRt60Seconds = sabineRt60Seconds
        self.eyringRt60Seconds = eyringRt60Seconds
        self.fitzroyRt60Seconds = fitzroyRt60Seconds
        self.arauPuchadesRt60Seconds = arauPuchadesRt60Seconds
    }
}

/// 【职责说明】：描述三维矩形包络腔体在低频驻波区求出的单个轴向（Axial）、切向（Tangential）或斜向（Oblique）简正本征模态 $(n_x, n_y, n_z)$。
/// 【设计模式】：三维亥姆霍兹波动方程本征模态值对象（3D Room Eigenmode Descriptor DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），区分轴向模态（`+6 dB` 边墙能量集中）、切向模态（`+3 dB`）与斜向模态以支持 Bonello 准则判别。
public struct RoomStandingWaveEigenmode: Equatable, Codable, Sendable, Identifiable {
    /// 模态唯一标识键（如 `"1-0-2"`）
    public var id: String { "\(nx)-\(ny)-\(nz)" }
    /// X 轴半波长阶数 $n_x$
    public let nx: Int
    /// Y 轴半波长阶数 $n_y$
    public let ny: Int
    /// Z 轴半波长阶数 $n_z$
    public let nz: Int
    /// 本征驻波频率 $f_{n_x,n_y,n_z} = \frac{c}{2}\sqrt{(n_x/L_x)^2 + (n_y/L_y)^2 + (n_z/L_z)^2}$（Hz）
    public let frequencyHz: Double
    /// 模态几何类别（`"Axial"`, `"Tangential"`, `"Oblique"`）
    public let modeClass: String
    /// 相对斜向模态的边界声压级能量权重（轴向 `4.0`，切向 `2.0`，斜向 `1.0`）
    public let boundaryEnergyWeight: Double

    /// 构造三维腔体简正驻波模态条目
    public init(
        nx: Int,
        ny: Int,
        nz: Int,
        frequencyHz: Double,
        modeClass: String,
        boundaryEnergyWeight: Double
    ) {
        self.nx = nx
        self.ny = ny
        self.nz = nz
        self.frequencyHz = frequencyHz
        self.modeClass = modeClass
        self.boundaryEnergyWeight = boundaryEnergyWeight
    }
}

/// 【职责说明】：汇总指定建筑声学空间的六倍频程四公式混响曲线、Schroeder 统计扩散交界频率、混响半径、低音温暖度比（BR）及 Bonello 三分之一倍频程驻波单调递增合格性报告。
/// 【设计模式】：建筑声学综合计量审计报告（Architectural Room Acoustics Metrology Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将几何射线统计域与低频波动模态域指标整合为不可变快照。
public struct ArchitecturalRoomMetrologyReport: Equatable, Codable, Sendable {
    /// 关联空间编号
    public let spaceID: String
    /// 室内实时计算声速 $c$（m/s）
    public let soundSpeedMps: Double
    /// 统计平均自由程 $\bar{\ell}$（m）
    public let meanFreePathMeters: Double
    /// Manfred Schroeder (1954) 波动模态域向统计扩散域过渡的临界频率 $f_{\text{Schroeder}} = 2000 \sqrt{RT_{60,1\text{kHz}} / V}$（Hz）
    public let schroederCrossoverHz: Double
    /// 直达声与混响声能量相等的临界混响半径 $r_c = 0.057 \sqrt{V / RT_{60,1\text{kHz}}}$（m）
    public let criticalDistanceMeters: Double
    /// Leo Beranek 低音比（Bass Ratio）：$\text{BR} = \frac{RT_{125} + RT_{250}}{RT_{500} + RT_{1000}}$（交响厅黄金区间 `1.10 .. 1.30`）
    public let beranekBassRatio: Double
    /// 高音明亮度比（Brilliance Ratio）：$\frac{RT_{2000} + RT_{4000}}{RT_{500} + RT_{1000}}$
    public let brillianceRatio: Double
    /// 六个倍频程的四模型混响对比表
    public let sixOctaveComparisons: [OctaveReverberationComparisonPoint]
    /// 最低前 24 阶简正驻波模态列表（按频率升序排列）
    public let lowest24Eigenmodes: [RoomStandingWaveEigenmode]
    /// Oscar Bonello (1981) 低频三分之一倍频程模态密度单调非递减判据是否完全通过
    public let passesBonelloMonotonicityCriterion: Bool
    /// 各低频三分之一倍频程内的模态计数序列
    public let bonelloThirdOctaveModalCounts: [Int]

    /// 构造建筑空间声学综合计量报告
    public init(
        spaceID: String,
        soundSpeedMps: Double,
        meanFreePathMeters: Double,
        schroederCrossoverHz: Double,
        criticalDistanceMeters: Double,
        beranekBassRatio: Double,
        brillianceRatio: Double,
        sixOctaveComparisons: [OctaveReverberationComparisonPoint],
        lowest24Eigenmodes: [RoomStandingWaveEigenmode],
        passesBonelloMonotonicityCriterion: Bool,
        bonelloThirdOctaveModalCounts: [Int]
    ) {
        self.spaceID = spaceID
        self.soundSpeedMps = soundSpeedMps
        self.meanFreePathMeters = meanFreePathMeters
        self.schroederCrossoverHz = schroederCrossoverHz
        self.criticalDistanceMeters = criticalDistanceMeters
        self.beranekBassRatio = beranekBassRatio
        self.brillianceRatio = brillianceRatio
        self.sixOctaveComparisons = sixOctaveComparisons
        self.lowest24Eigenmodes = lowest24Eigenmodes
        self.passesBonelloMonotonicityCriterion = passesBonelloMonotonicityCriterion
        self.bonelloThirdOctaveModalCounts = bonelloThirdOctaveModalCounts
    }
}

/// 【职责说明】：承载提琴/吉他音孔-背板双自由度耦合亥姆霍兹谐振（`A0` 与 `B1-` 耦合分裂）及大提琴 Schelleng 狼音（Wolf-Note）动力吸振消除器（Den Hartog TMD）的定量计算蓝图。
/// 【设计模式】：集总声学阻抗与耦合动力吸振结果值对象（Helmholtz & Wolf-Note TMD Blueprint DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），通过精确二自由度耦合特征多项式求解频率分裂与最优阻尼吸振质量。
public struct CoupledHelmholtzAndWolfSuppressorReport: Equatable, Codable, Sendable {
    /// 未耦合刚性壁亥姆霍兹空腔孤立谐振频率 $f_H = \frac{c}{2\pi}\sqrt{\frac{S_{\text{port}}}{V_{\text{cav}} L_{\text{eff}}}}$（Hz）
    public let rigidWallHelmholtzHz: Double
    /// 计入内外法兰辐射质量修正后的等效音孔气柱长度 $L_{\text{eff}} = L_{\text{neck}} + 1.7 a_{\text{port}}$（毫米 mm）
    public let effectiveNeckLengthMm: Double
    /// 音箱柔顺木板一阶主呼吸模态孤立频率 $f_{\text{plate}}$（Hz）
    public let uncoupledPlateModeHz: Double
    /// 腔体空气与弹性面板体积柔度耦合后分裂出的低阶 `A0` 空气呼吸共振峰（Hz）
    public let coupledLowerAirPeakA0Hz: Double
    /// 耦合分裂出的高阶主木板共振峰 `B1-`（Hz）
    public let coupledUpperBodyPeakB1Hz: Double
    /// 音孔粘滞边界层与声辐射总品质因数 $Q_{\text{Helmholtz}}$
    public let helmholtzQualityFactorQ: Double
    /// 大提琴琴弦与琴体主共振同频强耦合时的 Schelleng 临界狼音分裂拍频 $\Delta f_{\text{wolf}}$（Hz；每秒剧烈吞吐结巴次数！）
    public let unsuppressedWolfBeatRateHz: Double
    /// Den Hartog 动力调谐质量阻尼器（Wolf Eliminator Brass Tube）最优附加质量（克 g）
    public let optimalSuppressorMassGrams: Double
    /// 动力吸振器相对原狼音峰的最优失谐调音频率 $f_{\text{TMD}} = \frac{f_{\text{body}}}{1 + \mu}$（Hz）
    public let optimalSuppressorTuningHz: Double
    /// 动力吸振器橡胶衬套最优临界阻尼比 $\zeta_{\text{opt}} = \sqrt{\frac{3\mu}{8(1 + \mu)}}$
    public let optimalSuppressorDampingRatio: Double
    /// 安装调谐吸振器后的残余峰值导纳衰减分贝数（dB，通常可削平狼音尖峰 `11 .. 16 dB`！）
    public let wolfPeakSuppressionDb: Double

    /// 构造亥姆霍兹耦合音箱与大提琴狼音消除器报告
    public init(
        rigidWallHelmholtzHz: Double,
        effectiveNeckLengthMm: Double,
        uncoupledPlateModeHz: Double,
        coupledLowerAirPeakA0Hz: Double,
        coupledUpperBodyPeakB1Hz: Double,
        helmholtzQualityFactorQ: Double,
        unsuppressedWolfBeatRateHz: Double,
        optimalSuppressorMassGrams: Double,
        optimalSuppressorTuningHz: Double,
        optimalSuppressorDampingRatio: Double,
        wolfPeakSuppressionDb: Double
    ) {
        self.rigidWallHelmholtzHz = rigidWallHelmholtzHz
        self.effectiveNeckLengthMm = effectiveNeckLengthMm
        self.uncoupledPlateModeHz = uncoupledPlateModeHz
        self.coupledLowerAirPeakA0Hz = coupledLowerAirPeakA0Hz
        self.coupledUpperBodyPeakB1Hz = coupledUpperBodyPeakB1Hz
        self.helmholtzQualityFactorQ = helmholtzQualityFactorQ
        self.unsuppressedWolfBeatRateHz = unsuppressedWolfBeatRateHz
        self.optimalSuppressorMassGrams = optimalSuppressorMassGrams
        self.optimalSuppressorTuningHz = optimalSuppressorTuningHz
        self.optimalSuppressorDampingRatio = optimalSuppressorDampingRatio
        self.wolfPeakSuppressionDb = wolfPeakSuppressionDb
    }
}

/// 【职责说明】：标识 Jean-Marc Jot 反馈延迟网络（FDN）无损保能散射反馈矩阵的四类正交/酉群算子拓扑。
/// 【设计模式】：正交反馈矩阵策略枚举（Unitary FDN Scattering Matrix Strategy）。
/// 【设计原则】：遵循开闭原则（OCP），所有枚举分支生成的 $N \times N$ 矩阵均满足精确保能酉条件 $U^T U = I_N$。
public enum UnitaryFdnMatrixTopology: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Sylvester-Walsh 归一化阿达玛矩阵 $H_N / \sqrt{N}$（全通道等幅最大瞬态扩散，$O(N \log N)$ 快速蝶形变换）
    case normalizedWalshHadamard = "Sylvester-Walsh Hadamard"
    /// Householder 镜面反射矩阵 $I_N - \frac{2}{N} \mathbf{1}\mathbf{1}^T$（每个支路仅需 `2N` 次加减法，经典 Jot 高效拓扑）
    case householderReflection = "Householder Mirror Reflection"
    /// Stautner-Puckette 循环置换分块二维旋转正交矩阵（保留左右空间方位旋转感，适合水琴窟石瓮环绕混响）
    case pucketteCircularRotation = "Stautner-Puckette Spatial Ring"
    /// 级联黄金角 Givens 平面旋转稠密正交矩阵（消除阿达玛符号周期性，彻底粉碎金属回声染色）
    case cascadedGoldenGivens = "Cascaded Golden-Angle Givens"

    /// Identifiable 协议唯一标识符
    public var id: String { rawValue }
}

/// 【职责说明】：封装一套针对目标建筑空间平均自由程与高低频 $RT_{60}$ 精确合成的 $N \times N$（`N = 4, 8, 16`）反馈延迟网络互质素数延迟线、双频段 Jot 吸收搁架增益与正交散射矩阵校验蓝图。
/// 【设计模式】：参数化人工混响网络编译蓝图（Jot Unitary FDN Synthesis Blueprint DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），内置 $\|U^T U - I\|_F$ 弗罗贝尼乌斯正交残差硬校验，确保无损原型环路绝对零发散、零早衰。
public struct UnitaryFdnDesignBlueprint: Equatable, Codable, Sendable {
    /// 延迟支路阶数 $N$（`4`, `8` 或 `16`）
    public let orderN: Int
    /// 散射矩阵算子类型
    public let topology: UnitaryFdnMatrixTopology
    /// 采样率（Hz）
    public let sampleRateHz: Double
    /// 按对数间距围绕空间平均自由程选取的 $N$ 条两两互质素数采样延迟长度 $M_i$（samples）
    public let primeDelayLengthsSamples: [Int]
    /// 各支路保证低频衰减严格等于 `lowRt60Seconds` 的直流环路增益 $g_{\text{DC},i} = 10^{-3 M_i / (f_s \cdot RT_{60,\text{low}})}$
    public let branchLowGainCoefficients: [Double]
    /// 各支路保证奈奎斯特高频衰减严格等于 `highRt60Seconds` 的高频环路增益 $g_{\text{Nyq},i} = 10^{-3 M_i / (f_s \cdot RT_{60,\text{high}})}$
    public let branchHighGainCoefficients: [Double]
    /// 归一化 $N \times N$ 正交散射矩阵按行展平数组（长度 `N * N`）
    public let flattenedUnitaryMatrix: [Double]
    /// 实测正交保能残差范数 $\|U^T U - I_N\|_F$（数学无损门限 `< 1.0e-12`）
    public let unitarityResidualFrobeniusNorm: Double
    /// 回声脉冲密度达到高斯白噪声阈值（Schroeder `1000 echoes/sec`）所需的混合建立时间（毫秒 ms）
    public let echoDensityGaussianBuildMs: Double
    /// 总环形延迟线总时长对应的模态频率密度（modes / Hz，越大越无金属盒染色）
    public let modalDensityPerHz: Double

    /// 构造正交反馈延迟网络设计蓝图
    public init(
        orderN: Int,
        topology: UnitaryFdnMatrixTopology,
        sampleRateHz: Double,
        primeDelayLengthsSamples: [Int],
        branchLowGainCoefficients: [Double],
        branchHighGainCoefficients: [Double],
        flattenedUnitaryMatrix: [Double],
        unitarityResidualFrobeniusNorm: Double,
        echoDensityGaussianBuildMs: Double,
        modalDensityPerHz: Double
    ) {
        self.orderN = orderN
        self.topology = topology
        self.sampleRateHz = sampleRateHz
        self.primeDelayLengthsSamples = primeDelayLengthsSamples
        self.branchLowGainCoefficients = branchLowGainCoefficients
        self.branchHighGainCoefficients = branchHighGainCoefficients
        self.flattenedUnitaryMatrix = flattenedUnitaryMatrix
        self.unitarityResidualFrobeniusNorm = unitarityResidualFrobeniusNorm
        self.echoDensityGaussianBuildMs = echoDensityGaussianBuildMs
        self.modalDensityPerHz = modalDensityPerHz
    }
}

/// 【职责说明】：收录 28 座世界传奇交响厅堂、大教堂穹顶、地下储油回音石窟、京都古刹水琴窟陶瓮与钟表测音金库，并提供四公式混响对比、Bonello 简正模态校验、双耦合亥姆霍兹/狼音消除器及 $N \times N$ 正交 FDN 编译器的空间声学核心引擎。
/// 【设计模式】：建筑声学权威图鉴与混响网络综合引擎（Architectural Acoustics Atlas & Unitary FDN Compiler）。
/// 【设计原则】：遵循单一职责原则（SRP）与确定性数值计算规范，所有公式严格对齐 ISO 9613-1、ISO 3382 与 Jot (1991) 原始文献。
public struct ArchitecturalSpacesHelmholtzAndFdnAtlas: Sendable {

    /// 六个标准建筑声学倍频程中心频率（Hz）
    public static let standardSixOctaveHz: [Double] = [125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0]

    /// 构造无状态空间声学与 FDN 设计引擎
    public init() {}

    // MARK: - 1. 28 座传奇建筑厅堂、地下蓄水池、水琴窟陶瓮与消声测音金库图鉴 (SPC01 .. SPC28)

    /// 28 座权威建筑声学空间数据库
    public static let all28Spaces: [ArchitecturalSpaceAcousticSpec] = [
        // I. 世界殿堂级交响音乐厅与歌剧院 (SPC01 .. SPC09)
        .init(
            catalogNumber: 1,
            spaceTitle: "Musikverein GrosserGoldener Saal",
            cityAndYear: "Vienna, 1870 (Theophil Hansen)",
            category: .concertShoeboxAndVineyard,
            volumeCubicMeters: 15_000.0,
            dimensionsLxWxH: (48.8, 19.1, 17.75),
            absorptionX: [0.16, 0.17, 0.19, 0.20, 0.21, 0.22],
            absorptionY: [0.11, 0.12, 0.14, 0.15, 0.16, 0.18],
            absorptionZ: [0.22, 0.25, 0.29, 0.31, 0.32, 0.33],
            ambientTempCelsius: 20.5,
            relativeHumidityPercent: 48.0,
            acousticProvenance: "Archetypal narrow shoebox with gilt caryatids and hollow plaster ceiling yielding 2.04 s RT60 and enveloping lateral reflections."
        ),
        .init(
            catalogNumber: 2,
            spaceTitle: "Het Koninklijk Concertgebouw Grote Zaal",
            cityAndYear: "Amsterdam, 1888 (Adolf Leonard van Gendt)",
            category: .concertShoeboxAndVineyard,
            volumeCubicMeters: 18_780.0,
            dimensionsLxWxH: (44.0, 27.7, 17.1),
            absorptionX: [0.15, 0.16, 0.18, 0.19, 0.21, 0.23],
            absorptionY: [0.13, 0.14, 0.16, 0.17, 0.19, 0.21],
            absorptionZ: [0.21, 0.24, 0.28, 0.30, 0.31, 0.32],
            ambientTempCelsius: 20.0,
            relativeHumidityPercent: 52.0,
            acousticProvenance: "Wide coffered shoebox renowned for rich 1.22 Beranek Bass Ratio warmth and velvety late romantic string blend."
        ),
        .init(
            catalogNumber: 3,
            spaceTitle: "Boston Symphony Hall",
            cityAndYear: "Boston, 1900 (McKim, Mead & White · Wallace Sabine)",
            category: .concertShoeboxAndVineyard,
            volumeCubicMeters: 18_750.0,
            dimensionsLxWxH: (48.5, 22.9, 18.6),
            absorptionX: [0.18, 0.19, 0.20, 0.21, 0.22, 0.24],
            absorptionY: [0.12, 0.13, 0.15, 0.16, 0.17, 0.19],
            absorptionZ: [0.24, 0.27, 0.31, 0.33, 0.34, 0.35],
            ambientTempCelsius: 21.0,
            relativeHumidityPercent: 46.0,
            acousticProvenance: "First concert hall engineered quantitatively using Wallace Clement Sabine's reverberation equation and statue niche diffusers."
        ),
        .init(
            catalogNumber: 4,
            spaceTitle: "Berliner Philharmonie Grosser Saal",
            cityAndYear: "Berlin, 1963 (Hans Scharoun · Lothar Cremer)",
            category: .concertShoeboxAndVineyard,
            volumeCubicMeters: 21_000.0,
            dimensionsLxWxH: (52.0, 44.0, 17.5),
            absorptionX: [0.19, 0.19, 0.20, 0.20, 0.21, 0.23],
            absorptionY: [0.18, 0.18, 0.19, 0.20, 0.21, 0.22],
            absorptionZ: [0.25, 0.27, 0.29, 0.31, 0.32, 0.34],
            ambientTempCelsius: 20.5,
            relativeHumidityPercent: 49.0,
            acousticProvenance: "Pioneering terraced vineyard geometry where angled parapet walls supply crisp early lateral reflections to central seating."
        ),
        .init(
            catalogNumber: 5,
            spaceTitle: "Suntory Hall Main Auditorium",
            cityAndYear: "Tokyo, 1986 (Yasui Architects · Nagata Acoustics)",
            category: .concertShoeboxAndVineyard,
            volumeCubicMeters: 21_000.0,
            dimensionsLxWxH: (54.0, 36.0, 18.2),
            absorptionX: [0.17, 0.18, 0.19, 0.20, 0.21, 0.23],
            absorptionY: [0.16, 0.17, 0.18, 0.19, 0.20, 0.22],
            absorptionZ: [0.24, 0.26, 0.29, 0.31, 0.32, 0.33],
            ambientTempCelsius: 21.5,
            relativeHumidityPercent: 50.0,
            acousticProvenance: "Japanese vineyard jewel lined in white oak and Zelkova wood, prized for crystalline organ and percussion transient definition."
        ),
        .init(
            catalogNumber: 6,
            spaceTitle: "Elbphilharmonie Grosser Saal White-Skin",
            cityAndYear: "Hamburg, 2017 (Herzog & de Meuron · Yasuhisa Toyota)",
            category: .concertShoeboxAndVineyard,
            volumeCubicMeters: 23_000.0,
            dimensionsLxWxH: (51.0, 41.0, 22.0),
            absorptionX: [0.16, 0.17, 0.18, 0.19, 0.20, 0.22],
            absorptionY: [0.16, 0.17, 0.18, 0.19, 0.20, 0.21],
            absorptionZ: [0.26, 0.28, 0.31, 0.32, 0.33, 0.35],
            ambientTempCelsius: 20.5,
            relativeHumidityPercent: 50.0,
            acousticProvenance: "10,000 CNC-milled high-density gypsum-fiber cells scatter high-frequency wavefields uniformly without specular glare."
        ),
        .init(
            catalogNumber: 7,
            spaceTitle: "KKL Luzern Concert Hall Coupled Chambers",
            cityAndYear: "Lucerne, 1998 (Jean Nouvel · Russell Johnson Artec)",
            category: .concertShoeboxAndVineyard,
            volumeCubicMeters: 19_500.0,
            dimensionsLxWxH: (46.0, 22.5, 21.5),
            absorptionX: [0.14, 0.15, 0.16, 0.17, 0.18, 0.20],
            absorptionY: [0.11, 0.12, 0.13, 0.14, 0.15, 0.17],
            absorptionZ: [0.23, 0.26, 0.29, 0.31, 0.32, 0.34],
            ambientTempCelsius: 20.0,
            relativeHumidityPercent: 47.0,
            acousticProvenance: "Motorized concrete reverberation chamber doors couple an extra 6,000 m^3 halo volume for double-slope late bloom."
        ),
        .init(
            catalogNumber: 8,
            spaceTitle: "Teatro alla Scala Horseshoe Auditorium",
            cityAndYear: "Milan, 1778 (Giuseppe Piermarini)",
            category: .concertShoeboxAndVineyard,
            volumeCubicMeters: 11_250.0,
            dimensionsLxWxH: (33.5, 25.0, 19.5),
            absorptionX: [0.24, 0.26, 0.30, 0.33, 0.35, 0.37],
            absorptionY: [0.27, 0.29, 0.33, 0.36, 0.38, 0.40],
            absorptionZ: [0.26, 0.29, 0.34, 0.37, 0.39, 0.41],
            ambientTempCelsius: 21.5,
            relativeHumidityPercent: 48.0,
            acousticProvenance: "Six-tier velvet-draped Italianate horseshoe box theater yielding dry, ultra-intelligible 1.24 s bel-canto C50 clarity."
        ),
        .init(
            catalogNumber: 9,
            spaceTitle: "Bayreuth Festspielhaus Mystischer Abgrund",
            cityAndYear: "Bayreuth, 1876 (Richard Wagner · Otto Bruckwald)",
            category: .concertShoeboxAndVineyard,
            volumeCubicMeters: 10_300.0,
            dimensionsLxWxH: (35.0, 31.0, 16.5),
            absorptionX: [0.19, 0.20, 0.22, 0.24, 0.27, 0.30],
            absorptionY: [0.17, 0.18, 0.21, 0.23, 0.26, 0.29],
            absorptionZ: [0.23, 0.25, 0.29, 0.32, 0.35, 0.38],
            ambientTempCelsius: 21.0,
            relativeHumidityPercent: 52.0,
            acousticProvenance: "Timber-framed amphitheater with hooded sunken orchestra cowl filtering brass transients into dark low-mid glow."
        ),

        // II. 圣堂穹顶、中世纪洗礼堂与地下巨型回音石窟 (SPC10 .. SPC18)
        .init(
            catalogNumber: 10,
            spaceTitle: "Basilica di San Marco Antiphonal Domes",
            cityAndYear: "Venice, 1094 (Gabrieli Cori Spezzati)",
            category: .cathedralCisternAndCavern,
            volumeCubicMeters: 52_000.0,
            dimensionsLxWxH: (76.5, 62.5, 28.0),
            absorptionX: [0.06, 0.06, 0.07, 0.08, 0.09, 0.11],
            absorptionY: [0.06, 0.06, 0.07, 0.08, 0.09, 0.11],
            absorptionZ: [0.08, 0.09, 0.11, 0.12, 0.13, 0.15],
            ambientTempCelsius: 17.5,
            relativeHumidityPercent: 68.0,
            acousticProvenance: "Five gold-mosaic Byzantine domes and marble galleries inspiring Giovanni Gabrieli's polychoral brass echoes (4.8 s RT60)."
        ),
        .init(
            catalogNumber: 11,
            spaceTitle: "Hagia Sophia Pendentive Great Dome",
            cityAndYear: "Istanbul, 537 CE (Anthemius of Tralles & Isidore of Miletus)",
            category: .cathedralCisternAndCavern,
            volumeCubicMeters: 255_000.0,
            dimensionsLxWxH: (82.0, 73.0, 55.6),
            absorptionX: [0.05, 0.05, 0.06, 0.07, 0.08, 0.10],
            absorptionY: [0.05, 0.05, 0.06, 0.07, 0.08, 0.10],
            absorptionZ: [0.07, 0.08, 0.09, 0.10, 0.11, 0.13],
            ambientTempCelsius: 18.0,
            relativeHumidityPercent: 60.0,
            acousticProvenance: "Monumental 10.6-second low-mid reverberation where air-absorption relaxation gently tames 4 kHz energy down to 3.8 seconds."
        ),
        .init(
            catalogNumber: 12,
            spaceTitle: "Cathédrale Notre-Dame de Paris Nave Vault",
            cityAndYear: "Paris, 1260 (Perotin Organum Quadruplum)",
            category: .cathedralCisternAndCavern,
            volumeCubicMeters: 115_000.0,
            dimensionsLxWxH: (127.0, 48.0, 35.0),
            absorptionX: [0.05, 0.06, 0.07, 0.08, 0.09, 0.11],
            absorptionY: [0.05, 0.06, 0.07, 0.08, 0.09, 0.11],
            absorptionZ: [0.07, 0.08, 0.10, 0.11, 0.12, 0.14],
            ambientTempCelsius: 16.5,
            relativeHumidityPercent: 58.0,
            acousticProvenance: "Limestone sexpartite rib vaults sustaining 6.8-second modal drones over which Leonin and Perotin forged early polyphony."
        ),
        .init(
            catalogNumber: 13,
            spaceTitle: "Thomaskirche Leipzig Bach Organ Gallery",
            cityAndYear: "Leipzig, 1496 (J. S. Bach Cantorate 1723–1750)",
            category: .cathedralCisternAndCavern,
            volumeCubicMeters: 18_000.0,
            dimensionsLxWxH: (68.0, 25.0, 18.0),
            absorptionX: [0.12, 0.13, 0.14, 0.15, 0.16, 0.18],
            absorptionY: [0.11, 0.12, 0.13, 0.14, 0.16, 0.18],
            absorptionZ: [0.16, 0.18, 0.20, 0.22, 0.24, 0.26],
            ambientTempCelsius: 18.5,
            relativeHumidityPercent: 54.0,
            acousticProvenance: "Wooden galleries moderates Gothic stone reverberation to 2.6 s, preserving rapid contrapuntal fugue voice clarity."
        ),
        .init(
            catalogNumber: 14,
            spaceTitle: "Battistero di San Giovanni Conical Double-Dome",
            cityAndYear: "Pisa, 1152 (Diotisalvi Marble Rotunda)",
            category: .cathedralCisternAndCavern,
            volumeCubicMeters: 36_500.0,
            dimensionsLxWxH: (34.1, 34.1, 54.8),
            absorptionX: [0.018, 0.019, 0.021, 0.024, 0.028, 0.035],
            absorptionY: [0.018, 0.019, 0.021, 0.024, 0.028, 0.035],
            absorptionZ: [0.022, 0.024, 0.027, 0.030, 0.035, 0.042],
            ambientTempCelsius: 17.0,
            relativeHumidityPercent: 62.0,
            acousticProvenance: "Carrara marble rotunda with inner conical vault sustaining a legendary 12.5-second self-harmonizing arpeggio decay."
        ),
        .init(
            catalogNumber: 15,
            spaceTitle: "Inchindown Subterranean Fuel Cistern No. 1",
            cityAndYear: "Invergordon Scotland, 1941 (Trevor Cox Guinness Record)",
            category: .cathedralCisternAndCavern,
            volumeCubicMeters: 55_600.0,
            dimensionsLxWxH: (237.0, 9.0, 13.5),
            absorptionX: [0.005, 0.005, 0.006, 0.007, 0.009, 0.014],
            absorptionY: [0.004, 0.004, 0.005, 0.006, 0.008, 0.012],
            absorptionZ: [0.005, 0.005, 0.006, 0.007, 0.009, 0.014],
            ambientTempCelsius: 9.5,
            relativeHumidityPercent: 88.0,
            acousticProvenance: "45 cm oil-sealed concrete tunnel inside solid bedrock delivering extreme > 45 s low-frequency reverberation and humid high-Q sustain."
        ),
        .init(
            catalogNumber: 16,
            spaceTitle: "Dan Harpole Fort Worden Underground Cistern",
            cityAndYear: "Port Townsend Washington, 1908 (Stuart Dempster Deep Listening)",
            category: .cathedralCisternAndCavern,
            volumeCubicMeters: 16_100.0,
            dimensionsLxWxH: (56.7, 56.7, 4.3),
            absorptionX: [0.008, 0.009, 0.010, 0.012, 0.015, 0.020],
            absorptionY: [0.008, 0.009, 0.010, 0.012, 0.015, 0.020],
            absorptionZ: [0.010, 0.011, 0.012, 0.014, 0.018, 0.024],
            ambientTempCelsius: 12.5,
            relativeHumidityPercent: 82.0,
            acousticProvenance: "Cylindrical concrete cistern celebrated by Pauline Oliveros for 44-second omni-directional whispering-gallery phase blur."
        ),
        .init(
            catalogNumber: 17,
            spaceTitle: "Pantheon Coffered Concrete Rotunda & Oculus",
            cityAndYear: "Rome, 126 CE (Hadrianic Unreinforced Dome)",
            category: .cathedralCisternAndCavern,
            volumeCubicMeters: 57_500.0,
            dimensionsLxWxH: (43.3, 43.3, 43.3),
            absorptionX: [0.04, 0.04, 0.05, 0.06, 0.07, 0.09],
            absorptionY: [0.04, 0.04, 0.05, 0.06, 0.07, 0.09],
            absorptionZ: [0.08, 0.09, 0.10, 0.11, 0.12, 0.14],
            ambientTempCelsius: 19.0,
            relativeHumidityPercent: 55.0,
            acousticProvenance: "Five rings of 28 sunken dome coffers scatter radial focusing while the 8.8 m open sky oculus vents axial ceiling flutter."
        ),
        .init(
            catalogNumber: 18,
            spaceTitle: "Sanctuary of Asclepius Limestone Theater",
            cityAndYear: "Epidaurus, 340 BCE (Polykleitos the Younger)",
            category: .cathedralCisternAndCavern,
            volumeCubicMeters: 42_000.0,
            dimensionsLxWxH: (118.0, 58.0, 22.5),
            absorptionX: [0.35, 0.32, 0.28, 0.26, 0.28, 0.32],
            absorptionY: [0.35, 0.32, 0.28, 0.26, 0.28, 0.32],
            absorptionZ: [0.88, 0.86, 0.84, 0.82, 0.84, 0.86],
            ambientTempCelsius: 23.0,
            relativeHumidityPercent: 44.0,
            acousticProvenance: "55 stepped limestone seat tiers act as a Bragg diffraction high-pass acoustic filter suppressing < 500 Hz wind rumble while projecting 2 kHz formants!"
        ),

        // III. 京都古刹水琴窟陶瓮与维特鲁威共鸣青铜瓮 (SPC19 .. SPC22)
        .init(
            catalogNumber: 19,
            spaceTitle: "Enko-ji Temple Shigaraki Inverted Suikinkutsu Jar",
            cityAndYear: "Ichijoji Kyoto, Edo Period (48 cm Buried Stoneware)",
            category: .suikinkutsuAndResonatorJar,
            volumeCubicMeters: 0.115,
            dimensionsLxWxH: (0.46, 0.46, 0.68),
            absorptionX: [0.012, 0.011, 0.010, 0.012, 0.015, 0.022],
            absorptionY: [0.012, 0.011, 0.010, 0.012, 0.015, 0.022],
            absorptionZ: [0.025, 0.022, 0.018, 0.020, 0.025, 0.035],
            ambientTempCelsius: 14.5,
            relativeHumidityPercent: 95.0,
            acousticProvenance: "Inverted stoneware jar buried beneath washed river pebbles; bottom water pool tunes cavity modes between 580 Hz and 2.4 kHz."
        ),
        .init(
            catalogNumber: 20,
            spaceTitle: "Hosen-in Ohara Dual-Bamboo Suikinkutsu Cistern",
            cityAndYear: "Ohara Kyoto, Muromachi Garden (Twin Listening Culms)",
            category: .suikinkutsuAndResonatorJar,
            volumeCubicMeters: 0.168,
            dimensionsLxWxH: (0.52, 0.52, 0.78),
            absorptionX: [0.010, 0.010, 0.009, 0.011, 0.014, 0.020],
            absorptionY: [0.010, 0.010, 0.009, 0.011, 0.014, 0.020],
            absorptionZ: [0.020, 0.018, 0.016, 0.018, 0.022, 0.030],
            ambientTempCelsius: 13.5,
            relativeHumidityPercent: 96.0,
            acousticProvenance: "Deep twin-jar setup coupled via two hollow Moso bamboo tubes that act as 1/4-wave Helmholtz probes right to the listener's ear."
        ),
        .init(
            catalogNumber: 21,
            spaceTitle: "Bizen High-Fired Unglazed Iron-Clay Bell-Jar",
            cityAndYear: "Okayama Tradition, 1250°C Wood-Kiln Vitrified Cavern",
            category: .suikinkutsuAndResonatorJar,
            volumeCubicMeters: 0.092,
            dimensionsLxWxH: (0.42, 0.42, 0.62),
            absorptionX: [0.008, 0.008, 0.008, 0.009, 0.011, 0.016],
            absorptionY: [0.008, 0.008, 0.008, 0.009, 0.011, 0.016],
            absorptionZ: [0.018, 0.016, 0.014, 0.015, 0.019, 0.025],
            ambientTempCelsius: 15.0,
            relativeHumidityPercent: 94.0,
            acousticProvenance: "Dense unglazed Bizen ceramic walls ring with metallic koto-like upper partials when single Minnaert air bubbles detach."
        ),
        .init(
            catalogNumber: 22,
            spaceTitle: "Vitruvian Bronze Echeia Tetrachord Theater Vessel",
            cityAndYear: "De Architectura Book V.5, 25 BCE (Harmonic Niche Jar)",
            category: .suikinkutsuAndResonatorJar,
            volumeCubicMeters: 0.145,
            dimensionsLxWxH: (0.48, 0.48, 0.72),
            absorptionX: [0.006, 0.006, 0.007, 0.008, 0.010, 0.014],
            absorptionY: [0.006, 0.006, 0.007, 0.008, 0.010, 0.014],
            absorptionZ: [0.045, 0.040, 0.035, 0.030, 0.028, 0.032],
            ambientTempCelsius: 21.0,
            relativeHumidityPercent: 45.0,
            acousticProvenance: "Cast bronze Helmholtz resonator propped on stone wedges inside theater niches to sympathetically reinforce Nete and Hypate tetrachords."
        ),

        // IV. 传奇录音棚、室内乐沙龙与可变声学实验舱 (SPC23 .. SPC26)
        .init(
            catalogNumber: 23,
            spaceTitle: "Abbey Road Studio Two Acoustic Tile Room",
            cityAndYear: "St John's Wood London, 1931 (1960s Ensemble Live Room)",
            category: .chamberSalonAndScoringStage,
            volumeCubicMeters: 1_560.0,
            dimensionsLxWxH: (18.4, 11.4, 7.45),
            absorptionX: [0.26, 0.24, 0.22, 0.23, 0.25, 0.28],
            absorptionY: [0.22, 0.21, 0.20, 0.21, 0.23, 0.26],
            absorptionZ: [0.30, 0.28, 0.26, 0.27, 0.29, 0.32],
            ambientTempCelsius: 21.0,
            relativeHumidityPercent: 48.0,
            acousticProvenance: "Herringbone oak parquet floor with seaweed-filled wall quilt absorbers producing punchy 0.62 s drum and harpsichord slap ambience."
        ),
        .init(
            catalogNumber: 24,
            spaceTitle: "AIR Studios Lyndhurst Neogothic Scoring Hall",
            cityAndYear: "Hampstead London, 1884 / 1992 (Alfred Waterhouse · George Martin)",
            category: .chamberSalonAndScoringStage,
            volumeCubicMeters: 6_800.0,
            dimensionsLxWxH: (28.0, 20.0, 14.5),
            absorptionX: [0.18, 0.19, 0.20, 0.21, 0.23, 0.26],
            absorptionY: [0.17, 0.18, 0.19, 0.20, 0.22, 0.25],
            absorptionZ: [0.24, 0.26, 0.28, 0.29, 0.31, 0.34],
            ambientTempCelsius: 20.5,
            relativeHumidityPercent: 50.0,
            acousticProvenance: "Hexagonal church hall with movable canopy producing cinematic 1.38 s orchestral bloom without muddying rapid percussion ostinatos."
        ),
        .init(
            catalogNumber: 25,
            spaceTitle: "Esterhazy Palace Haydnsaal Chamber Salon",
            cityAndYear: "Eisenstadt, 1672 (Joseph Haydn String Quartet Cradle)",
            category: .chamberSalonAndScoringStage,
            volumeCubicMeters: 6_800.0,
            dimensionsLxWxH: (40.0, 14.2, 12.0),
            absorptionX: [0.14, 0.15, 0.16, 0.17, 0.19, 0.21],
            absorptionY: [0.10, 0.11, 0.12, 0.13, 0.15, 0.17],
            absorptionZ: [0.16, 0.18, 0.20, 0.22, 0.24, 0.26],
            ambientTempCelsius: 20.0,
            relativeHumidityPercent: 47.0,
            acousticProvenance: "Frescoed baroque banquet hall with narrow 14.2 m width delivering vivid 55 ms cross-wall reflections ideal for luthiery quartets."
        ),
        .init(
            catalogNumber: 26,
            spaceTitle: "IRCAM Espace de Projection Motorized Periactes",
            cityAndYear: "Place Igor-Stravinsky Paris, 1978 (Pierre Boulez · Peutz)",
            category: .chamberSalonAndScoringStage,
            volumeCubicMeters: 3_600.0,
            dimensionsLxWxH: (24.0, 15.5, 11.5),
            absorptionX: [0.21, 0.20, 0.19, 0.19, 0.20, 0.22],
            absorptionY: [0.19, 0.18, 0.18, 0.18, 0.19, 0.21],
            absorptionZ: [0.22, 0.21, 0.20, 0.20, 0.21, 0.23],
            ambientTempCelsius: 20.5,
            relativeHumidityPercent: 48.0,
            acousticProvenance: "171 motorized three-sided rotatable prism panels morphing smoothly between specular reflection, QRD diffusion, and broadband absorption."
        ),

        // V. 自由场消声尖劈暗室与日内瓦高级制表三问测音金库 (SPC27 .. SPC28)
        .init(
            catalogNumber: 27,
            spaceTitle: "Bell Labs Murray Hill Fiberglass Wedge Anechoic Vault",
            cityAndYear: "New Jersey, 1947 (Leo Beranek & Harvey Fletcher Free-Field)",
            category: .anechoicAndHorologyTestVault,
            volumeCubicMeters: 920.0,
            dimensionsLxWxH: (11.6, 9.2, 8.6),
            absorptionX: [0.975, 0.991, 0.995, 0.996, 0.996, 0.996],
            absorptionY: [0.975, 0.991, 0.995, 0.996, 0.996, 0.996],
            absorptionZ: [0.972, 0.990, 0.994, 0.996, 0.996, 0.996],
            ambientTempCelsius: 20.0,
            relativeHumidityPercent: 45.0,
            acousticProvenance: "1.4-meter deep fiberglass wedges suspended around a tensioned wire-rope floor achieving > 99.5% free-field absorption above 70 Hz."
        ),
        .init(
            catalogNumber: 28,
            spaceTitle: "Geneva Quai de l'Horloge Minute-Repeater Acoustic Booth",
            cityAndYear: "Geneva Watchmaking Bench (Spruce Soundboard & Micro-Vault)",
            category: .anechoicAndHorologyTestVault,
            volumeCubicMeters: 14.4,
            dimensionsLxWxH: (2.4, 2.0, 3.0),
            absorptionX: [0.18, 0.22, 0.26, 0.24, 0.18, 0.16],
            absorptionY: [0.42, 0.48, 0.54, 0.56, 0.58, 0.60],
            absorptionZ: [0.14, 0.16, 0.18, 0.16, 0.14, 0.13],
            ambientTempCelsius: 21.0,
            relativeHumidityPercent: 45.0,
            acousticProvenance: "Asymmetric watchmaker auditioning cabin: padded side walls kill lateral slap while Risoud spruce ceiling/table project 2–4 kHz repeater chimes!"
        )
    ]

    // MARK: - 2. 四大建筑混响模型（Sabine / Eyring / Fitzroy / Arau-Puchades）与 Bonello 模态密度综合求解器

    /// 计算给定建筑空间在全六个倍频程上的 Sabine、Eyring、Fitzroy、Arau-Puchades 混响曲线（计入 ISO 9613-1 温湿度空气分子衰减 $4 m V$），并枚举低频三维简正驻波模态检验 Oscar Bonello 单调递增声染色判据
    public static func analyzeRoomMetrology(
        space: ArchitecturalSpaceAcousticSpec
    ) -> ArchitecturalRoomMetrologyReport {
        let tempC = space.ambientTempCelsius
        let rh = space.relativeHumidityPercent
        let soundSpeed = 331.3 * Foundation.sqrt(1.0 + tempC / 273.15)

        let sx = 2.0 * space.widthYMeters * space.heightZMeters
        let sy = 2.0 * space.lengthXMeters * space.heightZMeters
        let sz = 2.0 * space.lengthXMeters * space.widthYMeters
        let sTotal = max(0.01, sx + sy + sz)
        let wx = sx / sTotal
        let wy = sy / sTotal
        let wz = sz / sTotal

        let vol = space.volumeCubicMeters
        // Sabine 经典比例常数 K = 24 * ln(10) / c（在 20°C c=343.2 m/s 时精确等于 0.16105 s/m！）
        let sabineK = (24.0 * Foundation.log(10.0)) / soundSpeed

        var bandPoints: [OctaveReverberationComparisonPoint] = []
        bandPoints.reserveCapacity(6)

        for idx in 0..<6 {
            let freq = standardSixOctaveHz[idx]
            let ax = min(max(space.absorptionX6Octaves[idx], 0.001), 0.996)
            let ay = min(max(space.absorptionY6Octaves[idx], 0.001), 0.996)
            let az = min(max(space.absorptionZ6Octaves[idx], 0.001), 0.996)

            let alphaMean = wx * ax + wy * ay + wz * az
            let mAir = iso9613PowerAirAttenuationPerMeter(
                frequencyHz: freq,
                celsius: tempC,
                relativeHumidityPercent: rh
            )
            let airTerm = 4.0 * mAir * vol

            // 1. Wallace Sabine (1900)
            let sabineDenom = max(1.0e-6, sTotal * alphaMean + airTerm)
            let rtSabine = (sabineK * vol) / sabineDenom

            // 2. Carl Eyring (1930)
            let eyringWall = -sTotal * Foundation.log(max(1.0e-5, 1.0 - alphaMean))
            let rtEyring = (sabineK * vol) / max(1.0e-6, eyringWall + airTerm)

            // 3. Dariel Fitzroy (1959): 非均匀三轴向颤动混响修正 T = (K*V / S^2) * (Sx/(-ln(1-ax)) + Sy/(-ln(1-ay)) + Sz/(-ln(1-az))) 含空气吸收并入
            let ex = max(1.0e-5, -Foundation.log(max(1.0e-5, 1.0 - ax)))
            let ey = max(1.0e-5, -Foundation.log(max(1.0e-5, 1.0 - ay)))
            let ez = max(1.0e-5, -Foundation.log(max(1.0e-5, 1.0 - az)))
            let fitzroyEffectiveAlpha = 1.0 / (wx / ex + wy / ey + wz / ez)
            let rtFitzroy = (sabineK * vol) / max(1.0e-6, sTotal * fitzroyEffectiveAlpha + airTerm)

            // 4. Higini Arau-Puchades (1988): 几何加权幂指数张量混响 T = K*V / (-S * (wx*ln(1-ax) + wy*ln(1-ay) + wz*ln(1-az)) + 4mV)
            // 注：在三维对数空间中，Arau-Puchades 的等效对数损耗率为 E_AP = (ex^wx) * (ey^wy) * (ez^wz)！
            let arauEffectiveLogLoss = Foundation.pow(ex, wx) * Foundation.pow(ey, wy) * Foundation.pow(ez, wz)
            let rtArau = (sabineK * vol) / max(1.0e-6, sTotal * arauEffectiveLogLoss + airTerm)

            bandPoints.append(
                OctaveReverberationComparisonPoint(
                    bandIndex: idx,
                    centerFrequencyHz: freq,
                    areaWeightedMeanAbsorption: alphaMean,
                    airAttenuationPowerCoeffPerM: mAir,
                    sabineRt60Seconds: rtSabine,
                    eyringRt60Seconds: rtEyring,
                    fitzroyRt60Seconds: rtFitzroy,
                    arauPuchadesRt60Seconds: rtArau
                )
            )
        }

        // 以 Eyring/Arau 在中频段的代表值计算 Schroeder 交界频率、混响半径、低音比 BR 与明亮度比
        let rt125 = bandPoints[0].arauPuchadesRt60Seconds
        let rt250 = bandPoints[1].arauPuchadesRt60Seconds
        let rt500 = bandPoints[2].arauPuchadesRt60Seconds
        let rt1k  = bandPoints[3].arauPuchadesRt60Seconds
        let rt2k  = bandPoints[4].arauPuchadesRt60Seconds
        let rt4k  = bandPoints[5].arauPuchadesRt60Seconds

        let midSum = max(0.001, rt500 + rt1k)
        let bassRatio = (rt125 + rt250) / midSum
        let brillianceRatio = (rt2k + rt4k) / midSum

        let schroederHz = 2000.0 * Foundation.sqrt(max(0.001, rt1k) / max(0.01, vol))
        let criticalDist = 0.057 * Foundation.sqrt(max(0.01, vol) / max(0.001, rt1k))

        // 三维矩形波动本征模态精确枚举与 Oscar Bonello 1/3 倍频程单调性审计
        // 为兼顾水琴窟小腔体（基频 ~250 Hz）与音乐厅大空间（基频 ~3.5 Hz），将搜索波数归一化到第一轴向基频 f_min 的 7 倍频带内！
        let fAxMin = (soundSpeed * 0.5) / max(space.lengthXMeters, max(space.widthYMeters, space.heightZMeters))
        let searchUpperHz = max(fAxMin * 6.5, min(260.0, fAxMin * 12.0))

        let maxNx = min(22, max(4, Int(ceil((2.0 * space.lengthXMeters * searchUpperHz) / soundSpeed))))
        let maxNy = min(22, max(4, Int(ceil((2.0 * space.widthYMeters * searchUpperHz) / soundSpeed))))
        let maxNz = min(22, max(4, Int(ceil((2.0 * space.heightZMeters * searchUpperHz) / soundSpeed))))

        var allModes: [RoomStandingWaveEigenmode] = []
        for nx in 0...maxNx {
            for ny in 0...maxNy {
                for nz in 0...maxNz {
                    if nx == 0 && ny == 0 && nz == 0 { continue }
                    let kx = Double(nx) / space.lengthXMeters
                    let ky = Double(ny) / space.widthYMeters
                    let kz = Double(nz) / space.heightZMeters
                    let fMode = 0.5 * soundSpeed * Foundation.sqrt(kx * kx + ky * ky + kz * kz)
                    if fMode <= searchUpperHz {
                        let nonZeroAxes = (nx > 0 ? 1 : 0) + (ny > 0 ? 1 : 0) + (nz > 0 ? 1 : 0)
                        let cls: String
                        let weight: Double
                        if nonZeroAxes == 1 {
                            cls = "Axial"
                            weight = 4.0
                        } else if nonZeroAxes == 2 {
                            cls = "Tangential"
                            weight = 2.0
                        } else {
                            cls = "Oblique"
                            weight = 1.0
                        }
                        allModes.append(
                            RoomStandingWaveEigenmode(
                                nx: nx,
                                ny: ny,
                                nz: nz,
                                frequencyHz: fMode,
                                modeClass: cls,
                                boundaryEnergyWeight: weight
                            )
                        )
                    }
                }
            }
        }
        allModes.sort { $0.frequencyHz < $1.frequencyHz }
        let lowest24 = Array(allModes.prefix(24))

        // 构建从 fAxMin 到 fAxMin * 4.0（两个八度共 6 个 1/3 倍频程带）的 Bonello 计数序列
        let twoThirdRoot = Foundation.pow(2.0, 1.0 / 3.0)
        let halfBandFactor = Foundation.pow(2.0, 1.0 / 6.0)
        var bonelloCounts: [Int] = []
        var fc = fAxMin * 1.15
        for _ in 0..<6 {
            let lo = fc / halfBandFactor
            let hi = fc * halfBandFactor
            let cnt = allModes.filter { $0.frequencyHz >= lo && $0.frequencyHz < hi }.count
            bonelloCounts.append(cnt)
            fc *= twoThirdRoot
        }

        var bonelloPass = true
        for b in 1..<bonelloCounts.count {
            if bonelloCounts[b] < bonelloCounts[b - 1] {
                bonelloPass = false
                break
            }
        }

        return ArchitecturalRoomMetrologyReport(
            spaceID: space.id,
            soundSpeedMps: soundSpeed,
            meanFreePathMeters: space.meanFreePathMeters,
            schroederCrossoverHz: schroederHz,
            criticalDistanceMeters: criticalDist,
            beranekBassRatio: bassRatio,
            brillianceRatio: brillianceRatio,
            sixOctaveComparisons: bandPoints,
            lowest24Eigenmodes: lowest24,
            passesBonelloMonotonicityCriterion: bonelloPass,
            bonelloThirdOctaveModalCounts: bonelloCounts
        )
    }

    // MARK: - 3. 双耦合亥姆霍兹音箱谐振与大提琴 Schelleng 狼音 Den Hartog 吸振器设计器

    /// 精确求解琴体空气腔与弹性面板耦合分裂出的 `A0 / B1-` 双谐振峰（如斯特拉迪瓦里小提琴 `275 Hz / 465 Hz` 或古典吉他 `98 Hz / 195 Hz`），并按 John Schelleng (1963) 琴弦-琴体强耦合导纳分裂方程与 Den Hartog 最优调谐质量阻尼器（TMD）理论计算大提琴狼音铜管消除器的精确质量、失谐频率与橡胶阻尼比
    public static func analyzeCoupledHelmholtzAndWolfSuppressor(
        cavityVolumeLiters: Double = 16.5,
        soundholeEquivalentRadiusMm: Double = 43.0,
        neckWallThicknessMm: Double = 2.6,
        uncoupledPlateModeHz: Double = 188.0,
        airBodyCouplingFactorKappa: Double = 0.24,
        effectiveBodyModalMassGrams: Double = 165.0,
        bowedStringWaveImpedanceRatio: Double = 0.046,
        suppressorToBodyMassRatioMu: Double = 0.055,
        airTemperatureCelsius: Double = 20.5
    ) -> CoupledHelmholtzAndWolfSuppressorReport {
        let tempC = min(max(airTemperatureCelsius, -5.0), 45.0)
        let soundSpeed = 331.3 * Foundation.sqrt(1.0 + tempC / 273.15)

        let volM3 = max(0.05, cavityVolumeLiters) * 1.0e-3
        let radiusM = max(1.5, soundholeEquivalentRadiusMm) * 1.0e-3
        let neckM = max(0.4, neckWallThicknessMm) * 1.0e-3
        // 双侧法兰孔口瑞利辐射质量末端修正：0.85 * a_port * 2 = 1.70 * a_port
        let lEffM = neckM + 1.70 * radiusM
        let portAreaM2 = Double.pi * radiusM * radiusM

        // 1. 刚性壁孤立亥姆霍兹频率 f_H
        let fHelmholtz = (soundSpeed / (2.0 * Double.pi)) * Foundation.sqrt(portAreaM2 / (volM3 * lEffM))
        let fPlate = max(25.0, uncoupledPlateModeHz)
        let kappa = min(max(airBodyCouplingFactorKappa, 0.0), 0.75)

        // 2. 二自由度空气腔-柔顺木板耦合特征方程：
        // (f^2 - f_H^2)(f^2 - f_P^2) - kappa^2 * f_H^2 * f_P^2 = 0
        let fh2 = fHelmholtz * fHelmholtz
        let fp2 = fPlate * fPlate
        let sumSq = fh2 + fp2
        let diffSq = fh2 - fp2
        let rad = Foundation.sqrt(diffSq * diffSq + 4.0 * kappa * kappa * fh2 * fp2)
        let lowerA0 = Foundation.sqrt(max(1.0, 0.5 * (sumSq - rad)))
        let upperB1 = Foundation.sqrt(max(lowerA0 * lowerA0 + 1.0, 0.5 * (sumSq + rad)))

        // 3. 音孔粘滞斯托克斯边界层损耗与声辐射阻决定的品质因数 Q_H
        let kinematicViscosity = 1.51e-5
        let omegaH = 2.0 * Double.pi * fHelmholtz
        let viscousSkinDepth = Foundation.sqrt((2.0 * kinematicViscosity) / max(1.0, omegaH))
        let radiationLoss = (omegaH * omegaH * portAreaM2) / (2.0 * Double.pi * soundSpeed * soundSpeed * lEffM) * lEffM
        let viscousLoss = viscousSkinDepth / max(1.0e-4, radiusM)
        let qHelmholtz = min(max(1.0 / max(1.0e-4, viscousLoss + radiationLoss), 4.0), 140.0)

        // 4. John Schelleng (1963) 大提琴 F#3/G3 (~180 Hz) 狼音分裂拍频：
        // 当琴弦基频精确落入琴体高 Q 主共振 B1Peak 时，无阻尼双耦合模态分裂宽度 Delta_f ~ f_body * sqrt(Z_string / Z_body_characteristic)
        let impRatio = min(max(bowedStringWaveImpedanceRatio, 0.002), 0.25)
        let wolfBeatHz = upperB1 * impRatio * 1.45

        // 5. J. P. Den Hartog (1956) 最优调谐质量阻尼器（Tuned-Mass Wolf Eliminator）闭式解析解：
        let mu = min(max(suppressorToBodyMassRatioMu, 0.005), 0.25)
        let bodyMassG = max(15.0, effectiveBodyModalMassGrams)
        let optMassG = bodyMassG * mu
        let optTuningHz = upperB1 / (1.0 + mu)
        let optZeta = Foundation.sqrt((3.0 * mu) / (8.0 * (1.0 + mu)))

        // 比较原琴体裸品质因数 Q_body (~38) 与加装最优 Den Hartog 吸振器后的等高双峰最大放大倍率 H_max = sqrt(1 + 2/mu)
        let bareBodyQ = 38.0
        let dampedPeakGain = Foundation.sqrt(1.0 + 2.0 / mu)
        let suppressionDb = max(0.0, 20.0 * Foundation.log10(max(1.0, bareBodyQ / dampedPeakGain)))

        return CoupledHelmholtzAndWolfSuppressorReport(
            rigidWallHelmholtzHz: fHelmholtz,
            effectiveNeckLengthMm: lEffM * 1000.0,
            uncoupledPlateModeHz: fPlate,
            coupledLowerAirPeakA0Hz: lowerA0,
            coupledUpperBodyPeakB1Hz: upperB1,
            helmholtzQualityFactorQ: qHelmholtz,
            unsuppressedWolfBeatRateHz: wolfBeatHz,
            optimalSuppressorMassGrams: optMassG,
            optimalSuppressorTuningHz: optTuningHz,
            optimalSuppressorDampingRatio: optZeta,
            wolfPeakSuppressionDb: suppressionDb
        )
    }

    // MARK: - 4. Jean-Marc Jot 任意阶（N = 4 / 8 / 16）保能正交 FDN 互质素数延迟与双频吸收编译器

    /// 为选定的建筑声学空间或自定义房间尺度自动编译 $N \times N$（`N = 4, 8, 16`）严格保能正交反馈延迟网络（支持 Hadamard、Householder、Stautner-Puckette 与 Golden-Givens 四种无损散射矩阵），自动围绕空间平均自由程搜索无公因子的对数均匀素数延迟线样本数，并计算消除脉宽依赖的 Jot 双频搁架吸收系数与正交残差范数 $\|U^T U - I_N\|_F$
    public static func designUnitaryFeedbackDelayNetwork(
        orderN requestedOrder: Int = 8,
        topology: UnitaryFdnMatrixTopology = .normalizedWalshHadamard,
        meanFreePathMeters: Double = 11.4,
        lowFrequencyRt60Seconds: Double = 2.25,
        highFrequencyRt60Seconds: Double = 1.45,
        sampleRateHz: Double = 48_000.0
    ) -> UnitaryFdnDesignBlueprint {
        // 规范化阶数为 4、8 或 16（以严格满足 Sylvester Walsh-Hadamard 与成对二维旋转构造）
        let n: Int
        if requestedOrder <= 4 {
            n = 4
        } else if requestedOrder <= 11 {
            n = 8
        } else {
            n = 16
        }

        let sr = max(8_000.0, sampleRateHz)
        let mfp = min(max(meanFreePathMeters, 0.22), 180.0)
        let cAir = 343.2
        let centerDelaySamples = max(47.0, (mfp / cAir) * sr)

        // 1. 围绕平均自由程跨度 [0.62 * d_mean, 1.68 * d_mean] 按指数均匀分布搜寻严格递增的素数延迟线长度 M_i
        let minDelay = max(29.0, centerDelaySamples * 0.62)
        let maxDelay = max(minDelay + Double(n * 6), centerDelaySamples * 1.68)
        var primeDelays: [Int] = []
        primeDelays.reserveCapacity(n)
        var lastPrime = 23

        for i in 0..<n {
            let frac = Double(i) / Double(max(1, n - 1))
            let targetSamples = minDelay * Foundation.pow(maxDelay / minDelay, frac)
            var candidate = max(lastPrime + 2, Int(targetSamples.rounded()))
            if candidate % 2 == 0 { candidate += 1 }
            while !isPrimePositive(candidate) {
                candidate += 2
            }
            primeDelays.append(candidate)
            lastPrime = candidate
        }

        // 2. Jean-Marc Jot (1991) 精确等衰减率支路增益：g_i = 10^(-3 * M_i / (f_s * RT60))
        let rtLow = min(max(lowFrequencyRt60Seconds, 0.04), 60.0)
        let rtHigh = min(max(highFrequencyRt60Seconds, 0.03), rtLow)
        var lowGains: [Double] = []
        var highGains: [Double] = []
        lowGains.reserveCapacity(n)
        highGains.reserveCapacity(n)

        var sumSamples = 0
        for m in primeDelays {
            sumSamples += m
            let tauSec = Double(m) / sr
            lowGains.append(Foundation.pow(10.0, (-3.0 * tauSec) / rtLow))
            highGains.append(Foundation.pow(10.0, (-3.0 * tauSec) / rtHigh))
        }

        // 3. 构建严格正交保能 N×N 散射矩阵 U
        let matrix2D = synthesizeUnitaryMatrix(orderN: n, topology: topology)
        var flat: [Double] = []
        flat.reserveCapacity(n * n)
        for r in 0..<n {
            for c in 0..<n {
                flat.append(matrix2D[r][c])
            }
        }

        // 4. 校验 ||U^T * U - I_N||_F 弗罗贝尼乌斯正交残差
        var residualSq = 0.0
        for i in 0..<n {
            for j in 0..<n {
                var dot = 0.0
                for k in 0..<n {
                    dot += matrix2D[k][i] * matrix2D[k][j]
                }
                let expected = (i == j) ? 1.0 : 0.0
                let diff = dot - expected
                residualSq += diff * diff
            }
        }
        let residualNorm = Foundation.sqrt(residualSq)

        // 5. 计算模态频率密度 D_f = (Sum M_i) / f_s 与到达 1000 echoes/s 高斯混响尾所需的回声建立时间
        let totalLoopSec = Double(sumSamples) / sr
        let meanLoopMs = (totalLoopSec / Double(n)) * 1000.0
        // 每经过一轮散射，非零分支数按有效扩散因子 k_eff 倍增（Hadamard/Givens ~ N，Householder ~ N-1，Puckette ~ 4）
        let branchingFactor: Double
        switch topology {
        case .normalizedWalshHadamard, .cascadedGoldenGivens:
            branchingFactor = Double(n) * 0.85
        case .householderReflection:
            branchingFactor = Double(n) * 0.65
        case .pucketteCircularRotation:
            branchingFactor = min(Double(n), 4.0)
        }
        let targetEchoesPerLoop = max(2.0, 1.0 * meanLoopMs) // 1000 echoes/sec == 1 echo/ms * loopMs
        let generations = max(1.0, Foundation.log(max(2.0, targetEchoesPerLoop * 4.0)) / Foundation.log(max(1.5, branchingFactor)))
        let buildTimeMs = generations * meanLoopMs

        return UnitaryFdnDesignBlueprint(
            orderN: n,
            topology: topology,
            sampleRateHz: sr,
            primeDelayLengthsSamples: primeDelays,
            branchLowGainCoefficients: lowGains,
            branchHighGainCoefficients: highGains,
            flattenedUnitaryMatrix: flat,
            unitarityResidualFrobeniusNorm: residualNorm,
            echoDensityGaussianBuildMs: buildTimeMs,
            modalDensityPerHz: totalLoopSec
        )
    }

    // MARK: - Private Physical & Matrix Helpers

    /// ISO 9613-1 大气声吸收声强指数衰减系数 $m_{\text{air}}$（单位 $\text{m}^{-1}$，直接用于 Sabine 分母 $+ 4 m_{\text{air}} V$）
    private static func iso9613PowerAirAttenuationPerMeter(
        frequencyHz: Double,
        celsius: Double,
        relativeHumidityPercent: Double
    ) -> Double {
        let tKelvin = 273.15 + celsius
        let tRef = 293.15 // 20°C
        let tTriple = 273.16
        // 水蒸气摩尔浓度百分比 h
        let pSatRatio = Foundation.pow(10.0, -6.8346 * Foundation.pow(tTriple / tKelvin, 1.261) + 4.6151)
        let hPercent = relativeHumidityPercent * pSatRatio

        // 氧气分子振动弛豫频率 frO 与氮气弛豫频率 frN (Hz)
        let frO = 24.0 + 4.04e4 * hPercent * ((0.02 + hPercent) / (0.391 + hPercent))
        let frN = Foundation.pow(tKelvin / tRef, -0.5) * (9.0 + 280.0 * hPercent * Foundation.exp(-4.170 * (Foundation.pow(tKelvin / tRef, -1.0 / 3.0) - 1.0)))

        let f2 = frequencyHz * frequencyHz
        let classicalTerm = 1.84e-11 * Foundation.pow(tKelvin / tRef, 0.5)
        let oxygenTerm = 0.01275 * Foundation.exp(-2239.1 / tKelvin) / (frO + f2 / frO)
        let nitrogenTerm = 0.1068 * Foundation.exp(-3352.0 / tKelvin) / (frN + f2 / frN)
        // alphaNpPerM 为声压奈培衰减系数（Np/m），声强能量衰减系数 m_air = 2 * alphaNpPerM
        let alphaNpPerM = f2 * (classicalTerm + Foundation.pow(tKelvin / tRef, -2.5) * (oxygenTerm + nitrogenTerm))
        return 2.0 * alphaNpPerM
    }

    private static func isPrimePositive(_ k: Int) -> Bool {
        if k < 2 { return false }
        if k == 2 || k == 3 { return true }
        if k % 2 == 0 || k % 3 == 0 { return false }
        var d = 5
        while d * d <= k {
            if k % d == 0 || k % (d + 2) == 0 { return false }
            d += 6
        }
        return true
    }

    private static func synthesizeUnitaryMatrix(
        orderN n: Int,
        topology: UnitaryFdnMatrixTopology
    ) -> [[Double]] {
        switch topology {
        case .normalizedWalshHadamard:
            var h: [[Double]] = [[1.0]]
            while h.count < n {
                let m = h.count
                var next = Array(repeating: Array(repeating: 0.0, count: 2 * m), count: 2 * m)
                for r in 0..<m {
                    for c in 0..<m {
                        let v = h[r][c]
                        next[r][c] = v
                        next[r][c + m] = v
                        next[r + m][c] = v
                        next[r + m][c + m] = -v
                    }
                }
                h = next
            }
            let norm = 1.0 / Foundation.sqrt(Double(n))
            for r in 0..<n {
                for c in 0..<n {
                    h[r][c] *= norm
                }
            }
            return h

        case .householderReflection:
            var u = Array(repeating: Array(repeating: 0.0, count: n), count: n)
            let twoOverN = 2.0 / Double(n)
            for r in 0..<n {
                for c in 0..<n {
                    u[r][c] = ((r == c) ? 1.0 : 0.0) - twoOverN
                }
            }
            return u

        case .pucketteCircularRotation:
            // Stautner & Puckette (1982) 推广的块循环二维旋转正交环：
            // 先做循环偶对移位，再对每组相邻对施加 pi/4 正交旋转，严格满足 U^T U = I_N！
            var u = Array(repeating: Array(repeating: 0.0, count: n), count: n)
            let invSqrt2 = 1.0 / Foundation.sqrt(2.0)
            let half = n / 2
            for k in 0..<half {
                let r0 = 2 * k
                let r1 = 2 * k + 1
                let c0 = (2 * k + 1) % n
                let c1 = (2 * k + 2) % n
                u[r0][c0] = invSqrt2
                u[r0][c1] = invSqrt2
                u[r1][c0] = -invSqrt2
                u[r1][c1] = invSqrt2
            }
            return u

        case .cascadedGoldenGivens:
            // 从单位矩阵出发，施加 3 层交错黄金分割角（2.399963 rad）Givens 平面正交旋转，生成无阿达玛周期伪影的稠密正交群元素！
            var u = Array(repeating: Array(repeating: 0.0, count: n), count: n)
            for i in 0..<n { u[i][i] = 1.0 }
            let goldenAngle = 2.399963229728653
            var stepIndex = 1
            for layer in 0..<4 {
                for p in 0..<(n - 1) {
                    let q = (p + 1 + layer) % n
                    if p == q { continue }
                    let theta = goldenAngle * Double(stepIndex) * 0.37
                    stepIndex += 1
                    let cs = Foundation.cos(theta)
                    let sn = Foundation.sin(theta)
                    for col in 0..<n {
                        let up = u[p][col]
                        let uq = u[q][col]
                        u[p][col] = cs * up - sn * uq
                        u[q][col] = sn * up + cs * uq
                    }
                }
            }
            return u
        }
    }
}
