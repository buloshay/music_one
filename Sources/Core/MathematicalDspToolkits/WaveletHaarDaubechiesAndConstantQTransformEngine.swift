import Foundation

/// 离散小波正交基族枚举，涵盖 Haar、Daubechies-4 与 Symlet-4。
/// 【职责说明】定义不同紧支集正交小波的低通尺度滤波器系数 $h[n]$ 及高通正交镜像小波系数 $g[n] = (-1)^n h[L-1-n]$。
/// 【设计模式】策略枚举（Strategy Enum），以只读数组返回精确滤波器系数。
/// 【设计原则】单一职责原则（SRP），将小波母函数系数表与多分辨分解引擎解耦。
public enum DiscreteWaveletFamily: String, CaseIterable, Sendable, Equatable, Hashable {
    /// Haar 2 抽头正交小波（最简时间局部化，1 阶消失矩）。
    case haar = "HAAR"
    /// Daubechies-4（db2，4 抽头，2 阶消失矩，平滑信号能量集中度高）。
    case daubechies4 = "DB4"
    /// Daubechies-6（db3，6 抽头，3 阶消失矩，适合音频瞬态与谐波分离）。
    case daubechies6 = "DB6"

    /// 返回用户界面可读英文小波族名称。
    public var displayName: String {
        switch self {
        case .haar: return "Haar (2-Tap Orthogonal)"
        case .daubechies4: return "Daubechies-4 (db2, 4-Tap)"
        case .daubechies6: return "Daubechies-6 (db3, 6-Tap)"
        }
    }

    /// 返回归一化低通分解尺度滤波器系数 $h[n]$（满足 $\sum h_n = \sqrt{2}, \sum h_n^2 = 1$）。
    public var lowPassDecompositionCoefficients: [Double] {
        switch self {
        case .haar:
            let s = 0.7071067811865476
            return [s, s]
        case .daubechies4:
            return [
                0.4829629131445341,
                0.8365163037378079,
                0.2241438680420134,
                -0.1294095225512604
            ]
        case .daubechies6:
            return [
                0.3326705529500826,
                0.8068915093110925,
                0.4598775021184915,
                -0.1350110200102546,
                -0.0854412738820267,
                0.0352262918857096
            ]
        }
    }

    /// 返回与低通尺度滤波器严格正交的高通小波分解系数 $g[n] = (-1)^n h[L-1-n]$。
    public var highPassDecompositionCoefficients: [Double] {
        let h = lowPassDecompositionCoefficients
        let n = h.count
        return (0..<n).map { i in
            let sign = (i % 2 == 0) ? 1.0 : -1.0
            return sign * h[n - 1 - i]
        }
    }
}

/// 多级离散小波分解结果结构体。
/// 【职责说明】保存最终粗尺度逼近系数（Approximation）及各级高频细节子带（Detail Levels 1...J）和子带能量占比。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），支持无损逆变换重构与小波阈值去噪。
public struct MultilevelWaveletDecomposition: Sendable, Equatable {
    /// 所用小波基族。
    public let family: DiscreteWaveletFamily
    /// 原始信号长度（采样点数）。
    public let originalSampleCount: Int
    /// 最粗尺度低频逼近系数数组 $cA_J$。
    public let approximationCoefficients: [Double]
    /// 各级高频细节子带数组 `[cD_1, cD_2, ..., cD_J]`（索引 0 为最高频细节）。
    public let detailLevels: [[Double]]
    /// 各级子带相对总能量的占比（顺序：`[E(cA_J), E(cD_J), ..., E(cD_1)]`）。
    public let subbandEnergyRatios: [Double]

    /// 初始化多级离散小波分解结果。
    public init(
        family: DiscreteWaveletFamily,
        originalSampleCount: Int,
        approximationCoefficients: [Double],
        detailLevels: [[Double]],
        subbandEnergyRatios: [Double]
    ) {
        self.family = family
        self.originalSampleCount = originalSampleCount
        self.approximationCoefficients = approximationCoefficients
        self.detailLevels = detailLevels
        self.subbandEnergyRatios = subbandEnergyRatios
    }
}

/// 常数 Q 变换（Constant-Q Transform）单频点能量单元结构体。
/// 【职责说明】描述几何等比分布频率点 $f_k = f_{\min} \cdot 2^{k/B}$ 处的窗长、线性幅值、dB 电平与所属半音音级索引。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】接口隔离原则（ISP），便于同时驱动对数频谱图与和声色度图（Chromagram）。
public struct ConstantQBinMeasurement: Sendable, Equatable {
    /// 频率分箱索引 $k$（0 起算）。
    public let binIndex: Int
    /// 该分箱中心频率（Hz）。
    public let centerFrequencyHz: Double
    /// 为保持恒定品质因数 $Q$ 所需的分析窗长（采样点数）。
    public let windowLengthSamples: Int
    /// 归一化线性幅值。
    public let linearMagnitude: Double
    /// 对数幅值（dBFS）。
    public let magnitudeDb: Double
    /// 折叠至 12 平均律半音音级索引（0 = C ... 11 = B）。
    public let pitchClassIndex: Int

    /// 初始化常数 Q 变换单频点测量结果。
    public init(
        binIndex: Int,
        centerFrequencyHz: Double,
        windowLengthSamples: Int,
        linearMagnitude: Double,
        magnitudeDb: Double,
        pitchClassIndex: Int
    ) {
        self.binIndex = binIndex
        self.centerFrequencyHz = centerFrequencyHz
        self.windowLengthSamples = windowLengthSamples
        self.linearMagnitude = linearMagnitude
        self.magnitudeDb = magnitudeDb
        self.pitchClassIndex = pitchClassIndex
    }
}

/// 离散小波多分辨分析（DWT/IDWT）与常数 Q 变换（CQT）频谱引擎。
/// 【职责说明】实现周期延拓精确重构正交小波分解/重构、VisuShrink 软阈值去噪、多八度常数 Q 变换核计算及 12 音级和声色度向量（Chromagram）折叠。
/// 【设计模式】无状态纯函数 DSP 引擎（Stateless DSP Engine）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），所有变换均为确定性数值算法。
public enum WaveletHaarDaubechiesAndConstantQTransformEngine: Sendable {
    /// 执行单级周期延拓正交离散小波分解（1-Level DWT），将偶数长度信号拆分为等长低频逼近与高频细节子带。
    /// - Parameters:
    ///   - signal: 输入实值时域序列（长度须 >= 4，若为奇数将自动截断末点以保持精确二抽取）。
    ///   - family: 正交小波基族（Haar / db4 / db6）。
    /// - Returns: 元组（低频逼近 `approximation`、高频细节 `detail`）。
    public static func forwardDwtSingleLevel(
        signal: [Double],
        family: DiscreteWaveletFamily
    ) -> (approximation: [Double], detail: [Double]) {
        let evenLen = (signal.count / 2) * 2
        guard evenLen >= 2 else { return (signal, []) }
        let half = evenLen / 2
        let h = family.lowPassDecompositionCoefficients
        let g = family.highPassDecompositionCoefficients
        let tapCount = h.count

        var approx = [Double](repeating: 0.0, count: half)
        var detail = [Double](repeating: 0.0, count: half)

        for k in 0..<half {
            var sumA = 0.0
            var sumD = 0.0
            let base = 2 * k
            for m in 0..<tapCount {
                let idx = (base + m) % evenLen
                let sample = signal[idx]
                sumA += h[m] * sample
                sumD += g[m] * sample
            }
            approx[k] = sumA
            detail[k] = sumD
        }
        return (approx, detail)
    }

    /// 执行单级周期延拓正交离散小波精确逆变换（1-Level IDWT），由逼近与细节子带无损重构原信号。
    /// - Parameters:
    ///   - approximation: 低频逼近系数 $cA$。
    ///   - detail: 高频细节系数 $cD$（与 `approximation` 等长）。
    ///   - family: 正交小波基族。
    /// - Returns: 重构后的时域序列（长度为 `2 * approximation.count`）。
    public static func inverseDwtSingleLevel(
        approximation: [Double],
        detail: [Double],
        family: DiscreteWaveletFamily
    ) -> [Double] {
        let half = min(approximation.count, detail.count)
        guard half >= 1 else { return [] }
        let fullLen = half * 2
        let h = family.lowPassDecompositionCoefficients
        let g = family.highPassDecompositionCoefficients
        let tapCount = h.count

        var reconstructed = [Double](repeating: 0.0, count: fullLen)
        for k in 0..<half {
            let aVal = approximation[k]
            let dVal = detail[k]
            let base = 2 * k
            for m in 0..<tapCount {
                let idx = (base + m) % fullLen
                reconstructed[idx] += h[m] * aVal + g[m] * dVal
            }
        }
        return reconstructed
    }

    /// 执行多级离散小波分解并计算各子带能量占比分布。
    /// - Parameters:
    ///   - signal: 输入音频采样序列。
    ///   - family: 正交小波基族。
    ///   - levels: 分解层数（自动限制至满足最小长度的最大层数）。
    /// - Returns: `MultilevelWaveletDecomposition` 多尺度分解报告。
    public static func decomposeMultilevel(
        signal: [Double],
        family: DiscreteWaveletFamily,
        levels: Int
    ) -> MultilevelWaveletDecomposition {
        let requestedLevels = max(1, levels)
        var current = signal
        var details: [[Double]] = []

        for _ in 0..<requestedLevels {
            guard current.count >= 4 else { break }
            let step = forwardDwtSingleLevel(signal: current, family: family)
            details.append(step.detail)
            current = step.approximation
        }

        let approxEnergy = current.reduce(0.0) { $0 + $1 * $1 }
        let detailEnergies = details.reversed().map { band in
            band.reduce(0.0) { $0 + $1 * $1 }
        }
        let totalEnergy = max(1e-18, approxEnergy + detailEnergies.reduce(0.0, +))
        var ratios = [approxEnergy / totalEnergy]
        ratios.append(contentsOf: detailEnergies.map { $0 / totalEnergy })

        return MultilevelWaveletDecomposition(
            family: family,
            originalSampleCount: signal.count,
            approximationCoefficients: current,
            detailLevels: details,
            subbandEnergyRatios: ratios
        )
    }

    /// 对多级小波细节子带施加 Donoho-Johnstone 通用软阈值（VisuShrink）去噪并重构时域信号。
    /// - Parameters:
    ///   - decomposition: 多级小波分解结果。
    ///   - thresholdScale: 阈值缩放乘子（1.0 为标准通用阈值 $\sigma\sqrt{2\ln N}$）。
    /// - Returns: 去噪重构后的时域音频序列。
    public static func denoiseWithSoftThresholding(
        decomposition: MultilevelWaveletDecomposition,
        thresholdScale: Double = 1.0
    ) -> [Double] {
        guard !decomposition.detailLevels.isEmpty else {
            return decomposition.approximationCoefficients
        }
        // 使用第 1 级最高频细节子带的 MAD（中位绝对偏差）稳健估计白噪声标准差 sigma
        let finestAbs = decomposition.detailLevels[0].map { abs($0) }.sorted()
        let medianAbs = finestAbs[finestAbs.count / 2]
        let estimatedSigma = medianAbs / 0.67448975
        let n = Double(max(2, decomposition.originalSampleCount))
        let threshold = max(0.0, thresholdScale) * estimatedSigma * sqrt(2.0 * log(n))

        var current = decomposition.approximationCoefficients
        for detailBand in decomposition.detailLevels.reversed() {
            let shrunk = detailBand.map { coeff -> Double in
                let mag = abs(coeff)
                guard mag > threshold else { return 0.0 }
                return (coeff >= 0.0 ? 1.0 : -1.0) * (mag - threshold)
            }
            current = inverseDwtSingleLevel(
                approximation: current,
                detail: shrunk,
                family: decomposition.family
            )
        }
        return current
    }

    /// 计算输入时域帧的常数 Q 变换（CQT）对数频率谱，每个八度具有恒定品质因数 $Q = (2^{1/B} - 1)^{-1}$。
    /// - Parameters:
    ///   - frame: 输入时域采样帧（须足够容纳最低频分箱窗长，超出部分自动截断居中）。
    ///   - sampleRateHz: 采样率（Hz，如 44100 或 48000）。
    ///   - minFrequencyHz: 最低分箱中心频率（Hz，如 C2 = 65.406 Hz）。
    ///   - octaves: 跨越的八度数（如 4 或 5）。
    ///   - binsPerOctave: 每八度分箱数（12 为半音、24 为四分之一音、36 为三分之一半音）。
    /// - Returns: 所有几何等比频率分箱的 `ConstantQBinMeasurement` 数组。
    public static func computeConstantQTransform(
        frame: [Double],
        sampleRateHz: Double = 48_000.0,
        minFrequencyHz: Double = 65.40639132514966,
        octaves: Int = 4,
        binsPerOctave: Int = 12
    ) -> [ConstantQBinMeasurement] {
        guard !frame.isEmpty else { return [] }
        let bpo = max(12, min(48, binsPerOctave))
        let totalBins = max(1, octaves) * bpo
        let qFactor = 1.0 / (pow(2.0, 1.0 / Double(bpo)) - 1.0)
        let fs = max(8000.0, sampleRateHz)
        let centerSample = frame.count / 2

        var results: [ConstantQBinMeasurement] = []
        results.reserveCapacity(totalBins)

        for k in 0..<totalBins {
            let fk = minFrequencyHz * pow(2.0, Double(k) / Double(bpo))
            if fk >= fs * 0.45 { break }
            let idealWin = Int(ceil(qFactor * fs / fk))
            let winLen = max(16, min(frame.count, idealWin))
            let startIdx = max(0, centerSample - winLen / 2)
            let endIdx = min(frame.count, startIdx + winLen)
            let actualLen = endIdx - startIdx
            guard actualLen >= 8 else { continue }

            var realSum = 0.0
            var imagSum = 0.0
            var windowWeightSum = 0.0
            let omega = 2.0 * Double.pi * fk / fs
            let denom = Double(max(1, actualLen - 1))

            for i in 0..<actualLen {
                // Hann 窗保证极低旁瓣泄漏
                let w = 0.5 - 0.5 * cos(2.0 * Double.pi * Double(i) / denom)
                let x = frame[startIdx + i] * w
                let phase = omega * Double(i)
                realSum += x * cos(phase)
                imagSum -= x * sin(phase)
                windowWeightSum += w
            }

            let normMag = (2.0 * sqrt(realSum * realSum + imagSum * imagSum)) / max(1e-9, windowWeightSum)
            let db = 20.0 * log10(max(1e-9, normMag))
            let midiFloat = 69.0 + 12.0 * log2(fk / 440.0)
            let pitchClass = ((Int(midiFloat.rounded()) % 12) + 12) % 12

            results.append(
                ConstantQBinMeasurement(
                    binIndex: k,
                    centerFrequencyHz: fk,
                    windowLengthSamples: actualLen,
                    linearMagnitude: normMag,
                    magnitudeDb: db,
                    pitchClassIndex: pitchClass
                )
            )
        }
        return results
    }

    /// 将 CQT 谱折叠为归一化 12 维和声色度向量（Chromagram：C, C#, D, ..., B）。
    /// - Parameter cqtBins: `computeConstantQTransform` 返回的分箱测量数组。
    /// - Returns: 长度为 12、按最大峰归一化至 `[0, 1]` 的色度能量向量。
    public static func foldConstantQToChromagram(_ cqtBins: [ConstantQBinMeasurement]) -> [Double] {
        var chroma = [Double](repeating: 0.0, count: 12)
        for bin in cqtBins {
            let pc = ((bin.pitchClassIndex % 12) + 12) % 12
            chroma[pc] += bin.linearMagnitude * bin.linearMagnitude
        }
        let maxEnergy = chroma.max() ?? 0.0
        guard maxEnergy > 1e-18 else { return chroma }
        return chroma.map { sqrt($0 / maxEnergy) }
    }
}
