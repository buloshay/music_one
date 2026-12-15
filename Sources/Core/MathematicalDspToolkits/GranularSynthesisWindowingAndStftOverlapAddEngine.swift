import Foundation

/// 【职责说明】定义短时傅里叶变换（STFT）与颗粒合成（Granular Synthesis）中常用的 8 种经典窗函数族。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分主瓣频率分辨率与旁瓣频谱泄漏抑制之间的权衡。
public enum SpectralAnalysisWindowFamily: String, CaseIterable, Sendable, Codable {
    /// 汉宁窗（Hann / Raised Cosine，50% 重叠严格满足 COLA）。
    case hann
    /// 汉明窗（Hamming，首旁瓣 -43 dB）。
    case hamming
    /// 四项布莱克曼-哈里斯窗（4-Term Blackman-Harris，旁瓣 -92 dB）。
    case blackmanHarris4Term
    /// 凯泽-贝塞尔可调窗（Kaiser-Bessel，$\beta = 8.6$ 旁瓣约 -85 dB）。
    case kaiserBessel
    /// 纳托尔最小四项窗（Nuttall，旁瓣 -98 dB）。
    case nuttall
    /// 平顶幅值校准窗（Flat-Top，幅值误差 < 0.01 dB）。
    case flatTop
    /// 图基余弦锥形窗（Tukey Tapered Cosine，$\alpha = 0.5$）。
    case tukey
    /// 高斯时频最紧凑窗（Gaussian，$\sigma = 0.4$）。
    case gaussian

    /// 英文可读窗函数名称。
    public var displayName: String {
        switch self {
        case .hann:
            return "Hann (Raised Cosine)"
        case .hamming:
            return "Hamming"
        case .blackmanHarris4Term:
            return "4-Term Blackman-Harris"
        case .kaiserBessel:
            return "Kaiser-Bessel (Beta 8.6)"
        case .nuttall:
            return "Nuttall 4-Term"
        case .flatTop:
            return "Flat-Top Calibration"
        case .tukey:
            return "Tukey Tapered (Alpha 0.5)"
        case .gaussian:
            return "Gaussian (Sigma 0.4)"
        }
    }
}

/// 【职责说明】封装生成窗函数的完整频谱特性与常数重叠相加（COLA）重建质量评估报告。
/// 【设计模式】分析结果对象（Analysis Result DTO）。
/// 【设计原则】数值透明度原则：同时报告相干增益、等效噪声带宽（ENBW）与实际步长 COLA 纹波。
public struct WindowColaMetrologyReport: Sendable, Codable, Equatable {
    /// 窗函数类型。
    public let family: SpectralAnalysisWindowFamily
    /// 窗长（采样点数）。
    public let windowLength: Int
    /// 重叠步长（Hop Size，采样点数）。
    public let hopSize: Int
    /// 窗函数相干增益（Coherent Gain = $\frac{1}{N}\sum w[n]$）。
    public let coherentGain: Double
    /// 等效噪声带宽（ENBW，单位：FFT 频格 Bins）。
    public let equivalentNoiseBandwidthBins: Double
    /// 重叠相加最大峰峰值纹波（分贝，越接近 0 dB 越完美）。
    public let colaRippleDecibels: Double
    /// 是否满足严格 COLA 重建条件（纹波低于 0.05 dB）。
    public let satisfiesStrictCola: Bool
    /// 窗函数采样数组。
    public let samples: [Double]

    /// 初始化窗函数 COLA 计量报告。
    public init(
        family: SpectralAnalysisWindowFamily,
        windowLength: Int,
        hopSize: Int,
        coherentGain: Double,
        equivalentNoiseBandwidthBins: Double,
        colaRippleDecibels: Double,
        satisfiesStrictCola: Bool,
        samples: [Double]
    ) {
        self.family = family
        self.windowLength = windowLength
        self.hopSize = hopSize
        self.coherentGain = coherentGain
        self.equivalentNoiseBandwidthBins = equivalentNoiseBandwidthBins
        self.colaRippleDecibels = colaRippleDecibels
        self.satisfiesStrictCola = satisfiesStrictCola
        self.samples = samples
    }
}

/// 【职责说明】描述单个异步或同步颗粒云事件（Acoustic Grain）的调度参数。
/// 【设计模式】不可变值对象模式（Immutable Value Object）。
/// 【设计原则】确定性调度原则：每个颗粒的起始偏移、持续时长、播放速率与立体声像均完全确定。
public struct ScheduledAcousticGrain: Identifiable, Sendable, Codable, Equatable {
    /// 颗粒唯一标识。
    public let id: String
    /// 输出时间轴上的触发时刻（秒）。
    public let onsetSeconds: Double
    /// 源波形读取起始位置（秒）。
    public let sourceReadOffsetSeconds: Double
    /// 颗粒持续时长（毫秒）。
    public let durationMilliseconds: Double
    /// 重采样播放速率比（1.0 = 原调，2.0 = 高八度）。
    public let playbackRateRatio: Double
    /// 立体声声像位置（-1.0 左至 +1.0 右）。
    public let stereoPan: Double
    /// 归一化峰值振幅增益（0.0 到 1.0）。
    public let peakAmplitudeGain: Double

    /// 初始化颗粒调度事件。
    public init(
        id: String,
        onsetSeconds: Double,
        sourceReadOffsetSeconds: Double,
        durationMilliseconds: Double,
        playbackRateRatio: Double,
        stereoPan: Double,
        peakAmplitudeGain: Double
    ) {
        self.id = id
        self.onsetSeconds = onsetSeconds
        self.sourceReadOffsetSeconds = sourceReadOffsetSeconds
        self.durationMilliseconds = durationMilliseconds
        self.playbackRateRatio = playbackRateRatio
        self.stereoPan = stereoPan
        self.peakAmplitudeGain = peakAmplitudeGain
    }
}

/// 【职责说明】封装波形相似重叠相加（WSOLA）时间伸缩的最优互相关对齐搜索结果。
/// 【设计模式】算法输出对象（Algorithm Result DTO）。
/// 【设计原则】单一职责原则（SRP）：独立输出最佳滞后偏移量与归一化互相关系数，便于音高保持验证。
public struct WsolaAlignmentResult: Sendable, Codable, Equatable {
    /// 最优对齐偏移量（采样点数，相对于标称搜索中心）。
    public let optimalLagSamples: Int
    /// 最优对齐处的归一化互相关系数（-1.0 到 +1.0）。
    public let peakNormalizedCorrelation: Double
    /// 零偏移参考处的互相关系数。
    public let zeroLagCorrelation: Double
    /// 搜索容差半径（采样点数）。
    public let searchRadiusSamples: Int

    /// 初始化 WSOLA 对齐搜索结果。
    public init(
        optimalLagSamples: Int,
        peakNormalizedCorrelation: Double,
        zeroLagCorrelation: Double,
        searchRadiusSamples: Int
    ) {
        self.optimalLagSamples = optimalLagSamples
        self.peakNormalizedCorrelation = peakNormalizedCorrelation
        self.zeroLagCorrelation = zeroLagCorrelation
        self.searchRadiusSamples = searchRadiusSamples
    }
}

/// 【职责说明】短时傅里叶变换窗函数族、COLA 重叠相加验证、WSOLA 波形相似对齐与颗粒云调度引擎。
/// 【设计模式】无状态领域信号处理引擎（Stateless DSP Engine）。
/// 【设计原则】数学严格性与可复现性原则：提供确定性伪随机颗粒散布与零阶修正贝塞尔函数 $I_0(x)$ 求解。
public enum GranularSynthesisWindowingAndStftOverlapAddEngine: Sendable {
    /// 生成指定类型的周期性 STFT 分析窗并执行相干增益、ENBW 与 COLA 纹波审计。
    public static func generateAndAuditWindow(
        family: SpectralAnalysisWindowFamily,
        windowLength: Int,
        hopSize: Int
    ) -> WindowColaMetrologyReport {
        let n = max(16, min(8192, windowLength))
        let hop = max(1, min(n, hopSize))
        var samples = [Double](repeating: 0.0, count: n)
        let denom = Double(n)

        for i in 0..<n {
            let phase = (2.0 * Double.pi * Double(i)) / denom
            switch family {
            case .hann:
                samples[i] = 0.5 * (1.0 - cos(phase))
            case .hamming:
                samples[i] = 0.54 - 0.46 * cos(phase)
            case .blackmanHarris4Term:
                samples[i] = 0.35875 - 0.48829 * cos(phase) + 0.14128 * cos(2.0 * phase) - 0.01168 * cos(3.0 * phase)
            case .kaiserBessel:
                let beta = 8.6
                let x = (2.0 * Double(i)) / Double(max(1, n - 1)) - 1.0
                let arg = beta * sqrt(max(0.0, 1.0 - x * x))
                samples[i] = modifiedBesselI0(arg) / max(1e-12, modifiedBesselI0(beta))
            case .nuttall:
                samples[i] = 0.355768 - 0.487396 * cos(phase) + 0.144232 * cos(2.0 * phase) - 0.012604 * cos(3.0 * phase)
            case .flatTop:
                samples[i] = 0.21557895
                    - 0.41663158 * cos(phase)
                    + 0.277263158 * cos(2.0 * phase)
                    - 0.083578947 * cos(3.0 * phase)
                    + 0.006947368 * cos(4.0 * phase)
            case .tukey:
                let alpha = 0.5
                let u = Double(i) / Double(max(1, n - 1))
                if u < alpha * 0.5 {
                    samples[i] = 0.5 * (1.0 + cos(Double.pi * ((2.0 * u / alpha) - 1.0)))
                } else if u > 1.0 - alpha * 0.5 {
                    samples[i] = 0.5 * (1.0 + cos(Double.pi * ((2.0 * u / alpha) - (2.0 / alpha) + 1.0)))
                } else {
                    samples[i] = 1.0
                }
            case .gaussian:
                let sigma = 0.4
                let centered = (Double(i) - 0.5 * Double(n - 1)) / (sigma * 0.5 * Double(n - 1))
                samples[i] = exp(-0.5 * centered * centered)
            }
        }

        let sumW = samples.reduce(0.0, +)
        let sumW2 = samples.reduce(0.0) { $0 + $1 * $1 }
        let coherentGain = sumW / Double(n)
        let enbw = (Double(n) * sumW2) / max(1e-12, sumW * sumW)

        // 模拟足够长缓冲区的重叠相加包络并测量稳态中段纹波
        let simFrames = max(8, (n / hop) * 3 + 4)
        let totalLen = (simFrames - 1) * hop + n
        var olaEnvelope = [Double](repeating: 0.0, count: totalLen)
        for frame in 0..<simFrames {
            let start = frame * hop
            for k in 0..<n {
                olaEnvelope[start + k] += samples[k]
            }
        }

        let steadyStart = min(totalLen - 1, n)
        let steadyEnd = max(steadyStart + 1, totalLen - n)
        var minEnv = Double.greatestFiniteMagnitude
        var maxEnv = 0.0
        for idx in steadyStart..<steadyEnd {
            let v = abs(olaEnvelope[idx])
            minEnv = min(minEnv, v)
            maxEnv = max(maxEnv, v)
        }

        let rippleDb = (minEnv > 1e-9 && maxEnv >= minEnv)
            ? 20.0 * log10(maxEnv / minEnv)
            : 99.0

        return WindowColaMetrologyReport(
            family: family,
            windowLength: n,
            hopSize: hop,
            coherentGain: coherentGain,
            equivalentNoiseBandwidthBins: enbw,
            colaRippleDecibels: rippleDb,
            satisfiesStrictCola: rippleDb <= 0.05,
            samples: samples
        )
    }

    /// 调度一组确定性颗粒合成云（Granular Cloud），支持时间伸缩比、音高移调、抖动与立体声扩散。
    public static func scheduleDeterministicGranularCloud(
        totalDurationSeconds: Double,
        grainDensityPerSecond: Double,
        meanGrainDurationMs: Double,
        pitchShiftSemitones: Double,
        timeStretchRatio: Double,
        positionJitterMs: Double,
        stereoSpreadWidth: Double,
        seed: UInt64 = 0x4752_414E_554C_4152
    ) -> [ScheduledAcousticGrain] {
        let durationSec = max(0.05, min(30.0, totalDurationSeconds))
        let density = max(2.0, min(120.0, grainDensityPerSecond))
        let grainMs = max(8.0, min(400.0, meanGrainDurationMs))
        let rateRatio = pow(2.0, max(-24.0, min(24.0, pitchShiftSemitones)) / 12.0)
        let stretch = max(0.15, min(8.0, timeStretchRatio))
        let jitterSec = max(0.0, positionJitterMs) / 1000.0
        let spread = max(0.0, min(1.0, stereoSpreadWidth))

        let grainCount = max(1, min(600, Int(round(durationSec * density))))
        let nominalStepSec = durationSec / Double(grainCount)
        // 按重叠密度自动归一化增益以防止削波
        let overlapFactor = max(1.0, (grainMs / 1000.0) * density)
        let baseGain = min(1.0, 1.0 / sqrt(overlapFactor))

        var rngState = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
        var grains: [ScheduledAcousticGrain] = []
        grains.reserveCapacity(grainCount)

        for idx in 0..<grainCount {
            let u1 = nextUnitDouble(&rngState)
            let u2 = nextUnitDouble(&rngState)
            let u3 = nextUnitDouble(&rngState)

            let nominalOnset = Double(idx) * nominalStepSec
            let jitteredOnset = max(0.0, nominalOnset + (u1 - 0.5) * jitterSec)
            let sourceOffset = max(0.0, (nominalOnset / stretch) + (u2 - 0.5) * jitterSec * 0.5)
            let pan = (u3 * 2.0 - 1.0) * spread

            grains.append(
                ScheduledAcousticGrain(
                    id: "grain_\(idx)",
                    onsetSeconds: jitteredOnset,
                    sourceReadOffsetSeconds: sourceOffset,
                    durationMilliseconds: grainMs * (0.92 + 0.16 * u1),
                    playbackRateRatio: rateRatio,
                    stereoPan: pan,
                    peakAmplitudeGain: baseGain
                )
            )
        }
        return grains.sorted { $0.onsetSeconds < $1.onsetSeconds }
    }

    /// 在模板片段与搜索窗口间执行归一化互相关（NCC），寻找 WSOLA 无相位跳变的最佳拼接滞后。
    public static func findOptimalWsolaLag(
        referenceTemplate: [Double],
        candidateBuffer: [Double],
        nominalCenterIndex: Int,
        searchRadiusSamples: Int
    ) -> WsolaAlignmentResult {
        let tplLen = referenceTemplate.count
        guard tplLen >= 8, candidateBuffer.count >= tplLen else {
            return WsolaAlignmentResult(
                optimalLagSamples: 0,
                peakNormalizedCorrelation: 0.0,
                zeroLagCorrelation: 0.0,
                searchRadiusSamples: 0
            )
        }

        let radius = max(0, min(512, searchRadiusSamples))
        let tplEnergy = max(1e-12, referenceTemplate.reduce(0.0) { $0 + $1 * $1 })

        var bestLag = 0
        var bestCorr = -2.0
        var zeroLagCorr = 0.0

        for lag in (-radius)...radius {
            let start = nominalCenterIndex + lag
            if start < 0 || start + tplLen > candidateBuffer.count {
                continue
            }
            var dot = 0.0
            var candEnergy = 0.0
            for k in 0..<tplLen {
                let c = candidateBuffer[start + k]
                dot += referenceTemplate[k] * c
                candEnergy += c * c
            }
            let corr = dot / sqrt(tplEnergy * max(1e-12, candEnergy))
            if lag == 0 {
                zeroLagCorr = corr
            }
            if corr > bestCorr {
                bestCorr = corr
                bestLag = lag
            }
        }

        if bestCorr < -1.5 {
            bestCorr = 0.0
        }

        return WsolaAlignmentResult(
            optimalLagSamples: bestLag,
            peakNormalizedCorrelation: bestCorr,
            zeroLagCorrelation: zeroLagCorr,
            searchRadiusSamples: radius
        )
    }

    /// 计算零阶第一类修正贝塞尔函数 $I_0(x) = \sum_{k=0}^{\infty} \frac{(x^2/4)^k}{(k!)^2}$。
    private static func modifiedBesselI0(_ x: Double) -> Double {
        let halfX = 0.5 * x
        let halfXSq = halfX * halfX
        var sum = 1.0
        var term = 1.0
        for k in 1...24 {
            term *= halfXSq / Double(k * k)
            sum += term
            if term < 1e-14 * sum {
                break
            }
        }
        return sum
    }

    /// 确定性 SplitMix64 伪随机数生成器，返回 $[0, 1)$ 均匀分布浮点数。
    private static func nextUnitDouble(_ state: inout UInt64) -> Double {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        z = z ^ (z >> 31)
        return Double(z >> 11) * (1.0 / Double(1 << 53))
    }
}
