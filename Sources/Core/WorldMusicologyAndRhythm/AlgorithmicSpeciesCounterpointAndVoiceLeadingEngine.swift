import Foundation

/// 【职责说明】定义福克斯《通向帕纳索斯山之阶》（Gradus ad Parnassum, 1725）五类严格对位法分类。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分一比一、二比一、四比一、切分挂留与华彩对位的节奏比例。
public enum FuxCounterpointSpecies: Int, CaseIterable, Sendable, Codable {
    /// 第一类：音对音（Note against Note，1:1）。
    case firstSpecies = 1
    /// 第二类：二对一（Two Notes against One，2:1）。
    case secondSpecies = 2
    /// 第三类：四对一（Four Notes against One，4:1）。
    case thirdSpecies = 3
    /// 第四类：切分挂留（Syncopation & Suspensions）。
    case fourthSpecies = 4
    /// 第五类：华彩混合对位（Florid Counterpoint）。
    case fifthSpecies = 5

    /// 英文可读分类名称。
    public var displayName: String {
        switch self {
        case .firstSpecies:
            return "1st Species (1:1 Note against Note)"
        case .secondSpecies:
            return "2nd Species (2:1 Passing Tones)"
        case .thirdSpecies:
            return "3rd Species (4:1 Diminutions)"
        case .fourthSpecies:
            return "4th Species (Suspensions & Syncopation)"
        case .fifthSpecies:
            return "5th Species (Florid Counterpoint)"
        }
    }
}

/// 【职责说明】定义二声部进行中的四种古典对位运动形态。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】完备性原则：覆盖反向、斜向、同向与平行运动，便于独立性评分。
public enum VoiceMotionType: String, CaseIterable, Sendable, Codable {
    /// 反向进行（Contrary Motion，最高声部独立性）。
    case contrary
    /// 斜向进行（Oblique Motion，一声部保持而另一声部移动）。
    case oblique
    /// 同向非平行进行（Similar Motion）。
    case similar
    /// 平行进行（Parallel Motion，同向且音程不变）。
    case parallel
    /// 静止保持（Static Motion）。
    case staticHold
}

/// 【职责说明】封装单条对位法违规或警告诊断记录（例如平行五度、隐伏八度、增四度跳进未解决等）。
/// 【设计模式】诊断报告条目（Diagnostic DTO）。
/// 【设计原则】可解释性原则：精确指出发生违规的小节序号与纯英文乐理诊断说明。
public struct CounterpointViolationDiagnostic: Identifiable, Sendable, Codable, Equatable {
    /// 违规条目唯一标识。
    public let id: String
    /// 违规发生的小节索引（从 1 开始）。
    public let measureIndex: Int
    /// 违规代码（例如 "PARALLEL_FIFTH", "DIRECT_OCTAVE", "TRITONE_LEAP"）。
    public let ruleCode: String
    /// 违规扣分权重。
    public let penaltyPoints: Double
    /// 英文乐理说明。
    public let explanation: String

    /// 初始化对位法违规诊断记录。
    public init(
        id: String,
        measureIndex: Int,
        ruleCode: String,
        penaltyPoints: Double,
        explanation: String
    ) {
        self.id = id
        self.measureIndex = measureIndex
        self.ruleCode = ruleCode
        self.penaltyPoints = penaltyPoints
        self.explanation = explanation
    }
}

/// 【职责说明】封装二声部第一类对位法的完整 Fux 乐理评估报告。
/// 【设计模式】聚合评估报告对象（Evaluation Report DTO）。
/// 【设计原则】高内聚原则：汇总声部运动分布、协和度比例、违规清单与百分制综合得分。
public struct FirstSpeciesCounterpointAuditReport: Sendable, Codable, Equatable {
    /// 定旋律（Cantus Firmus）MIDI 音高序列。
    public let cantusFirmusMidi: [Int]
    /// 对位声部（Counterpoint）MIDI 音高序列。
    public let counterpointMidi: [Int]
    /// 反向与斜向进行占比（0.0 到 1.0，古典对位鼓励高于 0.55）。
    public let contraryAndObliqueRatio: Double
    /// 不完全协和音程（三度、六度）占比（0.0 到 1.0）。
    public let imperfectConsonanceRatio: Double
    /// 检出的全部违规记录。
    public let violations: [CounterpointViolationDiagnostic]
    /// 百分制 Fux 严格对位合规得分（0.0 到 100.0）。
    public let fuxComplianceScore: Double

    /// 初始化第一类对位法评估报告。
    public init(
        cantusFirmusMidi: [Int],
        counterpointMidi: [Int],
        contraryAndObliqueRatio: Double,
        imperfectConsonanceRatio: Double,
        violations: [CounterpointViolationDiagnostic],
        fuxComplianceScore: Double
    ) {
        self.cantusFirmusMidi = cantusFirmusMidi
        self.counterpointMidi = counterpointMidi
        self.contraryAndObliqueRatio = contraryAndObliqueRatio
        self.imperfectConsonanceRatio = imperfectConsonanceRatio
        self.violations = violations
        self.fuxComplianceScore = fuxComplianceScore
    }
}

/// 【职责说明】封装十二音列（12-Tone Serialism）12×12 矩阵（原型 P、倒影 I、逆行 R、逆行倒影 RI）与六音群组合性审计。
/// 【设计模式】领域聚合根模式（Domain Aggregate）。
/// 【设计原则】群论对称性原则：验证音列是否为 0..11 的严格双射排列，并检测勋伯格 I-组合性。
public struct TwelveToneRowMatrixReport: Sendable, Codable, Equatable {
    /// 初始原型音列 $P_0$（12 个不重复音级 0..11）。
    public let primeZeroRow: [Int]
    /// 12×12 标准十二音矩阵（行主序，第 $r$ 行为 $P_{I_0[r]}$，第 $c$ 列为 $I_{P_0[c]}$）。
    public let matrix12x12: [[Int]]
    /// 是否为全音程音列（All-Interval Row，相邻 11 个有向半音程恰好遍历 1..11）。
    public let isAllIntervalRow: Bool
    /// 是否具备勋伯格反演六音群组合性（Hexachordal Inversional Combinatoriality）。
    public let hasInversionalHexachordalCombinatoriality: Bool
    /// 满足反演组合性的转位索引 $n$（若不存在则为 nil）。
    public let combinatorialInversionIndex: Int?
    /// 对称半音音程分布（1 至 6 半音的计数数组）。
    public let adjacentIntervalClassHistogram: [Int]

    /// 初始化十二音矩阵报告。
    public init(
        primeZeroRow: [Int],
        matrix12x12: [[Int]],
        isAllIntervalRow: Bool,
        hasInversionalHexachordalCombinatoriality: Bool,
        combinatorialInversionIndex: Int?,
        adjacentIntervalClassHistogram: [Int]
    ) {
        self.primeZeroRow = primeZeroRow
        self.matrix12x12 = matrix12x12
        self.isAllIntervalRow = isAllIntervalRow
        self.hasInversionalHexachordalCombinatoriality = hasInversionalHexachordalCombinatoriality
        self.combinatorialInversionIndex = combinatorialInversionIndex
        self.adjacentIntervalClassHistogram = adjacentIntervalClassHistogram
    }
}

/// 【职责说明】封装 Tymoczko 几何声部进行（Voice-Leading Orbifold）在两个和弦间的最小 $L_1$/$L_2$ 映射结果。
/// 【设计模式】优化结果对象（Optimization Result DTO）。
/// 【设计原则】几何不变性原则：在圆周 $\mathbb{R}/12\mathbb{Z}$ 上计算最短有向半音位移并保持平滑声部连接。
public struct OptimalVoiceLeadingMapping: Sendable, Codable, Equatable {
    /// 源和弦音级集合（0..11）。
    public let sourcePitchClasses: [Int]
    /// 目标和弦经最优配对重排后的音级序列。
    public let matchedTargetPitchClasses: [Int]
    /// 各声部最短有向半音位移（范围 -6 到 +6）。
    public let signedSemitoneDisplacements: [Int]
    /// 声部进行曼哈顿距离 $L_1 = \sum |d_i|$（总半音移动步数）。
    public let manhattanDistanceL1: Double
    /// 声部进行欧几里得距离 $L_2 = \sqrt{\sum d_i^2}$。
    public let euclideanDistanceL2: Double
    /// 是否为纯平稳半音连接（最大单声部移动不超过 2 半音）。
    public let isParsimonious: Bool

    /// 初始化最优声部进行映射结果。
    public init(
        sourcePitchClasses: [Int],
        matchedTargetPitchClasses: [Int],
        signedSemitoneDisplacements: [Int],
        manhattanDistanceL1: Double,
        euclideanDistanceL2: Double,
        isParsimonious: Bool
    ) {
        self.sourcePitchClasses = sourcePitchClasses
        self.matchedTargetPitchClasses = matchedTargetPitchClasses
        self.signedSemitoneDisplacements = signedSemitoneDisplacements
        self.manhattanDistanceL1 = manhattanDistanceL1
        self.euclideanDistanceL2 = euclideanDistanceL2
        self.isParsimonious = isParsimonious
    }
}

/// 【职责说明】算法严格对位法（Fux Species Counterpoint）、十二音列矩阵与 Tymoczko 最小声部进行求解引擎。
/// 【设计模式】无状态领域音乐理论引擎（Stateless Music Theory Engine）。
/// 【设计原则】确定性算法原则：提供可验证的对位法审计、动态规划第一类对位生成、十二音组合性检测与最短圆周声部进行。
public enum AlgorithmicSpeciesCounterpointAndVoiceLeadingEngine: Sendable {
    /// 经典 Fux《通向帕纳索斯山之阶》多利亚调式定旋律（D4 为主音的 MIDI 音高序列）。
    public static let canonicalFuxDorianCantusFirmus: [Int] = [
        62, 65, 64, 62, 67, 65, 69, 67, 65, 64, 62
    ]

    /// 著名历史十二音列预设库（勋伯格 Op.25、韦伯恩 Op.24、贝尔格小提琴协奏曲、全音程音列）。
    public static let historicalTwelveToneRows: [(title: String, row: [Int])] = [
        ("Schoenberg Suite Op. 25", [4, 5, 7, 1, 6, 3, 8, 2, 11, 0, 9, 10]),
        ("Webern Concerto Op. 24", [11, 10, 2, 3, 7, 6, 8, 4, 5, 0, 1, 9]),
        ("Berg Violin Concerto", [7, 10, 2, 6, 9, 0, 4, 8, 11, 1, 3, 5]),
        ("Klein Mutterakkord (All-Interval)", [0, 11, 7, 4, 2, 9, 3, 8, 10, 1, 5, 6])
    ]

    /// 对给定的定旋律与对位声部执行 Fux 第一类严格对位法全量规则审计。
    public static func auditFirstSpeciesCounterpoint(
        cantusFirmusMidi: [Int],
        counterpointMidi: [Int]
    ) -> FirstSpeciesCounterpointAuditReport {
        let count = min(cantusFirmusMidi.count, counterpointMidi.count)
        guard count >= 2 else {
            return FirstSpeciesCounterpointAuditReport(
                cantusFirmusMidi: cantusFirmusMidi,
                counterpointMidi: counterpointMidi,
                contraryAndObliqueRatio: 0.0,
                imperfectConsonanceRatio: 0.0,
                violations: [],
                fuxComplianceScore: 0.0
            )
        }

        let cf = Array(cantusFirmusMidi.prefix(count))
        let cp = Array(counterpointMidi.prefix(count))
        var violations: [CounterpointViolationDiagnostic] = []
        var contraryOrObliqueCount = 0
        var imperfectCount = 0

        for i in 0..<count {
            let interval = abs(cp[i] - cf[i])
            let simpleInterval = interval % 12

            // 检查纵向协和性（第一类只允许 0, 3, 4, 7, 8, 9 半音）
            let isPerfect = (simpleInterval == 0 || simpleInterval == 7)
            let isImperfect = (simpleInterval == 3 || simpleInterval == 4 || simpleInterval == 8 || simpleInterval == 9)
            if isImperfect {
                imperfectCount += 1
            } else if !isPerfect {
                violations.append(
                    CounterpointViolationDiagnostic(
                        id: "diss_\(i)",
                        measureIndex: i + 1,
                        ruleCode: "VERTICAL_DISSONANCE",
                        penaltyPoints: 18.0,
                        explanation: "Vertical interval of \(simpleInterval) semitones is dissonant in 1st species."
                    )
                )
            }

            // 首尾小节必须使用完全协和（同度、五度或八度）
            if (i == 0 || i == count - 1) && !isPerfect {
                violations.append(
                    CounterpointViolationDiagnostic(
                        id: "cadence_\(i)",
                        measureIndex: i + 1,
                        ruleCode: "IMPERFECT_BOUNDARY",
                        penaltyPoints: 15.0,
                        explanation: "Opening and closing measures must form a perfect unison, fifth, or octave."
                    )
                )
            }

            if i > 0 {
                let dCf = cf[i] - cf[i - 1]
                let dCp = cp[i] - cp[i - 1]
                let prevSimple = abs(cp[i - 1] - cf[i - 1]) % 12
                let motion = classifyVoiceMotion(deltaLower: dCf, deltaUpper: dCp)

                if motion == .contrary || motion == .oblique {
                    contraryOrObliqueCount += 1
                }

                // 禁止平行五度与平行八度
                if motion == .parallel && isPerfect && prevSimple == simpleInterval {
                    let name = simpleInterval == 7 ? "PARALLEL_FIFTH" : "PARALLEL_OCTAVE"
                    violations.append(
                        CounterpointViolationDiagnostic(
                            id: "par_\(i)",
                            measureIndex: i + 1,
                            ruleCode: name,
                            penaltyPoints: 25.0,
                            explanation: "Forbidden parallel perfect \(simpleInterval == 7 ? "fifth" : "octave") motion."
                        )
                    )
                }

                // 禁止同向跳进进入完全协和（隐伏五/八度）
                if motion == .similar && isPerfect && abs(dCp) > 2 {
                    violations.append(
                        CounterpointViolationDiagnostic(
                            id: "direct_\(i)",
                            measureIndex: i + 1,
                            ruleCode: "DIRECT_PERFECT_CONSONANCE",
                            penaltyPoints: 12.0,
                            explanation: "Direct motion by leap into a perfect consonance undermines voice independence."
                        )
                    )
                }

                // 禁止增四度旋律跳进
                if abs(dCp) == 6 {
                    violations.append(
                        CounterpointViolationDiagnostic(
                            id: "tritone_\(i)",
                            measureIndex: i + 1,
                            ruleCode: "MELODIC_TRITONE_LEAP",
                            penaltyPoints: 14.0,
                            explanation: "Direct melodic tritone leap (diabolus in musica) is prohibited."
                        )
                    )
                }
            }
        }

        let totalTransitions = max(1, count - 1)
        let indepRatio = Double(contraryOrObliqueCount) / Double(totalTransitions)
        let imperfRatio = Double(imperfectCount) / Double(count)
        let totalPenalty = violations.reduce(0.0) { $0 + $1.penaltyPoints }
        let score = max(0.0, min(100.0, 100.0 - totalPenalty))

        return FirstSpeciesCounterpointAuditReport(
            cantusFirmusMidi: cf,
            counterpointMidi: cp,
            contraryAndObliqueRatio: indepRatio,
            imperfectConsonanceRatio: imperfRatio,
            violations: violations,
            fuxComplianceScore: score
        )
    }

    /// 使用确定性动态规划为任意定旋律生成高分上方第一类严格对位声部。
    public static func synthesizeOptimalFirstSpeciesAbove(
        cantusFirmusMidi: [Int]
    ) -> [Int] {
        guard let firstCf = cantusFirmusMidi.first else { return [] }
        let n = cantusFirmusMidi.count
        if n == 1 { return [firstCf + 12] }

        // 候选纵向协和音程（上方 3, 4, 7, 8, 9, 12, 15, 16 半音）
        let allowedIntervals = [3, 4, 7, 8, 9, 12, 15, 16]
        let boundaryIntervals = [7, 12]

        var candidatesByStep: [[Int]] = []
        for idx in 0..<n {
            let intervals = (idx == 0 || idx == n - 1) ? boundaryIntervals : allowedIntervals
            candidatesByStep.append(intervals.map { cantusFirmusMidi[idx] + $0 })
        }

        var dpCost = candidatesByStep.map { Array(repeating: 1e9, count: $0.count) }
        var parentIdx = candidatesByStep.map { Array(repeating: 0, count: $0.count) }

        for c in 0..<candidatesByStep[0].count {
            dpCost[0][c] = (candidatesByStep[0][c] - cantusFirmusMidi[0] == 12) ? 0.0 : 1.5
        }

        for i in 1..<n {
            let dCf = cantusFirmusMidi[i] - cantusFirmusMidi[i - 1]
            for cCurr in 0..<candidatesByStep[i].count {
                let noteCurr = candidatesByStep[i][cCurr]
                let simpleCurr = abs(noteCurr - cantusFirmusMidi[i]) % 12
                let isPerfCurr = (simpleCurr == 0 || simpleCurr == 7)

                for cPrev in 0..<candidatesByStep[i - 1].count {
                    let notePrev = candidatesByStep[i - 1][cPrev]
                    let dCp = noteCurr - notePrev
                    let simplePrev = abs(notePrev - cantusFirmusMidi[i - 1]) % 12
                    let motion = classifyVoiceMotion(deltaLower: dCf, deltaUpper: dCp)

                    var stepCost = 0.0
                    // 重罚平行五八度与增四度跳进
                    if motion == .parallel && isPerfCurr && simpleCurr == simplePrev {
                        stepCost += 120.0
                    }
                    if motion == .similar && isPerfCurr && abs(dCp) > 2 {
                        stepCost += 45.0
                    }
                    if abs(dCp) == 6 || abs(dCp) > 9 {
                        stepCost += 60.0
                    }
                    // 鼓励级进与反向进行
                    stepCost += Double(abs(dCp)) * 1.4
                    if motion == .contrary {
                        stepCost -= 2.2
                    } else if motion == .oblique {
                        stepCost -= 1.0
                    }
                    if !isPerfCurr && i > 0 && i < n - 1 {
                        stepCost -= 1.2
                    }
                    if dCp == 0 {
                        stepCost += 4.0
                    }

                    let candidateTotal = dpCost[i - 1][cPrev] + stepCost
                    if candidateTotal < dpCost[i][cCurr] {
                        dpCost[i][cCurr] = candidateTotal
                        parentIdx[i][cCurr] = cPrev
                    }
                }
            }
        }

        var bestLast = 0
        for c in 1..<dpCost[n - 1].count where dpCost[n - 1][c] < dpCost[n - 1][bestLast] {
            bestLast = c
        }

        var result = Array(repeating: 0, count: n)
        var cursor = bestLast
        for i in stride(from: n - 1, through: 0, by: -1) {
            result[i] = candidatesByStep[i][cursor]
            cursor = parentIdx[i][cursor]
        }
        return result
    }

    /// 构造标准 12×12 十二音矩阵并检验全音程性质与勋伯格反演六音群组合性。
    public static func buildTwelveToneRowMatrix(primeRow: [Int]) -> TwelveToneRowMatrixReport {
        // 规范化输入为 0..11 的双射排列
        var seen: Set<Int> = []
        var cleanRow: [Int] = []
        for pc in primeRow {
            let modPc = ((pc % 12) + 12) % 12
            if !seen.contains(modPc) {
                seen.insert(modPc)
                cleanRow.append(modPc)
            }
        }
        for fallback in 0..<12 where !seen.contains(fallback) {
            cleanRow.append(fallback)
        }

        let p0 = cleanRow[0]
        let i0Row = cleanRow.map { ((2 * p0 - $0) % 12 + 12) % 12 }

        var matrix: [[Int]] = []
        matrix.reserveCapacity(12)
        for r in 0..<12 {
            let shift = ((i0Row[r] - p0) % 12 + 12) % 12
            let row = cleanRow.map { ($0 + shift) % 12 }
            matrix.append(row)
        }

        var directedIntervals: Set<Int> = []
        var icHistogram = Array(repeating: 0, count: 6)
        for idx in 0..<11 {
            let diff = ((cleanRow[idx + 1] - cleanRow[idx]) % 12 + 12) % 12
            directedIntervals.insert(diff)
            let ic = min(diff, 12 - diff)
            if ic >= 1 && ic <= 6 {
                icHistogram[ic - 1] += 1
            }
        }

        let isAllInterval = (directedIntervals.count == 11 && !directedIntervals.contains(0))

        // 检测六音群反演组合性：前六音与某 I_n 的前六音互不相交（并集为全部 12 音级）
        let firstHexachord = Set(cleanRow.prefix(6))
        var combinatorialIndex: Int?
        for n in 0..<12 {
            let invertedHex = Set(cleanRow.prefix(6).map { ((n - $0) % 12 + 12) % 12 })
            if firstHexachord.isDisjoint(with: invertedHex) {
                combinatorialIndex = n
                break
            }
        }

        return TwelveToneRowMatrixReport(
            primeZeroRow: cleanRow,
            matrix12x12: matrix,
            isAllIntervalRow: isAllInterval,
            hasInversionalHexachordalCombinatoriality: combinatorialIndex != nil,
            combinatorialInversionIndex: combinatorialIndex,
            adjacentIntervalClassHistogram: icHistogram
        )
    }

    /// 求解两个等基数和弦在 Tymoczko 音级圆周轨形上的最小 $L_1$/$L_2$ 声部进行映射。
    public static func solveOptimalVoiceLeading(
        sourcePitchClasses: [Int],
        targetPitchClasses: [Int]
    ) -> OptimalVoiceLeadingMapping {
        let count = min(sourcePitchClasses.count, targetPitchClasses.count)
        guard count > 0 else {
            return OptimalVoiceLeadingMapping(
                sourcePitchClasses: [],
                matchedTargetPitchClasses: [],
                signedSemitoneDisplacements: [],
                manhattanDistanceL1: 0.0,
                euclideanDistanceL2: 0.0,
                isParsimonious: true
            )
        }

        let src = sourcePitchClasses.prefix(count).map { (($0 % 12) + 12) % 12 }.sorted()
        let dstSorted = targetPitchClasses.prefix(count).map { (($0 % 12) + 12) % 12 }.sorted()

        // 在圆周上无声部交叉的最优映射必为循环移位之一（Tymoczko 轨形定理）
        var bestL1 = Double.greatestFiniteMagnitude
        var bestL2 = Double.greatestFiniteMagnitude
        var bestMatched = dstSorted
        var bestDisplacements = Array(repeating: 0, count: count)

        for rotation in 0..<count {
            var matched: [Int] = []
            var disps: [Int] = []
            var l1 = 0.0
            var l2Sq = 0.0

            for i in 0..<count {
                let targetPc = dstSorted[(i + rotation) % count]
                let d = shortestSignedCircularSemitones(from: src[i], to: targetPc)
                matched.append(targetPc)
                disps.append(d)
                l1 += Double(abs(d))
                l2Sq += Double(d * d)
            }

            let l2 = sqrt(l2Sq)
            if l1 < bestL1 - 1e-6 || (abs(l1 - bestL1) <= 1e-6 && l2 < bestL2) {
                bestL1 = l1
                bestL2 = l2
                bestMatched = matched
                bestDisplacements = disps
            }
        }

        let parsimonious = bestDisplacements.allSatisfy { abs($0) <= 2 }
        return OptimalVoiceLeadingMapping(
            sourcePitchClasses: src,
            matchedTargetPitchClasses: bestMatched,
            signedSemitoneDisplacements: bestDisplacements,
            manhattanDistanceL1: bestL1,
            euclideanDistanceL2: bestL2,
            isParsimonious: parsimonious
        )
    }

    /// 判定二声部在相邻两拍之间的运动类型。
    private static func classifyVoiceMotion(deltaLower: Int, deltaUpper: Int) -> VoiceMotionType {
        if deltaLower == 0 && deltaUpper == 0 {
            return .staticHold
        }
        if deltaLower == 0 || deltaUpper == 0 {
            return .oblique
        }
        if (deltaLower > 0 && deltaUpper < 0) || (deltaLower < 0 && deltaUpper > 0) {
            return .contrary
        }
        if deltaLower == deltaUpper {
            return .parallel
        }
        return .similar
    }

    /// 计算 12 音级圆周上从源音级到目标音级的最短有向半音距离（-6 至 +6）。
    private static func shortestSignedCircularSemitones(from source: Int, to target: Int) -> Int {
        var diff = ((target - source) % 12 + 12) % 12
        if diff > 6 {
            diff -= 12
        }
        return diff
    }
}
