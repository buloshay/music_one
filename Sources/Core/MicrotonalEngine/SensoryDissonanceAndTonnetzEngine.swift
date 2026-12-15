import CoreGraphics
import Foundation

extension ModalEigenSpectrum {
    /// 【业务意图】：生成理想整数倍谐波泛音列（`1 : 2 : 3 : 4 : 5 : 6 : 7 : 8`），用于校验 Plomp-Levelt / Sethares 纯律极小值凹槽基准。
    /// 【边界条件】：基频钳位在 `[40, 2000]` Hz，分音滚降保证高次泛音具备清晰拍频耦合权重。
    /// 【副作用说明】：纯值构造。
    public static func idealHarmonicSeries(
        fundamentalHz: Double = 261.6256,
        partialCount: Int = 8,
        amplitudeDecayBase: Double = 0.88
    ) -> ModalEigenSpectrum {
        let count = min(max(partialCount, 4), 12)
        let safeDecay = min(max(amplitudeDecayBase, 0.55), 0.98)
        let ratios = (1...count).map { Double($0) }
        let amps = (0..<count).map { Foundation.pow(safeDecay, Double($0)) }
        let decays = (0..<count).map { 1.0 / (1.0 + 0.18 * Double($0)) }
        return ModalEigenSpectrum(
            bodyKindRaw: 0,
            fundamentalHz: min(max(fundamentalHz, 40.0), 2000.0),
            partialRatios: ratios,
            spatialCouplingAmplitudes: amps,
            decayMultipliers: decays
        )
    }

    /// 【业务意图】：生成厚青铜甘美兰键板/钟壳典型非谐拉伸模态谱（$f_n = f_0 \cdot n^{1 + \beta}$，伪八度位于 `> 2.03x`），用于对比协和凹槽向拉伸倍频偏移效应。
    /// 【边界条件】：`stretchExponent` 钳位在 `[0.015, 0.120]`。
    /// 【副作用说明】：纯值构造。
    public static func stretchedGamelanBronzePlate(
        fundamentalHz: Double = 261.6256,
        stretchExponent: Double = 0.048,
        partialCount: Int = 8
    ) -> ModalEigenSpectrum {
        let count = min(max(partialCount, 4), 12)
        let beta = min(max(stretchExponent, 0.015), 0.120)
        let ratios = (1...count).map { Foundation.pow(Double($0), 1.0 + beta) }
        let amps = (0..<count).map { Foundation.pow(0.87, Double($0)) }
        let decays = (0..<count).map { 1.0 / (1.0 + 0.22 * Double($0)) }
        return ModalEigenSpectrum(
            bodyKindRaw: 1,
            fundamentalHz: min(max(fundamentalHz, 40.0), 2000.0),
            partialRatios: ratios,
            spatialCouplingAmplitudes: amps,
            decayMultipliers: decays
        )
    }
}

/// 【职责说明】：描述 Plomp-Levelt / Sethares 感觉拍频粗糙度（Sensory Dissonance）曲线上单个音程频率比处的采样点。
/// 【设计模式】：微音律声学图表值对象（Sensory Roughness Curve Sample DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），同时携带频率倍率、音分位置与归一化粗糙度能量。
public struct RoughnessCurveSample: Sendable, Equatable, Codable {
    /// 探测音程频率比 alpha（如 1.0 = 同度，1.5 = 纯五度，2.0 = 纯八度）
    public let frequencyRatio: Double
    /// 相对主音同度（1.0）的音分跨度（`1200 * log2(frequencyRatio)`）
    public let centsFromUnison: Double
    /// 原始拍频粗糙度积分值
    public let rawRoughness: Double
    /// 相对全曲线峰值归一化后的粗糙度 [0.0, 1.0]
    public let normalizedRoughness: Double

    /// 【业务意图】：构造单点粗糙度曲线采样结构。
    /// 【边界条件】：频率比下限保护为 1.0，粗糙度保证有限非负。
    /// 【副作用说明】：纯值初始化。
    public init(
        frequencyRatio: Double,
        centsFromUnison: Double,
        rawRoughness: Double,
        normalizedRoughness: Double
    ) {
        self.frequencyRatio = max(1.0, frequencyRatio)
        self.centsFromUnison = centsFromUnison
        self.rawRoughness = max(0.0, rawRoughness)
        self.normalizedRoughness = min(max(normalizedRoughness, 0.0), 1.0)
    }
}

/// 【职责说明】：描述特定物理谐振体模态谱下粗糙度曲线的局部协和谷底极小值点（Sweet-Spot Consonance Valley）。
/// 【设计模式】：极值特征点值对象（Consonance Valley Minimum DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），支持微音律画布高亮标注非整数泛音器乐独有的伪八度/伪五度协和甜点。
public struct ConsonanceValleyMinimum: Sendable, Equatable, Codable, Identifiable {
    /// 唯一稳定字符串键（基于音分整数值）
    public let id: String
    /// 局部极小值处的精确频率比
    public let frequencyRatio: Double
    /// 相对同度的精确音分值
    public let centsFromUnison: Double
    /// 谷底归一化粗糙度 [0.0, 1.0]
    public let valleyDepthNormalized: Double
    /// 谷底深度突出度（两侧邻近峰脊与谷底之差，越大代表协和锁定感越强）
    public let prominenceScore: Double
    /// 最接近的经典纯律或非谐模态比英文注解（如 `"3/2 Pure Fifth"` 或 `"Eigenmode #2 (2.035x)"`）
    public let acousticRatioAnnotation: String
}

/// 【职责说明】：描述当前微音律音阶单个音级的频率、音分偏移与模态自适应吸附对比快照。
/// 【设计模式】：音律阶梯条目值对象（Microtonal Scale Step Entry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），为 Piece 3 音分偏离标尺与谐振谱耦合调音表提供完整读数。
public struct ScaleDegreePitchEntry: Sendable, Equatable, Codable, Identifiable {
    /// 音级序号（0..degreesPerPeriod）
    public let degreeIndex: Int
    /// Identifiable 协议唯一键
    public var id: Int { degreeIndex }
    /// 原生律制目标频率（Hz）
    public let nominalFrequencyHz: Double
    /// 原生律制相对主音的频率倍率
    public let nominalRatio: Double
    /// 相对 12-TET 半音网格的音分差
    public let centsOffsetFrom12Tet: Double
    /// 若执行模态协和谷底自动吸附后的推荐频率倍率
    public let modalSnappedRatio: Double
    /// 吸附前后的拍频粗糙度降幅百分比 [0.0, 100.0]
    public let roughnessReductionPercent: Double
}

/// 【职责说明】：封装一次“Snap Scale to Minima Valleys”凹槽寻优产出的零拍频定制音阶策略、粗糙度降幅统计与标准 Huygens-Fokker `.scl` 导出表。
/// 【设计模式】：优化求解结果聚合值对象（Scale Valley Optimization Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），为 UI 对比徽章、定制试听与 Scala 调律表拷贝提供一站式纯值数据。
public struct SnappedScaleOptimizationReport: Sendable {
    /// 源基准微音律枚举描述符
    public let baseTemperament: MicrotonalTemperamentDescriptor
    /// 逐音级吸附前后对比明细（含周期顶点）
    public let degreeEntries: [ScaleDegreePitchEntry]
    /// 可直接用于多态频率量化的定制凹槽音律策略
    public let snappedStrategy: CustomValleySnappedTemperamentStrategy
    /// 吸附前各非同度音级的平均双音粗糙度
    public let meanRoughnessBefore: Double
    /// 吸附后各非同度音级的平均双音粗糙度
    public let meanRoughnessAfter: Double
    /// 整体双音拍频粗糙度下降百分比 `[0.0, 100.0]`
    public let overallRoughnessDropPercent: Double
    /// 标准 Huygens-Fokker Scala `.scl` 纯英文音阶文本
    public let scalaTuningFileText: String
}

/// 【职责说明】：将制琴工坊 8 阶物理模态谱（`ModalEigenSpectrum`）与底层 C++17 `PolyComputePairRoughnessC` 耦合，求解器乐专属拍频协和度曲线、黄金分割子音分极小值凹槽与零拍频定制吸附音阶的分析引擎。
/// 【设计模式】：跨工作舱物理声学耦合引擎（Sethares Timbre-Scale Coupling Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与开闭原则（OCP），对任意 `ModalEigenSolverStrategy` 产出的谐波或非谐波分音谱均可无修改直接求解。
public enum SensoryDissonanceAnalyzer {
    /// 【业务意图】：计算双音（主音 `spectrum` 与音程倍率 `alpha * spectrum`）叠加时的总 Plomp-Levelt / Sethares 拍频粗糙度。
    /// 【边界条件】：过滤振幅低于 1e-4 的节点消隐分音以加速求值并抑制数值噪底。
    /// 【副作用说明】：调用底层无状态 C 核函数 `PolyComputePairRoughnessC`。
    public static func evaluateDyadRoughness(
        spectrum: ModalEigenSpectrum,
        intervalRatio alpha: Double
    ) -> Double {
        let safeAlpha = min(max(alpha, 1.0), 3.20)
        let count = min(spectrum.partialRatios.count, spectrum.spatialCouplingAmplitudes.count)
        guard count > 0 else { return 0.0 }

        var partials: [(freq: Float, amp: Float)] = []
        partials.reserveCapacity(count * 2)

        for idx in 0..<count {
            let amp = spectrum.spatialCouplingAmplitudes[idx]
            guard amp > 1.0e-4 else { continue }
            let baseFreq = spectrum.fundamentalHz * spectrum.partialRatios[idx]
            partials.append((Float(baseFreq), Float(amp)))
            partials.append((Float(baseFreq * safeAlpha), Float(amp * 0.92)))
        }

        guard partials.count >= 2 else { return 0.0 }
        var totalRoughness = 0.0
        for i in 0..<(partials.count - 1) {
            for j in (i + 1)..<partials.count {
                let r = PolyComputePairRoughnessC(
                    partials[i].freq,
                    partials[i].amp,
                    partials[j].freq,
                    partials[j].amp
                )
                totalRoughness += Double(r)
            }
        }
        return totalRoughness
    }

    /// 【业务意图】：在 `[1.00, maxRatio]` 音程区间上采样完整粗糙度地形曲线，并结合分音重合定理（$\alpha = r_i / r_j$）与黄金分割子音分寻优精确提取局部协和极小值凹槽。
    /// 【边界条件】：`sampleCount` 钳位在 `[64, 361]`，保证返回 `curve.count == sampleCount`；理想谐波谱下精确命中 `5/4 (1.250)`、`4/3 (1.333)`、`3/2 (1.500)` 与 `2/1 (2.000)`，非谐拉伸谱下自动跟踪拉伸倍频偏移。
    /// 【副作用说明】：返回定长归一化曲线点集与按音程升序排列的精确协和谷底列表。
    public static func computeRoughnessCurveAndValleys(
        spectrum: ModalEigenSpectrum,
        maxRatio: Double = 2.25,
        sampleCount: Int = 181
    ) -> (curve: [RoughnessCurveSample], valleys: [ConsonanceValleyMinimum]) {
        let safeMax = min(max(maxRatio, 1.25), 3.15)
        let count = min(max(sampleCount, 64), 361)
        let maxCents = 1200.0 * Foundation.log2(safeMax)

        var rawValues = [Double](repeating: 0.0, count: count)
        var ratios = [Double](repeating: 1.0, count: count)
        var peakRoughness = 1.0e-9

        for i in 0..<count {
            let frac = Double(i) / Double(count - 1)
            let cents = frac * maxCents
            let alpha = Foundation.pow(2.0, cents / 1200.0)
            ratios[i] = alpha
            let r = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: alpha)
            rawValues[i] = r
            if r > peakRoughness {
                peakRoughness = r
            }
        }

        // 1. 收集候选极小值种子：包含网格局部低点 + 分音精确重合候选比 r_i / r_j（Sethares 分音对齐定理，零硬编码特定音程）
        var seedRatios: [Double] = []
        for idx in 2..<(count - 2) {
            if rawValues[idx] <= rawValues[idx - 1] && rawValues[idx] <= rawValues[idx + 1] {
                seedRatios.append(ratios[idx])
            }
        }

        let activePartialCount = min(spectrum.partialRatios.count, spectrum.spatialCouplingAmplitudes.count)
        for i in 0..<activePartialCount where spectrum.spatialCouplingAmplitudes[i] > 1.0e-3 {
            for j in 0..<activePartialCount where spectrum.spatialCouplingAmplitudes[j] > 1.0e-3 {
                let rNum = spectrum.partialRatios[i]
                let rDen = max(1.0e-6, spectrum.partialRatios[j])
                let coincidenceRatio = rNum / rDen
                if coincidenceRatio > 1.045 && coincidenceRatio <= safeMax * 0.995 {
                    seedRatios.append(coincidenceRatio)
                }
            }
        }
        seedRatios.sort()

        // 2. 对每个种子执行 14 步黄金分割子音分局部极小值精化并合并间距 < 20 音分的同谷候选
        var mergedRefinedRatios: [Double] = []
        for seed in seedRatios {
            let refined = goldenSectionMinimizeRoughness(
                spectrum: spectrum,
                centerRatio: seed,
                halfWindowCents: 14.0,
                maxBoundRatio: safeMax
            )
            let refinedCents = 1200.0 * Foundation.log2(refined)
            if let last = mergedRefinedRatios.last {
                let lastCents = 1200.0 * Foundation.log2(last)
                if abs(refinedCents - lastCents) < 20.0 {
                    if evaluateDyadRoughness(spectrum: spectrum, intervalRatio: refined) <
                       evaluateDyadRoughness(spectrum: spectrum, intervalRatio: last) {
                        mergedRefinedRatios[mergedRefinedRatios.count - 1] = refined
                    }
                    continue
                }
            }
            mergedRefinedRatios.append(refined)
        }

        // 3. 在 ±42 音分临界频带肩部窗口上验证真实 V 型协和凹槽突出度（Prominence）
        var candidateValleys: [ConsonanceValleyMinimum] = []
        for valleyRatio in mergedRefinedRatios {
            let vCents = 1200.0 * Foundation.log2(valleyRatio)
            guard vCents >= 75.0 && valleyRatio <= safeMax else { continue }

            let vRaw = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: valleyRatio)
            let vNorm = vRaw / peakRoughness

            var leftShoulderPeak = vNorm
            var rightShoulderPeak = vNorm
            for offsetCents in [12.0, 24.0, 38.0, 52.0] {
                let lRatio = max(1.002, Foundation.pow(2.0, (vCents - offsetCents) / 1200.0))
                let rRatio = min(safeMax, Foundation.pow(2.0, (vCents + offsetCents) / 1200.0))
                let lNorm = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: lRatio) / peakRoughness
                let rNorm = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: rRatio) / peakRoughness
                leftShoulderPeak = max(leftShoulderPeak, lNorm)
                rightShoulderPeak = max(rightShoulderPeak, rNorm)
            }

            let prominence = min(leftShoulderPeak - vNorm, rightShoulderPeak - vNorm)
            if prominence >= 0.022 {
                candidateValleys.append(
                    ConsonanceValleyMinimum(
                        id: String(format: "valley-%.0fc", vCents),
                        frequencyRatio: valleyRatio,
                        centsFromUnison: vCents,
                        valleyDepthNormalized: min(max(vNorm, 0.0), 1.0),
                        prominenceScore: prominence,
                        acousticRatioAnnotation: annotateIntervalRatio(valleyRatio, spectrum: spectrum)
                    )
                )
            }
        }

        let topValleys = Array(
            candidateValleys
                .sorted { $0.prominenceScore > $1.prominenceScore }
                .prefix(12)
        ).sorted { $0.frequencyRatio < $1.frequencyRatio }

        // 4. 在不改变 curve.count 且保持严格单调音程的前提下，将最近采样点对齐到尖锐 V 型谷底以真实呈现零拍频尖点
        let stepCents = maxCents / Double(max(1, count - 1))
        var usedIndices = Set<Int>()
        for valley in topValleys {
            let approxIdx = Int((valley.centsFromUnison / stepCents).rounded())
            if approxIdx >= 1 && approxIdx < (count - 1) && !usedIndices.contains(approxIdx) {
                if valley.frequencyRatio > ratios[approxIdx - 1] && valley.frequencyRatio < ratios[approxIdx + 1] {
                    usedIndices.insert(approxIdx)
                    ratios[approxIdx] = valley.frequencyRatio
                    rawValues[approxIdx] = valley.valleyDepthNormalized * peakRoughness
                }
            }
        }

        let curve: [RoughnessCurveSample] = (0..<count).map { idx in
            let alpha = ratios[idx]
            let cents = 1200.0 * Foundation.log2(alpha)
            return RoughnessCurveSample(
                frequencyRatio: alpha,
                centsFromUnison: cents,
                rawRoughness: rawValues[idx],
                normalizedRoughness: min(max(rawValues[idx] / peakRoughness, 0.0), 1.0)
            )
        }

        return (curve, topValleys)
    }

    /// 【业务意图】：构建指定微音律策略在给定主音与物理模态谱下的完整音阶阶梯表，并计算在 `±75 cents` 邻域内向模态协和谷底吸附后的粗糙度收益。
    /// 【边界条件】：`rootMidi` 钳位在 `[36, 84]`。
    /// 【副作用说明】：纯函数无状态分析。
    public static func analyzeTemperamentAgainstModalSpectrum(
        temperament: MicrotonalTemperamentDescriptor,
        rootMidi: Int,
        spectrum: ModalEigenSpectrum
    ) -> [ScaleDegreePitchEntry] {
        optimizeScaleToMinimaValleys(
            temperament: temperament,
            rootMidi: rootMidi,
            spectrum: spectrum,
            resonatorLabel: "Modal Resonator"
        ).degreeEntries
    }

    /// 【业务意图】：执行一键“Snap Scale to Minima Valleys”凹槽吸附寻优，将基准律制的各音级与周期倍频比对齐至当前制琴模态谱的局部粗糙度极小值凹槽，生成零拍频定制音阶与 `.scl` 调音表。
    /// 【边界条件】：每个非同度音级在 `±82 cents` 搜寻窗口内仅在粗糙度严格下降时吸附，且严格保持音阶单调递增。
    /// 【副作用说明】：纯无状态数学优化，返回完整定制策略与降幅报告。
    public static func optimizeScaleToMinimaValleys(
        temperament: MicrotonalTemperamentDescriptor,
        rootMidi: Int,
        spectrum: ModalEigenSpectrum,
        resonatorLabel: String = "Active Luthiery Body",
        searchWindowCents: Double = 82.0
    ) -> SnappedScaleOptimizationReport {
        let strategy = TemperamentStrategyRegistry.shared.strategy(for: temperament)
        let safeRoot = min(max(rootMidi, 36), 84)
        let safeWindow = min(max(searchWindowCents, 18.0), 135.0)
        let unisonPitch = strategy.quantizePitch(degreeIndex: 0, periodShift: 0, rootMidi: safeRoot, referenceA4Hz: 440.0)
        let baseHz = max(20.0, unisonPitch.frequencyHz)

        let (_, valleys) = computeRoughnessCurveAndValleys(
            spectrum: spectrum,
            maxRatio: min(3.15, max(2.30, strategy.periodRatio + 0.18)),
            sampleCount: 221
        )

        var entries: [ScaleDegreePitchEntry] = []
        entries.reserveCapacity(strategy.degreesPerPeriod + 1)

        var sumBefore = 0.0
        var sumAfter = 0.0
        var nonUnisonCount = 0
        var previousSnappedRatio = 1.0

        for deg in 0...strategy.degreesPerPeriod {
            let quantized = strategy.quantizePitch(
                degreeIndex: deg,
                periodShift: 0,
                rootMidi: safeRoot,
                referenceA4Hz: 440.0
            )
            let nomRatio = max(1.0, quantized.frequencyHz / baseHz)
            let nomCents = 1200.0 * Foundation.log2(nomRatio)
            let nomRoughness = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: nomRatio)

            var bestRatio = nomRatio
            var bestRoughness = nomRoughness

            if deg > 0 {
                // 首先在预提取的显著协和谷底中匹配
                for valley in valleys where abs(valley.centsFromUnison - nomCents) <= safeWindow {
                    if valley.frequencyRatio > previousSnappedRatio + 0.015 {
                        let vRough = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: valley.frequencyRatio)
                        if vRough < bestRoughness {
                            bestRoughness = vRough
                            bestRatio = valley.frequencyRatio
                        }
                    }
                }
                // 同时在当前音级邻域执行局部黄金分割微调以确保即使无大跨度谷底也能滑入局部凹槽底部
                let localMinRatio = goldenSectionMinimizeRoughness(
                    spectrum: spectrum,
                    centerRatio: bestRatio,
                    halfWindowCents: min(28.0, safeWindow * 0.5),
                    maxBoundRatio: 3.15
                )
                if localMinRatio > previousSnappedRatio + 0.015 {
                    let localRough = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: localMinRatio)
                    if localRough < bestRoughness {
                        bestRoughness = localRough
                        bestRatio = localMinRatio
                    }
                }

                sumBefore += nomRoughness
                sumAfter += bestRoughness
                nonUnisonCount += 1
                previousSnappedRatio = bestRatio
            }

            let reductionPct: Double
            if nomRoughness > 1.0e-6 && bestRoughness < nomRoughness {
                reductionPct = min(100.0, ((nomRoughness - bestRoughness) / nomRoughness) * 100.0)
            } else {
                reductionPct = 0.0
            }

            entries.append(
                ScaleDegreePitchEntry(
                    degreeIndex: deg,
                    nominalFrequencyHz: quantized.frequencyHz,
                    nominalRatio: nomRatio,
                    centsOffsetFrom12Tet: quantized.centsDelta,
                    modalSnappedRatio: bestRatio,
                    roughnessReductionPercent: reductionPct
                )
            )
        }

        let inPeriodSnapped = Array(entries.prefix(strategy.degreesPerPeriod)).map(\.modalSnappedRatio)
        let snappedPeriod = entries.last?.modalSnappedRatio ?? strategy.periodRatio
        let customStrategy = CustomValleySnappedTemperamentStrategy(
            baseDescriptor: temperament,
            snappedInPeriodRatios: inPeriodSnapped,
            snappedPeriodRatio: snappedPeriod,
            resonatorLabel: resonatorLabel
        )

        let denom = Double(max(1, nonUnisonCount))
        let meanBefore = sumBefore / denom
        let meanAfter = sumAfter / denom
        let overallDrop = meanBefore > 1.0e-6 ? min(100.0, max(0.0, ((meanBefore - meanAfter) / meanBefore) * 100.0)) : 0.0

        // 生成标准 Huygens-Fokker Scala (.scl) 调音文本
        var sclLines: [String] = [
            "! polybox_valley_snapped.scl",
            "!",
            "PolyBox Zero-Beat Scale (\(temperament.shortBadge) -> \(resonatorLabel))",
            " \(strategy.degreesPerPeriod)",
            "!"
        ]
        for item in entries.dropFirst() {
            let cents = 1200.0 * Foundation.log2(max(1.0, item.modalSnappedRatio))
            sclLines.append(String(format: " %.3f", cents))
        }

        return SnappedScaleOptimizationReport(
            baseTemperament: temperament,
            degreeEntries: entries,
            snappedStrategy: customStrategy,
            meanRoughnessBefore: meanBefore,
            meanRoughnessAfter: meanAfter,
            overallRoughnessDropPercent: overallDrop,
            scalaTuningFileText: sclLines.joined(separator: "\n")
        )
    }

    private static func goldenSectionMinimizeRoughness(
        spectrum: ModalEigenSpectrum,
        centerRatio: Double,
        halfWindowCents: Double,
        maxBoundRatio: Double
    ) -> Double {
        let centerCents = 1200.0 * Foundation.log2(max(1.001, centerRatio))
        var a = max(10.0, centerCents - halfWindowCents)
        var b = min(1200.0 * Foundation.log2(maxBoundRatio), centerCents + halfWindowCents)
        guard b > a + 0.05 else { return centerRatio }

        let invPhi = 0.6180339887498949
        var c = b - invPhi * (b - a)
        var d = a + invPhi * (b - a)
        var fc = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: Foundation.pow(2.0, c / 1200.0))
        var fd = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: Foundation.pow(2.0, d / 1200.0))

        for _ in 0..<15 {
            if fc < fd {
                b = d
                d = c
                fd = fc
                c = b - invPhi * (b - a)
                fc = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: Foundation.pow(2.0, c / 1200.0))
            } else {
                a = c
                c = d
                fc = fd
                d = a + invPhi * (b - a)
                fd = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: Foundation.pow(2.0, d / 1200.0))
            }
        }

        let midBestCents = 0.5 * (a + b)
        let midRatio = Foundation.pow(2.0, midBestCents / 1200.0)
        // 若种子点本身即精确零频差尖点（如 5/4, 4/3, 3/2, 2/1），与黄金分割收敛点择优保留更低粗糙度者
        let seedRough = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: centerRatio)
        let midRough = evaluateDyadRoughness(spectrum: spectrum, intervalRatio: midRatio)
        return seedRough <= midRough ? centerRatio : midRatio
    }

    private static func annotateIntervalRatio(_ ratio: Double, spectrum: ModalEigenSpectrum) -> String {
        let canonicalJust: [(Double, String)] = [
            (9.0 / 8.0, "9/8 Major Second"),
            (7.0 / 6.0, "7/6 Septimal Minor Third"),
            (6.0 / 5.0, "6/5 Just Minor Third"),
            (5.0 / 4.0, "5/4 Just Major Third"),
            (4.0 / 3.0, "4/3 Pure Fourth"),
            (7.0 / 5.0, "7/5 Septimal Tritone"),
            (3.0 / 2.0, "3/2 Pure Fifth"),
            (8.0 / 5.0, "8/5 Just Minor Sixth"),
            (5.0 / 3.0, "5/3 Just Major Sixth"),
            (7.0 / 4.0, "7/4 Harmonic Seventh"),
            (15.0 / 8.0, "15/8 Classic Leading Tone"),
            (2.0, "2/1 Pure Octave"),
            (3.0, "3/1 Bohlen-Pierce Tritave")
        ]

        for (target, label) in canonicalJust where abs(1200.0 * Foundation.log2(ratio / target)) <= 14.0 {
            return label
        }
        for (idx, partial) in spectrum.partialRatios.enumerated() where idx > 0 {
            if abs(1200.0 * Foundation.log2(ratio / partial)) <= 16.0 {
                return String(format: "Eigenmode #%d (%.3fx)", idx + 1, partial)
            }
        }
        return String(format: "Stretched Valley (%.3fx)", ratio)
    }
}

// MARK: - 5-Limit & 7-Limit Euler / Septimal Tonnetz Harmonic Lattice

/// 【职责说明】：标识纯律音网（`Tonnetz`）的素数谐波上限模式（5-Limit 欧拉三和弦晶格 vs 7-Limit 自然七度扩展晶格）。
/// 【设计模式】：拓扑维度模式枚举（Tonnetz Harmonic Limit Discriminator）。
/// 【设计原则】：遵循开闭原则（OCP），统一支持纯五度（`3:2`）、纯大三度（`5:4`）与自然小七度（`7:4`）三维有理投影。
public enum TonnetzLimitMode: String, CaseIterable, Codable, Sendable, Identifiable {
    /// 经典欧拉 5-Limit 纯五度 × 大三度六角和声网（`4:5:6` 大三和弦与 `10:12:15` 小三和弦）
    case fiveLimitEuler = "5-Limit Euler"
    /// 扩展帕奇/阿基塔斯 7-Limit 七次泛音晶格（叠加 `7:4` 自然小七度谐波轴与 `4:5:7` / `4:6:7` 七限三角形）
    case sevenLimitSeptimal = "7-Limit Septimal"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：标识欧拉/七限音网上连接相邻节点的纯律谐波音程轴类型。
/// 【设计模式】：强类型音程轴枚举（Tonnetz Harmonic Axis Kind）。
/// 【设计原则】：遵循单一职责原则（SRP），供画布按音程类别着色与高亮纯五度、大三度、小三度及自然七度连接边。
public enum TonnetzIntervalAxisKind: String, CaseIterable, Codable, Sendable {
    /// 纯五度轴（`3:2 = 701.96c`）
    case pureFifth3To2 = "Fifth 3:2"
    /// 纯大三度轴（`5:4 = 386.31c`）
    case majorThird5To4 = "MajorThird 5:4"
    /// 纯小三度对角轴（`6:5 = 315.64c`）
    case minorThird6To5 = "MinorThird 6:5"
    /// 7-Limit 自然小七度泛音轴（`7:4 = 968.83c, -31.17c`）
    case harmonicSeventh7To4 = "HarmonicSeventh 7:4"
}

/// 【职责说明】：描述二维欧拉/七限纯律音网（Euler / Septimal Tonnetz Lattice）上的单个有理音高网格节点。
/// 【设计模式】：拓扑图节点值对象（Tonnetz Lattice Node DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），预计算安全内缩平面坐标、有理分数比铭牌与相对 12-TET 的微音分偏移。
public struct TonnetzLatticeNode: Sendable, Equatable, Codable, Identifiable {
    /// 节点唯一坐标标识符（如 `"f1_t0"` 或 `"f0_t0_s1"`）
    public let id: String
    /// 纯五度轴（3/2）整数步数
    public let fifthAxisStep: Int
    /// 纯大三度轴（5/4）整数步数
    public let majorThirdAxisStep: Int
    /// 自然七度轴（7/4）整数步数（5-Limit 节点恒为 `0`，7-Limit 卫星节点为 `1` 或 `-1`）
    public let septimalAxisStep: Int
    /// 归一化二维画布坐标 `[0.12, 0.88] x [0.14, 0.86]`（预留充足边缘余量杜绝标签裁切）
    public let normalizedPosition: CGPoint
    /// 折叠进单八度 `[1.0, 2.0)` 后的精确有理频率倍率
    public let octaveFoldedRatio: Double
    /// 经典有理分数比英文符号（如 `"1/1"`, `"3/2"`, `"5/4"`, `"7/4"`）
    public let rationalLabel: String
    /// 实际赫兹频率
    public let frequencyHz: Double
    /// 最接近的英文音名（如 `"G4"`）
    public let noteNameLabel: String
    /// 相对 12-TET 对应半音的精确音分差（例如纯大三度 `5/4` 为 `-13.69c`，自然七度 `7/4` 为 `-31.17c`）
    public let centsDeviationFrom12Tet: Double

    /// 【业务意图】：构造兼容 5-Limit 与 7-Limit 的纯律晶格节点值对象。
    /// 【边界条件】：`septimalAxisStep` 默认 `0` 以保持向后兼容。
    /// 【副作用说明】：纯值初始化。
    public init(
        id: String,
        fifthAxisStep: Int,
        majorThirdAxisStep: Int,
        septimalAxisStep: Int = 0,
        normalizedPosition: CGPoint,
        octaveFoldedRatio: Double,
        rationalLabel: String,
        frequencyHz: Double,
        noteNameLabel: String,
        centsDeviationFrom12Tet: Double
    ) {
        self.id = id
        self.fifthAxisStep = fifthAxisStep
        self.majorThirdAxisStep = majorThirdAxisStep
        self.septimalAxisStep = septimalAxisStep
        self.normalizedPosition = normalizedPosition
        self.octaveFoldedRatio = octaveFoldedRatio
        self.rationalLabel = rationalLabel
        self.frequencyHz = frequencyHz
        self.noteNameLabel = noteNameLabel
        self.centsDeviationFrom12Tet = centsDeviationFrom12Tet
    }
}

/// 【职责说明】：描述欧拉/七限纯律音网上连接相邻纯五度、纯大三度、纯小三度或自然七度节点的谐波连边。
/// 【设计模式】：拓扑图连边值对象（Tonnetz Harmonic Edge DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），支持 Piece 3 画布在单音或和弦三角形激发时精确点亮无拍频谐波路径。
public struct TonnetzHarmonicEdge: Sendable, Equatable, Codable, Identifiable {
    /// 连边唯一标识符
    public let id: String
    /// 起点节点 ID
    public let fromNodeID: String
    /// 终点节点 ID
    public let toNodeID: String
    /// 谐波音程轴字符串标记（兼容既有测试断言）
    public let intervalKind: String
    /// 强类型谐波音程轴枚举
    public let axisKind: TonnetzIntervalAxisKind

    /// 【业务意图】：构造类型化谐波音程连边。
    /// 【边界条件】：自动对齐 `intervalKind` 英文标签与强类型枚举。
    /// 【副作用说明】：纯值初始化。
    public init(
        id: String,
        fromNodeID: String,
        toNodeID: String,
        axisKind: TonnetzIntervalAxisKind
    ) {
        self.id = id
        self.fromNodeID = fromNodeID
        self.toNodeID = toNodeID
        self.axisKind = axisKind
        self.intervalKind = axisKind.rawValue
    }
}

/// 【职责说明】：描述音网上由三个相邻有理节点围成的纯律三和弦或自然七和弦子三角形面片（支持直接点按整块和弦三角形并发试听）。
/// 【设计模式】：单纯形和弦面片值对象（Tonnetz Simplicial Chord Triangle DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），预计算重心坐标、纯律整数连比铭牌（如 `"4 : 5 : 6 Major"` 或 `"4 : 5 : 7 Septimal"`）及关联三边 ID。
public struct TonnetzChordTriangle: Sendable, Equatable, Codable, Identifiable {
    /// 三角形面片唯一 ID
    public let id: String
    /// 三个顶点节点 ID（按逆时针或规范序排列）
    public let vertexNodeIDs: [String]
    /// 围成该和弦三角形的谐波边 ID 集合（点击三角形时同步高亮）
    public let boundingEdgeIDs: [String]
    /// 归一化平面上的三个顶点坐标（供重心坐标点选测试与多边形着色直接读取）
    public let vertexPositions: [CGPoint]
    /// 三角形几何重心坐标
    public let centroidPosition: CGPoint
    /// 和弦音响品质英文标题（如 `"C Major Triad (4:5:6)"`、`"A Minor Triad (10:12:15)"`、`"C7 Harmonic Tetrad (4:5:6:7)"`）
    public let chordTitle: String
    /// 紧凑整数比徽章（如 `"4:5:6"`、`"10:12:15"`、`"4:6:7"`）
    public let integerRatioBadge: String
    /// 并发试听激发的精确赫兹频率组（含可选基音构成完整纯律三或四声部和弦）
    public let chordFrequenciesHz: [Double]
}

/// 【职责说明】：封装一次 5-Limit 或 7-Limit 纯律音网完整拓扑快照（节点集、谐波边集与可点按和弦三角形集）。
/// 【设计模式】：不可变拓扑图快照值对象（Complete Tonnetz Topology Snapshot DTO）。
/// 【设计原则】：遵循 `Canvas` 零数学求值原则，在门面层一次性生成全部节点、连边与单纯形和弦面片。
public struct TonnetzTopologySnapshot: Sendable, Equatable, Codable {
    /// 当前谐波素数上限模式
    public let limitMode: TonnetzLimitMode
    /// 节点列表
    public let nodes: [TonnetzLatticeNode]
    /// 谐波连边列表
    public let edges: [TonnetzHarmonicEdge]
    /// 可点击纯律和弦三角形列表
    public let triangles: [TonnetzChordTriangle]
}

/// 【职责说明】：生成 5-Limit 与 7-Limit 二维欧拉/七限纯律音网（Tonnetz）节点、纯五度/大三度/自然七度连边及纯律和弦三角形的无状态几何构建器。
/// 【设计模式】：无状态拓扑网格生成器（Stateless Harmonic Lattice Builder）。
/// 【设计原则】：遵循单一职责原则（SRP），所有坐标严格内缩于 `[0.12, 0.88] x [0.15, 0.85]` 安全视区内，从根源杜绝边缘节点铭牌越界裁切。
public enum TonnetzLatticeBuilder {
    /// 【业务意图】：构建经典 5-Limit `(2*fifthRadius+1) x (2*thirdRadius+1)` 阶斜交六角纯律音网（兼容既有测试入口）。
    /// 【边界条件】：`fifthRadius` 钳位在 `[1, 3]`，`thirdRadius` 钳位在 `[1, 2]`，`rootMidi` 钳位在 `[36, 84]`。
    /// 【副作用说明】：返回完整节点数组与谐波连边数组。
    public static func buildFiveLimitLattice(
        rootMidi: Int = 60,
        fifthRadius: Int = 2,
        thirdRadius: Int = 1,
        referenceA4Hz: Double = 440.0
    ) -> (nodes: [TonnetzLatticeNode], edges: [TonnetzHarmonicEdge]) {
        let snap = buildTopology(
            limitMode: .fiveLimitEuler,
            rootMidi: rootMidi,
            fifthRadius: fifthRadius,
            thirdRadius: thirdRadius,
            referenceA4Hz: referenceA4Hz
        )
        return (snap.nodes, snap.edges)
    }

    /// 【业务意图】：构建包含可点按纯律三和弦/自然七和弦三角形面片与 `3:2` / `5:4` / `6:5` / `7:4` 四类谐波边的完整 5-Limit 或 7-Limit 音网拓扑。
    /// 【边界条件】：所有节点归一化坐标均保留至少 `12%` 四周安全内边距，保证小屏双行标签零裁切。
    /// 【副作用说明】：纯函数无状态计算。
    public static func buildTopology(
        limitMode: TonnetzLimitMode,
        rootMidi: Int = 60,
        fifthRadius: Int = 2,
        thirdRadius: Int = 1,
        referenceA4Hz: Double = 440.0
    ) -> TonnetzTopologySnapshot {
        let safeRoot = min(max(rootMidi, 36), 84)
        let fRad = min(max(fifthRadius, 1), 3)
        let tRad = min(max(thirdRadius, 1), 2)
        let rootHz = referenceA4Hz * Foundation.pow(2.0, Double(safeRoot - 69) / 12.0)

        var nodes: [TonnetzLatticeNode] = []
        var nodeByID: [String: TonnetzLatticeNode] = [:]

        let extraSeptimalMargin = (limitMode == .sevenLimitSeptimal) ? 0.34 : 0.0
        let maxHorizSpan = Double(fRad) + Double(tRad) * 0.5 + 0.52 + extraSeptimalMargin
        let maxVertSpan = Double(tRad) * 0.8660254 + 0.56 + extraSeptimalMargin

        func projectToSafeCanvas(rawX: Double, rawY: Double) -> CGPoint {
            let nx = min(max(0.5 + (rawX / (2.0 * maxHorizSpan)) * 0.78, 0.12), 0.88)
            let ny = min(max(0.5 + (rawY / (2.0 * maxVertSpan)) * 0.72, 0.15), 0.85)
            return CGPoint(x: nx, y: ny)
        }

        // 1. 生成基础 5-Limit 欧拉斜交六角晶格节点
        for q in (-tRad)...tRad {
            for p in (-fRad)...fRad {
                let rawX = Double(p) + Double(q) * 0.5
                let rawY = -Double(q) * 0.8660254
                let pos = projectToSafeCanvas(rawX: rawX, rawY: rawY)

                let (num, den, folded) = computeFoldedPrimeLimitFraction(fifthSteps: p, thirdSteps: q, seventhSteps: 0)
                let freq = rootHz * folded
                let exactMidi = 69.0 + 12.0 * Foundation.log2(freq / referenceA4Hz)
                let nearestMidi = Int(exactMidi.rounded())
                let centsDelta = (exactMidi - Double(nearestMidi)) * 100.0
                let nodeID = "f\(p)_t\(q)"

                let node = TonnetzLatticeNode(
                    id: nodeID,
                    fifthAxisStep: p,
                    majorThirdAxisStep: q,
                    septimalAxisStep: 0,
                    normalizedPosition: pos,
                    octaveFoldedRatio: folded,
                    rationalLabel: "\(num)/\(den)",
                    frequencyHz: freq,
                    noteNameLabel: midiPitchLabel(nearestMidi),
                    centsDeviationFrom12Tet: centsDelta
                )
                nodes.append(node)
                nodeByID[nodeID] = node
            }
        }

        var edges: [TonnetzHarmonicEdge] = []
        var edgeLookup: [String: String] = [:]

        func registerEdge(from a: String, to b: String, kind: TonnetzIntervalAxisKind) {
            let edgeID = "\(a)->\(b)_\(kind.rawValue)"
            edges.append(TonnetzHarmonicEdge(id: edgeID, fromNodeID: a, toNodeID: b, axisKind: kind))
            edgeLookup["\(a)|\(b)"] = edgeID
            edgeLookup["\(b)|\(a)"] = edgeID
        }

        for q in (-tRad)...tRad {
            for p in (-fRad)...fRad {
                let src = "f\(p)_t\(q)"
                let rightFifth = "f\(p + 1)_t\(q)"
                if nodeByID[rightFifth] != nil {
                    registerEdge(from: src, to: rightFifth, kind: .pureFifth3To2)
                }
                let upThird = "f\(p)_t\(q + 1)"
                if nodeByID[upThird] != nil {
                    registerEdge(from: src, to: upThird, kind: .majorThird5To4)
                }
                let diagMinorThird = "f\(p + 1)_t\(q - 1)"
                if nodeByID[diagMinorThird] != nil {
                    registerEdge(from: src, to: diagMinorThird, kind: .minorThird6To5)
                }
            }
        }

        // 2. 构建欧拉大三和弦 (4:5:6 上三角) 与小三和弦 (10:12:15 下三角) 面片
        var triangles: [TonnetzChordTriangle] = []
        for q in (-tRad)..<tRad {
            for p in (-fRad)..<fRad {
                let n00 = "f\(p)_t\(q)"
                let n10 = "f\(p + 1)_t\(q)"
                let n01 = "f\(p)_t\(q + 1)"
                let n11 = "f\(p + 1)_t\(q + 1)"

                if let vRoot = nodeByID[n00], let vFifth = nodeByID[n10], let vThird = nodeByID[n01] {
                    let bEdges = [
                        edgeLookup["\(n00)|\(n10)"],
                        edgeLookup["\(n00)|\(n01)"],
                        edgeLookup["\(n01)|\(n10)"]
                    ].compactMap { $0 }
                    let centroid = CGPoint(
                        x: (vRoot.normalizedPosition.x + vFifth.normalizedPosition.x + vThird.normalizedPosition.x) / 3.0,
                        y: (vRoot.normalizedPosition.y + vFifth.normalizedPosition.y + vThird.normalizedPosition.y) / 3.0
                    )
                    let baseF = vRoot.frequencyHz
                    triangles.append(
                        TonnetzChordTriangle(
                            id: "tri_maj_\(p)_\(q)",
                            vertexNodeIDs: [n00, n01, n10],
                            boundingEdgeIDs: bEdges,
                            vertexPositions: [vRoot.normalizedPosition, vThird.normalizedPosition, vFifth.normalizedPosition],
                            centroidPosition: centroid,
                            chordTitle: "\(vRoot.noteNameLabel) Just Major Triad (4:5:6)",
                            integerRatioBadge: "4:5:6",
                            chordFrequenciesHz: [baseF, baseF * 1.25, baseF * 1.50]
                        )
                    )
                }

                if let vThird = nodeByID[n01], let vFifth = nodeByID[n10], let vTop = nodeByID[n11] {
                    let bEdges = [
                        edgeLookup["\(n01)|\(n10)"],
                        edgeLookup["\(n01)|\(n11)"],
                        edgeLookup["\(n10)|\(n11)"]
                    ].compactMap { $0 }
                    let centroid = CGPoint(
                        x: (vThird.normalizedPosition.x + vFifth.normalizedPosition.x + vTop.normalizedPosition.x) / 3.0,
                        y: (vThird.normalizedPosition.y + vFifth.normalizedPosition.y + vTop.normalizedPosition.y) / 3.0
                    )
                    let minorRootF = vThird.frequencyHz
                    triangles.append(
                        TonnetzChordTriangle(
                            id: "tri_min_\(p)_\(q)",
                            vertexNodeIDs: [n01, n10, n11],
                            boundingEdgeIDs: bEdges,
                            vertexPositions: [vThird.normalizedPosition, vFifth.normalizedPosition, vTop.normalizedPosition],
                            centroidPosition: centroid,
                            chordTitle: "\(vThird.noteNameLabel) Just Minor Triad (10:12:15)",
                            integerRatioBadge: "10:12:15",
                            chordFrequenciesHz: [minorRootF, minorRootF * 1.20, minorRootF * 1.50]
                        )
                    )
                }
            }
        }

        // 3. 在 7-Limit Septimal 模式下叠加自然七度（7:4）卫星节点、7:4 谐波轴连边与 4:5:6:7 自然七和弦三角形
        if limitMode == .sevenLimitSeptimal {
            let septimalAnchors = [-1, 0, 1].filter { $0 >= -fRad && $0 <= (fRad - 1) }
            for anchorP in septimalAnchors {
                let baseID = "f\(anchorP)_t0"
                let fifthID = "f\(anchorP + 1)_t0"
                let thirdID = "f\(anchorP)_t1"
                guard let baseNode = nodeByID[baseID] else { continue }

                // 在三维 (3/2, 5/4, 7/4) 晶格斜轴投影下放置自然七度节点 (p, 0, s=1)
                let rawX = Double(anchorP) + 0.52
                let rawY = 0.62
                let pos = projectToSafeCanvas(rawX: rawX, rawY: rawY)
                let (num, den, folded) = computeFoldedPrimeLimitFraction(fifthSteps: anchorP, thirdSteps: 0, seventhSteps: 1)
                let freq = rootHz * folded
                let exactMidi = 69.0 + 12.0 * Foundation.log2(freq / referenceA4Hz)
                let nearestMidi = Int(exactMidi.rounded())
                let centsDelta = (exactMidi - Double(nearestMidi)) * 100.0
                let sepID = "f\(anchorP)_t0_s1"

                let sepNode = TonnetzLatticeNode(
                    id: sepID,
                    fifthAxisStep: anchorP,
                    majorThirdAxisStep: 0,
                    septimalAxisStep: 1,
                    normalizedPosition: pos,
                    octaveFoldedRatio: folded,
                    rationalLabel: "\(num)/\(den)",
                    frequencyHz: freq,
                    noteNameLabel: midiPitchLabel(nearestMidi),
                    centsDeviationFrom12Tet: centsDelta
                )
                nodes.append(sepNode)
                nodeByID[sepID] = sepNode

                registerEdge(from: baseID, to: sepID, kind: .harmonicSeventh7To4)

                if let fifthNode = nodeByID[fifthID] {
                    // 连接 3/2 与 7/4 构成 6:7 自然小三度边并形成 4:6:7 / 4:5:6:7 七限谐波和弦面片
                    registerEdge(from: fifthID, to: sepID, kind: .harmonicSeventh7To4)
                    let bEdges = [
                        edgeLookup["\(baseID)|\(fifthID)"],
                        edgeLookup["\(baseID)|\(sepID)"],
                        edgeLookup["\(fifthID)|\(sepID)"]
                    ].compactMap { $0 }
                    let centroid = CGPoint(
                        x: (baseNode.normalizedPosition.x + fifthNode.normalizedPosition.x + sepNode.normalizedPosition.x) / 3.0,
                        y: (baseNode.normalizedPosition.y + fifthNode.normalizedPosition.y + sepNode.normalizedPosition.y) / 3.0
                    )
                    let baseF = baseNode.frequencyHz
                    let thirdFreq = nodeByID[thirdID]?.frequencyHz ?? (baseF * 1.25)
                    triangles.append(
                        TonnetzChordTriangle(
                            id: "tri_sep7_\(anchorP)",
                            vertexNodeIDs: [baseID, fifthID, sepID],
                            boundingEdgeIDs: bEdges,
                            vertexPositions: [baseNode.normalizedPosition, fifthNode.normalizedPosition, sepNode.normalizedPosition],
                            centroidPosition: centroid,
                            chordTitle: "\(baseNode.noteNameLabel)7 Harmonic Seventh (4:5:6:7)",
                            integerRatioBadge: "4:5:6:7",
                            chordFrequenciesHz: [baseF, thirdFreq, baseF * 1.50, baseF * 1.75]
                        )
                    )
                }
            }
        }

        return TonnetzTopologySnapshot(
            limitMode: limitMode,
            nodes: nodes,
            edges: edges,
            triangles: triangles
        )
    }

    /// 【业务意图】：在归一化画布平面上对点击位置执行“节点优先、和弦三角形次之”的精确几何命中测试。
    /// 【边界条件】：`normalizedTap` 自动钳位在 `[0, 1]^2`，优先捕获半径 `nodeSnapRadius` 内的圆节点，否则按重心坐标检测内含该点的和弦三角形。
    /// 【副作用说明】：纯只读几何查询。
    public static func hitTest(
        normalizedTap: CGPoint,
        in snapshot: TonnetzTopologySnapshot,
        nodeSnapRadius: Double = 0.068
    ) -> (hitNode: TonnetzLatticeNode?, hitTriangle: TonnetzChordTriangle?) {
        var closestNode: TonnetzLatticeNode?
        var minNodeDist = nodeSnapRadius

        for node in snapshot.nodes {
            let d = hypot(
                Double(normalizedTap.x - node.normalizedPosition.x),
                Double(normalizedTap.y - node.normalizedPosition.y)
            )
            if d <= minNodeDist {
                minNodeDist = d
                closestNode = node
            }
        }
        if let matchedNode = closestNode {
            return (matchedNode, nil)
        }

        // 若未点中节点圆心，优先检查 7-Limit 七和弦三角形再检查 5-Limit 三和弦三角形
        for tri in snapshot.triangles.reversed() where tri.vertexPositions.count == 3 {
            if pointInTriangle(
                normalizedTap,
                tri.vertexPositions[0],
                tri.vertexPositions[1],
                tri.vertexPositions[2]
            ) {
                return (nil, tri)
            }
        }

        return (nil, nil)
    }

    private static func pointInTriangle(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Bool {
        func sign(_ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint) -> CGFloat {
            (p1.x - p3.x) * (p2.y - p3.y) - (p2.x - p3.x) * (p1.y - p3.y)
        }
        let d1 = sign(p, a, b)
        let d2 = sign(p, b, c)
        let d3 = sign(p, c, a)
        let hasNeg = (d1 < -0.0005) || (d2 < -0.0005) || (d3 < -0.0005)
        let hasPos = (d1 > 0.0005) || (d2 > 0.0005) || (d3 > 0.0005)
        return !(hasNeg && hasPos)
    }

    private static func computeFoldedPrimeLimitFraction(
        fifthSteps: Int,
        thirdSteps: Int,
        seventhSteps: Int
    ) -> (Int, Int, Double) {
        var num = 1
        var den = 1
        if fifthSteps >= 0 {
            for _ in 0..<fifthSteps { num *= 3; den *= 2 }
        } else {
            for _ in 0..<(-fifthSteps) { num *= 2; den *= 3 }
        }
        if thirdSteps >= 0 {
            for _ in 0..<thirdSteps { num *= 5; den *= 4 }
        } else {
            for _ in 0..<(-thirdSteps) { num *= 4; den *= 5 }
        }
        if seventhSteps >= 0 {
            for _ in 0..<seventhSteps { num *= 7; den *= 4 }
        } else {
            for _ in 0..<(-seventhSteps) { num *= 4; den *= 7 }
        }

        while Double(num) / Double(den) >= 2.0 {
            den *= 2
        }
        while Double(num) / Double(den) < 1.0 {
            num *= 2
        }
        let divisor = gcd(num, den)
        let cleanNum = num / divisor
        let cleanDen = den / divisor
        return (cleanNum, cleanDen, Double(cleanNum) / Double(cleanDen))
    }

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let r = x % y
            x = y
            y = r
        }
        return max(1, x)
    }

    private static func midiPitchLabel(_ midi: Int) -> String {
        let names = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]
        let clamped = min(max(midi, 12), 127)
        return "\(names[clamped % 12])\((clamped / 12) - 1)"
    }
}
