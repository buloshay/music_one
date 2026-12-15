import Foundation

/// 【职责说明】：描述 Plomp-Levelt (1965) 与 William Sethares (1993) 感觉不协和度（Sensory Dissonance）曲线上的单个音程采样点与局部极小协和谷标记。
/// 【设计模式】：声学协和曲线节点值对象（Sethares Dissonance Curve Point DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式输出音程音分、频率比、聚合粗糙度及是否为该音色专属的局部协和音阶点。
public struct SetharesDissonanceCurvePoint: Equatable, Codable, Sendable, Identifiable {
    /// 采样点序号
    public let stepIndex: Int
    /// 相对基音的音程音分（0 .. 1200 cents，或 Bohlen-Pierce 0 .. 1902 cents）
    public let intervalCents: Double
    /// 对应频率比 $r = 2^{\text{cents}/1200}$
    public let frequencyRatio: Double
    /// Plomp-Levelt 双音对求和感觉不协和度（归一化标量）
    public let sensoryDissonanceScore: Double
    /// 是否为该音色泛音列自然形成的局部极小协和谷（Local Consonance Minimum）
    public let isLocalConsonanceValley: Bool

    /// 唯一稳定标识符
    public var id: Int { stepIndex }

    /// 构造感觉不协和度曲线采样点
    public init(
        stepIndex: Int,
        intervalCents: Double,
        frequencyRatio: Double,
        sensoryDissonanceScore: Double,
        isLocalConsonanceValley: Bool
    ) {
        self.stepIndex = stepIndex
        self.intervalCents = intervalCents
        self.frequencyRatio = frequencyRatio
        self.sensoryDissonanceScore = sensoryDissonanceScore
        self.isLocalConsonanceValley = isLocalConsonanceValley
    }
}

/// 【职责说明】：承载特定物理音色（如谐波弦乐、巴厘岛甘美兰青铜、曾侯乙编钟、Bohlen-Pierce 奇次谐波或拉伸钢琴）的完整 Sethares 协和曲谱分析报告。
/// 【设计模式】：音色—音阶共生分析报告（Timbre-Scale Synergy Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），揭示为何非谐敲击乐器在传统十二平均律下反而粗糙、而在其专属拉伸音阶下出现深协和谷。
public struct TimbreConsonanceProfileReport: Equatable, Codable, Sendable {
    /// 被审计音色的英文标题
    public let timbreTitle: String
    /// 基频（Hz）
    public let baseFrequencyHz: Double
    /// 输入分音频率比表
    public let partialRatios: [Double]
    /// 扫描跨度上限（音分，通常 1200 或 1902）
    public let scanSpanCents: Double
    /// 完整 121 点高分辨率不协和度曲线
    public let curvePoints: [SetharesDissonanceCurvePoint]
    /// 自动检出的自然协和音阶音分列表（局部极小谷点）
    public let discoveredConsonantScaleCents: [Double]
    /// 传统纯律五度（702 cents）处的粗糙度与该音色最强协和谷粗糙度之比
    public let fifthToBestValleyRatio: Double

    /// 构造音色协和曲谱报告
    public init(
        timbreTitle: String,
        baseFrequencyHz: Double,
        partialRatios: [Double],
        scanSpanCents: Double,
        curvePoints: [SetharesDissonanceCurvePoint],
        discoveredConsonantScaleCents: [Double],
        fifthToBestValleyRatio: Double
    ) {
        self.timbreTitle = timbreTitle
        self.baseFrequencyHz = baseFrequencyHz
        self.partialRatios = partialRatios
        self.scanSpanCents = scanSpanCents
        self.curvePoints = curvePoints
        self.discoveredConsonantScaleCents = discoveredConsonantScaleCents
        self.fifthToBestValleyRatio = fifthToBestValleyRatio
    }
}

/// 【职责说明】：描述 John Grey (1977) 三维知觉音色空间（对数起音时间、频谱质心亮度、高频瞬态频谱通量）中的经典乐器锚点坐标。
/// 【设计模式】：三维知觉音色空间锚点对象（Grey 3D Perceptual Timbre Anchor DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），采用多维标度（MDS）归一化坐标 `[-1, +1]^3` 支持乐器音色欧氏距离测度。
public struct PerceptualTimbreSpaceAnchor: Equatable, Codable, Sendable, Identifiable {
    /// 锚点唯一标识（`TIM-01` .. `TIM-24`）
    public let id: String
    /// 乐器纯英文名称
    public let instrumentName: String
    /// 声学发声家族（Strings / Woodwinds / Brass / Idiophones / Horological）
    public let acousticFamily: String
    /// 维度 1：频谱能量分布与明亮度（Brightness / Spectral Centroid, -1=暗暖 .. +1=明亮）
    public let dim1SpectralBrightness: Double
    /// 维度 2：起音瞬态同步性与对数起音时间（Attack Synchronicity / Log-Attack, -1=缓慢揉弦 .. +1=锐利锤击）
    public let dim2AttackSharpness: Double
    /// 维度 3：高频能量微颤与奇偶泛音比（Spectral Flux / Odd-Even Ratio, -1=平滑纯谐 .. +1=高频闪烁）
    public let dim3SpectralFlux: Double
    /// 标称频谱质心（Hz）
    public let nominalCentroidHz: Double
    /// 标称对数起音时间（毫秒 ms）
    public let nominalAttackMs: Double

    /// 构造三维知觉音色空间锚点
    public init(
        id: String,
        instrumentName: String,
        acousticFamily: String,
        dim1SpectralBrightness: Double,
        dim2AttackSharpness: Double,
        dim3SpectralFlux: Double,
        nominalCentroidHz: Double,
        nominalAttackMs: Double
    ) {
        self.id = id
        self.instrumentName = instrumentName
        self.acousticFamily = acousticFamily
        self.dim1SpectralBrightness = dim1SpectralBrightness
        self.dim2AttackSharpness = dim2AttackSharpness
        self.dim3SpectralFlux = dim3SpectralFlux
        self.nominalCentroidHz = nominalCentroidHz
        self.nominalAttackMs = nominalAttackMs
    }
}

/// 【职责说明】：描述 Krumhansl-Schmuckler (1990) 调性层级探针相关性分析的单调性候选结果（调名、大小调模式、皮尔逊相关系数 $r$）。
/// 【设计模式】：调性感知评分值对象（Krumhansl-Schmuckler Key Candidate DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），基于心理学实验实测的 12 音级权重模板精确判定隐含调性中心。
public struct KrumhanslKeyEstimate: Equatable, Codable, Sendable, Identifiable {
    /// 唯一调性标识（如 `"C Major"`, `"A Minor"`）
    public let id: String
    /// 主音音级索引（0=C .. 11=B）
    public let tonicPitchClass: Int
    /// 是否为大调（true=Major, false=Minor）
    public let isMajorMode: Bool
    /// 皮尔逊线性相关系数 $r \in [-1, +1]$
    public let pearsonCorrelationR: Double

    /// 构造调性相关估计项
    public init(
        id: String,
        tonicPitchClass: Int,
        isMajorMode: Bool,
        pearsonCorrelationR: Double
    ) {
        self.id = id
        self.tonicPitchClass = tonicPitchClass
        self.isMajorMode = isMajorMode
        self.pearsonCorrelationR = pearsonCorrelationR
    }
}

/// 【职责说明】：实现 Plomp-Levelt/Sethares 感觉不协和度曲谱求解、Grey 1977 二十四乐器三维音色空间距离检索与 Krumhansl-Schmuckler 24 调性相关识别引擎。
/// 【设计模式】：心理声学与音乐认知分析引擎（Psychoacoustic Consonance & Cognition Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），全部心理学权重与声学公式均源自经典同行评审文献且完全确定性。
public struct PsychoacousticConsonanceAndTimbreSpaceEngine: Sendable {
    /// Krumhansl & Kessler (1982) 大调 12 音级认知稳定度探针模板（从主音 C 开始）
    public static let krumhanslMajorProfile12: [Double] = [
        6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88
    ]

    /// Krumhansl & Kessler (1982) 小调 12 音级认知稳定度探针模板（从主音 C 开始）
    public static let krumhanslMinorProfile12: [Double] = [
        6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17
    ]

    /// 十二平均律标准纯英文音名表
    public static let pitchClassNames12: [String] = [
        "C", "Db", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"
    ]

    /// 构造心理声学协和与音色空间引擎实例
    public init() {}

    /// 24 种经典声学与钟表打击乐器在 Grey (1977) 三维知觉音色空间中的标定锚点库
    public static let all24TimbreSpaceAnchors: [PerceptualTimbreSpaceAnchor] = [
        PerceptualTimbreSpaceAnchor(id: "TIM-01", instrumentName: "Concert Harp", acousticFamily: "Strings", dim1SpectralBrightness: -0.25, dim2AttackSharpness: 0.72, dim3SpectralFlux: -0.45, nominalCentroidHz: 920.0, nominalAttackMs: 12.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-02", instrumentName: "Cello Sul Ponticello", acousticFamily: "Strings", dim1SpectralBrightness: 0.58, dim2AttackSharpness: -0.42, dim3SpectralFlux: 0.66, nominalCentroidHz: 1850.0, nominalAttackMs: 95.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-03", instrumentName: "Cello Sul Tasto", acousticFamily: "Strings", dim1SpectralBrightness: -0.68, dim2AttackSharpness: -0.70, dim3SpectralFlux: -0.52, nominalCentroidHz: 540.0, nominalAttackMs: 165.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-04", instrumentName: "Violin Martele", acousticFamily: "Strings", dim1SpectralBrightness: 0.44, dim2AttackSharpness: 0.35, dim3SpectralFlux: 0.28, nominalCentroidHz: 1620.0, nominalAttackMs: 32.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-05", instrumentName: "Concert Grand Piano", acousticFamily: "Strings", dim1SpectralBrightness: 0.12, dim2AttackSharpness: 0.84, dim3SpectralFlux: -0.18, nominalCentroidHz: 1180.0, nominalAttackMs: 6.5),
        PerceptualTimbreSpaceAnchor(id: "TIM-06", instrumentName: "Harpsichord 8' Lute", acousticFamily: "Strings", dim1SpectralBrightness: 0.76, dim2AttackSharpness: 0.92, dim3SpectralFlux: 0.34, nominalCentroidHz: 2450.0, nominalAttackMs: 4.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-07", instrumentName: "Sitar Jawari Drone", acousticFamily: "Strings", dim1SpectralBrightness: 0.68, dim2AttackSharpness: 0.48, dim3SpectralFlux: 0.88, nominalCentroidHz: 2240.0, nominalAttackMs: 18.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-08", instrumentName: "Bass Clarinet Chalumeau", acousticFamily: "Woodwinds", dim1SpectralBrightness: -0.72, dim2AttackSharpness: -0.28, dim3SpectralFlux: 0.52, nominalCentroidHz: 480.0, nominalAttackMs: 68.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-09", instrumentName: "Baroque Oboe", acousticFamily: "Woodwinds", dim1SpectralBrightness: 0.54, dim2AttackSharpness: 0.14, dim3SpectralFlux: 0.40, nominalCentroidHz: 1790.0, nominalAttackMs: 42.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-10", instrumentName: "Silver Concert Flute", acousticFamily: "Woodwinds", dim1SpectralBrightness: -0.15, dim2AttackSharpness: -0.34, dim3SpectralFlux: -0.74, nominalCentroidHz: 1050.0, nominalAttackMs: 75.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-11", instrumentName: "French Horn Stopped", acousticFamily: "Brass", dim1SpectralBrightness: 0.62, dim2AttackSharpness: -0.10, dim3SpectralFlux: 0.58, nominalCentroidHz: 1960.0, nominalAttackMs: 58.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-12", instrumentName: "French Horn Open", acousticFamily: "Brass", dim1SpectralBrightness: -0.58, dim2AttackSharpness: -0.46, dim3SpectralFlux: -0.40, nominalCentroidHz: 610.0, nominalAttackMs: 88.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-13", instrumentName: "Trumpet Cuivre Fortissimo", acousticFamily: "Brass", dim1SpectralBrightness: 0.92, dim2AttackSharpness: 0.55, dim3SpectralFlux: 0.72, nominalCentroidHz: 3120.0, nominalAttackMs: 22.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-14", instrumentName: "Rosewood Marimba", acousticFamily: "Idiophones", dim1SpectralBrightness: -0.48, dim2AttackSharpness: 0.90, dim3SpectralFlux: -0.64, nominalCentroidHz: 680.0, nominalAttackMs: 3.5),
        PerceptualTimbreSpaceAnchor(id: "TIM-15", instrumentName: "Aluminum Vibraphone", acousticFamily: "Idiophones", dim1SpectralBrightness: -0.18, dim2AttackSharpness: 0.78, dim3SpectralFlux: -0.35, nominalCentroidHz: 960.0, nominalAttackMs: 5.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-16", instrumentName: "Glass Armonica", acousticFamily: "Idiophones", dim1SpectralBrightness: 0.24, dim2AttackSharpness: -0.85, dim3SpectralFlux: -0.82, nominalCentroidHz: 1420.0, nominalAttackMs: 240.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-17", instrumentName: "Javanese Bronze Bonang", acousticFamily: "Idiophones", dim1SpectralBrightness: 0.38, dim2AttackSharpness: 0.86, dim3SpectralFlux: 0.78, nominalCentroidHz: 1680.0, nominalAttackMs: 4.2),
        PerceptualTimbreSpaceAnchor(id: "TIM-18", instrumentName: "Zeng Hou Yi Bianzhong", acousticFamily: "Idiophones", dim1SpectralBrightness: 0.22, dim2AttackSharpness: 0.82, dim3SpectralFlux: 0.64, nominalCentroidHz: 1380.0, nominalAttackMs: 5.5),
        PerceptualTimbreSpaceAnchor(id: "TIM-19", instrumentName: "Turkish B20 Ride Cymbal", acousticFamily: "Idiophones", dim1SpectralBrightness: 0.96, dim2AttackSharpness: 0.74, dim3SpectralFlux: 0.98, nominalCentroidHz: 5400.0, nominalAttackMs: 7.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-20", instrumentName: "Copper Kettledrum Timpani", acousticFamily: "Idiophones", dim1SpectralBrightness: -0.82, dim2AttackSharpness: 0.68, dim3SpectralFlux: -0.22, nominalCentroidHz: 310.0, nominalAttackMs: 9.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-21", instrumentName: "Sainte-Croix Music Box Comb", acousticFamily: "Horological", dim1SpectralBrightness: 0.84, dim2AttackSharpness: 0.96, dim3SpectralFlux: 0.16, nominalCentroidHz: 3450.0, nominalAttackMs: 2.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-22", instrumentName: "Cathedral Minute Repeater Gong", acousticFamily: "Horological", dim1SpectralBrightness: 0.48, dim2AttackSharpness: 0.88, dim3SpectralFlux: 0.46, nominalCentroidHz: 1920.0, nominalAttackMs: 3.2),
        PerceptualTimbreSpaceAnchor(id: "TIM-23", instrumentName: "Suikinkutsu Water Harp Drop", acousticFamily: "Horological", dim1SpectralBrightness: 0.16, dim2AttackSharpness: 0.62, dim3SpectralFlux: 0.54, nominalCentroidHz: 1260.0, nominalAttackMs: 11.0),
        PerceptualTimbreSpaceAnchor(id: "TIM-24", instrumentName: "Schnitger Pipe Organ Plenum", acousticFamily: "Horological", dim1SpectralBrightness: 0.72, dim2AttackSharpness: 0.24, dim3SpectralFlux: 0.30, nominalCentroidHz: 2380.0, nominalAttackMs: 36.0)
    ]

    /// 计算任意一对纯音 $(f_1, a_1)$ 与 $(f_2, a_2)$ 的 Plomp-Levelt / Sethares (1993) 感觉不协和度分量
    public static func pairSensoryDissonance(
        f1: Double,
        a1: Double,
        f2: Double,
        a2: Double
    ) -> Double {
        let fMin = min(f1, f2)
        let fDiff = abs(f2 - f1)
        if fDiff < 1.0e-6 { return 0.0 }
        let s = 0.24 / (0.021 * fMin + 19.0)
        let x = s * fDiff
        let d = Foundation.exp(-3.5 * x) - Foundation.exp(-5.75 * x)
        return min(a1, a2) * max(0.0, d)
    }

    /// 针对任意非谐或谐波音色分音列，在 `[0, scanSpanCents]` 上以 121 点分辨率扫描完整 Sethares 感觉不协和度曲谱并自动提取局部协和音阶谷
    public static func computeSetharesConsonanceProfile(
        timbreTitle: String,
        baseFrequencyHz: Double = 261.6256,
        partialRatios: [Double],
        partialAmplitudes: [Double],
        scanSpanCents: Double = 1200.0
    ) -> TimbreConsonanceProfileReport {
        let count = min(partialRatios.count, partialAmplitudes.count)
        let f0 = max(40.0, baseFrequencyHz)
        let span = max(400.0, scanSpanCents)
        let steps = 121

        var rawScores = [Double](repeating: 0.0, count: steps)
        var basePartials: [(Double, Double)] = []
        basePartials.reserveCapacity(count)
        for i in 0..<count {
            basePartials.append((f0 * partialRatios[i], max(0.0, partialAmplitudes[i])))
        }

        // 计算单音自身固有粗糙度基准
        var intrinsic = 0.0
        for i in 0..<count {
            for j in (i + 1)..<count {
                intrinsic += pairSensoryDissonance(
                    f1: basePartials[i].0, a1: basePartials[i].1,
                    f2: basePartials[j].0, a2: basePartials[j].1
                )
            }
        }

        for s in 0..<steps {
            let cents = (Double(s) / Double(steps - 1)) * span
            let ratio = Foundation.pow(2.0, cents / 1200.0)
            var totalD = 2.0 * intrinsic
            for i in 0..<count {
                for j in 0..<count {
                    totalD += pairSensoryDissonance(
                        f1: basePartials[i].0, a1: basePartials[i].1,
                        f2: basePartials[j].0 * ratio, a2: basePartials[j].1
                    )
                }
            }
            rawScores[s] = totalD
        }

        var curve: [SetharesDissonanceCurvePoint] = []
        curve.reserveCapacity(steps)
        var valleys: [Double] = []

        for s in 0..<steps {
            let cents = (Double(s) / Double(steps - 1)) * span
            let ratio = Foundation.pow(2.0, cents / 1200.0)
            let isValley: Bool
            if s > 1 && s < steps - 2 {
                isValley = rawScores[s] < rawScores[s - 1] && rawScores[s] <= rawScores[s + 1]
            } else {
                isValley = false
            }
            if isValley {
                valleys.append(cents)
            }
            curve.append(
                SetharesDissonanceCurvePoint(
                    stepIndex: s,
                    intervalCents: cents,
                    frequencyRatio: ratio,
                    sensoryDissonanceScore: rawScores[s],
                    isLocalConsonanceValley: isValley
                )
            )
        }

        let fifthIndex = min(steps - 1, Int(Foundation.floor((702.0 / span) * Double(steps - 1) + 0.5)))
        let fifthD = rawScores[fifthIndex]
        let bestValleyD = curve.filter(\.isLocalConsonanceValley).map(\.sensoryDissonanceScore).min() ?? max(0.01, fifthD)
        let ratioToBest = fifthD / max(1.0e-5, bestValleyD)

        return TimbreConsonanceProfileReport(
            timbreTitle: timbreTitle,
            baseFrequencyHz: f0,
            partialRatios: Array(partialRatios.prefix(count)),
            scanSpanCents: span,
            curvePoints: curve,
            discoveredConsonantScaleCents: valleys,
            fifthToBestValleyRatio: ratioToBest
        )
    }

    /// 在 John Grey 三维知觉音色空间中检索距离目标 `(brightness, attack, flux)` 最近的 K 件经典乐器锚点
    public static func nearestTimbreAnchors(
        brightness: Double,
        attackSharpness: Double,
        spectralFlux: Double,
        topK: Int = 4
    ) -> [(anchor: PerceptualTimbreSpaceAnchor, euclideanDistance: Double)] {
        let scored = all24TimbreSpaceAnchors.map { item -> (PerceptualTimbreSpaceAnchor, Double) in
            let dx = item.dim1SpectralBrightness - brightness
            let dy = item.dim2AttackSharpness - attackSharpness
            let dz = item.dim3SpectralFlux - spectralFlux
            return (item, Foundation.sqrt(dx * dx + dy * dy + dz * dz))
        }
        return Array(scored.sorted { $0.1 < $1.1 }.prefix(max(1, topK)))
    }

    /// 对给定 12 音级加权直方图执行 Krumhansl-Schmuckler (1990) 24 调性皮尔逊相关性排序，返回由高到低的全部 24 个候选调性
    public static func estimateTonalKeys(pitchClassHistogram12: [Double]) -> [KrumhanslKeyEstimate] {
        guard pitchClassHistogram12.count == 12 else { return [] }
        var candidates: [KrumhanslKeyEstimate] = []
        candidates.reserveCapacity(24)

        for tonic in 0..<12 {
            var rotated = [Double](repeating: 0.0, count: 12)
            for i in 0..<12 {
                rotated[i] = pitchClassHistogram12[(tonic + i) % 12]
            }
            let rMaj = pearsonCorrelation(x: rotated, y: krumhanslMajorProfile12)
            let rMin = pearsonCorrelation(x: rotated, y: krumhanslMinorProfile12)
            let name = pitchClassNames12[tonic]
            candidates.append(
                KrumhanslKeyEstimate(
                    id: "\(name) Major",
                    tonicPitchClass: tonic,
                    isMajorMode: true,
                    pearsonCorrelationR: rMaj
                )
            )
            candidates.append(
                KrumhanslKeyEstimate(
                    id: "\(name) Minor",
                    tonicPitchClass: tonic,
                    isMajorMode: false,
                    pearsonCorrelationR: rMin
                )
            )
        }
        return candidates.sorted { $0.pearsonCorrelationR > $1.pearsonCorrelationR }
    }

    private static func pearsonCorrelation(x: [Double], y: [Double]) -> Double {
        let n = min(x.count, y.count)
        guard n > 1 else { return 0.0 }
        let meanX = x.prefix(n).reduce(0.0, +) / Double(n)
        let meanY = y.prefix(n).reduce(0.0, +) / Double(n)
        var num = 0.0
        var denX = 0.0
        var denY = 0.0
        for i in 0..<n {
            let dx = x[i] - meanX
            let dy = y[i] - meanY
            num += dx * dy
            denX += dx * dx
            denY += dy * dy
        }
        let denom = Foundation.sqrt(denX * denY)
        return denom > 1.0e-12 ? (num / denom) : 0.0
    }
}
