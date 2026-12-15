import Foundation

/// 【职责说明】：描述 Iannis Xenakis 残差类音筛（Sieve Theory）的基本同余子句 `M_i + r_i`（即所有满足 `n ≡ r_i (mod M_i)` 的整数音高或节拍网格点）。
/// 【设计模式】：同余残差值对象（Modulo Residual Class Clause）。
/// 【设计原则】：遵循值类型不可变性原则，确保模数严格为正整数以避免除零异常。
public struct XenakisResidualClause: Hashable, Sendable {
    /// 模数 M（周期步长，强制 >= 1）
    public let modulus: Int
    /// 余数 r（相位偏移，自动规范化至 0 ..< modulus）
    public let residue: Int
    /// 是否对该同余类取逻辑补集（NOT）
    public let isComplemented: Bool

    /// 构造单个 Xenakis 同余残差类子句
    public init(modulus: Int, residue: Int, isComplemented: Bool = false) {
        let safeMod = max(1, modulus)
        let normRes = ((residue % safeMod) + safeMod) % safeMod
        self.modulus = safeMod
        self.residue = normRes
        self.isComplemented = isComplemented
    }

    /// 判定给定整数格点 n 是否落入当前同余残差类
    public func matches(_ value: Int) -> Bool {
        let rem = ((value % modulus) + modulus) % modulus
        let raw = (rem == residue)
        return isComplemented ? !raw : raw
    }

    /// 经典 Xenakis 符号记法（例如 "3_1" 或 "~4_0"）
    public var canonicalNotation: String {
        let prefix = isComplemented ? "~" : ""
        return "\(prefix)\(modulus)_\(residue)"
    }
}

/// 【职责说明】：以析取范式（DNF：交集项的并集）表达任意 Xenakis 布尔音筛公式，支持周期最小公倍数求解、音阶步长分布统计与回文对称性审计。
/// 【设计模式】：组合布尔音筛表达式值对象（Disjunctive Normal Form Sieve Formula）。
/// 【设计原则】：遵循单一职责原则（SRP），将符号音筛定义与网格求值解耦。
public struct XenakisBooleanSieveFormula: Identifiable, Sendable {
    /// 音筛档案编号（XEN-01 .. XEN-08）
    public let id: String
    /// 英文标题（含历史作品出处）
    public let title: String
    /// 析取范式项数组：外层数组为并集（UNION），内层数组为交集（INTERSECTION）
    public let unionOfIntersections: [[XenakisResidualClause]]
    /// 纯英文作曲学注解
    public let compositionalNote: String

    /// 构造析取范式布尔音筛
    public init(
        id: String,
        title: String,
        unionOfIntersections: [[XenakisResidualClause]],
        compositionalNote: String
    ) {
        self.id = id
        self.title = title
        self.unionOfIntersections = unionOfIntersections
        self.compositionalNote = compositionalNote
    }

    /// 判定整数格点 n 是否被当前布尔音筛激活
    public func evaluatesTrue(at n: Int) -> Bool {
        for conjunction in unionOfIntersections {
            if conjunction.isEmpty { continue }
            var allPass = true
            for clause in conjunction {
                if !clause.matches(n) {
                    allPass = false
                    break
                }
            }
            if allPass {
                return true
            }
        }
        return false
    }
}

/// 【职责说明】：汇总 Xenakis 音筛在给定范围的激活格点、理论最小周期、相邻步长序列、回文对称判定与网格密度。
/// 【设计模式】：音筛求值只读快照（Immutable Xenakis Sieve Evaluation Report）。
/// 【设计原则】：保持纯值语义，供天文台音筛可视化与单元测试直接验证。
public struct XenakisSieveEvaluationReport: Sendable {
    /// 音筛编号
    public let sieveID: String
    /// 音筛理论最小公倍数周期 P
    public let theoreticalPeriod: Int
    /// 在扫描区间内被音筛激活的整数格点列表
    public let activeLatticePoints: [Int]
    /// 相邻激活格点之间的步长间隔序列
    public let stepIntervals: [Int]
    /// 格点激活密度（激活数 / 扫描总长）
    public let activationDensity: Double
    /// 步长序列在单周期内是否构成对称回文
    public let isIntervalPalindrome: Bool
    /// 标准 Xenakis 逻辑表达式字符串
    public let expressionText: String

    /// 构造 Xenakis 音筛求值报告
    public init(
        sieveID: String,
        theoreticalPeriod: Int,
        activeLatticePoints: [Int],
        stepIntervals: [Int],
        activationDensity: Double,
        isIntervalPalindrome: Bool,
        expressionText: String
    ) {
        self.sieveID = sieveID
        self.theoreticalPeriod = theoreticalPeriod
        self.activeLatticePoints = activeLatticePoints
        self.stepIntervals = stepIntervals
        self.activationDensity = activationDensity
        self.isIntervalPalindrome = isIntervalPalindrome
        self.expressionText = expressionText
    }
}

/// 【职责说明】：描述 Olivier Messiaen 七种有限移调调式（Modes of Limited Transposition）的半音集合、严格移调数目、色彩联想与不可逆回文节奏型。
/// 【设计模式】：梅西安有限移调调式档案值对象（Messiaen Limited Transposition Mode Entry）。
/// 【设计原则】：遵循值类型不可变性原则与纯英文界面文案要求。
public struct MessiaenLimitedModeEntry: Identifiable, Sendable {
    /// 调式序号（1..7）
    public let id: Int
    /// 调式英文标准名
    public let modeTitle: String
    /// 半音音级集合（0..11）
    public let pitchClasses: [Int]
    /// 理论独立移调总数（Mode 1=2, Mode 2=3, Mode 3=4, Modes 4-7=6）
    public let distinctTranspositionCount: Int
    /// 音阶步长对称周期（半音，例如 2, 3, 4, 6）
    public let symmetryPeriodSemitones: Int
    /// 梅西安联觉色彩描述（纯英文）
    public let synestheticColorNote: String

    /// 构造梅西安有限移调调式记录
    public init(
        id: Int,
        modeTitle: String,
        pitchClasses: [Int],
        distinctTranspositionCount: Int,
        symmetryPeriodSemitones: Int,
        synestheticColorNote: String
    ) {
        self.id = id
        self.modeTitle = modeTitle
        self.pitchClasses = pitchClasses
        self.distinctTranspositionCount = distinctTranspositionCount
        self.symmetryPeriodSemitones = symmetryPeriodSemitones
        self.synestheticColorNote = synestheticColorNote
    }
}

/// 【职责说明】：描述法国频谱主义（Gérard Grisey / Tristan Murail）FM/环形调制边带分音的频率、相对振幅、最接近四分之一音（24-EDO）管弦乐量化音高与音分残差。
/// 【设计模式】：频谱分音管弦乐量化条目（Spectral Orchestration Partial Entry）。
/// 【设计原则】：保持纯数学数据表示，方便直接映射至微音律管弦乐总谱。
public struct SpectralOrchestrationPartial: Identifiable, Sendable {
    /// 分音序号（0..N-1）
    public let id: Int
    /// 边带阶次标签（例如 "fc + 2*fm" 或 "fc - 1*fm"）
    public let sidebandLabel: String
    /// 精确物理频率（Hz，自动折叠负频率为正值）
    public let frequencyHz: Double
    /// 归一化分音振幅权重（0..1）
    public let amplitudeWeight: Double
    /// 对应 12-TET 连续浮点 MIDI 音高
    public let exactMidiPitch: Double
    /// 四分之一音（24-EDO，0.5 半音步进）量化后的管弦乐谱 MIDI 音高
    public let quarterToneQuantizedMidi: Double
    /// 相对四分之一音记谱的残余微调偏差（音分，-25 .. +25）
    public let residualCentsError: Double

    /// 构造频谱管弦乐分音条目
    public init(
        id: Int,
        sidebandLabel: String,
        frequencyHz: Double,
        amplitudeWeight: Double,
        exactMidiPitch: Double,
        quarterToneQuantizedMidi: Double,
        residualCentsError: Double
    ) {
        self.id = id
        self.sidebandLabel = sidebandLabel
        self.frequencyHz = frequencyHz
        self.amplitudeWeight = amplitudeWeight
        self.exactMidiPitch = exactMidiPitch
        self.quarterToneQuantizedMidi = quarterToneQuantizedMidi
        self.residualCentsError = residualCentsError
    }
}

/// 【职责说明】：汇总法国频谱主义 FM/环形调制和声光谱、拉伸八度非谐度与四分之一音管弦乐化报告。
/// 【设计模式】：频谱和声分析只读快照（French Spectralism Harmony Report）。
/// 【设计原则】：遵循单一职责原则（SRP），确保管弦乐声部量化精度可验证。
public struct FrenchSpectralHarmonyReport: Sendable {
    /// 载波频率 fc（Hz）
    public let carrierHz: Double
    /// 调制频率 fm（Hz）
    public let modulatorHz: Double
    /// 载波与调制频率比（无理比产生钟鸣非谐频谱，有理比产生谐波频谱）
    public let cmRatio: Double
    /// 频率调制指数 I（决定贝塞尔边带展开宽度）
    public let modulationIndex: Double
    /// 频率拉伸系数 alpha（1.0 = 纯泛音列，>1.0 = 拉伸光谱，<1.0 = 压缩光谱）
    public let spectralStretchExponent: Double
    /// 生成并按频率升序排列的频谱管弦乐分音列表
    public let orchestratedPartials: [SpectralOrchestrationPartial]
    /// 光谱谐波度指数（0 = 高度非谐金属簇，1 = 纯整数谐波列）
    public let harmonicityIndex: Double
    /// 四分之一音量化平均绝对误差（音分）
    public let meanQuarterToneErrorCents: Double

    /// 构造法国频谱主义和声分析报告
    public init(
        carrierHz: Double,
        modulatorHz: Double,
        cmRatio: Double,
        modulationIndex: Double,
        spectralStretchExponent: Double,
        orchestratedPartials: [SpectralOrchestrationPartial],
        harmonicityIndex: Double,
        meanQuarterToneErrorCents: Double
    ) {
        self.carrierHz = carrierHz
        self.modulatorHz = modulatorHz
        self.cmRatio = cmRatio
        self.modulationIndex = modulationIndex
        self.spectralStretchExponent = spectralStretchExponent
        self.orchestratedPartials = orchestratedPartials
        self.harmonicityIndex = harmonicityIndex
        self.meanQuarterToneErrorCents = meanQuarterToneErrorCents
    }
}

/// 【职责说明】：汇总 6 状态遍历马尔可夫链随机作曲引擎的稳态概率分布、香农转移熵与确定性生成乐句序列。
/// 【设计模式】：随机马尔可夫作曲快照（Stochastic Markov Composition Report）。
/// 【设计原则】：使用确定性 SplitMix64 伪随机生成器，杜绝跨平台非确定性漂移。
public struct MarkovStochasticPhraseReport: Sendable {
    /// 6 状态稳态平稳分布向量（概率之和严格为 1.0）
    public let stationaryDistribution6: [Double]
    /// 转移矩阵平均香农条件熵（bits/step，越高越具不可预测性）
    public let transitionEntropyBits: Double
    /// 确定性生成的 32 步状态轨迹（值域 0..5）
    public let generatedStateSequence32: [Int]
    /// 各状态在 32 步序列中的实测出现频次
    public let observedStateCounts6: [Int]

    /// 构造马尔可夫随机作曲分析报告
    public init(
        stationaryDistribution6: [Double],
        transitionEntropyBits: Double,
        generatedStateSequence32: [Int],
        observedStateCounts6: [Int]
    ) {
        self.stationaryDistribution6 = stationaryDistribution6
        self.transitionEntropyBits = transitionEntropyBits
        self.generatedStateSequence32 = generatedStateSequence32
        self.observedStateCounts6 = observedStateCounts6
    }
}

/// 【职责说明】：集成 20 世纪先锋数理作曲四大引擎：Iannis Xenakis 布尔残差音筛求解器、Olivier Messiaen 7 种有限移调调式与不可逆回文节奏引擎、Gérard Grisey/Tristan Murail 频谱主义 FM 管弦乐量化器及遍历马尔可夫随机作曲机。
/// 【设计模式】：算法作曲与频谱和声求解门面（Algorithmic Composition & Spectral Harmony Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与纯函数无状态约束，全部数学性质可通过单元测试严格断言。
public enum XenakisSievesAndSpectralHarmonyEngine {
    /// 8 组历史经典 Xenakis 布尔残差音筛全集（XEN-01 .. XEN-08）
    public static let canonicalXenakisSieves: [XenakisBooleanSieveFormula] = [
        XenakisBooleanSieveFormula(
            id: "XEN-01",
            title: "Major Diatonic Sieve (Formalized Music)",
            unionOfIntersections: [
                [XenakisResidualClause(modulus: 3, residue: 2, isComplemented: true), XenakisResidualClause(modulus: 4, residue: 0)],
                [XenakisResidualClause(modulus: 3, residue: 1, isComplemented: true), XenakisResidualClause(modulus: 4, residue: 1)],
                [XenakisResidualClause(modulus: 3, residue: 2), XenakisResidualClause(modulus: 4, residue: 2)],
                [XenakisResidualClause(modulus: 3, residue: 0, isComplemented: true), XenakisResidualClause(modulus: 4, residue: 3)]
            ],
            compositionalNote: "Xenakis's iconic mod-3 & mod-4 Boolean reconstruction of the 7-note diatonic major scale."
        ),
        XenakisBooleanSieveFormula(
            id: "XEN-02",
            title: "Jonchaies Pelog-Inspired Sieve",
            unionOfIntersections: [
                [XenakisResidualClause(modulus: 12, residue: 0)],
                [XenakisResidualClause(modulus: 12, residue: 2)],
                [XenakisResidualClause(modulus: 12, residue: 3)],
                [XenakisResidualClause(modulus: 12, residue: 6)],
                [XenakisResidualClause(modulus: 12, residue: 7)],
                [XenakisResidualClause(modulus: 12, residue: 9)],
                [XenakisResidualClause(modulus: 12, residue: 10)]
            ],
            compositionalNote: "Asymmetric non-octaviating modal kernel used in the monumental string opening of Jonchaies (1977)."
        ),
        XenakisBooleanSieveFormula(
            id: "XEN-03",
            title: "Nomos Alpha Symmetric Sieve",
            unionOfIntersections: [
                [XenakisResidualClause(modulus: 5, residue: 0)],
                [XenakisResidualClause(modulus: 7, residue: 0)],
                [XenakisResidualClause(modulus: 5, residue: 2), XenakisResidualClause(modulus: 7, residue: 4)]
            ],
            compositionalNote: "Period-35 coprime lattice spanning nearly three octaves without repeating identical pitch classes."
        ),
        XenakisBooleanSieveFormula(
            id: "XEN-04",
            title: "Octatonic Diminished Sieve (Mod 3)",
            unionOfIntersections: [
                [XenakisResidualClause(modulus: 3, residue: 0)],
                [XenakisResidualClause(modulus: 3, residue: 1)]
            ],
            compositionalNote: "Alternating 1-2 semitone symmetric lattice identical to Messiaen Mode 2."
        ),
        XenakisBooleanSieveFormula(
            id: "XEN-05",
            title: "Pleiades Six-Percussion Prime Lattice",
            unionOfIntersections: [
                [XenakisResidualClause(modulus: 11, residue: 0)],
                [XenakisResidualClause(modulus: 13, residue: 3)],
                [XenakisResidualClause(modulus: 7, residue: 2)]
            ],
            compositionalNote: "Triple-prime coprime rhythmic sieve generating quasi-aperiodic Sixxen polyrhythms (P = 1001)."
        ),
        XenakisBooleanSieveFormula(
            id: "XEN-06",
            title: "Mists Quarter-Tone Arborescence",
            unionOfIntersections: [
                [XenakisResidualClause(modulus: 4, residue: 0), XenakisResidualClause(modulus: 9, residue: 0, isComplemented: true)],
                [XenakisResidualClause(modulus: 6, residue: 3)],
                [XenakisResidualClause(modulus: 9, residue: 5)]
            ],
            compositionalNote: "Period-36 crystalline piano sieve yielding sparkling irregular arpeggiations."
        ),
        XenakisBooleanSieveFormula(
            id: "XEN-07",
            title: "Byzantine Chromatic Double-Harmonic",
            unionOfIntersections: [
                [XenakisResidualClause(modulus: 12, residue: 0)],
                [XenakisResidualClause(modulus: 12, residue: 1)],
                [XenakisResidualClause(modulus: 12, residue: 4)],
                [XenakisResidualClause(modulus: 12, residue: 5)],
                [XenakisResidualClause(modulus: 12, residue: 7)],
                [XenakisResidualClause(modulus: 12, residue: 8)],
                [XenakisResidualClause(modulus: 12, residue: 11)]
            ],
            compositionalNote: "Augmented-second Eastern Mediterranean symmetrical tetrachord sieve."
        ),
        XenakisBooleanSieveFormula(
            id: "XEN-08",
            title: "Fibonacci-Coprime 8 & 13 Sieve",
            unionOfIntersections: [
                [XenakisResidualClause(modulus: 8, residue: 0)],
                [XenakisResidualClause(modulus: 13, residue: 0)],
                [XenakisResidualClause(modulus: 8, residue: 5), XenakisResidualClause(modulus: 13, residue: 8)]
            ],
            compositionalNote: "Period-104 golden-ratio lattice balancing dense rhythmic bursts with expansive silences."
        )
    ]

    /// Olivier Messiaen 全部 7 种有限移调调式（Modes of Limited Transposition）
    public static let all7MessiaenLimitedModes: [MessiaenLimitedModeEntry] = [
        MessiaenLimitedModeEntry(
            id: 1,
            modeTitle: "Mode 1 (Whole-Tone Scale)",
            pitchClasses: [0, 2, 4, 6, 8, 10],
            distinctTranspositionCount: 2,
            symmetryPeriodSemitones: 2,
            synestheticColorNote: "Translucent floating haze with zero leading-tone pull."
        ),
        MessiaenLimitedModeEntry(
            id: 2,
            modeTitle: "Mode 2 (Octatonic / Diminished)",
            pitchClasses: [0, 1, 3, 4, 6, 7, 9, 10],
            distinctTranspositionCount: 3,
            symmetryPeriodSemitones: 3,
            synestheticColorNote: "Blue-violet stained-glass luminosity (Quartet for the End of Time)."
        ),
        MessiaenLimitedModeEntry(
            id: 3,
            modeTitle: "Mode 3 (9-Note Augmented-Third)",
            pitchClasses: [0, 2, 3, 4, 6, 7, 8, 10, 11],
            distinctTranspositionCount: 4,
            symmetryPeriodSemitones: 4,
            synestheticColorNote: "Orange-gold and milky-white radiant chordal towers."
        ),
        MessiaenLimitedModeEntry(
            id: 4,
            modeTitle: "Mode 4 (Tritone-Symmetric 8-Note)",
            pitchClasses: [0, 1, 2, 5, 6, 7, 8, 11],
            distinctTranspositionCount: 6,
            symmetryPeriodSemitones: 6,
            synestheticColorNote: "Deep violet with metallic silver reflections across the tritone axis."
        ),
        MessiaenLimitedModeEntry(
            id: 5,
            modeTitle: "Mode 5 (Sparse Tritone Hexachord)",
            pitchClasses: [0, 1, 5, 6, 7, 11],
            distinctTranspositionCount: 6,
            symmetryPeriodSemitones: 6,
            synestheticColorNote: "Stark open-fourth and semitone bell sonorities."
        ),
        MessiaenLimitedModeEntry(
            id: 6,
            modeTitle: "Mode 6 (Whole-Tone + Semitone Pair)",
            pitchClasses: [0, 2, 4, 5, 6, 8, 10, 11],
            distinctTranspositionCount: 6,
            symmetryPeriodSemitones: 6,
            synestheticColorNote: "Warm amber-gold pastoral shimmer blending Mode 1 and Mode 4."
        ),
        MessiaenLimitedModeEntry(
            id: 7,
            modeTitle: "Mode 7 (10-Note Chromatic Wing)",
            pitchClasses: [0, 1, 2, 3, 5, 6, 7, 8, 9, 11],
            distinctTranspositionCount: 6,
            symmetryPeriodSemitones: 6,
            synestheticColorNote: "Dense iridescent plumage framing two tritone-separated major-second gaps."
        )
    ]

    /// 计算两个正整数的最大公约数
    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let t = x % y
            x = y
            y = t
        }
        return max(1, x)
    }

    /// 计算两个正整数的最小公倍数（带溢出保护上限 100,000）
    private static func lcm(_ a: Int, _ b: Int) -> Int {
        let g = gcd(a, b)
        let prod = (a / g) * b
        return min(100_000, max(1, prod))
    }

    /// 求值指定 Xenakis 布尔音筛在 `[0, spanLength)` 内的激活格点、步长序列与周期对称性
    public static func evaluateXenakisSieve(
        formula: XenakisBooleanSieveFormula,
        spanLength: Int = 36
    ) -> XenakisSieveEvaluationReport {
        let safeSpan = min(256, max(12, spanLength))
        var period = 1
        var unionParts: [String] = []

        for conj in formula.unionOfIntersections {
            var interParts: [String] = []
            for clause in conj {
                period = lcm(period, clause.modulus)
                interParts.append(clause.canonicalNotation)
            }
            if !interParts.isEmpty {
                unionParts.append("(\(interParts.joined(separator: " & ")))")
            }
        }

        var points: [Int] = []
        points.reserveCapacity(safeSpan)
        for n in 0..<safeSpan {
            if formula.evaluatesTrue(at: n) {
                points.append(n)
            }
        }

        var intervals: [Int] = []
        if points.count >= 2 {
            intervals.reserveCapacity(points.count - 1)
            for i in 1..<points.count {
                intervals.append(points[i] - points[i - 1])
            }
        }

        // 检查单周期内（或扫描区间内）步长序列是否为回文对称
        let isPal: Bool
        if intervals.isEmpty {
            isPal = true
        } else {
            isPal = (intervals == intervals.reversed())
        }

        let density = Double(points.count) / Double(safeSpan)
        let expr = unionParts.joined(separator: " U ")

        return XenakisSieveEvaluationReport(
            sieveID: formula.id,
            theoreticalPeriod: period,
            activeLatticePoints: points,
            stepIntervals: intervals,
            activationDensity: density,
            isIntervalPalindrome: isPal,
            expressionText: expr
        )
    }

    /// 验证梅西安有限移调调式的实际独立移调数，并生成给定种子与中轴值的不可逆回文节奏（Non-Retrogradable Rhythm）
    public static func verifyMessiaenModeAndBuildPalindrome(
        mode: MessiaenLimitedModeEntry,
        rhythmLeftWing: [Int] = [3, 1, 2],
        centralAxisDuration: Int = 5
    ) -> (verifiedTranspositionCount: Int, nonRetrogradableRhythm: [Int], isStrictlyPalindromic: Bool) {
        let baseSet = Set(mode.pitchClasses.map { (($0 % 12) + 12) % 12 })
        var distinctSets: Set<Set<Int>> = []
        for t in 0..<12 {
            let shifted = Set(baseSet.map { ($0 + t) % 12 })
            distinctSets.insert(shifted)
        }
        let cleanedWing = rhythmLeftWing.map { max(1, $0) }
        let axis = max(1, centralAxisDuration)
        let palindrome = cleanedWing + [axis] + cleanedWing.reversed()
        return (distinctSets.count, palindrome, palindrome == palindrome.reversed())
    }

    /// 求解法国频谱主义 FM/环形调制光谱，计算贝塞尔边带权重并量化至管弦乐四分之一音（24-EDO）总谱
    public static func synthesizeSpectralOrchestration(
        carrierHz: Double = 110.0,
        modulatorHz: Double = 155.5635,
        modulationIndex: Double = 2.4,
        spectralStretchExponent: Double = 1.0,
        maxSidebandOrder: Int = 5
    ) -> FrenchSpectralHarmonyReport {
        let fc = min(2000.0, max(32.0, carrierHz))
        let fm = min(2000.0, max(12.0, modulatorHz))
        let modIdx = min(6.0, max(0.2, modulationIndex))
        let stretch = min(1.25, max(0.80, spectralStretchExponent))
        let maxK = min(8, max(2, maxSidebandOrder))

        var rawPartials: [(label: String, freq: Double, amp: Double)] = []
        // 用截断泰勒级数计算第一类贝塞尔函数 J_k(I) 的近似边带幅值
        func besselJApprox(order k: Int, x: Double) -> Double {
            let kf = Double(k)
            var sum = 0.0
            var factM = 1.0
            var factKM = 1.0
            for j in 1...max(1, k) {
                factKM *= Double(j)
            }
            if k == 0 { factKM = 1.0 }
            for m in 0..<8 {
                if m > 0 {
                    factM *= Double(m)
                    factKM *= Double(k + m)
                }
                let sign = (m % 2 == 0) ? 1.0 : -1.0
                let term = sign * pow(x * 0.5, 2.0 * Double(m) + kf) / (factM * factKM)
                sum += term
            }
            return abs(sum)
        }

        // k = 0 载波
        rawPartials.append(("fc", fc, max(0.05, besselJApprox(order: 0, x: modIdx))))
        for k in 1...maxK {
            let amp = besselJApprox(order: k, x: modIdx)
            guard amp > 0.025 else { continue }
            let kScaled = pow(Double(k), stretch)
            let upper = fc + kScaled * fm
            let lower = abs(fc - kScaled * fm)
            rawPartials.append(("fc+\(k)fm", upper, amp))
            if lower >= 28.0 {
                rawPartials.append(("|fc-\(k)fm|", lower, amp))
            }
        }

        rawPartials.sort { $0.freq < $1.freq }
        let maxAmp = max(1e-6, rawPartials.map(\.amp).max() ?? 1.0)

        var orchestrated: [SpectralOrchestrationPartial] = []
        orchestrated.reserveCapacity(rawPartials.count)
        var errSum = 0.0
        var harmonicProximitySum = 0.0
        let fLow = max(28.0, rawPartials.first?.freq ?? fc)

        for (idx, p) in rawPartials.enumerated() {
            let normAmp = p.amp / maxAmp
            let exactMidi = 69.0 + 12.0 * log2(max(16.0, p.freq) / 440.0)
            // 四分之一音（24-EDO）量化：乘以 2 取整再除以 2
            let qMidi = (exactMidi * 2.0).rounded() * 0.5
            let resCents = (exactMidi - qMidi) * 100.0
            errSum += abs(resCents)

            let ratioToLow = p.freq / fLow
            let nearestInt = max(1.0, round(ratioToLow))
            let dist = abs(ratioToLow - nearestInt) / nearestInt
            harmonicProximitySum += exp(-8.0 * dist)

            orchestrated.append(
                SpectralOrchestrationPartial(
                    id: idx,
                    sidebandLabel: p.label,
                    frequencyHz: p.freq,
                    amplitudeWeight: normAmp,
                    exactMidiPitch: exactMidi,
                    quarterToneQuantizedMidi: qMidi,
                    residualCentsError: resCents
                )
            )
        }

        let countD = Double(max(1, orchestrated.count))
        return FrenchSpectralHarmonyReport(
            carrierHz: fc,
            modulatorHz: fm,
            cmRatio: fc / fm,
            modulationIndex: modIdx,
            spectralStretchExponent: stretch,
            orchestratedPartials: orchestrated,
            harmonicityIndex: harmonicProximitySum / countD,
            meanQuarterToneErrorCents: errSum / countD
        )
    }

    /// 求解 6 状态遍历马尔可夫链稳态分布与香农转移熵，并利用确定性 SplitMix64 生成 32 步随机作曲乐句
    public static func runMarkovStochasticComposer(
        transitionMatrix6x6: [[Double]]? = nil,
        seed: UInt64 = 0x5845_4E41_4B49_5301
    ) -> MarkovStochasticPhraseReport {
        // 默认 6 状态遍历转移矩阵（模拟 Xenakis Analogique A 的 6 个声部密度幕）
        let defaultMat: [[Double]] = [
            [0.25, 0.35, 0.15, 0.10, 0.10, 0.05],
            [0.15, 0.25, 0.30, 0.15, 0.10, 0.05],
            [0.10, 0.15, 0.25, 0.25, 0.15, 0.10],
            [0.05, 0.10, 0.20, 0.30, 0.25, 0.10],
            [0.10, 0.10, 0.15, 0.20, 0.25, 0.20],
            [0.30, 0.15, 0.10, 0.10, 0.15, 0.20]
        ]

        // 行归一化确保严格随机矩阵
        let rawMat = (transitionMatrix6x6?.count == 6) ? (transitionMatrix6x6 ?? defaultMat) : defaultMat
        var mat: [[Double]] = []
        for r in 0..<6 {
            let row = rawMat[r].count == 6 ? rawMat[r] : defaultMat[r]
            let clamped = row.map { max(0.001, $0) }
            let sum = clamped.reduce(0.0, +)
            mat.append(clamped.map { $0 / sum })
        }

        // 幂迭代 40 步求解左特征向量稳态分布 pi = pi * P
        var pi = [Double](repeating: 1.0 / 6.0, count: 6)
        for _ in 0..<40 {
            var nextPi = [Double](repeating: 0.0, count: 6)
            for j in 0..<6 {
                var acc = 0.0
                for i in 0..<6 {
                    acc += pi[i] * mat[i][j]
                }
                nextPi[j] = acc
            }
            let norm = max(1e-9, nextPi.reduce(0.0, +))
            pi = nextPi.map { $0 / norm }
        }

        // 计算条件香农熵 H = - sum_i pi_i sum_j P_ij log2(P_ij)
        var entropy = 0.0
        for i in 0..<6 {
            var rowH = 0.0
            for j in 0..<6 {
                let p = mat[i][j]
                if p > 1e-9 {
                    rowH -= p * log2(p)
                }
            }
            entropy += pi[i] * rowH
        }

        // SplitMix64 确定性采样 32 步状态轨迹
        var rngState = seed
        func nextUnitDouble() -> Double {
            rngState &+= 0x9E37_79B9_7F4A_7C15
            var z = rngState
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            z = z ^ (z >> 31)
            return Double(z >> 11) / Double(1 << 53)
        }

        var seq: [Int] = []
        seq.reserveCapacity(32)
        var counts = [Int](repeating: 0, count: 6)
        var currentState = 0
        for _ in 0..<32 {
            seq.append(currentState)
            counts[currentState] += 1
            let u = nextUnitDouble()
            var cdf = 0.0
            var nextState = 5
            for j in 0..<6 {
                cdf += mat[currentState][j]
                if u <= cdf {
                    nextState = j
                    break
                }
            }
            currentState = nextState
        }

        return MarkovStochasticPhraseReport(
            stationaryDistribution6: pi,
            transitionEntropyBits: entropy,
            generatedStateSequence32: seq,
            observedStateCounts6: counts
        )
    }
}
