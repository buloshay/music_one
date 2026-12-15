import Foundation

/// 一阶传声器极性指向模式枚举。
/// 【职责说明】定义全指向、宽心形、心形、超心形、强心形与双指向（8 字形）的压力/压差混合系数 $\alpha$。
/// 【设计模式】值类型枚举（Value Enum），将指向性物理参数封装为只读计算属性。
/// 【设计原则】单一职责原则（SRP），将极性响应解析式与立体声制式解耦。
public enum MicrophonePolarPattern: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 全指向（Omnidirectional，$\alpha = 0.00$，纯压力式，无近讲效应）。
    case omnidirectional = "OMNIDIRECTIONAL"
    /// 宽心形 / 亚心形（Subcardioid，$\alpha = 0.30$）。
    case subcardioid = "SUBCARDIOID"
    /// 标准心形（Cardioid，$\alpha = 0.50$，180° 零点）。
    case cardioid = "CARDIOID"
    /// 超心形（Supercardioid，$\alpha = 0.63$，126° 零点，最大前向距离因数 1.9）。
    case supercardioid = "SUPERCARDIOID"
    /// 强心形（Hypercardioid，$\alpha = 0.75$，110° 零点，最大随机入射抑制 6.0 dB）。
    case hypercardioid = "HYPERCARDIOID"
    /// 8 字双指向（Figure-8 / Bidirectional，$\alpha = 1.00$，90° 零点，纯压差式）。
    case figureEight = "FIGURE_EIGHT"

    /// 返回用户界面可读英文指向名称。
    public var displayName: String {
        switch self {
        case .omnidirectional: return "Omnidirectional (Pressure)"
        case .subcardioid: return "Subcardioid (Wide Cardioid)"
        case .cardioid: return "Cardioid (180 deg Null)"
        case .supercardioid: return "Supercardioid (126 deg Null)"
        case .hypercardioid: return "Hypercardioid (110 deg Null)"
        case .figureEight: return "Figure-8 (Pressure Gradient)"
        }
    }

    /// 返回压差梯度成分权重 $\alpha \in [0, 1]$，其中 $P(\theta) = (1 - \alpha) + \alpha \cos\theta$。
    public var pressureGradientAlpha: Double {
        switch self {
        case .omnidirectional: return 0.00
        case .subcardioid: return 0.30
        case .cardioid: return 0.50
        case .supercardioid: return 0.63
        case .hypercardioid: return 0.75
        case .figureEight: return 1.00
        }
    }

    /// 返回理论最大抑制零点入射角（度）；全指向无零点返回 `nil`。
    public var nullAngleDegrees: Double? {
        let a = pressureGradientAlpha
        guard a >= 0.5 else { return nil }
        let cosTheta = -(1.0 - a) / a
        return acos(max(-1.0, min(1.0, cosTheta))) * 180.0 / Double.pi
    }
}

/// 经典立体声拾音制式枚举。
/// 【职责说明】收录 XY、Blumlein、ORTF、NOS、DIN、Decca Tree 与 Jecklin Disk 的振膜间距与张角几何标准。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】开闭原则（OCP），新立体声制式可直接新增枚举分支。
public enum StereoMicrophoneTechnique: String, CaseIterable, Sendable, Equatable, Hashable {
    /// X/Y 同点心形（0 cm 间距，90° 张角，纯声级差，完美单声道兼容）。
    case xyCoincident90 = "XY_90"
    /// Blumlein 同点 8 字对（0 cm 间距，90° 张角，自然厅堂感）。
    case blumleinPair = "BLUMLEIN"
    /// 法国广播 ORTF 近同点心形（17 cm 间距，110° 张角）。
    case ortfFrench = "ORTF"
    /// 荷兰广播 NOS 近同点心形（30 cm 间距，90° 张角）。
    case nosDutch = "NOS"
    /// 德国广播 DIN 近同点心形（20 cm 间距，90° 张角）。
    case dinGerman = "DIN"
    /// Jecklin Disk OSS 声障板全指向对（36 cm 间距，中置 35 cm 吸声障板）。
    case jecklinDiskOSS = "JECKLIN_OSS"

    /// 返回英文制式名称。
    public var displayName: String {
        switch self {
        case .xyCoincident90: return "X/Y Coincident (0 cm, 90 deg)"
        case .blumleinPair: return "Blumlein Pair (Fig-8, 90 deg)"
        case .ortfFrench: return "ORTF (17 cm, 110 deg)"
        case .nosDutch: return "NOS (30 cm, 90 deg)"
        case .dinGerman: return "DIN (20 cm, 90 deg)"
        case .jecklinDiskOSS: return "Jecklin Disk OSS (36 cm)"
        }
    }

    /// 返回左/右传声器振膜物理间距（厘米）。
    public var capsuleSpacingCm: Double {
        switch self {
        case .xyCoincident90, .blumleinPair: return 0.0
        case .ortfFrench: return 17.0
        case .nosDutch: return 30.0
        case .dinGerman: return 20.0
        case .jecklinDiskOSS: return 36.0
        }
    }

    /// 返回两支传声器主轴之间的夹角（度）。
    public var includedAngleDegrees: Double {
        switch self {
        case .xyCoincident90, .blumleinPair, .nosDutch, .dinGerman: return 90.0
        case .ortfFrench: return 110.0
        case .jecklinDiskOSS: return 40.0
        }
    }

    /// 返回该立体声制式所用的标准极性指向。
    public var capsulePolarPattern: MicrophonePolarPattern {
        switch self {
        case .blumleinPair: return .figureEight
        case .jecklinDiskOSS: return .omnidirectional
        default: return .cardioid
        }
    }
}

/// 传声器极性响应与声压梯度近讲效应评估结构体。
/// 【职责说明】汇总特定入射角、频率与拾音距离下的极性衰减、距离因数 DSF、随机入射抑制及低频近讲提升量。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】接口隔离原则（ISP），输出独立的极性、扩散场与近讲指标。
public struct MicrophoneDirectivityAndProximityAudit: Sendable, Equatable {
    /// 极性指向类型。
    public let polarPattern: MicrophonePolarPattern
    /// 声源入射偏轴角（度，0° 为正轴）。
    public let incidenceAngleDegrees: Double
    /// 相对正轴（0°）的极性响应增益（dB，<= 0）。
    public let offAxisAttenuationDb: Double
    /// 随机入射能量效率（REE，无量纲 0...1，全指向为 1.0）。
    public let randomEnergyEfficiency: Double
    /// 距离因数（Distance Factor, DSF = 1 / sqrt(REE)，表示等效混响拾取距离倍率）。
    public let distanceFactor: Double
    /// 声压梯度近讲低频提升量（dB，>= 0）。
    public let proximityLowFrequencyBoostDb: Double

    /// 初始化传声器极性响应与近讲效应评估结构体。
    public init(
        polarPattern: MicrophonePolarPattern,
        incidenceAngleDegrees: Double,
        offAxisAttenuationDb: Double,
        randomEnergyEfficiency: Double,
        distanceFactor: Double,
        proximityLowFrequencyBoostDb: Double
    ) {
        self.polarPattern = polarPattern
        self.incidenceAngleDegrees = incidenceAngleDegrees
        self.offAxisAttenuationDb = offAxisAttenuationDb
        self.randomEnergyEfficiency = randomEnergyEfficiency
        self.distanceFactor = distanceFactor
        self.proximityLowFrequencyBoostDb = proximityLowFrequencyBoostDb
    }
}

/// 立体声拾音制式声像映射与单声道兼容性评估结构体。
/// 【职责说明】描述给定偏角声源在左右传声器间产生的时间差 ITD（ms）、声级差 ILD（dB）以及预估声像偏置百分比。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），基于 Williams 立体声定位法则计算精确声像分布。
public struct StereoImageProjectionAudit: Sendable, Equatable {
    /// 立体声拾音制式。
    public let technique: StereoMicrophoneTechnique
    /// 声源相对正中轴的偏角（度，正值为右侧）。
    public let sourceAngleDegrees: Double
    /// 左右通道到达时间差 ITD（毫秒）。
    public let interchannelTimeDiffMs: Double
    /// 左右通道声级差 ILD（dB）。
    public let interchannelLevelDiffDb: Double
    /// 综合声像偏移百分比（-100% 极左 ... 0% 正中 ... +100% 极右）。
    public let stereoImageDisplacementPercent: Double
    /// 是否存在显著梳状滤波风险（间距 > 0 cm 时单声道叠加产生高频陷波）。
    public let hasMonoCombFilterRisk: Bool

    /// 初始化立体声拾音制式声像评估结构体。
    public init(
        technique: StereoMicrophoneTechnique,
        sourceAngleDegrees: Double,
        interchannelTimeDiffMs: Double,
        interchannelLevelDiffDb: Double,
        stereoImageDisplacementPercent: Double,
        hasMonoCombFilterRisk: Bool
    ) {
        self.technique = technique
        self.sourceAngleDegrees = sourceAngleDegrees
        self.interchannelTimeDiffMs = interchannelTimeDiffMs
        self.interchannelLevelDiffDb = interchannelLevelDiffDb
        self.stereoImageDisplacementPercent = stereoImageDisplacementPercent
        self.hasMonoCombFilterRisk = hasMonoCombFilterRisk
    }
}

/// 录音棚传声器极性指向、近讲效应与立体声制式声像物理引擎。
/// 【职责说明】基于球面波声压梯度方程、三维扩散场随机能量积分与 Williams ITD/ILD 联合定位模型，提供传声器极性图绘制、近讲低频隆起估算及立体声声场宽度分析。
/// 【设计模式】无状态纯函数声学服务（Stateless Acoustic Physics Service）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），零可变状态。
public enum MicrophoneCapsuleDirectivityPolarAndProximityEffectEngine: Sendable {
    /// 计算指定极性传声器在偏轴角、频率与拾音距离下的完整极性与近讲效应评估。
    /// - Parameters:
    ///   - pattern: 传声器极性指向。
    ///   - incidenceAngleDegrees: 声源偏离正轴角度（度）。
    ///   - frequencyHz: 评估频率（Hz，近讲效应在 40–250 Hz 最显著）。
    ///   - sourceDistanceMeters: 声源至振膜距离（米，典型近讲 0.05–0.30 m）。
    /// - Returns: `MicrophoneDirectivityAndProximityAudit` 综合报告。
    public static func evaluateDirectivityAndProximity(
        pattern: MicrophonePolarPattern,
        incidenceAngleDegrees: Double,
        frequencyHz: Double,
        sourceDistanceMeters: Double
    ) -> MicrophoneDirectivityAndProximityAudit {
        let alpha = pattern.pressureGradientAlpha
        let thetaRad = incidenceAngleDegrees * Double.pi / 180.0
        let linearGain = abs((1.0 - alpha) + alpha * cos(thetaRad))
        let offAxisDb = 20.0 * log10(max(1e-6, linearGain))

        // 三维球面积分求得随机入射能量效率：REE = (1 - alpha)^2 + (1/3) * alpha^2
        let ree = pow(1.0 - alpha, 2.0) + (alpha * alpha) / 3.0
        let dsf = 1.0 / sqrt(max(1e-6, ree))

        // 球面波声压梯度近讲效应：压差支路幅值增益为 sqrt(1 + (1 / (k * r))^2)
        let speedOfSound = 343.2
        let k = (2.0 * Double.pi * max(15.0, frequencyHz)) / speedOfSound
        let r = max(0.015, sourceDistanceMeters)
        let kr = k * r
        let gradientNearFieldFactor = sqrt(1.0 + 1.0 / (kr * kr))
        // 合成正轴压力与压差支路：|(1 - alpha) + alpha * (1 - j/(kr))|
        let realPart = 1.0
        let imagPart = -alpha / kr
        let netProximityLinear = sqrt(realPart * realPart + imagPart * imagPart)
        let proximityBoostDb = 20.0 * log10(max(1.0, min(gradientNearFieldFactor, netProximityLinear)))

        return MicrophoneDirectivityAndProximityAudit(
            polarPattern: pattern,
            incidenceAngleDegrees: incidenceAngleDegrees,
            offAxisAttenuationDb: offAxisDb,
            randomEnergyEfficiency: ree,
            distanceFactor: dsf,
            proximityLowFrequencyBoostDb: proximityBoostDb
        )
    }

    /// 生成 0° 至 360° 的完整极坐标响应曲线采样，供观察台极性图（Polar Plot）Canvas 渲染。
    /// - Parameters:
    ///   - pattern: 传声器极性指向。
    ///   - stepDegrees: 角度步长（度，默认 5°）。
    /// - Returns: `(angleDegrees, linearMagnitude, isNegativePolarity)` 采样点数组。
    public static func samplePolarPlotCurve(
        pattern: MicrophonePolarPattern,
        stepDegrees: Double = 5.0
    ) -> [(angleDegrees: Double, linearMagnitude: Double, isNegativePolarity: Bool)] {
        let step = max(1.0, min(30.0, stepDegrees))
        let alpha = pattern.pressureGradientAlpha
        var samples: [(Double, Double, Bool)] = []
        var deg = 0.0
        while deg <= 360.0 + 1e-6 {
            let rad = deg * Double.pi / 180.0
            let signedResponse = (1.0 - alpha) + alpha * cos(rad)
            samples.append((deg, abs(signedResponse), signedResponse < 0.0))
            deg += step
        }
        return samples
    }

    /// 评估指定立体声拾音制式在给定声源偏角处产生的 ITD、ILD 及综合声像位移百分比。
    /// - Parameters:
    ///   - technique: 立体声拾音制式。
    ///   - sourceAngleDegrees: 声源相对正中轴的方位角（度，-90°...+90°）。
    /// - Returns: `StereoImageProjectionAudit` 声像定位报告。
    public static func evaluateStereoImageProjection(
        technique: StereoMicrophoneTechnique,
        sourceAngleDegrees: Double
    ) -> StereoImageProjectionAudit {
        let clampedAngle = max(-90.0, min(90.0, sourceAngleDegrees))
        let spacingMeters = technique.capsuleSpacingCm / 100.0
        let speedOfSound = 343.2
        // 远场平面波到达时间差 ITD = (d * sin(theta)) / c
        let itdMs = ((spacingMeters * sin(clampedAngle * Double.pi / 180.0)) / speedOfSound) * 1000.0

        let halfIncluded = technique.includedAngleDegrees * 0.5
        let alpha = technique.capsulePolarPattern.pressureGradientAlpha
        let angleToRight = (clampedAngle - halfIncluded) * Double.pi / 180.0
        let angleToLeft = (clampedAngle + halfIncluded) * Double.pi / 180.0
        let gainRight = abs((1.0 - alpha) + alpha * cos(angleToRight))
        let gainLeft = abs((1.0 - alpha) + alpha * cos(angleToLeft))
        let ildDb = 20.0 * log10(max(1e-5, gainRight) / max(1e-5, gainLeft))

        // Williams 近似换算：满偏 100% 约对应 15 dB ILD 或 1.2 ms ITD
        let displacementFromIld = (ildDb / 15.0) * 100.0
        let displacementFromItd = (itdMs / 1.2) * 100.0
        let combinedDisplacement = max(-100.0, min(100.0, displacementFromIld + displacementFromItd))

        return StereoImageProjectionAudit(
            technique: technique,
            sourceAngleDegrees: clampedAngle,
            interchannelTimeDiffMs: itdMs,
            interchannelLevelDiffDb: ildDb,
            stereoImageDisplacementPercent: combinedDisplacement,
            hasMonoCombFilterRisk: technique.capsuleSpacingCm > 0.5
        )
    }
}
