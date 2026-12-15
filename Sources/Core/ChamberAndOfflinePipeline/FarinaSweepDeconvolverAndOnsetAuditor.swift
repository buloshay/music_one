import Foundation

/// 【职责说明】：配置 Farina 对数指数扫频声学辨识的频段与窗函数参数。
/// 【设计模式】：不可变测量配置值对象（ESS Measurement Configuration DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），构造期统一钳位采样率与奈奎斯特安全边界。
public struct FarinaSweepConfiguration: Equatable, Codable, Sendable {
    /// 采样率（Hz）
    public let sampleRateHz: Double
    /// 起始低频（Hz）
    public let startFrequencyHz: Double
    /// 终止高频（Hz）
    public let stopFrequencyHz: Double
    /// 扫频总时长（秒）
    public let durationSeconds: Double
    /// 首尾汉宁淡入淡出比例
    public let fadeWindowFraction: Double

    /// 构造指数正弦扫频测量配置
    public init(
        sampleRateHz: Double = 24_000.0,
        startFrequencyHz: Double = 45.0,
        stopFrequencyHz: Double = 9_600.0,
        durationSeconds: Double = 0.40,
        fadeWindowFraction: Double = 0.04
    ) {
        let sr = min(max(sampleRateHz, 8_000.0), 96_000.0)
        let f1 = min(max(startFrequencyHz, 15.0), sr * 0.20)
        let f2 = min(max(stopFrequencyHz, f1 * 2.0), sr * 0.46)
        self.sampleRateHz = sr
        self.startFrequencyHz = f1
        self.stopFrequencyHz = f2
        self.durationSeconds = min(max(durationSeconds, 0.08), 4.0)
        self.fadeWindowFraction = min(max(fadeWindowFraction, 0.01), 0.15)
    }

    /// 对数扫频时间常数 $L = T / \ln(f_2 / f_1)$
    public var logarithmicRateConstantL: Double {
        durationSeconds / Foundation.log(stopFrequencyHz / startFrequencyHz)
    }
}

/// 【职责说明】：承载 Farina 逆滤波反卷积分离出的线性脉冲响应与谐波失真计量指标。
/// 【设计模式】：系统辨识结果值对象（Deconvolved IR & Distortion Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），同步封装因果混响衰减与非因果前驱谐波能量。
public struct FarinaDeconvolvedImpulseReport: Equatable, Codable, Sendable {
    /// 线性主峰样本索引
    public let linearPeakSampleIndex: Int
    /// 归一化因果脉冲响应前 256 点采样
    public let linearImpulseResponseHead256: [Double]
    /// 二次谐波相对线性主峰分贝（dB）
    public let secondHarmonicRelativeDb: Double
    /// 三次谐波相对线性主峰分贝（dB）
    public let thirdHarmonicRelativeDb: Double
    /// 总谐波失真百分比（%）
    public let totalHarmonicDistortionPercent: Double
    /// 早期衰变时间 EDT（秒）
    public let earlyDecayTimeEdtSeconds: Double
    /// 混响时间 T20（秒）
    public let reverberationT20Seconds: Double
    /// 音乐明晰度 C80（dB）
    public let clarityC80Db: Double
    /// 64 点 Schroeder 反向积分衰减曲线（dB）
    public let schroederDecayCurve64Db: [Double]

    /// 构造反卷积脉冲与非线性失真报告
    public init(
        linearPeakSampleIndex: Int,
        linearImpulseResponseHead256: [Double],
        secondHarmonicRelativeDb: Double,
        thirdHarmonicRelativeDb: Double,
        totalHarmonicDistortionPercent: Double,
        earlyDecayTimeEdtSeconds: Double,
        reverberationT20Seconds: Double,
        clarityC80Db: Double,
        schroederDecayCurve64Db: [Double]
    ) {
        self.linearPeakSampleIndex = linearPeakSampleIndex
        self.linearImpulseResponseHead256 = linearImpulseResponseHead256
        self.secondHarmonicRelativeDb = secondHarmonicRelativeDb
        self.thirdHarmonicRelativeDb = thirdHarmonicRelativeDb
        self.totalHarmonicDistortionPercent = totalHarmonicDistortionPercent
        self.earlyDecayTimeEdtSeconds = earlyDecayTimeEdtSeconds
        self.reverberationT20Seconds = reverberationT20Seconds.isFinite ? max(0.0, reverberationT20Seconds) : 0.0
        self.clarityC80Db = clarityC80Db
        self.schroederDecayCurve64Db = schroederDecayCurve64Db
    }
}

/// 【职责说明】：记录复数域频谱通量盲检测器捕获的单个声学发声瞬态点。
/// 【设计模式】：瞬态检测点值对象（Detected Acoustic Onset DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），保存抛物线插值亚帧时间戳与周期相位。
public struct DetectedAcousticOnsetPoint: Equatable, Codable, Sendable, Identifiable {
    /// 瞬态唯一标识
    public var id: Int { onsetIndex }
    /// 瞬态顺序索引
    public let onsetIndex: Int
    /// 精确时间戳（秒）
    public let timestampSeconds: Double
    /// 归一化周期圆周相位 `[0, 1)`
    public let normalizedCyclePhase: Double
    /// 复数域新奇度峰值强度
    public let complexNoveltyStrength: Double

    /// 构造声学瞬态检测点
    public init(
        onsetIndex: Int,
        timestampSeconds: Double,
        normalizedCyclePhase: Double,
        complexNoveltyStrength: Double
    ) {
        self.onsetIndex = onsetIndex
        self.timestampSeconds = timestampSeconds
        self.normalizedCyclePhase = normalizedCyclePhase
        self.complexNoveltyStrength = complexNoveltyStrength
    }
}

/// 【职责说明】：汇总渲染波形瞬态检测点与理论复合律动网格之间的亚毫秒抖动及 Rayleigh 锁相统计。
/// 【设计模式】：音频时序相干审计报告（Audio Timing & Phase Coherence Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），闭环检验几何排程到音频波形的端到端定时精度。
public struct PolyrhythmAudioTimingAuditReport: Equatable, Codable, Sendable {
    /// 理论去重联合节拍网格数
    public let expectedGridOnsetCount: Int
    /// 实测捕获瞬态总数
    public let detectedOnsetCount: Int
    /// 平均绝对定时误差（ms）
    public let meanAbsoluteTimingErrorMs: Double
    /// 最大单次定时抖动（ms）
    public let maxTimingJitterMs: Double
    /// 圆周相位凝聚度矢量模长 $R \in [0, 1]$
    public let circularPhaseVectorStrengthR: Double
    /// Rayleigh 锁相显著性统计量 $Z = K R^2$
    public let rayleighPhaseLockStatisticZ: Double
    /// 捕获瞬态点数组
    public let detectedOnsets: [DetectedAcousticOnsetPoint]
    /// 归一化复数新奇度包络曲线
    public let noveltyEnvelopeCurve: [Double]

    /// 构造复合律动音频时序审计报告
    public init(
        expectedGridOnsetCount: Int,
        detectedOnsetCount: Int,
        meanAbsoluteTimingErrorMs: Double,
        maxTimingJitterMs: Double,
        circularPhaseVectorStrengthR: Double,
        rayleighPhaseLockStatisticZ: Double,
        detectedOnsets: [DetectedAcousticOnsetPoint],
        noveltyEnvelopeCurve: [Double]
    ) {
        self.expectedGridOnsetCount = expectedGridOnsetCount
        self.detectedOnsetCount = detectedOnsetCount
        self.meanAbsoluteTimingErrorMs = meanAbsoluteTimingErrorMs
        self.maxTimingJitterMs = maxTimingJitterMs
        self.circularPhaseVectorStrengthR = circularPhaseVectorStrengthR
        self.rayleighPhaseLockStatisticZ = rayleighPhaseLockStatisticZ
        self.detectedOnsets = detectedOnsets
        self.noveltyEnvelopeCurve = noveltyEnvelopeCurve
    }
}

/// 【职责说明】：实现 Farina 指数正弦扫频反卷积谐波分离与 Bello 复数域瞬态锁相审计引擎。
/// 【设计模式】：无状态声学系统辨识与时序计量服务（ESS Deconvolver & Onset Auditor）。
/// 【设计原则】：遵循单一职责原则（SRP），内置纯 Swift 原地基 2 FFT 核且完全并发安全。
public struct FarinaSweepDeconvolverAndOnsetAuditor: Sendable {

    /// 构造无状态扫频反卷积与瞬态审计器
    public init() {}

    /// 生成相位连续指数正弦扫频激励及 -6 dB/oct 幅度白化匹配逆滤波器
    public static func generateExponentialSweepAndInverseFilter(
        config: FarinaSweepConfiguration
    ) -> (excitationSweep: [Double], matchedInverseFilter: [Double]) {
        let nSamples = max(128, Int((config.durationSeconds * config.sampleRateHz).rounded()))
        let w1 = 2.0 * Double.pi * config.startFrequencyHz
        let rateL = config.logarithmicRateConstantL
        let fadeLen = max(8, Int(Double(nSamples) * config.fadeWindowFraction))

        var sweep = Array(repeating: 0.0, count: nSamples)
        for n in 0..<nSamples {
            let t = Double(n) / config.sampleRateHz
            let phase = w1 * rateL * (Foundation.exp(t / rateL) - 1.0)
            var win = 1.0
            if n < fadeLen {
                win = 0.5 * (1.0 - Foundation.cos(Double.pi * Double(n) / Double(fadeLen)))
            } else if n >= nSamples - fadeLen {
                let rem = (nSamples - 1) - n
                win = 0.5 * (1.0 - Foundation.cos(Double.pi * Double(rem) / Double(fadeLen)))
            }
            sweep[n] = Foundation.sin(phase) * win
        }

        let totalDur = Double(nSamples - 1) / config.sampleRateHz
        var invFilter = Array(repeating: 0.0, count: nSamples)
        let normScale = (w1 / config.sampleRateHz) * 2.0
        for n in 0..<nSamples {
            let srcIdx = (nSamples - 1) - n
            let origTime = Double(srcIdx) / config.sampleRateHz
            let whiteningDecay = Foundation.exp(-origTime / rateL)
            let centeredWeight = whiteningDecay * Foundation.exp(0.5 * totalDur / rateL)
            invFilter[n] = sweep[srcIdx] * centeredWeight * normScale
        }
        return (sweep, invFilter)
    }

    /// 执行频域快速线性反卷积，分离因果脉冲响应 $H_1$、超前谐波失真 $H_2/H_3$ 与 Schroeder 衰减指标
    public static func deconvolveSweepResponse(
        recordedResponse: [Double],
        matchedInverseFilter: [Double],
        config: FarinaSweepConfiguration
    ) -> FarinaDeconvolvedImpulseReport {
        guard !recordedResponse.isEmpty && !matchedInverseFilter.isEmpty else {
            return FarinaDeconvolvedImpulseReport(
                linearPeakSampleIndex: 0,
                linearImpulseResponseHead256: Array(repeating: 0.0, count: 256),
                secondHarmonicRelativeDb: -120.0,
                thirdHarmonicRelativeDb: -120.0,
                totalHarmonicDistortionPercent: 0.0,
                earlyDecayTimeEdtSeconds: 0.0,
                reverberationT20Seconds: 0.0,
                clarityC80Db: 0.0,
                schroederDecayCurve64Db: Array(repeating: -60.0, count: 64)
            )
        }

        let convLen = recordedResponse.count + matchedInverseFilter.count - 1
        var fftSize = 1
        while fftSize < convLen { fftSize <<= 1 }

        var yRe = Array(repeating: 0.0, count: fftSize)
        var yIm = Array(repeating: 0.0, count: fftSize)
        for i in 0..<recordedResponse.count { yRe[i] = recordedResponse[i] }

        var fRe = Array(repeating: 0.0, count: fftSize)
        var fIm = Array(repeating: 0.0, count: fftSize)
        for i in 0..<matchedInverseFilter.count { fRe[i] = matchedInverseFilter[i] }

        radix2FFT(real: &yRe, imag: &yIm, inverse: false)
        radix2FFT(real: &fRe, imag: &fIm, inverse: false)

        var cRe = Array(repeating: 0.0, count: fftSize)
        var cIm = Array(repeating: 0.0, count: fftSize)
        for k in 0..<fftSize {
            cRe[k] = yRe[k] * fRe[k] - yIm[k] * fIm[k]
            cIm[k] = yRe[k] * fIm[k] + yIm[k] * fRe[k]
        }
        radix2FFT(real: &cRe, imag: &cIm, inverse: true)

        let nominalAnchor = matchedInverseFilter.count - 1
        let searchLo = max(0, nominalAnchor - Int(config.sampleRateHz * 0.04))
        let searchHi = min(convLen - 1, nominalAnchor + Int(config.sampleRateHz * 0.08))
        var h1PeakIdx = nominalAnchor
        var h1MaxAbs = 1.0e-12
        for idx in searchLo...max(searchLo, searchHi) {
            let a = abs(cRe[idx])
            if a > h1MaxAbs {
                h1MaxAbs = a
                h1PeakIdx = idx
            }
        }

        let irMaxLen = min(convLen - h1PeakIdx, Int(config.sampleRateHz * 1.5))
        var linearIR = Array(repeating: 0.0, count: max(1, irMaxLen))
        var eH1 = 0.0
        for i in 0..<linearIR.count {
            let v = cRe[h1PeakIdx + i] / h1MaxAbs
            linearIR[i] = v
            eH1 += cRe[h1PeakIdx + i] * cRe[h1PeakIdx + i]
        }

        var head256 = Array(repeating: 0.0, count: 256)
        for i in 0..<min(256, linearIR.count) {
            head256[i] = linearIR[i]
        }

        let rateL = config.logarithmicRateConstantL
        let lag2Samples = Int((rateL * Foundation.log(2.0) * config.sampleRateHz).rounded())
        let lag3Samples = Int((rateL * Foundation.log(3.0) * config.sampleRateHz).rounded())
        let harmWinHalf = max(12, Int(config.sampleRateHz * 0.006))

        func integratePrecursorWindow(centerIndex: Int) -> Double {
            let lo = max(0, centerIndex - harmWinHalf)
            let hi = min(h1PeakIdx - harmWinHalf, centerIndex + harmWinHalf)
            guard hi > lo else { return 0.0 }
            var energy = 0.0
            for idx in lo...hi {
                energy += cRe[idx] * cRe[idx]
            }
            return energy
        }

        let eH2 = integratePrecursorWindow(centerIndex: h1PeakIdx - lag2Samples)
        let eH3 = integratePrecursorWindow(centerIndex: h1PeakIdx - lag3Samples)
        let safeEH1 = max(1.0e-18, eH1)

        let h2Db = eH2 > 1.0e-18 ? 10.0 * Foundation.log10(eH2 / safeEH1) : -120.0
        let h3Db = eH3 > 1.0e-18 ? 10.0 * Foundation.log10(eH3 / safeEH1) : -120.0
        let thdPct = 100.0 * Foundation.sqrt((eH2 + eH3) / safeEH1)

        var cumEnergy = Array(repeating: 0.0, count: linearIR.count)
        var running = 0.0
        for i in stride(from: linearIR.count - 1, through: 0, by: -1) {
            running += linearIR[i] * linearIR[i]
            cumEnergy[i] = running
        }
        let totalIRPower = max(1.0e-15, cumEnergy[0])
        let decayDb: [Double] = cumEnergy.map { e in
            e > 1.0e-15 ? 10.0 * Foundation.log10(e / totalIRPower) : -90.0
        }

        let idx80ms = min(linearIR.count - 1, Int((0.080 * config.sampleRateHz).rounded()))
        let lateEnergy = idx80ms + 1 < cumEnergy.count ? cumEnergy[idx80ms + 1] : 1.0e-12
        let earlyEnergy = max(1.0e-12, totalIRPower - lateEnergy)
        let c80 = 10.0 * Foundation.log10(earlyEnergy / max(1.0e-12, lateEnergy))

        let edtSec = extrapolateRt60FromRange(
            decayDb: decayDb,
            sampleRateHz: config.sampleRateHz,
            topDb: -0.1,
            bottomDb: -10.0
        )
        let t20Sec = extrapolateRt60FromRange(
            decayDb: decayDb,
            sampleRateHz: config.sampleRateHz,
            topDb: -5.0,
            bottomDb: -25.0
        )

        let curve64: [Double] = (0..<64).map { b in
            let pos = min(decayDb.count - 1, (b * max(1, decayDb.count - 1)) / 63)
            return decayDb[pos]
        }

        return FarinaDeconvolvedImpulseReport(
            linearPeakSampleIndex: h1PeakIdx,
            linearImpulseResponseHead256: head256,
            secondHarmonicRelativeDb: h2Db,
            thirdHarmonicRelativeDb: h3Db,
            totalHarmonicDistortionPercent: thdPct,
            earlyDecayTimeEdtSeconds: edtSec,
            reverberationT20Seconds: t20Sec,
            clarityC80Db: c80,
            schroederDecayCurve64Db: curve64
        )
    }

    /// 基于 256 窗 / 64 跳步 STFT 复数域相位偏差拾取音频瞬态并计算复合律动圆周锁相度
    public static func auditPolyrhythmOnsetCoherence(
        interleavedStereoSamples: [Float],
        sampleRateHz: Double,
        cycleFrameCount: Int,
        expectedStrikeEvents: [OfflinePolyrhythmStrikeEvent]
    ) -> PolyrhythmAudioTimingAuditReport {
        let frameTotal = interleavedStereoSamples.count / 2
        guard frameTotal >= 256 && sampleRateHz > 0.0 else {
            return PolyrhythmAudioTimingAuditReport(
                expectedGridOnsetCount: expectedStrikeEvents.count,
                detectedOnsetCount: 0,
                meanAbsoluteTimingErrorMs: 0.0,
                maxTimingJitterMs: 0.0,
                circularPhaseVectorStrengthR: 0.0,
                rayleighPhaseLockStatisticZ: 0.0,
                detectedOnsets: [],
                noveltyEnvelopeCurve: []
            )
        }

        var mono = Array(repeating: 0.0, count: frameTotal)
        for i in 0..<frameTotal {
            mono[i] = 0.5 * (Double(interleavedStereoSamples[i * 2]) + Double(interleavedStereoSamples[i * 2 + 1]))
        }

        let winSize = 256
        let hopSize = 64
        let halfBins = winSize / 2
        let hann: [Double] = (0..<winSize).map { n in
            0.5 * (1.0 - Foundation.cos((2.0 * Double.pi * Double(n)) / Double(winSize)))
        }

        let numHops = max(1, (frameTotal - winSize) / hopSize + 1)
        var prevMag = Array(repeating: 0.0, count: halfBins)
        var prevPhase = Array(repeating: 0.0, count: halfBins)
        var prevPrevPhase = Array(repeating: 0.0, count: halfBins)
        var novelty = Array(repeating: 0.0, count: numHops)

        for h in 0..<numHops {
            let start = h * hopSize
            var re = Array(repeating: 0.0, count: winSize)
            var im = Array(repeating: 0.0, count: winSize)
            for n in 0..<winSize {
                let idx = (start + n) % frameTotal
                re[n] = mono[idx] * hann[n]
            }
            radix2FFT(real: &re, imag: &im, inverse: false)

            var cdSum = 0.0
            for k in 1..<halfBins {
                let mag = Foundation.hypot(re[k], im[k])
                let ph = Foundation.atan2(im[k], re[k])
                let targetPh = 2.0 * prevPhase[k] - prevPrevPhase[k]
                let predRe = prevMag[k] * Foundation.cos(targetPh)
                let predIm = prevMag[k] * Foundation.sin(targetPh)

                if mag > prevMag[k] * 1.04 {
                    let dRe = re[k] - predRe
                    let dIm = im[k] - predIm
                    cdSum += Foundation.hypot(dRe, dIm)
                }

                prevPrevPhase[k] = prevPhase[k]
                prevPhase[k] = ph
                prevMag[k] = mag
            }
            novelty[h] = cdSum
        }

        let maxNov = novelty.max() ?? 0.0
        guard maxNov > 1.0e-5 else {
            return PolyrhythmAudioTimingAuditReport(
                expectedGridOnsetCount: expectedStrikeEvents.count,
                detectedOnsetCount: 0,
                meanAbsoluteTimingErrorMs: 0.0,
                maxTimingJitterMs: 0.0,
                circularPhaseVectorStrengthR: 0.0,
                rayleighPhaseLockStatisticZ: 0.0,
                detectedOnsets: [],
                noveltyEnvelopeCurve: novelty
            )
        }

        let normNovelty = novelty.map { $0 / maxNov }
        let minRefractoryHops = max(2, Int((0.035 * sampleRateHz) / Double(hopSize)))
        var detected: [DetectedAcousticOnsetPoint] = []
        var lastPeakHop = -minRefractoryHops * 2
        let cycSec = Double(max(1, cycleFrameCount)) / sampleRateHz

        for h in 0..<numHops {
            let prevVal = h > 0 ? normNovelty[h - 1] : normNovelty[numHops - 1]
            let currVal = normNovelty[h]
            let nextVal = h + 1 < numHops ? normNovelty[h + 1] : normNovelty[0]

            var localMean = 0.0
            var cnt = 0
            for w in -4...4 {
                let idx = (h + w + numHops) % numHops
                localMean += normNovelty[idx]
                cnt += 1
            }
            localMean /= Double(max(1, cnt))
            let adaptiveThresh = max(0.08, localMean * 1.28)

            if currVal >= prevVal && currVal > nextVal && currVal >= adaptiveThresh && (h - lastPeakHop) >= minRefractoryHops {
                let denom = prevVal - 2.0 * currVal + nextVal
                let deltaHop = abs(denom) > 1.0e-8
                    ? min(max(0.5 * (prevVal - nextVal) / denom, -0.5), 0.5)
                    : 0.0
                let exactFrame = max(0.0, (Double(h) + deltaHop) * Double(hopSize))
                let tsSec = exactFrame / sampleRateHz
                let phase = (tsSec / cycSec).truncatingRemainder(dividingBy: 1.0)

                detected.append(
                    DetectedAcousticOnsetPoint(
                        onsetIndex: detected.count,
                        timestampSeconds: tsSec,
                        normalizedCyclePhase: phase < 0.0 ? phase + 1.0 : phase,
                        complexNoveltyStrength: currVal
                    )
                )
                lastPeakHop = h
            }
        }

        var uniqueExpectedFrames: [Int] = []
        for ev in expectedStrikeEvents {
            if uniqueExpectedFrames.last != ev.sampleFrameOffset {
                uniqueExpectedFrames.append(ev.sampleFrameOffset)
            }
        }

        guard !uniqueExpectedFrames.isEmpty && !detected.isEmpty else {
            return PolyrhythmAudioTimingAuditReport(
                expectedGridOnsetCount: uniqueExpectedFrames.count,
                detectedOnsetCount: detected.count,
                meanAbsoluteTimingErrorMs: 0.0,
                maxTimingJitterMs: 0.0,
                circularPhaseVectorStrengthR: 0.0,
                rayleighPhaseLockStatisticZ: 0.0,
                detectedOnsets: detected,
                noveltyEnvelopeCurve: normNovelty
            )
        }

        var sumAbsErrMs = 0.0
        var maxErrMs = 0.0
        var cosSum = 0.0
        var sinSum = 0.0

        for onset in detected {
            var bestPhaseDiff = 1.0
            for expFrame in uniqueExpectedFrames {
                let expPhase = Double(expFrame) / Double(max(1, cycleFrameCount))
                var diff = onset.normalizedCyclePhase - expPhase
                while diff > 0.5 { diff -= 1.0 }
                while diff < -0.5 { diff += 1.0 }
                if abs(diff) < abs(bestPhaseDiff) {
                    bestPhaseDiff = diff
                }
            }
            let errMs = abs(bestPhaseDiff) * cycSec * 1000.0
            sumAbsErrMs += errMs
            if errMs > maxErrMs { maxErrMs = errMs }

            let gridSubdivisionScale = Double(max(1, uniqueExpectedFrames.count))
            let theta = 2.0 * Double.pi * bestPhaseDiff * min(gridSubdivisionScale, 8.0)
            cosSum += Foundation.cos(theta)
            sinSum += Foundation.sin(theta)
        }

        let kDouble = Double(detected.count)
        let meanErrMs = sumAbsErrMs / kDouble
        let vecR = min(1.0, Foundation.hypot(cosSum, sinSum) / kDouble)
        let rayleighZ = kDouble * vecR * vecR

        return PolyrhythmAudioTimingAuditReport(
            expectedGridOnsetCount: uniqueExpectedFrames.count,
            detectedOnsetCount: detected.count,
            meanAbsoluteTimingErrorMs: meanErrMs,
            maxTimingJitterMs: maxErrMs,
            circularPhaseVectorStrengthR: vecR,
            rayleighPhaseLockStatisticZ: rayleighZ,
            detectedOnsets: detected,
            noveltyEnvelopeCurve: normNovelty
        )
    }

    private static func extrapolateRt60FromRange(
        decayDb: [Double],
        sampleRateHz: Double,
        topDb: Double,
        bottomDb: Double
    ) -> Double {
        var iStart = 0
        var iEnd = decayDb.count - 1
        var foundStart = false
        for (idx, db) in decayDb.enumerated() {
            if !foundStart && db <= topDb {
                iStart = idx
                foundStart = true
            }
            if foundStart && db <= bottomDb {
                iEnd = idx
                break
            }
        }
        guard foundStart && iEnd > iStart + 2 else { return 0.0 }

        var sumT = 0.0
        var sumY = 0.0
        var sumTT = 0.0
        var sumTY = 0.0
        let count = Double(iEnd - iStart + 1)
        for idx in iStart...iEnd {
            let t = Double(idx) / sampleRateHz
            let y = decayDb[idx]
            sumT += t
            sumY += y
            sumTT += t * t
            sumTY += t * y
        }
        let denom = count * sumTT - sumT * sumT
        guard abs(denom) > 1.0e-12 else { return 0.0 }
        let slopeDbPerSec = (count * sumTY - sumT * sumY) / denom
        guard slopeDbPerSec < -0.05 else { return 0.0 }
        return -60.0 / slopeDbPerSec
    }

    private static func radix2FFT(real: inout [Double], imag: inout [Double], inverse: Bool) {
        let n = real.count
        guard n > 1 && (n & (n - 1)) == 0 else { return }

        var j = 0
        for i in 1..<n {
            var bit = n >> 1
            while (j & bit) != 0 {
                j ^= bit
                bit >>= 1
            }
            j ^= bit
            if i < j {
                real.swapAt(i, j)
                imag.swapAt(i, j)
            }
        }

        var length = 2
        let sign = inverse ? 1.0 : -1.0
        while length <= n {
            let half = length >> 1
            let theta = (sign * 2.0 * Double.pi) / Double(length)
            let wStepRe = Foundation.cos(theta)
            let wStepIm = Foundation.sin(theta)

            var start = 0
            while start < n {
                var wRe = 1.0
                var wIm = 0.0
                for k in 0..<half {
                    let uIdx = start + k
                    let vIdx = uIdx + half
                    let tRe = wRe * real[vIdx] - wIm * imag[vIdx]
                    let tIm = wRe * imag[vIdx] + wIm * real[vIdx]
                    real[vIdx] = real[uIdx] - tRe
                    imag[vIdx] = imag[uIdx] - tIm
                    real[uIdx] += tRe
                    imag[uIdx] += tIm

                    let nextWRe = wRe * wStepRe - wIm * wStepIm
                    wIm = wRe * wStepIm + wIm * wStepRe
                    wRe = nextWRe
                }
                start += length
            }
            length <<= 1
        }

        if inverse {
            let invN = 1.0 / Double(n)
            for i in 0..<n {
                real[i] *= invN
                imag[i] *= invN
            }
        }
    }
}
