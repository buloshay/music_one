import Foundation

/// 【职责说明】封装 Levinson-Durbin 线性预测编码（LPC）求解结果，包含自回归系数、PARCOR 反射系数与声道全极点稳定性验证。
/// 【设计模式】数值求解结果对象（Solver Result DTO）。
/// 【设计原则】数值稳定性原则：同时输出预测误差能量与 Schur 反射系数上限，保证全极点滤波器严格稳定。
public struct LevinsonDurbinLpcAnalysis: Sendable, Codable, Equatable {
    /// 线性预测阶数 $p$（通常为 8 至 24）。
    public let predictionOrder: Int
    /// 自回归预测多项式系数 $a_0 = 1, a_1, \dots, a_p$。
    public let lpcCoefficients: [Double]
    /// 偏相关反射系数（PARCOR / Lattice $k_1 \dots k_p$，绝对值均小于 1 表示稳定）。
    public let reflectionCoefficients: [Double]
    /// 归一化最终预测残差误差能量 $E_p / R_0$（越小表示信号周期性与共振峰结构越强）。
    public let normalizedPredictionError: Double
    /// 预测增益（分贝，$10 \log_{10}(R_0 / E_p)$）。
    public let predictionGainDecibels: Double
    /// 是否满足全极点位于单位圆内的 Schur 稳定性准则。
    public let isAllPoleStable: Bool
    /// 由反射系数反推的声道等效截面积比序列 $A_1 \dots A_p$（归一化至声门 $A_0 = 1$）。
    public let normalizedVocalTractAreas: [Double]

    /// 初始化 Levinson-Durbin LPC 分析结果。
    public init(
        predictionOrder: Int,
        lpcCoefficients: [Double],
        reflectionCoefficients: [Double],
        normalizedPredictionError: Double,
        predictionGainDecibels: Double,
        isAllPoleStable: Bool,
        normalizedVocalTractAreas: [Double]
    ) {
        self.predictionOrder = predictionOrder
        self.lpcCoefficients = lpcCoefficients
        self.reflectionCoefficients = reflectionCoefficients
        self.normalizedPredictionError = normalizedPredictionError
        self.predictionGainDecibels = predictionGainDecibels
        self.isAllPoleStable = isAllPoleStable
        self.normalizedVocalTractAreas = normalizedVocalTractAreas
    }
}

/// 【职责说明】封装由 LPC 全极点频谱包络检出的单个声道共振峰（Formant）中心频率、带宽与峰值幅度。
/// 【设计模式】值对象模式（Value Object）。
/// 【设计原则】单一职责原则（SRP）：清晰表达单个声道共振峰的频域几何参数。
public struct ExtractedFormantPeak: Identifiable, Sendable, Codable, Equatable {
    /// 共振峰序号标识（例如 "F1", "F2", "F3"）。
    public let id: String
    /// 共振峰中心频率（赫兹）。
    public let centerFrequencyHz: Double
    /// 近似 -3 dB 共振带宽（赫兹）。
    public let bandwidthHz: Double
    /// 归一化谱包络峰值电平（分贝）。
    public let peakMagnitudeDecibels: Double

    /// 初始化提取出的共振峰条目。
    public init(
        id: String,
        centerFrequencyHz: Double,
        bandwidthHz: Double,
        peakMagnitudeDecibels: Double
    ) {
        self.id = id
        self.centerFrequencyHz = centerFrequencyHz
        self.bandwidthHz = bandwidthHz
        self.peakMagnitudeDecibels = peakMagnitudeDecibels
    }
}

/// 【职责说明】封装倒谱提升（Cepstral Liftering）分离出的声门基频周期与平滑声道包络评估结果。
/// 【设计模式】信号分解报告对象（Decomposition DTO）。
/// 【设计原则】同态信号处理原则：在对数谱域清晰分离低倒频（声道共振峰）与高倒频（声门基频脉冲）。
public struct CepstralLifteringReport: Sendable, Codable, Equatable {
    /// 低倒频截断阶数（Quefrency Cutoff，采样点数）。
    public let lifterCutoffSamples: Int
    /// 高倒频区域检出的最强基频倒频峰值位置（采样点数）。
    public let detectedPitchQuefrencySamples: Int
    /// 换算后的估计基频（赫兹）。
    public let estimatedFundamentalHz: Double
    /// 倒谱基频显著度（Cepstral Peak Prominence, CPP，分贝，衡量嗓音清澈度与周期性）。
    public let cepstralPeakProminenceDb: Double
    /// 经低倒频截断平滑后的声道对数幅度包络（分贝）。
    public let smoothedSpectralEnvelopeDb: [Double]

    /// 初始化倒谱提升分析报告。
    public init(
        lifterCutoffSamples: Int,
        detectedPitchQuefrencySamples: Int,
        estimatedFundamentalHz: Double,
        cepstralPeakProminenceDb: Double,
        smoothedSpectralEnvelopeDb: [Double]
    ) {
        self.lifterCutoffSamples = lifterCutoffSamples
        self.detectedPitchQuefrencySamples = detectedPitchQuefrencySamples
        self.estimatedFundamentalHz = estimatedFundamentalHz
        self.cepstralPeakProminenceDb = cepstralPeakProminenceDb
        self.smoothedSpectralEnvelopeDb = smoothedSpectralEnvelopeDb
    }
}

/// 【职责说明】线性预测编码（Levinson-Durbin LPC）、PARCOR 声道面积反演、共振峰峰检与倒谱提升（Cepstral Liftering）引擎。
/// 【设计模式】无状态领域 DSP 引擎（Stateless DSP Engine）。
/// 【设计原则】数学严格性原则：采用 Toeplitz 矩阵 $O(p^2)$ 递推与 0.97 预加重滤波消除声门辐射 -6 dB/oct 倾斜。
public enum LinearPredictiveCodingFormantAndCepstralLifteringEngine: Sendable {
    /// 对输入音频帧施加一阶预加重（$1 - \mu z^{-1}$）并求解 $p$ 阶 Levinson-Durbin 线性预测模型。
    public static func solveLevinsonDurbinLpc(
        samples: [Double],
        order: Int = 12,
        preEmphasisAlpha: Double = 0.97
    ) -> LevinsonDurbinLpcAnalysis {
        let p = max(2, min(28, order))
        guard samples.count > p + 4 else {
            return LevinsonDurbinLpcAnalysis(
                predictionOrder: p,
                lpcCoefficients: [1.0] + [Double](repeating: 0.0, count: p),
                reflectionCoefficients: [Double](repeating: 0.0, count: p),
                normalizedPredictionError: 1.0,
                predictionGainDecibels: 0.0,
                isAllPoleStable: true,
                normalizedVocalTractAreas: [Double](repeating: 1.0, count: p)
            )
        }

        // 1. 预加重与汉明加窗
        let alpha = max(0.0, min(0.99, preEmphasisAlpha))
        let n = samples.count
        var windowed = [Double](repeating: 0.0, count: n)
        for i in 0..<n {
            let pre = (i == 0) ? samples[0] : (samples[i] - alpha * samples[i - 1])
            let hamming = 0.54 - 0.46 * cos((2.0 * Double.pi * Double(i)) / Double(max(1, n - 1)))
            windowed[i] = pre * hamming
        }

        // 2. 计算偏置自相关序列 R[0...p]
        var r = [Double](repeating: 0.0, count: p + 1)
        for lag in 0...p {
            var sum = 0.0
            for i in 0..<(n - lag) {
                sum += windowed[i] * windowed[i + lag]
            }
            r[lag] = sum
        }

        // 添加微小白噪声正则化防止静音帧矩阵奇异
        r[0] = max(1e-12, r[0] * 1.0001 + 1e-10)

        // 3. Levinson-Durbin 递推
        var a = [Double](repeating: 0.0, count: p + 1)
        a[0] = 1.0
        var reflections = [Double](repeating: 0.0, count: p)
        var error = r[0]

        for m in 1...p {
            var acc = r[m]
            if m > 1 {
                for j in 1..<m {
                    acc += a[j] * r[m - j]
                }
            }
            let km = max(-0.9995, min(0.9995, -acc / max(1e-15, error)))
            reflections[m - 1] = km

            var aNext = a
            aNext[m] = km
            if m > 1 {
                for j in 1..<m {
                    aNext[j] = a[j] + km * a[m - j]
                }
            }
            a = aNext
            error = max(1e-15, error * (1.0 - km * km))
        }

        let normErr = max(1e-9, min(1.0, error / r[0]))
        let predGainDb = 10.0 * log10(1.0 / normErr)
        let stable = reflections.allSatisfy { abs($0) < 1.0 }

        // 4. 由 PARCOR 反射系数反推无损声道截面积函数 A_{m} = A_{m-1} * (1 - k_m) / (1 + k_m)
        var areas = [Double](repeating: 1.0, count: p)
        var runningArea = 1.0
        for m in 0..<p {
            let k = reflections[m]
            runningArea *= (1.0 - k) / max(1e-4, 1.0 + k)
            areas[m] = max(0.05, min(25.0, runningArea))
        }

        return LevinsonDurbinLpcAnalysis(
            predictionOrder: p,
            lpcCoefficients: a,
            reflectionCoefficients: reflections,
            normalizedPredictionError: normErr,
            predictionGainDecibels: predGainDb,
            isAllPoleStable: stable,
            normalizedVocalTractAreas: areas
        )
    }

    /// 评估 LPC 全极点声道模型在指定频格数上的对数频谱包络并提取前 4 个共振峰（F1–F4）。
    public static func extractFormantsFromLpcEnvelope(
        lpc: LevinsonDurbinLpcAnalysis,
        sampleRateHz: Double = 16_000.0,
        spectrumResolutionBins: Int = 256
    ) -> [ExtractedFormantPeak] {
        let bins = max(64, min(1024, spectrumResolutionBins))
        let nyquist = max(2_000.0, sampleRateHz * 0.5)
        let gainScale = sqrt(max(1e-9, lpc.normalizedPredictionError))

        var envelopeDb = [Double](repeating: -60.0, count: bins)
        for b in 0..<bins {
            let omega = (Double.pi * Double(b)) / Double(bins - 1)
            var re = 0.0
            var im = 0.0
            for k in 0..<lpc.lpcCoefficients.count {
                let coeff = lpc.lpcCoefficients[k]
                re += coeff * cos(Double(k) * omega)
                im -= coeff * sin(Double(k) * omega)
            }
            let mag = gainScale / max(1e-9, hypot(re, im))
            envelopeDb[b] = 20.0 * log10(max(1e-6, mag))
        }

        // 在 180 Hz 至 4800 Hz 范围内检测局部极大值作为共振峰候选
        var peaks: [ExtractedFormantPeak] = []
        let hzPerBin = nyquist / Double(bins - 1)
        let minBin = max(2, Int(ceil(180.0 / hzPerBin)))
        let maxBin = min(bins - 3, Int(floor(min(4800.0, nyquist * 0.92) / hzPerBin)))

        if maxBin > minBin {
            for b in minBin...maxBin {
                let v = envelopeDb[b]
                if v > envelopeDb[b - 1] && v >= envelopeDb[b + 1] {
                    // 抛物线插值精细定位峰值频率
                    let denom = (envelopeDb[b - 1] - 2.0 * v + envelopeDb[b + 1])
                    let delta = abs(denom) > 1e-9 ? 0.5 * (envelopeDb[b - 1] - envelopeDb[b + 1]) / denom : 0.0
                    let refinedFreq = (Double(b) + max(-0.5, min(0.5, delta))) * hzPerBin

                    // 搜索左右 -3 dB 交叉点估算带宽
                    var leftIdx = b
                    while leftIdx > 1 && envelopeDb[leftIdx] > v - 3.0 {
                        leftIdx -= 1
                    }
                    var rightIdx = b
                    while rightIdx < bins - 2 && envelopeDb[rightIdx] > v - 3.0 {
                        rightIdx += 1
                    }
                    let bwHz = max(35.0, Double(rightIdx - leftIdx) * hzPerBin)

                    peaks.append(
                        ExtractedFormantPeak(
                            id: "F\(peaks.count + 1)",
                            centerFrequencyHz: refinedFreq,
                            bandwidthHz: bwHz,
                            peakMagnitudeDecibels: v
                        )
                    )
                    if peaks.count >= 4 {
                        break
                    }
                }
            }
        }
        return peaks
    }

    /// 对输入实数幅度谱执行同态倒谱提升（Cepstral Liftering），提取基频周期与平滑声道包络。
    public static func analyzeRealCepstrumAndLifter(
        logMagnitudeSpectrumDb: [Double],
        sampleRateHz: Double = 16_000.0,
        lifterCutoffSamples: Int = 18
    ) -> CepstralLifteringReport {
        let m = logMagnitudeSpectrumDb.count
        guard m >= 16 else {
            return CepstralLifteringReport(
                lifterCutoffSamples: lifterCutoffSamples,
                detectedPitchQuefrencySamples: 0,
                estimatedFundamentalHz: 0.0,
                cepstralPeakProminenceDb: 0.0,
                smoothedSpectralEnvelopeDb: logMagnitudeSpectrumDb
            )
        }

        let cutoff = max(4, min(m / 2, lifterCutoffSamples))
        let maxQuefrency = min(m - 1, Int(sampleRateHz / 65.0))
        let minPitchQ = max(cutoff + 1, Int(sampleRateHz / 500.0))

        // 计算偶对称余弦逆变换得到实倒谱 c[q]
        var cepstrum = [Double](repeating: 0.0, count: m)
        let normFactor = 1.0 / Double(m)
        for q in 0..<m {
            var sum = 0.0
            for k in 0..<m {
                sum += logMagnitudeSpectrumDb[k] * cos((Double.pi * Double(q) * Double(k)) / Double(m - 1))
            }
            cepstrum[q] = sum * normFactor
        }

        // 在人声基频倒频区间寻找最大倒谱峰值与 CPP 显著度
        var peakQ = min(m - 1, minPitchQ)
        var peakVal = -Double.greatestFiniteMagnitude
        var meanVal = 0.0
        var scanCount = 0

        if maxQuefrency > minPitchQ {
            for q in minPitchQ...maxQuefrency {
                let v = cepstrum[q]
                meanVal += v
                scanCount += 1
                if v > peakVal {
                    peakVal = v
                    peakQ = q
                }
            }
        }
        let baseline = scanCount > 0 ? (meanVal / Double(scanCount)) : 0.0
        let cppDb = max(0.0, peakVal - baseline)
        let estF0 = peakQ > 0 ? (sampleRateHz / Double(peakQ)) : 0.0

        // 低倒频截断重构平滑声道包络
        var smoothEnv = [Double](repeating: 0.0, count: m)
        for k in 0..<m {
            var val = cepstrum[0]
            for q in 1..<cutoff {
                val += 2.0 * cepstrum[q] * cos((Double.pi * Double(q) * Double(k)) / Double(m - 1))
            }
            smoothEnv[k] = val
        }

        return CepstralLifteringReport(
            lifterCutoffSamples: cutoff,
            detectedPitchQuefrencySamples: peakQ,
            estimatedFundamentalHz: estF0,
            cepstralPeakProminenceDb: cppDb,
            smoothedSpectralEnvelopeDb: smoothEnv
        )
    }
}
