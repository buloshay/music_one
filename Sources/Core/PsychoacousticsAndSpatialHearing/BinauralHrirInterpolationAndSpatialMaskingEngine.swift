import Foundation

/// 【职责说明】定义双耳空间听觉中掩蔽噪声与目标信号的相位极性组合，用于计算双耳掩蔽级差（BMLD）。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分同相参考态（N0S0）与各类反相去掩蔽态（N0Spi、NpiS0、N0Sm）。
public enum BinauralMaskingCondition: String, CaseIterable, Sendable, Codable {
    /// 双耳噪声同相、双耳信号同相（参考基准，BMLD = 0 dB）。
    case n0s0DioticReference
    /// 双耳噪声同相、双耳信号反相（最大去掩蔽收益，低频可达 +15 dB）。
    case n0sPiAntiphasicSignal
    /// 双耳噪声反相、双耳信号同相（低频收益约 +12 至 +13 dB）。
    case nPiS0AntiphasicNoise
    /// 双耳噪声同相、单耳信号呈现（低频收益约 +9 dB）。
    case n0sMMonoticSignal

    /// 英文可读掩蔽构型标签。
    public var displayName: String {
        switch self {
        case .n0s0DioticReference:
            return "N0S0 (Diotic Reference)"
        case .n0sPiAntiphasicSignal:
            return "N0Spi (Antiphasic Signal)"
        case .nPiS0AntiphasicNoise:
            return "NpiS0 (Antiphasic Noise)"
        case .n0sMMonoticSignal:
            return "N0Sm (Monotic Signal)"
        }
    }
}

/// 【职责说明】封装球面声源方位角与仰角下的双耳定位线索（Woodworth ITD、头影 ILD 与耳廓仰角陷波）。
/// 【设计模式】物理线索快照对象（Acoustic Cue DTO）。
/// 【设计原则】量纲显式化原则：清晰分离微秒级时间差、分贝级强度差与赫兹级耳廓谱峰/陷波频率。
public struct BinauralLocalizationCueSnapshot: Sendable, Codable, Equatable {
    /// 声源方位角（度，-180 至 +180，正值表示右侧）。
    public let azimuthDegrees: Double
    /// 声源仰角（度，-45 至 +90）。
    public let elevationDegrees: Double
    /// Woodworth-Schlosberg 球形头颅耳间时间差（微秒，$\mu s$）。
    public let woodworthItdMicroseconds: Double
    /// 低频（500 Hz）头影耳间声级差（分贝）。
    public let lowFrequencyIldDecibels: Double
    /// 高频（4000 Hz）头影耳间声级差（分贝）。
    public let highFrequencyIldDecibels: Double
    /// 第一耳廓反射谱陷波中心频率 $N_1$（赫兹，决定前上方仰角感知）。
    public let primaryPinnaNotchHz: Double
    /// 第二耳廓反射谱陷波中心频率 $N_2$（赫兹）。
    public let secondaryPinnaNotchHz: Double
    /// 外耳道共振峰中心频率（约 2700–3200 Hz）。
    public let earCanalResonanceHz: Double
    /// 混淆锥（Cone of Confusion）前后歧义风险评分（0.0 到 1.0）。
    public let frontBackConfusionRisk: Double

    /// 初始化双耳定位线索快照。
    public init(
        azimuthDegrees: Double,
        elevationDegrees: Double,
        woodworthItdMicroseconds: Double,
        lowFrequencyIldDecibels: Double,
        highFrequencyIldDecibels: Double,
        primaryPinnaNotchHz: Double,
        secondaryPinnaNotchHz: Double,
        earCanalResonanceHz: Double,
        frontBackConfusionRisk: Double
    ) {
        self.azimuthDegrees = azimuthDegrees
        self.elevationDegrees = elevationDegrees
        self.woodworthItdMicroseconds = woodworthItdMicroseconds
        self.lowFrequencyIldDecibels = lowFrequencyIldDecibels
        self.highFrequencyIldDecibels = highFrequencyIldDecibels
        self.primaryPinnaNotchHz = primaryPinnaNotchHz
        self.secondaryPinnaNotchHz = secondaryPinnaNotchHz
        self.earCanalResonanceHz = earCanalResonanceHz
        self.frontBackConfusionRisk = frontBackConfusionRisk
    }
}

/// 【职责说明】封装稀疏 HRIR 球面测量网格上任意方向的重心双线性/球面三角形插值权重结果。
/// 【设计模式】插值权重结果对象（Interpolation Result DTO）。
/// 【设计原则】凸组合守恒原则：三个顶点权重非负且总和严格等于 1.0，避免插值相位抵消。
public struct SphericalHrirInterpolationWeights: Sendable, Codable, Equatable {
    /// 三个邻近网格顶点索引（对应球面测量节点）。
    public let vertexIndices: [Int]
    /// 三个顶点对应的归一化重心权重（总和为 1.0）。
    public let barycentricWeights: [Double]
    /// 目标方向与最近测量网格节点的球面大圆角距（度）。
    public let nearestNodeAngularErrorDegrees: Double
    /// 经最小相位分离后重构的等效额外 ITD 补偿（微秒）。
    public let interpolatedResidualItdMicroseconds: Double

    /// 初始化球面 HRIR 插值权重结果。
    public init(
        vertexIndices: [Int],
        barycentricWeights: [Double],
        nearestNodeAngularErrorDegrees: Double,
        interpolatedResidualItdMicroseconds: Double
    ) {
        self.vertexIndices = vertexIndices
        self.barycentricWeights = barycentricWeights
        self.nearestNodeAngularErrorDegrees = nearestNodeAngularErrorDegrees
        self.interpolatedResidualItdMicroseconds = interpolatedResidualItdMicroseconds
    }
}

/// 【职责说明】封装哈斯优先效应（Haas / Precedence Effect）在领先直达声与滞后反射声之间的听觉融合判定结果。
/// 【设计模式】心理声学评估对象（Psychoacoustic Evaluation DTO）。
/// 【设计原则】单一职责原则（SRP）：明确区分求和定位区、优先融合区与离散回声分离区。
public struct HaasPrecedenceAssessment: Sendable, Codable, Equatable {
    /// 滞后声相对领先声的时间延迟（毫秒）。
    public let lagDelayMilliseconds: Double
    /// 滞后声相对领先声的增益差（分贝）。
    public let lagRelativeLevelDecibels: Double
    /// 心理声学状态标签（纯英文："Summing Localization", "Precedence Fusion", "Echo Threshold"）。
    public let perceptualZoneLabel: String
    /// 感知声像向滞后声方向偏移的权重比例（0.0 = 完全锁定领先声，1.0 = 完全转向滞后声）。
    public let perceivedImageShiftTowardsLag: Double
    /// 维持声像居中所需的交易增益补偿（Trading Ratio，分贝）。
    public let requiredTradingLevelBoostDecibels: Double

    /// 初始化哈斯优先效应评估结果。
    public init(
        lagDelayMilliseconds: Double,
        lagRelativeLevelDecibels: Double,
        perceptualZoneLabel: String,
        perceivedImageShiftTowardsLag: Double,
        requiredTradingLevelBoostDecibels: Double
    ) {
        self.lagDelayMilliseconds = lagDelayMilliseconds
        self.lagRelativeLevelDecibels = lagRelativeLevelDecibels
        self.perceptualZoneLabel = perceptualZoneLabel
        self.perceivedImageShiftTowardsLag = perceivedImageShiftTowardsLag
        self.requiredTradingLevelBoostDecibels = requiredTradingLevelBoostDecibels
    }
}

/// 【职责说明】封装双耳掩蔽级差（BMLD）与空间去掩蔽清晰度改善（Spatial Release from Masking）计算结果。
/// 【设计模式】心理声学评估对象（Psychoacoustic Evaluation DTO）。
/// 【设计原则】透明度原则：同步给出双耳互相关系数（IACC）影响与可懂度信噪比收益。
public struct BinauralMaskingReleaseReport: Sendable, Codable, Equatable {
    /// 评估的掩蔽极性构型。
    public let condition: BinauralMaskingCondition
    /// 目标信号频率（赫兹）。
    public let signalFrequencyHz: Double
    /// 背景噪声耳间互相关系数（IACC，0.0 到 1.0）。
    public let noiseInterauralCorrelation: Double
    /// 双耳掩蔽级差收益 BMLD（分贝，非负）。
    public let maskingLevelDifferenceDecibels: Double
    /// 等效言语接受阈改善估计（SRT Improvement，分贝）。
    public let estimatedSpeechIntelligibilityGainDb: Double

    /// 初始化双耳掩蔽级差报告。
    public init(
        condition: BinauralMaskingCondition,
        signalFrequencyHz: Double,
        noiseInterauralCorrelation: Double,
        maskingLevelDifferenceDecibels: Double,
        estimatedSpeechIntelligibilityGainDb: Double
    ) {
        self.condition = condition
        self.signalFrequencyHz = signalFrequencyHz
        self.noiseInterauralCorrelation = noiseInterauralCorrelation
        self.maskingLevelDifferenceDecibels = maskingLevelDifferenceDecibels
        self.estimatedSpeechIntelligibilityGainDb = estimatedSpeechIntelligibilityGainDb
    }
}

/// 【职责说明】双耳听觉定位、球面 HRIR 插值、双耳掩蔽级差（BMLD）与哈斯优先效应心理声学计算引擎。
/// 【设计模式】无状态领域心理声学引擎（Stateless Psychoacoustic Engine）。
/// 【设计原则】生理声学严谨性原则：严格遵循 Woodworth 衍射公式、Brown-Duda 头影模型与 Durlach 均衡-抵消（EC）理论。
public enum BinauralHrirInterpolationAndSpatialMaskingEngine: Sendable {
    /// 标准人类声学等效头颅半径（米，CIPIC / KEMAR 参考值 8.75 cm）。
    public static let defaultHeadRadiusMeters: Double = 0.0875
    /// 空气声速（米/秒）。
    public static let speedOfSoundMetersPerSec: Double = 343.2

    /// 计算任意方位角与仰角下的 Woodworth ITD、Brown-Duda 头影 ILD 与耳廓陷波频率。
    public static func evaluateLocalizationCues(
        azimuthDegrees: Double,
        elevationDegrees: Double,
        headRadiusMeters: Double = defaultHeadRadiusMeters
    ) -> BinauralLocalizationCueSnapshot {
        let clampedAz = max(-180.0, min(180.0, azimuthDegrees))
        let clampedEl = max(-45.0, min(90.0, elevationDegrees))
        let r = max(0.06, min(0.12, headRadiusMeters))

        // 水平面等效侧向角 theta（弧度）
        let azRad = clampedAz * Double.pi / 180.0
        let elRad = clampedEl * Double.pi / 180.0
        let lateralSin = sin(azRad) * cos(elRad)
        let thetaLat = asin(max(-1.0, min(1.0, lateralSin)))

        // Woodworth-Schlosberg 公式：ITD = (a / c) * (theta + sin(theta))
        let itdSeconds = (r / speedOfSoundMetersPerSec) * (thetaLat + sin(thetaLat))
        let itdMicros = itdSeconds * 1_000_000.0

        // Brown-Duda 球形头影频率相关 ILD 估计
        let ild500Hz = brownDudaHeadShadowIldDecibels(
            lateralAngleRadians: thetaLat,
            frequencyHz: 500.0,
            headRadiusMeters: r
        )
        let ild4000Hz = brownDudaHeadShadowIldDecibels(
            lateralAngleRadians: thetaLat,
            frequencyHz: 4000.0,
            headRadiusMeters: r
        )

        // 耳廓仰角谱陷波（Hebrank-Wright 经验规律：随仰角从 -30° 升至 +60°，N1 从 ~6.2 kHz 升至 ~10.8 kHz）
        let normEl = (clampedEl + 45.0) / 135.0
        let n1Hz = 5_800.0 + normEl * 5_200.0 - abs(sin(azRad)) * 450.0
        let n2Hz = n1Hz * 1.48 + 700.0
        let canalResHz = 2_850.0 + cos(elRad) * 180.0

        // 正中矢状面附近（|sin(az)| 小）前后混淆风险最高
        let confusionRisk = max(0.05, min(0.95, (1.0 - abs(lateralSin)) * (0.82 - 0.25 * abs(sin(elRad)))))

        return BinauralLocalizationCueSnapshot(
            azimuthDegrees: clampedAz,
            elevationDegrees: clampedEl,
            woodworthItdMicroseconds: itdMicros,
            lowFrequencyIldDecibels: ild500Hz,
            highFrequencyIldDecibels: ild4000Hz,
            primaryPinnaNotchHz: n1Hz,
            secondaryPinnaNotchHz: n2Hz,
            earCanalResonanceHz: canalResHz,
            frontBackConfusionRisk: confusionRisk
        )
    }

    /// 在规则球面 HRIR 测量网格（15° 方位步进 × 15° 仰角步进）上求解目标方向的 3 顶点重心插值权重。
    public static func computeSphericalHrirBarycentricWeights(
        targetAzimuthDegrees: Double,
        targetElevationDegrees: Double,
        gridStepDegrees: Double = 15.0
    ) -> SphericalHrirInterpolationWeights {
        let step = max(5.0, min(30.0, gridStepDegrees))
        let wrappedAz = ((targetAzimuthDegrees.truncatingRemainder(dividingBy: 360.0)) + 360.0).truncatingRemainder(dividingBy: 360.0)
        let clampedEl = max(-45.0, min(90.0, targetElevationDegrees))

        let azCols = max(1, Int(round(360.0 / step)))
        let azIndexFloat = wrappedAz / step
        let elIndexFloat = (clampedEl + 45.0) / step

        let i0 = Int(floor(azIndexFloat)) % azCols
        let i1 = (i0 + 1) % azCols
        let j0 = max(0, Int(floor(elIndexFloat)))
        let j1 = j0 + 1

        let u = max(0.0, min(1.0, azIndexFloat - floor(azIndexFloat)))
        let v = max(0.0, min(1.0, elIndexFloat - floor(elIndexFloat)))

        // 将网格单元沿对角线剖分为两个球面三角形，确保重心权重非负且和为 1
        let idxA: Int
        let idxB: Int
        let idxC: Int
        let wA: Double
        let wB: Double
        let wC: Double

        if u + v <= 1.0 {
            idxA = j0 * azCols + i0
            idxB = j0 * azCols + i1
            idxC = j1 * azCols + i0
            wA = 1.0 - u - v
            wB = u
            wC = v
        } else {
            idxA = j1 * azCols + i1
            idxB = j0 * azCols + i1
            idxC = j1 * azCols + i0
            wA = u + v - 1.0
            wB = 1.0 - v
            wC = 1.0 - u
        }

        let dAz = min(u, 1.0 - u) * step * cos(clampedEl * Double.pi / 180.0)
        let dEl = min(v, 1.0 - v) * step
        let angularErr = hypot(dAz, dEl)

        let cue = evaluateLocalizationCues(
            azimuthDegrees: wrappedAz > 180.0 ? wrappedAz - 360.0 : wrappedAz,
            elevationDegrees: clampedEl
        )

        return SphericalHrirInterpolationWeights(
            vertexIndices: [idxA, idxB, idxC],
            barycentricWeights: [wA, wB, wC],
            nearestNodeAngularErrorDegrees: angularErr,
            interpolatedResidualItdMicroseconds: cue.woodworthItdMicroseconds
        )
    }

    /// 依据 Durlach 均衡-抵消（EC）双耳模型计算给定频率与噪声相关性下的双耳掩蔽级差（BMLD）。
    public static func evaluateBinauralMaskingLevelDifference(
        condition: BinauralMaskingCondition,
        signalFrequencyHz: Double,
        noiseInterauralCorrelation: Double = 0.96
    ) -> BinauralMaskingReleaseReport {
        let freq = max(60.0, min(12_000.0, signalFrequencyHz))
        let rho = max(0.0, min(1.0, noiseInterauralCorrelation))

        if condition == .n0s0DioticReference {
            return BinauralMaskingReleaseReport(
                condition: condition,
                signalFrequencyHz: freq,
                noiseInterauralCorrelation: rho,
                maskingLevelDifferenceDecibels: 0.0,
                estimatedSpeechIntelligibilityGainDb: 0.0
            )
        }

        // 人类听神经锁相上限约 1.5 kHz，高于 1.5 kHz 后 BMLD 迅速衰减至 2–3 dB
        let phaseLockFactor = 1.0 / (1.0 + pow(freq / 1150.0, 2.2))
        let maxConditionGainDb: Double
        switch condition {
        case .n0s0DioticReference:
            maxConditionGainDb = 0.0
        case .n0sPiAntiphasicSignal:
            maxConditionGainDb = 15.2
        case .nPiS0AntiphasicNoise:
            maxConditionGainDb = 13.0
        case .n0sMMonoticSignal:
            maxConditionGainDb = 9.2
        }

        let highFreqResidual = (condition == .n0sPiAntiphasicSignal) ? 2.6 : 1.8
        let correlationScale = pow(rho, 1.45)
        let bmldDb = correlationScale * (highFreqResidual + (maxConditionGainDb - highFreqResidual) * phaseLockFactor)
        let srtGainDb = bmldDb * 0.42

        return BinauralMaskingReleaseReport(
            condition: condition,
            signalFrequencyHz: freq,
            noiseInterauralCorrelation: rho,
            maskingLevelDifferenceDecibels: bmldDb,
            estimatedSpeechIntelligibilityGainDb: srtGainDb
        )
    }

    /// 评估哈斯优先效应（Haas / Precedence Effect），计算听觉融合区间与声像偏移量。
    public static func evaluateHaasPrecedenceEffect(
        lagDelayMilliseconds: Double,
        lagRelativeLevelDecibels: Double,
        isPercussiveTransient: Bool = true
    ) -> HaasPrecedenceAssessment {
        let delayMs = max(0.0, lagDelayMilliseconds)
        let levelDb = max(-30.0, min(20.0, lagRelativeLevelDecibels))
        let echoThresholdMs = isPercussiveTransient ? 12.0 : 35.0

        let zoneLabel: String
        if delayMs < 1.0 {
            zoneLabel = "Summing Localization"
        } else if delayMs <= echoThresholdMs {
            zoneLabel = "Precedence Fusion"
        } else {
            zoneLabel = "Echo Threshold"
        }

        // 优先效应交易比：在 2–15 ms 区间内，滞后声需要高出约 10–12 dB 才能将声像拉回中点
        let tradingBoostDb: Double
        if delayMs < 1.0 {
            tradingBoostDb = delayMs * 8.5
        } else if delayMs <= 15.0 {
            tradingBoostDb = 8.5 + min(3.5, log2(delayMs) * 0.9)
        } else {
            tradingBoostDb = max(4.0, 12.0 - (delayMs - 15.0) * 0.15)
        }

        // S 型曲线映射声像向滞后声的偏移比例
        let netBias = levelDb - tradingBoostDb
        let shiftTowardsLag = 1.0 / (1.0 + exp(-netBias * 0.35))

        return HaasPrecedenceAssessment(
            lagDelayMilliseconds: delayMs,
            lagRelativeLevelDecibels: levelDb,
            perceptualZoneLabel: zoneLabel,
            perceivedImageShiftTowardsLag: shiftTowardsLag,
            requiredTradingLevelBoostDecibels: tradingBoostDb
        )
    }

    /// 基于 Brown-Duda（1998）一阶球形头影模型计算指定频率处的耳间声级差（分贝）。
    private static func brownDudaHeadShadowIldDecibels(
        lateralAngleRadians: Double,
        frequencyHz: Double,
        headRadiusMeters: Double
    ) -> Double {
        let omega = 2.0 * Double.pi * max(20.0, frequencyHz)
        let omega0 = speedOfSoundMetersPerSec / max(0.05, headRadiusMeters)
        let ratioSq = pow(omega / omega0, 2.0)

        let alphaRight = 1.0 + sin(lateralAngleRadians)
        let alphaLeft = 1.0 - sin(lateralAngleRadians)

        let magRightSq = (alphaRight * alphaRight * ratioSq + 1.0) / (ratioSq + 1.0)
        let magLeftSq = (alphaLeft * alphaLeft * ratioSq + 1.0) / (ratioSq + 1.0)
        return 10.0 * log10(max(1e-6, magRightSq / max(1e-6, magLeftSq)))
    }
}
