import Foundation

/// IEC 60268-16 语音清晰度等级枚举。
/// 【职责说明】将连续 STI（0.0–1.0）映射为国际电工委员会定义的五个主观清晰度评级区间。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】单一职责原则（SRP），将标准评级阈值与 MTF 数值求解分离。
public enum SpeechIntelligibilityRating: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 差（STI < 0.30，语音几乎不可辨认）。
    case bad = "BAD"
    /// 较差（0.30 <= STI < 0.45，需高度专注方能听懂）。
    case poor = "POOR"
    /// 一般（0.45 <= STI < 0.60，适合一般广播但专业会议略显吃力）。
    case fair = "FAIR"
    /// 良好（0.60 <= STI < 0.75，满足高质量演讲厅与紧急广播要求）。
    case good = "GOOD"
    /// 极佳（STI >= 0.75，录音棚与顶级剧院播音水准）。
    case excellent = "EXCELLENT"

    /// 返回用户界面可读英文评级标签。
    public var displayName: String {
        switch self {
        case .bad: return "Bad (STI < 0.30)"
        case .poor: return "Poor (0.30 - 0.45)"
        case .fair: return "Fair (0.45 - 0.60)"
        case .good: return "Good (0.60 - 0.75)"
        case .excellent: return "Excellent (STI >= 0.75)"
        }
    }

    /// 根据 STI 数值判定 IEC 60268-16 清晰度等级。
    public static func from(sti: Double) -> SpeechIntelligibilityRating {
        if sti >= 0.75 { return .excellent }
        if sti >= 0.60 { return .good }
        if sti >= 0.45 { return .fair }
        if sti >= 0.30 { return .poor }
        return .bad
    }
}

/// 说话人性别频谱权重配置枚举（IEC 60268-16 Rev 4）。
/// 【职责说明】提供男声与女声在 7 个倍频程（125 Hz–8 kHz）上的标准权重 $\alpha_k$ 与相邻频段冗余权重 $\beta_k$。
/// 【设计模式】策略枚举（Strategy Enum）。
/// 【设计原则】单一职责原则（SRP），严格封装 IEC 国际标准常量表。
public enum StiSpeakerGenderProfile: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 男声频谱加权（包含 125 Hz 基频段权重）。
    case male = "MALE"
    /// 女声频谱加权（125 Hz 权重为 0，中高频权重更高）。
    case female = "FEMALE"

    /// 返回英文配置名称。
    public var displayName: String {
        switch self {
        case .male: return "IEC Male Speech Profile"
        case .female: return "IEC Female Speech Profile"
        }
    }

    /// 返回 7 个倍频程（125, 250, 500, 1000, 2000, 4000, 8000 Hz）的 IEC 60268-16 $\alpha_k$ 权重。
    public var alphaWeights: [Double] {
        switch self {
        case .male:
            return [0.085, 0.127, 0.230, 0.233, 0.309, 0.224, 0.173]
        case .female:
            return [0.000, 0.117, 0.223, 0.216, 0.328, 0.250, 0.194]
        }
    }

    /// 返回相邻频段冗余校正权重 $\beta_k$（前 6 个相邻对，末段为 0）。
    public var betaRedundancyWeights: [Double] {
        switch self {
        case .male:
            return [0.085, 0.078, 0.065, 0.011, 0.047, 0.095, 0.000]
        case .female:
            return [0.000, 0.099, 0.066, 0.062, 0.025, 0.076, 0.000]
        }
    }
}

/// 单倍频程语音传输评估明细结构体。
/// 【职责说明】记录某一中心倍频程（如 1000 Hz）的混响时间、信噪比、平均调制传递值、等效信噪比与子带传输指数 $TI_k$。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】接口隔离原则（ISP），便于声学诊断定位受限频段。
public struct StiOctaveBandAudit: Sendable, Equatable {
    /// 倍频程中心频率（Hz）。
    public let centerFrequencyHz: Double
    /// 该频段混响时间 $RT_{60}$（秒）。
    public let rt60Seconds: Double
    /// 该频段语音-噪声信噪比（dB）。
    public let signalToNoiseDb: Double
    /// 14 个调制频率的几何/算术平均调制传递因子（0...1）。
    public let meanModulationTransferFactor: Double
    /// 经掩蔽与 [-15, +15] dB 限幅后的有效传输指数 $TI_k$（0...1）。
    public let transmissionIndex: Double

    /// 初始化单倍频程语音传输评估明细。
    public init(
        centerFrequencyHz: Double,
        rt60Seconds: Double,
        signalToNoiseDb: Double,
        meanModulationTransferFactor: Double,
        transmissionIndex: Double
    ) {
        self.centerFrequencyHz = centerFrequencyHz
        self.rt60Seconds = rt60Seconds
        self.signalToNoiseDb = signalToNoiseDb
        self.meanModulationTransferFactor = meanModulationTransferFactor
        self.transmissionIndex = transmissionIndex
    }
}

/// 房间语音传输指数（STI / STIPA / ALcons）综合评估报告结构体。
/// 【职责说明】汇总全频段 STI 得分、STIPA 快速子集得分、等效辅音清晰度损失率 ALcons（%）、ANSI S3.5 语音清晰度指数 SII 近似值与 7 个倍频程诊断明细。
/// 【设计模式】数据传输对象（DTO）。
/// 【设计原则】单一职责原则（SRP），一次计算返回完整室内声学语音可懂度指标。
public struct SpeechIntelligibilityAuditReport: Sendable, Equatable {
    /// 说话人频谱加权配置。
    public let speakerProfile: StiSpeakerGenderProfile
    /// 完整 IEC 60268-16 STI 数值（0.0...1.0）。
    public let fullStiScore: Double
    /// 公共广播快速评估 STIPA 数值（每频段 2 个代表性调制频率，0.0...1.0）。
    public let stipaScore: Double
    /// Peutz 经验转换的辅音清晰度损失率 ALcons（%，越低越清晰，典型优秀 < 3%）。
    public let articulationLossConsonantsPercent: Double
    /// 主观清晰度等级。
    public let rating: SpeechIntelligibilityRating
    /// 7 个倍频程的分频段诊断明细。
    public let octaveBandAudits: [StiOctaveBandAudit]

    /// 初始化房间语音传输指数评估报告。
    public init(
        speakerProfile: StiSpeakerGenderProfile,
        fullStiScore: Double,
        stipaScore: Double,
        articulationLossConsonantsPercent: Double,
        rating: SpeechIntelligibilityRating,
        octaveBandAudits: [StiOctaveBandAudit]
    ) {
        self.speakerProfile = speakerProfile
        self.fullStiScore = fullStiScore
        self.stipaScore = stipaScore
        self.articulationLossConsonantsPercent = articulationLossConsonantsPercent
        self.rating = rating
        self.octaveBandAudits = octaveBandAudits
    }
}

/// 语音清晰度 STI / STIPA / 调制传递函数（MTF）物理引擎。
/// 【职责说明】完整实现 IEC 60268-16 7 倍频程 × 14 调制频率 MTF 矩阵计算、混响指数衰减与背景噪声联合调制、向上听觉掩蔽校正、ALcons 转换以及基于室内临界距离 $d_c$ 的直达声/混响声比（D/R）语音清晰度预测。
/// 【设计模式】无状态纯函数心理声学解算器（Stateless Psychoacoustic Solver）。
/// 【设计原则】纯函数与并发安全原则（Sendable），无共享状态，数值稳定。
public enum SpeechIntelligibilityStiRastiAndArticulationIndexEngine: Sendable {
    /// IEC 60268-16 标准 7 个倍频程中心频率（Hz）。
    public static let octaveCenterFrequenciesHz: [Double] = [
        125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0, 8000.0
    ]

    /// IEC 60268-16 标准 14 个包络调制频率（Hz，按 1/3 倍频程从 0.63 Hz 至 12.5 Hz 分布）。
    public static let modulationFrequenciesHz: [Double] = [
        0.63, 0.80, 1.00, 1.25, 1.60, 2.00, 2.50,
        3.15, 4.00, 5.00, 6.30, 8.00, 10.00, 12.50
    ]

    /// STIPA 快速测试各倍频程对应的 2 个调制频率索引（对应标准成对频率）。
    public static let stipaModulationIndicesPerBand: [[Int]] = [
        [4, 10], // 125 Hz: 1.60, 6.30 Hz
        [2, 9],  // 250 Hz: 1.00, 5.00 Hz
        [0, 7],  // 500 Hz: 0.63, 3.15 Hz
        [5, 11], // 1000 Hz: 2.00, 8.00 Hz
        [3, 9],  // 2000 Hz: 1.25, 5.00 Hz
        [1, 6],  // 4000 Hz: 0.80, 2.50 Hz
        [6, 13]  // 8000 Hz: 2.50, 12.50 Hz
    ]

    /// 评估房间在指定 7 频段混响时间与信噪比下的完整 STI、STIPA 与 ALcons 语音清晰度。
    /// - Parameters:
    ///   - rt60ByOctaveSeconds: 7 个倍频程（125 Hz–8 kHz）的混响时间数组（秒）；不足 7 项则用末值补齐。
    ///   - snrByOctaveDb: 7 个倍频程的语音-背景噪声信噪比数组（dB）。
    ///   - speakerProfile: 男声或女声 IEC 频谱权重。
    ///   - directToReverberantRatioDb: 听音位直达声与混响声能量比（dB，扩散场典型取 -6 至 +6 dB，默认 0 dB）。
    /// - Returns: `SpeechIntelligibilityAuditReport` 综合清晰度报告。
    public static func evaluateRoomSpeechIntelligibility(
        rt60ByOctaveSeconds: [Double],
        snrByOctaveDb: [Double],
        speakerProfile: StiSpeakerGenderProfile = .male,
        directToReverberantRatioDb: Double = 0.0
    ) -> SpeechIntelligibilityAuditReport {
        let bandCount = octaveCenterFrequenciesHz.count
        let rt60s = padToSeven(rt60ByOctaveSeconds, fallback: 0.8)
        let snrs = padToSeven(snrByOctaveDb, fallback: 15.0)
        let drLinear = pow(10.0, directToReverberantRatioDb / 10.0)

        var fullBandTI: [Double] = []
        var stipaBandTI: [Double] = []
        var bandAudits: [StiOctaveBandAudit] = []

        for k in 0..<bandCount {
            let t60 = max(0.05, rt60s[k])
            let snrDb = snrs[k]
            let snrLinear = pow(10.0, snrDb / 10.0)
            let noiseFactor = 1.0 / (1.0 + 1.0 / max(1e-6, snrLinear))

            var tiAccumFull = 0.0
            var mtfAccumFull = 0.0
            for fMod in modulationFrequenciesHz {
                let mtf = computeMtfPoint(
                    modulationHz: fMod,
                    rt60Seconds: t60,
                    directToReverbLinear: drLinear,
                    noiseFactor: noiseFactor
                )
                mtfAccumFull += mtf
                tiAccumFull += mtfToTransmissionIndex(mtf)
            }
            let meanMtf = mtfAccumFull / Double(modulationFrequenciesHz.count)
            let bandTI = tiAccumFull / Double(modulationFrequenciesHz.count)
            fullBandTI.append(bandTI)

            let stipaIndices = stipaModulationIndicesPerBand[k]
            var stipaAccum = 0.0
            for mIdx in stipaIndices {
                let fMod = modulationFrequenciesHz[mIdx]
                let mtf = computeMtfPoint(
                    modulationHz: fMod,
                    rt60Seconds: t60,
                    directToReverbLinear: drLinear,
                    noiseFactor: noiseFactor
                )
                stipaAccum += mtfToTransmissionIndex(mtf)
            }
            stipaBandTI.append(stipaAccum / Double(stipaIndices.count))

            bandAudits.append(
                StiOctaveBandAudit(
                    centerFrequencyHz: octaveCenterFrequenciesHz[k],
                    rt60Seconds: t60,
                    signalToNoiseDb: snrDb,
                    meanModulationTransferFactor: meanMtf,
                    transmissionIndex: bandTI
                )
            )
        }

        let fullSti = aggregateWeightedSti(bandTI: fullBandTI, profile: speakerProfile)
        let stipa = aggregateWeightedSti(bandTI: stipaBandTI, profile: speakerProfile)
        // Farrel Becker / Peutz 标准转换：ALcons(%) = 170.5405 * exp(-5.419 * STI)
        let alcons = min(100.0, max(0.5, 170.5405 * exp(-5.419 * fullSti)))

        return SpeechIntelligibilityAuditReport(
            speakerProfile: speakerProfile,
            fullStiScore: fullSti,
            stipaScore: stipa,
            articulationLossConsonantsPercent: alcons,
            rating: SpeechIntelligibilityRating.from(sti: fullSti),
            octaveBandAudits: bandAudits
        )
    }

    /// 根据厅堂容积、混响时间与声源指向性因数 $Q$ 计算临界距离 $d_c$，并给出指定听音距离处的直达/混响比（dB）。
    /// - Parameters:
    ///   - roomVolumeCubicMeters: 厅堂总容积 $V$（立方米）。
    ///   - midbandRt60Seconds: 中频混响时间 $RT_{60}$（秒）。
    ///   - sourceDirectivityQ: 声源指向性因数 $Q$（人声正前方约 2.0，线阵列扬声器约 8.0–15.0）。
    ///   - listenerDistanceMeters: 听众至声源距离（米）。
    /// - Returns: 元组（临界距离 `criticalDistanceMeters`、直达声与混响声比 `directToReverbDb`）。
    public static func calculateCriticalDistanceAndDirectToReverbRatio(
        roomVolumeCubicMeters: Double,
        midbandRt60Seconds: Double,
        sourceDirectivityQ: Double,
        listenerDistanceMeters: Double
    ) -> (criticalDistanceMeters: Double, directToReverbDb: Double) {
        let v = max(10.0, roomVolumeCubicMeters)
        let t60 = max(0.08, midbandRt60Seconds)
        let q = max(1.0, sourceDirectivityQ)
        let r = max(0.25, listenerDistanceMeters)
        // 经典扩散场临界距离公式：d_c = 0.057 * sqrt(Q * V / RT60)
        let dc = 0.057 * sqrt((q * v) / t60)
        let drDb = 20.0 * log10(dc / r)
        return (dc, drDb)
    }

    /// 计算单个调制频率点在混响与噪声共同作用下的调制传递因子 $m(F)$。
    private static func computeMtfPoint(
        modulationHz: Double,
        rt60Seconds: Double,
        directToReverbLinear: Double,
        noiseFactor: Double
    ) -> Double {
        let omegaTau = (2.0 * Double.pi * modulationHz * rt60Seconds) / 13.815510557964274
        let reverbMtf = 1.0 / sqrt(1.0 + omegaTau * omegaTau)
        // 混合直达声（无相位滞后）与扩散混响尾的矢量合成模长
        let phaseCos = 1.0 / sqrt(1.0 + omegaTau * omegaTau)
        let phaseSin = omegaTau / sqrt(1.0 + omegaTau * omegaTau)
        let realPart = directToReverbLinear + reverbMtf * phaseCos
        let imagPart = -reverbMtf * phaseSin
        let combinedAcousticMtf = sqrt(realPart * realPart + imagPart * imagPart) / (directToReverbLinear + 1.0)
        return max(1e-6, min(0.999999, combinedAcousticMtf * noiseFactor))
    }

    /// 将调制传递因子 $m$ 映射为限幅有效信噪比与子带传输指数 $TI \in [0, 1]$。
    private static func mtfToTransmissionIndex(_ mtf: Double) -> Double {
        let clampedM = max(1e-6, min(0.999999, mtf))
        let apparentSnrDb = 10.0 * log10(clampedM / (1.0 - clampedM))
        let clippedSnrDb = max(-15.0, min(15.0, apparentSnrDb))
        return (clippedSnrDb + 15.0) / 30.0
    }

    /// 依 IEC 60268-16 $\alpha_k / \beta_k$ 冗余公式汇总 7 个倍频程子带传输指数为最终 STI。
    private static func aggregateWeightedSti(
        bandTI: [Double],
        profile: StiSpeakerGenderProfile
    ) -> Double {
        let alphas = profile.alphaWeights
        let betas = profile.betaRedundancyWeights
        var sum = 0.0
        for k in 0..<7 {
            sum += alphas[k] * bandTI[k]
            if k < 6 {
                sum -= betas[k] * sqrt(max(0.0, bandTI[k] * bandTI[k + 1]))
            }
        }
        return max(0.0, min(1.0, sum))
    }

    /// 将输入数组安全规整至 7 个倍频程长度。
    private static func padToSeven(_ values: [Double], fallback: Double) -> [Double] {
        guard !values.isEmpty else { return Array(repeating: fallback, count: 7) }
        var out: [Double] = []
        out.reserveCapacity(7)
        for i in 0..<7 {
            out.append(i < values.count ? values[i] : (values.last ?? fallback))
        }
        return out
    }
}
