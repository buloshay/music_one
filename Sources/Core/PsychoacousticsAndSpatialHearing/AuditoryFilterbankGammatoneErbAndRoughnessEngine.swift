import Foundation

/// 【职责说明】封装单通道人耳基底膜等效矩形带宽（ERB）与四阶 Gammatone 听觉滤波器规格。
/// 【设计模式】不可变值对象模式（Immutable Value Object）。
/// 【设计原则】听觉生理学保真原则：严格遵循 Glasberg & Moore (1990) 线性 ERB-速率标度与四阶脉冲包络模型。
public struct GammatoneErbChannelSpec: Identifiable, Sendable, Codable, Equatable {
    /// 通道唯一标识。
    public let id: String
    /// 通道序号（从 0 开始）。
    public let channelIndex: Int
    /// 滤波器中心频率 $f_c$（赫兹）。
    public let centerFrequencyHz: Double
    /// Glasberg-Moore 等效矩形带宽 $\text{ERB}(f_c) = 24.7 (4.37 f_c / 1000 + 1)$（赫兹）。
    public let erbBandwidthHz: Double
    /// ERB-速率标度坐标（Cam 单位）。
    public let erbRateCams: Double
    /// 四阶 Gammatone 衰减带宽参数 $b = 1.019 \cdot \text{ERB}(f_c)$（赫兹）。
    public let gammatoneDecayParamBHz: Double
    /// 脉冲响应包络峰值到达时间 $t_{\text{peak}} = \frac{3}{2\pi b}$（毫秒）。
    public let groupDelayPeakMilliseconds: Double

    /// 初始化 Gammatone ERB 听觉滤波器通道规格。
    public init(
        id: String,
        channelIndex: Int,
        centerFrequencyHz: Double,
        erbBandwidthHz: Double,
        erbRateCams: Double,
        gammatoneDecayParamBHz: Double,
        groupDelayPeakMilliseconds: Double
    ) {
        self.id = id
        self.channelIndex = channelIndex
        self.centerFrequencyHz = centerFrequencyHz
        self.erbBandwidthHz = erbBandwidthHz
        self.erbRateCams = erbRateCams
        self.gammatoneDecayParamBHz = gammatoneDecayParamBHz
        self.groupDelayPeakMilliseconds = groupDelayPeakMilliseconds
    }
}

/// 【职责说明】表示用于 Plomp-Levelt / Vassilakis 粗糙度（Sensory Roughness）分析的单个正弦分音成分。
/// 【设计模式】值对象模式（Value Object）。
/// 【设计原则】单一职责原则（SRP）：轻量承载分音频率与线性振幅。
public struct AuditorySpectralPartial: Sendable, Codable, Equatable {
    /// 分音频率（赫兹）。
    public let frequencyHz: Double
    /// 分音线性振幅（0.0 到 1.0）。
    public let amplitude: Double

    /// 初始化听觉频谱分音。
    public init(frequencyHz: Double, amplitude: Double) {
        self.frequencyHz = frequencyHz
        self.amplitude = amplitude
    }
}

/// 【职责说明】封装复音和弦或音程的 Plomp-Levelt / Vassilakis 心理声学粗糙度与协和度评估结果。
/// 【设计模式】分析结果对象（Analysis Result DTO）。
/// 【设计原则】透明度原则：同步给出总感官粗糙度、最大冲突分音对以及归一化协和度评分。
public struct SensoryRoughnessAndConsonanceReport: Sendable, Codable, Equatable {
    /// 总 Vassilakis 感官粗糙度（无量纲累积拍频粗糙度指数）。
    public let totalVassilakisRoughness: Double
    /// 归一化协和度评分（0.0 = 极度粗糙尖锐，1.0 = 纯净融合协和）。
    public let normalizedConsonanceScore: Double
    /// 产生最大单对拍频粗糙度的频率对低音（赫兹）。
    public let dominantClashLowerHz: Double
    /// 产生最大单对拍频粗糙度的频率对高音（赫兹）。
    public let dominantClashUpperHz: Double
    /// 主导冲突对的拍频频率 $|f_2 - f_1|$（赫兹）。
    public let dominantBeatFrequencyHz: Double

    /// 初始化感官粗糙度与协和度报告。
    public init(
        totalVassilakisRoughness: Double,
        normalizedConsonanceScore: Double,
        dominantClashLowerHz: Double,
        dominantClashUpperHz: Double,
        dominantBeatFrequencyHz: Double
    ) {
        self.totalVassilakisRoughness = totalVassilakisRoughness
        self.normalizedConsonanceScore = normalizedConsonanceScore
        self.dominantClashLowerHz = dominantClashLowerHz
        self.dominantClashUpperHz = dominantClashUpperHz
        self.dominantBeatFrequencyHz = dominantBeatFrequencyHz
    }
}

/// 【职责说明】封装 ISO 226 等响度曲线（Equal-Loudness Contour）在指定频率与方（Phon）值处的物理声压级换算结果。
/// 【设计模式】物理换算对象（Conversion DTO）。
/// 【设计原则】声学标准对齐原则：清晰输出目标方值对应的物理 dB SPL、听阈与相对 1 kHz 的频响偏移。
public struct Iso226EqualLoudnessPoint: Sendable, Codable, Equatable {
    /// 评估频率（赫兹）。
    public let frequencyHz: Double
    /// 目标等响度级别（Phon，例如 20、40、60、80、100 Phon）。
    public let targetLoudnessPhons: Double
    /// 达到目标响度所需的物理声压级（dB SPL）。
    public let requiredSoundPressureLevelDb: Double
    /// 相对 1000 Hz 基准声压级的偏移量（分贝，正值表示人耳该频段较不敏感）。
    public let offsetFrom1kHzDecibels: Double
    /// 该频率处的静息听阈估计（dB SPL，0 Phon 近似线）。
    public let thresholdOfHearingDbSpl: Double

    /// 初始化 ISO 226 等响度点结果。
    public init(
        frequencyHz: Double,
        targetLoudnessPhons: Double,
        requiredSoundPressureLevelDb: Double,
        offsetFrom1kHzDecibels: Double,
        thresholdOfHearingDbSpl: Double
    ) {
        self.frequencyHz = frequencyHz
        self.targetLoudnessPhons = targetLoudnessPhons
        self.requiredSoundPressureLevelDb = requiredSoundPressureLevelDb
        self.offsetFrom1kHzDecibels = offsetFrom1kHzDecibels
        self.thresholdOfHearingDbSpl = thresholdOfHearingDbSpl
    }
}

/// 【职责说明】听觉 ERB/Gammatone 滤波器组、Plomp-Levelt/Vassilakis 感官粗糙度与 ISO 226 等响度曲线计算引擎。
/// 【设计模式】无状态领域心理声学引擎（Stateless Psychoacoustic Engine）。
/// 【设计原则】生理声学严谨性原则：所有 ERB 换算、Gammatone 脉冲响应与粗糙度公式均可确定性复现。
public enum AuditoryFilterbankGammatoneErbAndRoughnessEngine: Sendable {
    /// 计算给定频率处的人耳 Glasberg-Moore 等效矩形带宽（ERB，赫兹）。
    public static func glasbergMooreErbHz(frequencyHz: Double) -> Double {
        let f = max(20.0, frequencyHz)
        return 24.7 * (4.37 * (f / 1000.0) + 1.0)
    }

    /// 将物理频率（赫兹）转换为 Glasberg-Moore ERB-速率标度（Cam 单位）。
    public static func frequencyHzToErbRate(_ frequencyHz: Double) -> Double {
        let f = max(20.0, frequencyHz)
        return 21.4 * log10(4.37 * (f / 1000.0) + 1.0)
    }

    /// 将 ERB-速率标度（Cam）逆向转换为物理频率（赫兹）。
    public static func erbRateToFrequencyHz(_ erbRate: Double) -> Double {
        let clamped = max(0.0, min(42.0, erbRate))
        return ((pow(10.0, clamped / 21.4) - 1.0) / 4.37) * 1000.0
    }

    /// 在指定频率范围内按均匀 ERB-速率间隔构造 $N$ 通道四阶 Gammatone 听觉滤波器组。
    public static func designGammatoneFilterbank(
        lowFrequencyHz: Double = 80.0,
        highFrequencyHz: Double = 14_000.0,
        channelCount: Int = 32
    ) -> [GammatoneErbChannelSpec] {
        let count = max(4, min(64, channelCount))
        let erbLow = frequencyHzToErbRate(max(20.0, lowFrequencyHz))
        let erbHigh = frequencyHzToErbRate(max(lowFrequencyHz + 50.0, highFrequencyHz))
        let step = (erbHigh - erbLow) / Double(max(1, count - 1))

        var channels: [GammatoneErbChannelSpec] = []
        channels.reserveCapacity(count)

        for idx in 0..<count {
            let cam = erbLow + Double(idx) * step
            let fc = erbRateToFrequencyHz(cam)
            let erb = glasbergMooreErbHz(frequencyHz: fc)
            let bParam = 1.019 * erb
            // 四阶 Gammatone 包络 t^3 * exp(-2*pi*b*t) 在 t = 3 / (2*pi*b) 处达最大值
            let peakDelayMs = (3.0 / (2.0 * Double.pi * bParam)) * 1000.0

            channels.append(
                GammatoneErbChannelSpec(
                    id: "gt_ch_\(idx)",
                    channelIndex: idx,
                    centerFrequencyHz: fc,
                    erbBandwidthHz: erb,
                    erbRateCams: cam,
                    gammatoneDecayParamBHz: bParam,
                    groupDelayPeakMilliseconds: peakDelayMs
                )
            )
        }
        return channels
    }

    /// 生成单通道四阶 Gammatone 听觉滤波器的离散时间脉冲响应 $g(t) = a t^3 e^{-2\pi b t} \cos(2\pi f_c t)$。
    public static func synthesizeGammatoneImpulseResponse(
        channel: GammatoneErbChannelSpec,
        sampleRateHz: Double = 48_000.0,
        sampleCount: Int = 256
    ) -> [Double] {
        let fs = max(8_000.0, sampleRateHz)
        let n = max(16, min(2048, sampleCount))
        var samples = [Double](repeating: 0.0, count: n)
        var maxAbs = 1e-12

        for i in 0..<n {
            let t = Double(i) / fs
            let env = pow(t, 3.0) * exp(-2.0 * Double.pi * channel.gammatoneDecayParamBHz * t)
            let val = env * cos(2.0 * Double.pi * channel.centerFrequencyHz * t)
            samples[i] = val
            maxAbs = max(maxAbs, abs(val))
        }

        // 峰值归一化至 1.0
        for i in 0..<n {
            samples[i] /= maxAbs
        }
        return samples
    }

    /// 使用 Vassilakis（2001）振幅调制改进版 Plomp-Levelt 模型计算任意分音集合的感官粗糙度与协和度。
    public static func evaluateSensoryRoughness(
        partials: [AuditorySpectralPartial]
    ) -> SensoryRoughnessAndConsonanceReport {
        guard partials.count >= 2 else {
            return SensoryRoughnessAndConsonanceReport(
                totalVassilakisRoughness: 0.0,
                normalizedConsonanceScore: 1.0,
                dominantClashLowerHz: partials.first?.frequencyHz ?? 0.0,
                dominantClashUpperHz: partials.first?.frequencyHz ?? 0.0,
                dominantBeatFrequencyHz: 0.0
            )
        }

        var totalRoughness = 0.0
        var maxPairRoughness = -1.0
        var clashLow = 0.0
        var clashHigh = 0.0

        for i in 0..<(partials.count - 1) {
            for j in (i + 1)..<partials.count {
                let f1 = min(partials[i].frequencyHz, partials[j].frequencyHz)
                let f2 = max(partials[i].frequencyHz, partials[j].frequencyHz)
                let a1 = max(0.0, partials[i].amplitude)
                let a2 = max(0.0, partials[j].amplitude)
                if a1 <= 1e-6 || a2 <= 1e-6 || f2 - f1 < 1e-3 {
                    continue
                }

                // Vassilakis 振幅加权因子：(a1 * a2)^0.1 * 0.5 * (2*min / (a1 + a2))^3.11
                let aMin = min(a1, a2)
                let ampWeight = pow(a1 * a2, 0.1) * 0.5 * pow((2.0 * aMin) / (a1 + a2), 3.11)

                // Sethares / Plomp-Levelt 临界频带归一曲线 s = 0.24 / (0.0207 * f1 + 18.96)
                let s = 0.24 / (0.0207 * f1 + 18.96)
                let df = f2 - f1
                let curve = exp(-3.5 * s * df) - exp(-5.75 * s * df)
                let pairRoughness = max(0.0, ampWeight * curve)

                totalRoughness += pairRoughness
                if pairRoughness > maxPairRoughness {
                    maxPairRoughness = pairRoughness
                    clashLow = f1
                    clashHigh = f2
                }
            }
        }

        let consonance = 1.0 / (1.0 + totalRoughness * 1.45)
        return SensoryRoughnessAndConsonanceReport(
            totalVassilakisRoughness: totalRoughness,
            normalizedConsonanceScore: consonance,
            dominantClashLowerHz: clashLow,
            dominantClashUpperHz: clashHigh,
            dominantBeatFrequencyHz: max(0.0, clashHigh - clashLow)
        )
    }

    /// 估算 ISO 226 等响度曲线在任意频率（20 Hz–16 kHz）与目标方值（0–100 Phon）下的物理声压级（dB SPL）。
    public static func evaluateIso226EqualLoudness(
        frequencyHz: Double,
        targetLoudnessPhons: Double
    ) -> Iso226EqualLoudnessPoint {
        let f = max(20.0, min(16_000.0, frequencyHz))
        let phons = max(0.0, min(110.0, targetLoudnessPhons))

        // Terhardt (1979) 经典人耳静息听阈解析近似 T_q(f)（dB SPL）
        let fKhz = f / 1000.0
        let thresholdDb = 3.64 * pow(fKhz, -0.8)
            - 6.5 * exp(-0.6 * pow(fKhz - 3.3, 2.0))
            + 0.001 * pow(fKhz, 4.0)

        // 高声压级下等响度曲线逐渐趋平（低频与极高频补偿系数随 Phon 升高而压缩）
        let compressionFactor = max(0.28, 1.0 - (phons / 135.0))
        let requiredSpl = phons + thresholdDb * compressionFactor
        let offsetDb = requiredSpl - phons

        return Iso226EqualLoudnessPoint(
            frequencyHz: f,
            targetLoudnessPhons: phons,
            requiredSoundPressureLevelDb: requiredSpl,
            offsetFrom1kHzDecibels: offsetDb,
            thresholdOfHearingDbSpl: thresholdDb
        )
    }
}
