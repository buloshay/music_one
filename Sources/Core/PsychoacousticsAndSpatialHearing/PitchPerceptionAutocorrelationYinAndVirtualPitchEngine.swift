import Foundation

/// 【职责说明】封装 De Cheveigné & Kawahara（2002）YIN 累积均值归一化差分函数（CMNDF）基频检测结果。
/// 【设计模式】信号分析报告对象（Pitch Result DTO）。
/// 【设计原则】亚采样精度原则：通过抛物线顶点插值获得超越单采样点分辨率的基频估计与非周期性评分。
public struct YinPitchEstimationReport: Sendable, Codable, Equatable {
    /// 检测到的基频（赫兹，若为纯噪声或无周期性则为 0）。
    public let detectedPitchHz: Double
    /// 经抛物线插值后的亚采样周期长度（采样点数）。
    public let refinedPeriodSamples: Double
    /// 最小 CMNDF 谷值（0.0 = 完美周期正弦波，小于 0.15 通常为清晰有调音）。
    public let cmndfValleyDepth: Double
    /// 音高检测置信度（0.0 到 1.0）。
    public let pitchConfidence: Double
    /// 是否检出有效周期性音高。
    public let isPitchedVoiced: Bool

    /// 初始化 YIN 基频估计报告。
    public init(
        detectedPitchHz: Double,
        refinedPeriodSamples: Double,
        cmndfValleyDepth: Double,
        pitchConfidence: Double,
        isPitchedVoiced: Bool
    ) {
        self.detectedPitchHz = detectedPitchHz
        self.refinedPeriodSamples = refinedPeriodSamples
        self.cmndfValleyDepth = cmndfValleyDepth
        self.pitchConfidence = pitchConfidence
        self.isPitchedVoiced = isPitchedVoiced
    }
}

/// 【职责说明】封装 Terhardt 虚拟基音（缺失基频 / Missing Fundamental）谐波筛网求解结果。
/// 【设计模式】心理声学推导对象（Psychoacoustic Inference DTO）。
/// 【设计原则】认知透明度原则：同步给出最可能的虚拟基音、匹配度权重以及次优八度/五度歧义候选。
public struct VirtualPitchHarmonicSieveReport: Sendable, Codable, Equatable {
    /// 推断出的主导虚拟基音频率（赫兹）。
    public let perceivedVirtualPitchHz: Double
    /// 谐波筛网加权匹配得分（0.0 到 1.0）。
    public let harmonicTemplateConfidence: Double
    /// 物理频谱中是否实际缺失该基频分量（缺失基频现象判定）。
    public let isMissingFundamentalIllusion: Bool
    /// 次优备选虚拟基音频率（赫兹，常见于八度或纯五度歧义）。
    public let secondaryCandidatePitchHz: Double
    /// 每个输入分音对应的最佳整数谐波阶次映射。
    public let assignedHarmonicOrders: [Int]

    /// 初始化虚拟基音谐波筛网报告。
    public init(
        perceivedVirtualPitchHz: Double,
        harmonicTemplateConfidence: Double,
        isMissingFundamentalIllusion: Bool,
        secondaryCandidatePitchHz: Double,
        assignedHarmonicOrders: [Int]
    ) {
        self.perceivedVirtualPitchHz = perceivedVirtualPitchHz
        self.harmonicTemplateConfidence = harmonicTemplateConfidence
        self.isMissingFundamentalIllusion = isMissingFundamentalIllusion
        self.secondaryCandidatePitchHz = secondaryCandidatePitchHz
        self.assignedHarmonicOrders = assignedHarmonicOrders
    }
}

/// 【职责说明】封装谢泼德-里塞（Shepard-Risset）无限上升/下降环形音高错觉的八度分音高斯包络帧。
/// 【设计模式】音高错觉状态快照（Illusion Frame DTO）。
/// 【设计原则】环形不变性原则：保证相位每前进 12 半音，各八度高斯钟形权重总和与频谱质心严格周期复现。
public struct ShepardRissetIllusionFrame: Sendable, Codable, Equatable {
    /// 当前音级环形相位（0.0 到 12.0 半音）。
    public let chromaPhaseSemitones: Double
    /// 各八度正弦分音的频率列表（赫兹）。
    public let octaveComponentFrequenciesHz: [Double]
    /// 对应的高斯钟形包络振幅权重（0.0 到 1.0）。
    public let gaussianEnvelopeAmplitudes: [Double]
    /// 帧总声学均方根能量（用于验证恒定响度平滑过渡）。
    public let frameRmsEnergy: Double
    /// 当前瞬时能量加权频谱质心（赫兹）。
    public let instantaneousCentroidHz: Double

    /// 初始化谢泼德-里塞错觉帧。
    public init(
        chromaPhaseSemitones: Double,
        octaveComponentFrequenciesHz: [Double],
        gaussianEnvelopeAmplitudes: [Double],
        frameRmsEnergy: Double,
        instantaneousCentroidHz: Double
    ) {
        self.chromaPhaseSemitones = chromaPhaseSemitones
        self.octaveComponentFrequenciesHz = octaveComponentFrequenciesHz
        self.gaussianEnvelopeAmplitudes = gaussianEnvelopeAmplitudes
        self.frameRmsEnergy = frameRmsEnergy
        self.instantaneousCentroidHz = instantaneousCentroidHz
    }
}

/// 【职责说明】音高感知心理声学引擎，集成 YIN 亚采样基频追踪、Terhardt 缺失基频虚拟音高、Shepard-Risset 环形错觉与人耳频率辨别阈（JND/DLF）。
/// 【设计模式】无状态领域心理声学引擎（Stateless Psychoacoustic Engine）。
/// 【设计原则】听觉认知保真原则：精确建模人耳听觉皮层对谐波筛网、锁相辨别阈与高斯八度谱的感知规律。
public enum PitchPerceptionAutocorrelationYinAndVirtualPitchEngine: Sendable {
    /// 执行 De Cheveigné & Kawahara（2002）YIN 算法检测单音基频与置信度。
    public static func estimatePitchWithYin(
        samples: [Double],
        sampleRateHz: Double = 48_000.0,
        minFrequencyHz: Double = 55.0,
        maxFrequencyHz: Double = 2_000.0,
        aperiodicityThreshold: Double = 0.15
    ) -> YinPitchEstimationReport {
        let fs = max(8_000.0, sampleRateHz)
        let maxLag = min(samples.count / 2 - 1, Int(ceil(fs / max(20.0, minFrequencyHz))))
        let minLag = max(2, Int(floor(fs / max(minFrequencyHz + 10.0, maxFrequencyHz))))

        guard maxLag > minLag + 2, samples.count >= maxLag * 2 else {
            return YinPitchEstimationReport(
                detectedPitchHz: 0.0,
                refinedPeriodSamples: 0.0,
                cmndfValleyDepth: 1.0,
                pitchConfidence: 0.0,
                isPitchedVoiced: false
            )
        }

        // 1. 计算平方差分函数 d(tau)
        let integrationLen = samples.count / 2
        var diff = [Double](repeating: 0.0, count: maxLag + 1)
        for tau in 1...maxLag {
            var sum = 0.0
            for j in 0..<integrationLen {
                let delta = samples[j] - samples[j + tau]
                sum += delta * delta
            }
            diff[tau] = sum
        }

        // 2. 计算累积均值归一化差分函数 d'(tau)
        var cmndf = [Double](repeating: 1.0, count: maxLag + 1)
        var runningSum = 0.0
        for tau in 1...maxLag {
            runningSum += diff[tau]
            cmndf[tau] = runningSum > 1e-12 ? (diff[tau] * Double(tau) / runningSum) : 1.0
        }

        // 3. 寻找第一个低于阈值的局部极小值，若无则取全局最小谷值
        var bestTau = minLag
        var foundBelowThreshold = false
        for tau in minLag..<maxLag {
            if cmndf[tau] < aperiodicityThreshold {
                var cursor = tau
                while cursor + 1 <= maxLag && cmndf[cursor + 1] < cmndf[cursor] {
                    cursor += 1
                }
                bestTau = cursor
                foundBelowThreshold = true
                break
            }
        }

        if !foundBelowThreshold {
            var minVal = Double.greatestFiniteMagnitude
            for tau in minLag...maxLag where cmndf[tau] < minVal {
                minVal = cmndf[tau]
                bestTau = tau
            }
        }

        // 4. 三点抛物线插值细化滞后周期
        var refinedTau = Double(bestTau)
        if bestTau > 1 && bestTau < maxLag {
            let s0 = cmndf[bestTau - 1]
            let s1 = cmndf[bestTau]
            let s2 = cmndf[bestTau + 1]
            let denom = 2.0 * (s0 - 2.0 * s1 + s2)
            if abs(denom) > 1e-12 {
                let shift = (s0 - s2) / denom
                refinedTau += max(-0.5, min(0.5, shift))
            }
        }

        let valley = cmndf[bestTau]
        let confidence = max(0.0, min(1.0, 1.0 - valley))
        let pitched = valley <= max(0.32, aperiodicityThreshold * 1.8)
        let pitchHz = (pitched && refinedTau > 1.0) ? (fs / refinedTau) : 0.0

        return YinPitchEstimationReport(
            detectedPitchHz: pitchHz,
            refinedPeriodSamples: refinedTau,
            cmndfValleyDepth: valley,
            pitchConfidence: confidence,
            isPitchedVoiced: pitched
        )
    }

    /// 通过谐波筛网最大似然匹配求解一组物理分音的 Terhardt 虚拟基音（缺失基频效应）。
    public static func inferVirtualPitchFromPartials(
        partialFrequenciesHz: [Double],
        searchMinF0Hz: Double = 55.0,
        searchMaxF0Hz: Double = 600.0
    ) -> VirtualPitchHarmonicSieveReport {
        let validPartials = partialFrequenciesHz.filter { $0 > 20.0 }.sorted()
        guard !validPartials.isEmpty else {
            return VirtualPitchHarmonicSieveReport(
                perceivedVirtualPitchHz: 0.0,
                harmonicTemplateConfidence: 0.0,
                isMissingFundamentalIllusion: false,
                secondaryCandidatePitchHz: 0.0,
                assignedHarmonicOrders: []
            )
        }

        let lowF0 = max(30.0, searchMinF0Hz)
        let highF0 = max(lowF0 + 20.0, searchMaxF0Hz)

        // 对数等距网格扫描候选基频（约 8 音分步进）
        let steps = 360
        let ratio = pow(highF0 / lowF0, 1.0 / Double(steps))

        var bestF0 = validPartials[0]
        var bestScore = -1.0
        var secondF0 = bestF0
        var secondScore = -1.0

        for s in 0...steps {
            let candidate = lowF0 * pow(ratio, Double(s))
            var score = 0.0
            for f in validPartials {
                let nearestHarmonic = max(1.0, round(f / candidate))
                if nearestHarmonic > 12.0 { continue }
                let expected = candidate * nearestHarmonic
                let relErr = abs(f - expected) / expected
                // 3% 谐波筛窗（高阶泛音赋予逐渐衰减的感知权重，3–5 阶主导区权重最高）
                let dominanceWeight = (nearestHarmonic >= 2.0 && nearestHarmonic <= 6.0) ? 1.25 : (1.0 / sqrt(nearestHarmonic))
                score += dominanceWeight * exp(-pow(relErr / 0.025, 2.0))
            }
            let normalized = score / Double(validPartials.count)
            if normalized > bestScore {
                if abs(candidate - bestF0) > bestF0 * 0.12 {
                    secondF0 = bestF0
                    secondScore = bestScore
                }
                bestScore = normalized
                bestF0 = candidate
            } else if normalized > secondScore && abs(candidate - bestF0) > bestF0 * 0.12 {
                secondScore = normalized
                secondF0 = candidate
            }
        }

        let orders = validPartials.map { max(1, Int(round($0 / max(1.0, bestF0)))) }
        let hasPhysicalFundamental = validPartials.contains { abs($0 - bestF0) / max(1.0, bestF0) < 0.04 }

        return VirtualPitchHarmonicSieveReport(
            perceivedVirtualPitchHz: bestF0,
            harmonicTemplateConfidence: min(1.0, max(0.0, bestScore / 1.25)),
            isMissingFundamentalIllusion: !hasPhysicalFundamental && bestScore > 0.55,
            secondaryCandidatePitchHz: secondF0,
            assignedHarmonicOrders: orders
        )
    }

    /// 合成谢泼德-里塞（Shepard-Risset）环形无限升降音高错觉在指定半音相位处的 8 个八度高斯包络分音。
    public static func synthesizeShepardRissetFrame(
        chromaPhaseSemitones: Double,
        centerBellFrequencyHz: Double = 523.2511,
        gaussianSigmaOctaves: Double = 1.65,
        octaveLayerCount: Int = 8
    ) -> ShepardRissetIllusionFrame {
        let wrappedChroma = ((chromaPhaseSemitones.truncatingRemainder(dividingBy: 12.0)) + 12.0).truncatingRemainder(dividingBy: 12.0)
        let layers = max(4, min(10, octaveLayerCount))
        let sigma = max(0.6, min(3.5, gaussianSigmaOctaves))
        let centerF = max(130.0, min(2_000.0, centerBellFrequencyHz))

        // 基准最低八度设为 C1 (32.7032 Hz)
        let baseC1Hz = 32.70319566
        var freqs: [Double] = []
        var amps: [Double] = []
        freqs.reserveCapacity(layers)
        amps.reserveCapacity(layers)

        var energySqSum = 0.0
        var weightedFreq = 0.0
        var ampSum = 0.0

        for oct in 0..<layers {
            let semitonesFromC1 = Double(oct * 12) + wrappedChroma
            let freq = baseC1Hz * pow(2.0, semitonesFromC1 / 12.0)
            let octaveDist = log2(freq / centerF)
            let amp = exp(-0.5 * pow(octaveDist / sigma, 2.0))

            freqs.append(freq)
            amps.append(amp)
            energySqSum += amp * amp
            weightedFreq += freq * amp
            ampSum += amp
        }

        let rms = sqrt(energySqSum)
        let centroid = ampSum > 1e-12 ? (weightedFreq / ampSum) : centerF

        return ShepardRissetIllusionFrame(
            chromaPhaseSemitones: wrappedChroma,
            octaveComponentFrequenciesHz: freqs,
            gaussianEnvelopeAmplitudes: amps,
            frameRmsEnergy: rms,
            instantaneousCentroidHz: centroid
        )
    }

    /// 估算人耳纯音频率最小可觉差（JND / Difference Limen for Frequency，单位：赫兹与音分，Moore 1973 曲线）。
    public static func pitchDiscriminationLimen(frequencyHz: Double) -> (dlfHz: Double, dlfCents: Double) {
        let f = max(40.0, min(16_000.0, frequencyHz))
        // 500 Hz 以下约为恒定 ~1.0–1.5 Hz，500 Hz 至 4 kHz 约为 0.2%–0.35%，高于 4 kHz 因锁相消失快速恶化
        let dlfHz: Double
        if f <= 500.0 {
            dlfHz = 0.95 + 0.0012 * f
        } else if f <= 4_000.0 {
            dlfHz = 0.0028 * f
        } else {
            let excess = f / 4_000.0
            dlfHz = 11.2 * pow(excess, 2.35)
        }
        let cents = 1200.0 * log2((f + dlfHz) / f)
        return (dlfHz: dlfHz, dlfCents: cents)
    }
}
