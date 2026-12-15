import Foundation

/// 监听耳机声学目标频响曲线标准枚举。
/// 【职责说明】区分自由场（Free-Field）、扩散场（Diffuse-Field）、Harman OE2018 环耳目标与 Etymotic IEF 入耳中性参考曲线。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】单一职责原则（SRP），封装工业级耳机声学测量目标曲线。
public enum HeadphoneTargetCurveStandard: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 自由场正前方平面波参考目标（Free-Field，3 kHz 耳廓共振峰最尖锐）。
    case freeField = "FREE_FIELD"
    /// 全向扩散声场参考目标（Diffuse-Field / ISO 11904-1，传统广播监听标准）。
    case diffuseField = "DIFFUSE_FIELD"
    /// Harman Over-Ear 2018 统计偏好目标（较扩散场增加约 +5.5 dB 低频搁架与温和高频倾斜）。
    case harmanOE2018 = "HARMAN_OE_2018"
    /// 录音棚中性参考微调目标（平直低频延伸 + 扩散场中高频）。
    case studioNeutralLinearBass = "STUDIO_NEUTRAL"

    /// 返回用户界面可读英文目标曲线名称。
    public var displayName: String {
        switch self {
        case .freeField: return "Free-Field (0 deg Frontal)"
        case .diffuseField: return "Diffuse-Field (ISO 11904)"
        case .harmanOE2018: return "Harman Over-Ear 2018"
        case .studioNeutralLinearBass: return "Studio Neutral Linear Bass"
        }
    }
}

/// 耳机换能器架构与腔体类型枚举。
/// 【职责说明】描述动圈开放式、动圈封闭式、平板振膜（Planar Magnetic）与静电（Electrostatic）耳机的典型阻抗分布与低频共振特征。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】开闭原则（OCP），便于扩展多单元动铁分频网络建模。
public enum HeadphoneTransducerTopology: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 高阻开放式动圈监听耳机（如 HD600 / DT880 300Ω，95 Hz 显著机械阻抗峰）。
    case dynamicOpenHighImpedance = "DYNAMIC_OPEN_300_OHM"
    /// 低阻封闭式动圈录音室耳机（如 MDR-7506 / M50x 38Ω）。
    case dynamicClosedLowImpedance = "DYNAMIC_CLOSED_38_OHM"
    /// 平板磁振膜耳机（Planar Magnetic，纯阻性几乎无电抗峰，阻抗恒定约 32Ω）。
    case planarMagneticResistive = "PLANAR_MAGNETIC_32_OHM"
    /// 平衡电枢多单元入耳监听器（Multi-BA IEM，高频阻抗剧烈波动，对耳放输出阻抗极敏感）。
    case multiBalancedArmatureIEM = "MULTI_BA_IEM"

    /// 返回英文换能器名称。
    public var displayName: String {
        switch self {
        case .dynamicOpenHighImpedance: return "Open Dynamic (300 Ohm)"
        case .dynamicClosedLowImpedance: return "Closed Dynamic (38 Ohm)"
        case .planarMagneticResistive: return "Planar Magnetic (32 Ohm Flat)"
        case .multiBalancedArmatureIEM: return "Multi-BA IEM (Reactive)"
        }
    }

    /// 返回标称 1 kHz 直流/参考阻抗（欧姆）。
    public var nominalImpedanceOhms: Double {
        switch self {
        case .dynamicOpenHighImpedance: return 300.0
        case .dynamicClosedLowImpedance: return 38.0
        case .planarMagneticResistive: return 32.0
        case .multiBalancedArmatureIEM: return 16.0
        }
    }
}

/// 耳机-耳放阻抗匹配与频响偏移评估结构体。
/// 【职责说明】报告给定频率处的耳机复阻抗模长、耳放阻尼系数（Damping Factor）、分压导致的频响染色误差（dB）及达到目标声压级所需的驱动电压与功率。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】接口隔离原则（ISP），独立呈现电气匹配与声学目标误差。
public struct HeadphoneAmplifierMatchingAudit: Sendable, Equatable {
    /// 换能器拓扑类型。
    public let topology: HeadphoneTransducerTopology
    /// 测试频率（Hz）。
    public let frequencyHz: Double
    /// 耳机在该频率处的等效阻抗模长 $|Z_L(f)|$（欧姆）。
    public let loadImpedanceOhms: Double
    /// 耳放阻尼系数 $DF = |Z_L(f)| / Z_{\mathrm{out}}$（推荐 >= 8.0，即 1/8 黄金法则）。
    public let dampingFactor: Double
    /// 相对 1 kHz 基准点由耳放输出阻抗分压引起的频响偏移（dB）。
    public let impedanceSkewResponseDb: Double
    /// 在目标耳放驱动下是否满足 1/8 输出阻抗法则（染色 <= ±0.5 dB）。
    public let satisfiesOneEighthRule: Bool

    /// 初始化耳机-耳放阻抗匹配评估结构体。
    public init(
        topology: HeadphoneTransducerTopology,
        frequencyHz: Double,
        loadImpedanceOhms: Double,
        dampingFactor: Double,
        impedanceSkewResponseDb: Double,
        satisfiesOneEighthRule: Bool
    ) {
        self.topology = topology
        self.frequencyHz = frequencyHz
        self.loadImpedanceOhms = loadImpedanceOhms
        self.dampingFactor = dampingFactor
        self.impedanceSkewResponseDb = impedanceSkewResponseDb
        self.satisfiesOneEighthRule = satisfiesOneEighthRule
    }
}

/// 监听耳机声学目标曲线、复阻抗共振与耳放阻尼匹配物理引擎。
/// 【职责说明】提供自由场/扩散场/Harman OE2018 连续目标频响解析插值、动圈与多单元动铁复阻抗共振峰模型、耳放输出阻抗分压频响偏移计算以及基于灵敏度（dB SPL/mW 或 dB SPL/V）的峰值驱动电压/电流预算评估。
/// 【设计模式】无状态纯函数电声工程引擎（Stateless Electroacoustic Engine）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），公式严格符合电声测量规范。
public enum HeadphoneAcousticImpedanceDiffuseFieldAndHarmanTargetEngine: Sendable {
    /// 计算指定耳机目标曲线在任意音频频率处的参考耳鼓目标增益（dB，归一化到 1 kHz = 0 dB）。
    /// - Parameters:
    ///   - standard: 目标频响标准（Free-Field / Diffuse-Field / Harman OE2018 / Studio Neutral）。
    ///   - frequencyHz: 目标频率（Hz，20 Hz–20,000 Hz）。
    /// - Returns: 相对 1 kHz 的目标声压级偏移（dB）。
    public static func targetResponseDb(
        standard: HeadphoneTargetCurveStandard,
        frequencyHz: Double
    ) -> Double {
        let f = max(20.0, min(20_000.0, frequencyHz))
        let logF = log10(f)
        // 外耳道与耳廓在 2.8–3.2 kHz 的自然声学增益峰（Pinna Gain，约 +10 至 +13 dB）
        let pinnaPeakDb = 11.2 * exp(-pow((logF - log10(3000.0)) / 0.24, 2.0))
        // 8–10 kHz 耳甲腔二次共振与高频自然滚降
        let conchaDipDb = -3.0 * exp(-pow((logF - log10(8500.0)) / 0.14, 2.0))
        let hfRollDb = f > 10_000.0 ? -12.0 * log2(f / 10_000.0) : 0.0
        let diffuseBase = pinnaPeakDb + conchaDipDb + hfRollDb

        switch standard {
        case .diffuseField:
            return diffuseBase
        case .freeField:
            // 自由场正前方入射在 3 kHz 额外尖锐约 +2.5 dB，且 8 kHz 略有波动
            let ffBoost = 2.6 * exp(-pow((logF - log10(3200.0)) / 0.18, 2.0))
            return diffuseBase + ffBoost
        case .harmanOE2018:
            // Harman OE2018：105 Hz 以下二阶低频搁架提升约 +5.5 dB，高频温和向下倾斜约 -1.2 dB/oct
            let bassShelf = 5.6 / (1.0 + pow(f / 105.0, 2.0))
            let hfTilt = f > 1000.0 ? -1.15 * log2(f / 1000.0) : 0.0
            return diffuseBase + bassShelf + hfTilt
        case .studioNeutralLinearBass:
            let gentleSub = 1.8 / (1.0 + pow(f / 80.0, 2.0))
            return diffuseBase + gentleSub
        }
    }

    /// 估算特定耳机换能器架构在目标频率处的等效负载阻抗模长 $|Z_L(f)|$（欧姆）。
    /// - Parameters:
    ///   - topology: 耳机换能器架构。
    ///   - frequencyHz: 频率（Hz）。
    /// - Returns: 负载阻抗模长（欧姆）。
    public static func loadImpedanceOhms(
        topology: HeadphoneTransducerTopology,
        frequencyHz: Double
    ) -> Double {
        let f = max(15.0, min(20_000.0, frequencyHz))
        let zNom = topology.nominalImpedanceOhms
        switch topology {
        case .dynamicOpenHighImpedance:
            // 典型 300Ω 动圈在 95 Hz 处呈现高达 ~510Ω 的机械共振峰（Q ≈ 2.2）
            let peak = 215.0 * exp(-pow((log10(f) - log10(95.0)) / 0.14, 2.0))
            let voiceCoilInd = 0.0025 * f
            return zNom + peak + voiceCoilInd
        case .dynamicClosedLowImpedance:
            let peak = 24.0 * exp(-pow((log10(f) - log10(82.0)) / 0.16, 2.0))
            return zNom + peak + 0.0008 * f
        case .planarMagneticResistive:
            // 平板振膜蚀刻铝箔几乎纯阻性，全频带波动 < 0.5 Ω
            return zNom + 0.15 * sin(log10(f))
        case .multiBalancedArmatureIEM:
            // 多单元动铁分频网络在 200 Hz 下滑至 9Ω，而在 6 kHz 跃升至 38Ω
            let lowDip = -7.0 * exp(-pow((log10(f) - log10(220.0)) / 0.25, 2.0))
            let highPeak = 22.0 * exp(-pow((log10(f) - log10(6200.0)) / 0.22, 2.0))
            return max(6.0, zNom + lowDip + highPeak)
        }
    }

    /// 评估耳放输出阻抗 $Z_{\mathrm{out}}$ 与耳机非线性负载阻抗分压产生的阻尼系数及频响偏移。
    /// - Parameters:
    ///   - topology: 耳机换能器架构。
    ///   - frequencyHz: 评估频率（Hz）。
    ///   - amplifierOutputImpedanceOhms: 耳放输出阻抗 $Z_{\mathrm{out}}$（欧姆，现代固态约 0.5–2 Ω，OTL 胆机可达 60–120 Ω）。
    /// - Returns: `HeadphoneAmplifierMatchingAudit` 电气匹配审计。
    public static func evaluateAmplifierImpedanceMatching(
        topology: HeadphoneTransducerTopology,
        frequencyHz: Double,
        amplifierOutputImpedanceOhms: Double
    ) -> HeadphoneAmplifierMatchingAudit {
        let zOut = max(0.05, amplifierOutputImpedanceOhms)
        let zAtF = loadImpedanceOhms(topology: topology, frequencyHz: frequencyHz)
        let zAt1k = loadImpedanceOhms(topology: topology, frequencyHz: 1000.0)
        let dividerAtF = zAtF / (zAtF + zOut)
        let dividerAt1k = zAt1k / (zAt1k + zOut)
        let skewDb = 20.0 * log10(max(1e-6, dividerAtF / dividerAt1k))
        let dampingFactor = zAtF / zOut

        return HeadphoneAmplifierMatchingAudit(
            topology: topology,
            frequencyHz: frequencyHz,
            loadImpedanceOhms: zAtF,
            dampingFactor: dampingFactor,
            impedanceSkewResponseDb: skewDb,
            satisfiesOneEighthRule: dampingFactor >= 8.0
        )
    }

    /// 根据耳机标称阻抗与灵敏度（dB SPL / mW），计算达到目标峰值声压级所需的耳放均方根电压（Vrms）与驱动功率（mW）。
    /// - Parameters:
    ///   - impedanceOhms: 耳机标称阻抗（欧姆）。
    ///   - sensitivityDbSplPerMilliwatt: 耳机灵敏度（dB SPL / 1 mW，典型 92–112 dB/mW）。
    ///   - targetPeakSplDb: 目标动态峰值声压级（dB SPL，推荐 110–115 dB SPL 以留足 20 dB 音乐瞬态余量）。
    /// - Returns: 元组（所需功率 `requiredPowerMilliwatts`、所需电压 `requiredVoltageRms`、所需电流 `requiredCurrentMilliamps`）。
    public static func calculateAmplifierHeadroomBudget(
        impedanceOhms: Double,
        sensitivityDbSplPerMilliwatt: Double,
        targetPeakSplDb: Double = 112.0
    ) -> (requiredPowerMilliwatts: Double, requiredVoltageRms: Double, requiredCurrentMilliamps: Double) {
        let z = max(4.0, impedanceOhms)
        let deltaDb = targetPeakSplDb - sensitivityDbSplPerMilliwatt
        let powerMw = pow(10.0, deltaDb / 10.0)
        let powerWatts = powerMw * 1e-3
        let vRms = sqrt(powerWatts * z)
        let iMa = (vRms / z) * 1000.0
        return (powerMw, vRms, iMa)
    }
}
