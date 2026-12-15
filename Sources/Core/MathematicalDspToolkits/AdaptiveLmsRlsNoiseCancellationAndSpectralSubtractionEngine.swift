import Foundation

/// 【职责说明】定义自适应滤波与实时音频降噪/回声消除算法的更新拓扑。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分归一化最小均方（NLMS）、递归最小二乘（RLS）与谱减维纳滤波。
public enum AdaptiveFilterAlgorithmKind: String, CaseIterable, Sendable, Codable {
    /// 归一化最小均方（NLMS，复杂度 $O(L)$，步长自动按输入能量归一化）。
    case normalizedLeastMeanSquares
    /// 递归最小二乘（RLS，复杂度 $O(L^2)$，指数遗忘因子快速收敛）。
    case recursiveLeastSquares
    /// 频域维纳谱减增益掩膜（Wiener / Ephraim-Malah 近似先验信噪比门控）。
    case wienerSpectralSubtraction

    /// 英文可读算法名称。
    public var displayName: String {
        switch self {
        case .normalizedLeastMeanSquares:
            return "Normalized LMS (NLMS)"
        case .recursiveLeastSquares:
            return "Recursive Least Squares (RLS)"
        case .wienerSpectralSubtraction:
            return "Wiener Spectral Subtraction"
        }
    }
}

/// 【职责说明】封装自适应滤波器（NLMS 或 RLS）在系统辨识与声学回声消除（AEC）任务中的收敛性能报告。
/// 【设计模式】算法评估报告对象（Benchmark DTO）。
/// 【设计原则】数值透明度原则：输出回声返回损耗增强（ERLE，分贝）、稳态均方误差与学习曲线尾段统计。
public struct AdaptiveFilterConvergenceReport: Sendable, Codable, Equatable {
    /// 采用的自适应算法类型。
    public let algorithm: AdaptiveFilterAlgorithmKind
    /// 滤波器抽头长度 $L$。
    public let filterTapCount: Int
    /// 回声返回损耗增强（ERLE，分贝，越高表示回声抑制越彻底）。
    public let echoReturnLossEnhancementDb: Double
    /// 初始阶段均方误差（MSE）。
    public let initialMeanSquaredError: Double
    /// 末尾稳态阶段均方误差（MSE）。
    public let finalMeanSquaredError: Double
    /// 估计达到 -15 dB 抑制所需的收敛采样点数。
    public let convergenceSamplesToMinus15Db: Int
    /// 收敛后的最终权重向量 $w[0 \dots L-1]$。
    public let convergedWeights: [Double]

    /// 初始化自适应滤波收敛报告。
    public init(
        algorithm: AdaptiveFilterAlgorithmKind,
        filterTapCount: Int,
        echoReturnLossEnhancementDb: Double,
        initialMeanSquaredError: Double,
        finalMeanSquaredError: Double,
        convergenceSamplesToMinus15Db: Int,
        convergedWeights: [Double]
    ) {
        self.algorithm = algorithm
        self.filterTapCount = filterTapCount
        self.echoReturnLossEnhancementDb = echoReturnLossEnhancementDb
        self.initialMeanSquaredError = initialMeanSquaredError
        self.finalMeanSquaredError = finalMeanSquaredError
        self.convergenceSamplesToMinus15Db = convergenceSamplesToMinus15Db
        self.convergedWeights = convergedWeights
    }
}

/// 【职责说明】封装频域维纳降噪增益掩膜与残余音乐噪声抑制评估结果。
/// 【设计模式】信号处理输出对象（DSP Output DTO）。
/// 【设计原则】听觉保护原则：通过最小增益下限（Spectral Floor）避免过度谱减引入“音乐噪声”伪影。
public struct WienerSpectralMaskReport: Sendable, Codable, Equatable {
    /// 各频格的后验信噪比（分贝）。
    public let posterioriSnrDb: [Double]
    /// 经由决策导向（Decision-Directed）平滑后的维纳增益系数（0.0 到 1.0）。
    public let wienerGainMask: [Double]
    /// 平均宽带噪声衰减量（分贝）。
    public let meanNoiseAttenuationDb: Double
    /// 保留的语音/乐器信号失真风险指标（0.0 = 无失真，1.0 = 严重过度抑制）。
    public let signalDistortionRiskIndex: Double

    /// 初始化维纳频谱掩膜报告。
    public init(
        posterioriSnrDb: [Double],
        wienerGainMask: [Double],
        meanNoiseAttenuationDb: Double,
        signalDistortionRiskIndex: Double
    ) {
        self.posterioriSnrDb = posterioriSnrDb
        self.wienerGainMask = wienerGainMask
        self.meanNoiseAttenuationDb = meanNoiseAttenuationDb
        self.signalDistortionRiskIndex = signalDistortionRiskIndex
    }
}

/// 【职责说明】封装声学反馈啸叫（Howling）自动检测与高 Q 陷波抑制参数。
/// 【设计模式】诊断与控制结果对象（Control DTO）。
/// 【设计原则】扩声安全原则：基于峰值-中值频谱比（Peak-to-Median Ratio）快速锁定单频啸叫点并生成二阶陷波参数。
public struct AcousticHowlingNotchReport: Sendable, Codable, Equatable {
    /// 是否检出显著声学反馈啸叫。
    public let howlingDetected: Bool
    /// 检出的最强啸叫频点（赫兹）。
    public let detectedFrequencyHz: Double
    /// 峰值相对邻域中值频谱的突出度（分贝）。
    public let peakToMedianRatioDb: Double
    /// 推荐部署的二阶陷波滤波器品质因数 $Q$。
    public let recommendedNotchQ: Double
    /// 推荐陷波衰减深度（分贝，负值）。
    public let recommendedNotchDepthDb: Double

    /// 初始化声学啸叫陷波报告。
    public init(
        howlingDetected: Bool,
        detectedFrequencyHz: Double,
        peakToMedianRatioDb: Double,
        recommendedNotchQ: Double,
        recommendedNotchDepthDb: Double
    ) {
        self.howlingDetected = howlingDetected
        self.detectedFrequencyHz = detectedFrequencyHz
        self.peakToMedianRatioDb = peakToMedianRatioDb
        self.recommendedNotchQ = recommendedNotchQ
        self.recommendedNotchDepthDb = recommendedNotchDepthDb
    }
}

/// 【职责说明】自适应 NLMS/RLS 回声消除、频域维纳降噪掩膜与扩声反馈啸叫自动陷波引擎。
/// 【设计模式】无状态领域 DSP 引擎（Stateless DSP Engine）。
/// 【设计原则】数值鲁棒性原则：NLMS 采用正则化防除零项 $\epsilon$，RLS 采用 Sherman-Morrison 逆矩阵递推避免矩阵求逆。
public enum AdaptiveLmsRlsNoiseCancellationAndSpectralSubtractionEngine: Sendable {
    /// 运行归一化最小均方（NLMS）自适应滤波器以辨识未知房间脉冲响应并计算 ERLE 收敛指标。
    public static func runNlmsAcousticEchoCanceller(
        referenceInput: [Double],
        desiredMicrophoneSignal: [Double],
        filterTapCount: Int = 16,
        stepSizeMu: Double = 0.55,
        regularizationEpsilon: Double = 1e-4
    ) -> AdaptiveFilterConvergenceReport {
        let n = min(referenceInput.count, desiredMicrophoneSignal.count)
        let taps = max(2, min(64, filterTapCount))
        let mu = max(0.01, min(1.8, stepSizeMu))
        let eps = max(1e-7, regularizationEpsilon)

        guard n >= taps else {
            return AdaptiveFilterConvergenceReport(
                algorithm: .normalizedLeastMeanSquares,
                filterTapCount: taps,
                echoReturnLossEnhancementDb: 0.0,
                initialMeanSquaredError: 0.0,
                finalMeanSquaredError: 0.0,
                convergenceSamplesToMinus15Db: n,
                convergedWeights: [Double](repeating: 0.0, count: taps)
            )
        }

        var weights = [Double](repeating: 0.0, count: taps)
        var xBuf = [Double](repeating: 0.0, count: taps)
        var errors = [Double](repeating: 0.0, count: n)

        var desiredTailEnergy = 0.0
        var errorTailEnergy = 0.0
        let tailStart = max(0, n - max(32, n / 4))
        var convIndex = n

        for i in 0..<n {
            // 移位更新延迟线
            for k in stride(from: taps - 1, through: 1, by: -1) {
                xBuf[k] = xBuf[k - 1]
            }
            xBuf[0] = referenceInput[i]

            var yHat = 0.0
            var normSq = eps
            for k in 0..<taps {
                yHat += weights[k] * xBuf[k]
                normSq += xBuf[k] * xBuf[k]
            }

            let d = desiredMicrophoneSignal[i]
            let err = d - yHat
            errors[i] = err

            let step = (mu * err) / normSq
            for k in 0..<taps {
                weights[k] += step * xBuf[k]
            }

            if i >= tailStart {
                desiredTailEnergy += d * d
                errorTailEnergy += err * err
            }
            if convIndex == n && i >= taps * 2 && abs(d) > 1e-3 && (abs(err) / abs(d)) < 0.178 {
                convIndex = i
            }
        }

        let headLen = max(1, min(32, n / 4))
        let initMse = errors.prefix(headLen).reduce(0.0) { $0 + $1 * $1 } / Double(headLen)
        let tailLen = max(1, n - tailStart)
        let finalMse = errorTailEnergy / Double(tailLen)
        let erleDb = 10.0 * log10(max(1e-9, desiredTailEnergy) / max(1e-9, errorTailEnergy))

        return AdaptiveFilterConvergenceReport(
            algorithm: .normalizedLeastMeanSquares,
            filterTapCount: taps,
            echoReturnLossEnhancementDb: max(0.0, erleDb),
            initialMeanSquaredError: initMse,
            finalMeanSquaredError: finalMse,
            convergenceSamplesToMinus15Db: convIndex,
            convergedWeights: weights
        )
    }

    /// 运行递归最小二乘（RLS）自适应滤波器（采用 Sherman-Morrison 协方差逆矩阵递推更新）。
    public static func runRlsAdaptiveIdentifier(
        referenceInput: [Double],
        desiredMicrophoneSignal: [Double],
        filterTapCount: Int = 8,
        forgettingFactorLambda: Double = 0.985,
        initialInverseCovarianceDelta: Double = 100.0
    ) -> AdaptiveFilterConvergenceReport {
        let n = min(referenceInput.count, desiredMicrophoneSignal.count)
        let taps = max(2, min(24, filterTapCount))
        let lambda = max(0.90, min(0.9999, forgettingFactorLambda))
        let invLambda = 1.0 / lambda

        guard n >= taps else {
            return AdaptiveFilterConvergenceReport(
                algorithm: .recursiveLeastSquares,
                filterTapCount: taps,
                echoReturnLossEnhancementDb: 0.0,
                initialMeanSquaredError: 0.0,
                finalMeanSquaredError: 0.0,
                convergenceSamplesToMinus15Db: n,
                convergedWeights: [Double](repeating: 0.0, count: taps)
            )
        }

        var weights = [Double](repeating: 0.0, count: taps)
        var xBuf = [Double](repeating: 0.0, count: taps)
        var pMat = [Double](repeating: 0.0, count: taps * taps)
        for i in 0..<taps {
            pMat[i * taps + i] = max(1.0, initialInverseCovarianceDelta)
        }

        var errors = [Double](repeating: 0.0, count: n)
        var desiredTailEnergy = 0.0
        var errorTailEnergy = 0.0
        let tailStart = max(0, n - max(32, n / 4))
        var convIndex = n

        for i in 0..<n {
            for k in stride(from: taps - 1, through: 1, by: -1) {
                xBuf[k] = xBuf[k - 1]
            }
            xBuf[0] = referenceInput[i]

            // 计算 pi = P * x
            var piVec = [Double](repeating: 0.0, count: taps)
            var xTPx = 0.0
            for r in 0..<taps {
                var sum = 0.0
                for c in 0..<taps {
                    sum += pMat[r * taps + c] * xBuf[c]
                }
                piVec[r] = sum
                xTPx += xBuf[r] * sum
            }

            let denom = max(1e-9, lambda + xTPx)
            var gainK = [Double](repeating: 0.0, count: taps)
            for r in 0..<taps {
                gainK[r] = piVec[r] / denom
            }

            var yHat = 0.0
            for k in 0..<taps {
                yHat += weights[k] * xBuf[k]
            }
            let d = desiredMicrophoneSignal[i]
            let aPrioriErr = d - yHat
            errors[i] = aPrioriErr

            for k in 0..<taps {
                weights[k] += gainK[k] * aPrioriErr
            }

            // 更新 P = (P - k * pi^T) / lambda
            for r in 0..<taps {
                let kr = gainK[r]
                for c in 0..<taps {
                    pMat[r * taps + c] = (pMat[r * taps + c] - kr * piVec[c]) * invLambda
                }
            }

            if i >= tailStart {
                desiredTailEnergy += d * d
                errorTailEnergy += aPrioriErr * aPrioriErr
            }
            if convIndex == n && i >= taps && abs(d) > 1e-3 && (abs(aPrioriErr) / abs(d)) < 0.178 {
                convIndex = i
            }
        }

        let headLen = max(1, min(32, n / 4))
        let initMse = errors.prefix(headLen).reduce(0.0) { $0 + $1 * $1 } / Double(headLen)
        let tailLen = max(1, n - tailStart)
        let finalMse = errorTailEnergy / Double(tailLen)
        let erleDb = 10.0 * log10(max(1e-9, desiredTailEnergy) / max(1e-9, errorTailEnergy))

        return AdaptiveFilterConvergenceReport(
            algorithm: .recursiveLeastSquares,
            filterTapCount: taps,
            echoReturnLossEnhancementDb: max(0.0, erleDb),
            initialMeanSquaredError: initMse,
            finalMeanSquaredError: finalMse,
            convergenceSamplesToMinus15Db: convIndex,
            convergedWeights: weights
        )
    }

    /// 计算频域维纳谱减增益掩膜（含过减因子与最小增益下限防音乐噪声）。
    public static func computeWienerSpectralMask(
        noisyPowerSpectrum: [Double],
        estimatedNoisePowerSpectrum: [Double],
        overSubtractionAlpha: Double = 1.6,
        spectralFloorGain: Double = 0.08
    ) -> WienerSpectralMaskReport {
        let count = min(noisyPowerSpectrum.count, estimatedNoisePowerSpectrum.count)
        guard count > 0 else {
            return WienerSpectralMaskReport(
                posterioriSnrDb: [],
                wienerGainMask: [],
                meanNoiseAttenuationDb: 0.0,
                signalDistortionRiskIndex: 0.0
            )
        }

        let alpha = max(0.5, min(4.0, overSubtractionAlpha))
        let floorG = max(0.01, min(0.5, spectralFloorGain))

        var snrDbList: [Double] = []
        var gains: [Double] = []
        snrDbList.reserveCapacity(count)
        gains.reserveCapacity(count)

        var attenSumDb = 0.0
        var lowGainBins = 0

        for idx in 0..<count {
            let pNoisy = max(1e-12, noisyPowerSpectrum[idx])
            let pNoise = max(1e-12, estimatedNoisePowerSpectrum[idx])
            let gamma = pNoisy / pNoise
            let snrDb = 10.0 * log10(gamma)
            snrDbList.append(snrDb)

            let xi = max(0.0, gamma - alpha)
            let wienerG = max(floorG, min(1.0, xi / (xi + 1.0)))
            gains.append(wienerG)

            attenSumDb += -20.0 * log10(wienerG)
            if wienerG < 0.25 {
                lowGainBins += 1
            }
        }

        let meanAtten = attenSumDb / Double(count)
        let distortionRisk = min(1.0, (Double(lowGainBins) / Double(count)) * (alpha / 2.2))

        return WienerSpectralMaskReport(
            posterioriSnrDb: snrDbList,
            wienerGainMask: gains,
            meanNoiseAttenuationDb: meanAtten,
            signalDistortionRiskIndex: distortionRisk
        )
    }

    /// 检测频谱中是否存在尖锐单频声学反馈啸叫（Howling），并输出推荐高 Q 陷波滤波器参数。
    public static func detectAcousticFeedbackHowling(
        magnitudeSpectrumDb: [Double],
        sampleRateHz: Double = 48_000.0,
        thresholdPeakToMedianDb: Double = 14.0
    ) -> AcousticHowlingNotchReport {
        guard magnitudeSpectrumDb.count >= 8 else {
            return AcousticHowlingNotchReport(
                howlingDetected: false,
                detectedFrequencyHz: 0.0,
                peakToMedianRatioDb: 0.0,
                recommendedNotchQ: 12.0,
                recommendedNotchDepthDb: 0.0
            )
        }

        let sortedDb = magnitudeSpectrumDb.sorted()
        let medianDb = sortedDb[sortedDb.count / 2]

        var peakIdx = 0
        var peakVal = -Double.greatestFiniteMagnitude
        for (idx, val) in magnitudeSpectrumDb.enumerated() where val > peakVal {
            peakVal = val
            peakIdx = idx
        }

        let pmrDb = peakVal - medianDb
        let detected = pmrDb >= thresholdPeakToMedianDb
        let binHz = (sampleRateHz * 0.5) / Double(max(1, magnitudeSpectrumDb.count - 1))
        let freqHz = Double(peakIdx) * binHz

        let notchQ = detected ? min(45.0, max(12.0, 14.0 + (pmrDb - thresholdPeakToMedianDb) * 1.4)) : 12.0
        let notchDepth = detected ? -min(24.0, pmrDb * 0.85) : 0.0

        return AcousticHowlingNotchReport(
            howlingDetected: detected,
            detectedFrequencyHz: freqHz,
            peakToMedianRatioDb: pmrDb,
            recommendedNotchQ: notchQ,
            recommendedNotchDepthDb: notchDepth
        )
    }
}
