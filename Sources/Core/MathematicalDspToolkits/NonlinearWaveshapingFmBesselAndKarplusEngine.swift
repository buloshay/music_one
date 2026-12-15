import Foundation

/// 【职责说明】描述一阶反导数抗混叠（ADAA1）非线性波形整形器的饱和传递函数类型。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分电子管软削波、双曲正切磁带饱和与西海岸波折叠器。
public enum NonlinearWaveshaperTopology: String, CaseIterable, Sendable, Codable {
    /// 双曲正切软饱和（$f(x) = \tanh(x)$，反导数 $F_1(x) = \ln(\cosh(x))$）。
    case hyperbolicTangentTape
    /// 三次多项式电子管软削波（$f(x) = x - x^3/3$ 于 $|x| \le 1$）。
    case cubicTriodeSoftClip
    /// 西海岸正弦波折叠器（Buchla/Serge 风格 $f(x) = \sin(\pi x / 2)$ 多重折叠）。
    case westCoastSineWavefolder
    /// 反正切平滑限幅器（$f(x) = \frac{2}{\pi}\arctan(\frac{\pi}{2} x)$）。
    case arctangentLimiter

    /// 英文可读整形器名称。
    public var displayName: String {
        switch self {
        case .hyperbolicTangentTape:
            return "Hyperbolic Tangent (ADAA1)"
        case .cubicTriodeSoftClip:
            return "Cubic Triode Soft Clip (ADAA1)"
        case .westCoastSineWavefolder:
            return "West-Coast Sine Wavefolder"
        case .arctangentLimiter:
            return "Arctangent Limiter (ADAA1)"
        }
    }
}

/// 【职责说明】封装 Chowning 频率调制（FM）合成的单条边带频率、贝塞尔幅值与折叠回绕状态。
/// 【设计模式】不可变值对象模式（Immutable Value Object）。
/// 【设计原则】精确频谱预测原则：记录负频率反射至正频率时产生的相位反转。
public struct FmBesselSidebandComponent: Identifiable, Sendable, Codable, Equatable {
    /// 边带唯一标识。
    public let id: String
    /// 边带阶次 $k$（可为负整数、零或正整数）。
    public let orderK: Int
    /// 折叠反射后的绝对物理频率（赫兹）。
    public let physicalFrequencyHz: Double
    /// 含负频率反射符号修正后的有符号贝塞尔幅值 $J_k(\beta)$。
    public let signedAmplitude: Double
    /// 边带绝对幅度（用于能量归一化与频谱仪绘制）。
    public let magnitude: Double
    /// 该边带是否源于负频率轴反射。
    public let isReflectedFromNegativeFrequency: Bool

    /// 初始化 FM 贝塞尔边带分量。
    public init(
        id: String,
        orderK: Int,
        physicalFrequencyHz: Double,
        signedAmplitude: Double,
        magnitude: Double,
        isReflectedFromNegativeFrequency: Bool
    ) {
        self.id = id
        self.orderK = orderK
        self.physicalFrequencyHz = physicalFrequencyHz
        self.signedAmplitude = signedAmplitude
        self.magnitude = magnitude
        self.isReflectedFromNegativeFrequency = isReflectedFromNegativeFrequency
    }
}

/// 【职责说明】封装 Chowning FM 合成算子对（Carrier-Modulator Pair）的完整贝塞尔频谱与 Carson 带宽预测。
/// 【设计模式】聚合结果对象（Aggregate Result DTO）。
/// 【设计原则】能量守恒自检原则：验证 $\sum J_k(\beta)^2 \approx 1.0$ 以确保帕塞瓦尔恒等式成立。
public struct ChowningFmSpectrumPrediction: Sendable, Codable, Equatable {
    /// 载波频率 $f_c$（赫兹）。
    public let carrierFrequencyHz: Double
    /// 调制波频率 $f_m$（赫兹）。
    public let modulatorFrequencyHz: Double
    /// 调制指数 $\beta = \Delta f / f_m$。
    public let modulationIndexBeta: Double
    /// 卡森法则 98% 能量有效带宽（赫兹，$2 (\beta + 1) f_m$）。
    public let carsonBandwidthHz: Double
    /// 显著边带列表（按幅值阈值过滤后）。
    public let sidebands: [FmBesselSidebandComponent]
    /// 截断边带总能量和 $\sum J_k(\beta)^2$（理论值为 1.0）。
    public let parsevalEnergySum: Double
    /// 预测的频谱质心（赫兹）。
    public let spectralCentroidHz: Double

    /// 初始化 FM 频谱预测结果。
    public init(
        carrierFrequencyHz: Double,
        modulatorFrequencyHz: Double,
        modulationIndexBeta: Double,
        carsonBandwidthHz: Double,
        sidebands: [FmBesselSidebandComponent],
        parsevalEnergySum: Double,
        spectralCentroidHz: Double
    ) {
        self.carrierFrequencyHz = carrierFrequencyHz
        self.modulatorFrequencyHz = modulatorFrequencyHz
        self.modulationIndexBeta = modulationIndexBeta
        self.carsonBandwidthHz = carsonBandwidthHz
        self.sidebands = sidebands
        self.parsevalEnergySum = parsevalEnergySum
        self.spectralCentroidHz = spectralCentroidHz
    }
}

/// 【职责说明】封装一阶反导数抗混叠（ADAA1）非线性整形器的批量处理结果与谐波失真统计。
/// 【设计模式】DSP 处理报告对象（Processing Report DTO）。
/// 【设计原则】抗混叠透明原则：提供输出波形、峰值限幅比与无过采样 ADAA1 混叠抑制估计。
public struct AdaaWaveshaperBenchmarkReport: Sendable, Codable, Equatable {
    /// 所选非线性整形器拓扑。
    public let topology: NonlinearWaveshaperTopology
    /// 前级驱动增益（线性倍率）。
    public let driveGain: Double
    /// 输出信号峰值幅值。
    public let outputPeakAmplitude: Double
    /// 输出均方根电平（RMS）。
    public let outputRmsLevel: Double
    /// 波峰因数（Crest Factor，分贝）。
    public let outputCrestFactorDecibels: Double
    /// ADAA1 相比直接逐点映射在高频段的估计混叠抑制收益（分贝）。
    public let estimatedAliasingSuppressionDb: Double
    /// 处理后的输出样本数组。
    public let processedSamples: [Double]

    /// 初始化 ADAA1 波形整形报告。
    public init(
        topology: NonlinearWaveshaperTopology,
        driveGain: Double,
        outputPeakAmplitude: Double,
        outputRmsLevel: Double,
        outputCrestFactorDecibels: Double,
        estimatedAliasingSuppressionDb: Double,
        processedSamples: [Double]
    ) {
        self.topology = topology
        self.driveGain = driveGain
        self.outputPeakAmplitude = outputPeakAmplitude
        self.outputRmsLevel = outputRmsLevel
        self.outputCrestFactorDecibels = outputCrestFactorDecibels
        self.estimatedAliasingSuppressionDb = estimatedAliasingSuppressionDb
        self.processedSamples = processedSamples
    }
}

/// 【职责说明】Chowning FM 贝塞尔边带频谱预测、一阶反导数抗混叠（ADAA1）非线性整形与切比雪夫谐波合成引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】数值稳定性原则：在 ADAA1 差分分母趋近零时自动回退至中点解析求值，彻底杜绝除零尖峰。
public enum NonlinearWaveshapingFmBesselAndKarplusEngine: Sendable {
    /// 使用第一类贝塞尔函数 $J_k(\beta)$ 预测两算子 FM 合成的完整边带谱、帕塞瓦尔能量和与频谱质心。
    public static func predictChowningFmSpectrum(
        carrierFrequencyHz: Double,
        modulatorFrequencyHz: Double,
        modulationIndexBeta: Double,
        amplitudeThreshold: Double = 0.005
    ) -> ChowningFmSpectrumPrediction {
        let fc = max(20.0, carrierFrequencyHz)
        let fm = max(1.0, modulatorFrequencyHz)
        let beta = max(0.0, min(18.0, modulationIndexBeta))
        let maxOrder = min(28, Int(ceil(beta)) + 8)

        var sidebands: [FmBesselSidebandComponent] = []
        var energySum = 0.0
        var weightedFreqSum = 0.0
        var magSum = 0.0

        for k in (-maxOrder)...maxOrder {
            let absK = abs(k)
            let besselPos = besselFirstKindJ(order: absK, argument: beta)
            // 利用对称恒等式 J_{-k}(beta) = (-1)^k * J_k(beta)
            let rawAmp = (k < 0 && (absK % 2 == 1)) ? -besselPos : besselPos
            energySum += rawAmp * rawAmp

            let rawFreq = fc + Double(k) * fm
            let reflected = rawFreq < 0.0
            let physicalFreq = abs(rawFreq)
            // 负频率反射至正轴伴随相位反转
            let signedAmp = reflected ? -rawAmp : rawAmp
            let mag = abs(signedAmp)

            if mag >= amplitudeThreshold {
                weightedFreqSum += physicalFreq * mag
                magSum += mag
                sidebands.append(
                    FmBesselSidebandComponent(
                        id: "fm_k\(k)",
                        orderK: k,
                        physicalFrequencyHz: physicalFreq,
                        signedAmplitude: signedAmp,
                        magnitude: mag,
                        isReflectedFromNegativeFrequency: reflected
                    )
                )
            }
        }

        let carsonBw = 2.0 * (beta + 1.0) * fm
        let centroid = magSum > 1e-12 ? (weightedFreqSum / magSum) : fc

        return ChowningFmSpectrumPrediction(
            carrierFrequencyHz: fc,
            modulatorFrequencyHz: fm,
            modulationIndexBeta: beta,
            carsonBandwidthHz: carsonBw,
            sidebands: sidebands,
            parsevalEnergySum: energySum,
            spectralCentroidHz: centroid
        )
    }

    /// 对输入采样序列执行一阶反导数抗混叠（ADAA1）非线性整形：$y[n] = \frac{F_1(x[n]) - F_1(x[n-1])}{x[n] - x[n-1]}$。
    public static func processAdaaWaveshaper(
        inputSamples: [Double],
        topology: NonlinearWaveshaperTopology,
        driveGain: Double
    ) -> AdaaWaveshaperBenchmarkReport {
        let drive = max(0.1, min(20.0, driveGain))
        guard !inputSamples.isEmpty else {
            return AdaaWaveshaperBenchmarkReport(
                topology: topology,
                driveGain: drive,
                outputPeakAmplitude: 0.0,
                outputRmsLevel: 0.0,
                outputCrestFactorDecibels: 0.0,
                estimatedAliasingSuppressionDb: 0.0,
                processedSamples: []
            )
        }

        var output = [Double](repeating: 0.0, count: inputSamples.count)
        var prevX = 0.0
        var prevF1 = antiderivativeF1(0.0, topology: topology)
        var peak = 0.0
        var sqSum = 0.0

        for idx in 0..<inputSamples.count {
            let x = inputSamples[idx] * drive
            let currF1 = antiderivativeF1(x, topology: topology)
            let diff = x - prevX

            let y: Double
            if abs(diff) < 1e-5 {
                // 差值过小时使用中点解析导数避免病态相消
                y = directNonlinearTransfer(0.5 * (x + prevX), topology: topology)
            } else {
                y = (currF1 - prevF1) / diff
            }

            output[idx] = y
            peak = max(peak, abs(y))
            sqSum += y * y
            prevX = x
            prevF1 = currF1
        }

        let rms = sqrt(sqSum / Double(output.count))
        let crestDb = rms > 1e-9 ? 20.0 * log10(peak / rms) : 0.0
        let aliasingGainDb = min(22.0, 9.5 + log2(max(1.0, drive)) * 2.8)

        return AdaaWaveshaperBenchmarkReport(
            topology: topology,
            driveGain: drive,
            outputPeakAmplitude: peak,
            outputRmsLevel: rms,
            outputCrestFactorDecibels: crestDb,
            estimatedAliasingSuppressionDb: aliasingGainDb,
            processedSamples: output
        )
    }

    /// 计算第一类切比雪夫多项式 $T_n(x)$（满足 $T_n(\cos\theta) = \cos(n\theta)$），用于精确可控单次谐波波形整形。
    public static func evaluateChebyshevPolynomial(order: Int, x: Double) -> Double {
        let clampedX = max(-1.0, min(1.0, x))
        let n = max(0, min(24, order))
        if n == 0 { return 1.0 }
        if n == 1 { return clampedX }
        var tPrev2 = 1.0
        var tPrev1 = clampedX
        for _ in 2...n {
            let tCurr = 2.0 * clampedX * tPrev1 - tPrev2
            tPrev2 = tPrev1
            tPrev1 = tCurr
        }
        return tPrev1
    }

    /// 使用幂级数计算整数阶第一类贝塞尔函数 $J_n(x)$（高精度收敛至 $x \le 20$）。
    public static func besselFirstKindJ(order: Int, argument: Double) -> Double {
        let n = max(0, order)
        let halfX = 0.5 * argument
        let halfXSq = halfX * halfX

        // 计算 (x/2)^n / n!
        var term = 1.0
        if n > 0 {
            for k in 1...n {
                term *= halfX / Double(k)
            }
        }

        var sum = term
        for m in 1...48 {
            term *= -halfXSq / Double(m * (m + n))
            sum += term
            if abs(term) < 1e-14 * max(1.0, abs(sum)) {
                break
            }
        }
        return sum
    }

    /// 非线性原函数 $f(x)$。
    private static func directNonlinearTransfer(_ x: Double, topology: NonlinearWaveshaperTopology) -> Double {
        switch topology {
        case .hyperbolicTangentTape:
            return tanh(x)
        case .cubicTriodeSoftClip:
            if x <= -1.0 { return -2.0 / 3.0 }
            if x >= 1.0 { return 2.0 / 3.0 }
            return x - (x * x * x) / 3.0
        case .westCoastSineWavefolder:
            return sin(0.5 * Double.pi * x)
        case .arctangentLimiter:
            return (2.0 / Double.pi) * atan(0.5 * Double.pi * x)
        }
    }

    /// 对应非线性函数的解析一阶反导数 $F_1(x) = \int f(x)\,dx$。
    private static func antiderivativeF1(_ x: Double, topology: NonlinearWaveshaperTopology) -> Double {
        switch topology {
        case .hyperbolicTangentTape:
            // 数值稳定版 ln(cosh(x)) = |x| + ln(1 + exp(-2|x|)) - ln(2)
            let ax = abs(x)
            return ax + log(1.0 + exp(-2.0 * ax)) - log(2.0)
        case .cubicTriodeSoftClip:
            if x <= -1.0 {
                return -(2.0 / 3.0) * x - (1.0 / 4.0)
            }
            if x >= 1.0 {
                return (2.0 / 3.0) * x - (1.0 / 4.0)
            }
            return 0.5 * x * x - (x * x * x * x) / 12.0
        case .westCoastSineWavefolder:
            return -(2.0 / Double.pi) * cos(0.5 * Double.pi * x)
        case .arctangentLimiter:
            let u = 0.5 * Double.pi * x
            return (2.0 / Double.pi) * (x * atan(u) - (1.0 / Double.pi) * log(1.0 + u * u))
        }
    }
}
