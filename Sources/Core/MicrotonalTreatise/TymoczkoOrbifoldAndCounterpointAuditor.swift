import Foundation

/// 【职责说明】：标识新黎曼音网理论（Neo-Riemannian Tonnetz Group）推广至微音律纯律三和弦群的六种上下文反演变换算子枚举。
/// 【设计模式】：代数群变换算子枚举（Neo-Riemannian Contextual Operator Enum）。
/// 【设计原则】：遵循开闭原则（OCP），无需依赖十二平均律即可在任意 $(1 : 5/4 : 3/2)$ 正纯律大三和弦与 $(1 : 6/5 : 3/2)$ 倒影小三和弦之间做精准翻转。
public enum NeoRiemannianOperation: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 同主音平行大小调反演（Parallel $P$：保持纯五度外框不动，大三度与小三度翻转）
    case parallelP = "P"
    /// 导音变换（Leittonwechsel $L$：保持小三度不动，移动大三和弦根音向下小二度）
    case leadingToneL = "L"
    /// 关系大小调反演（Relative $R$：保持大三度不动，移动五音）
    case relativeR = "R"
    /// 下属邻亲变换（Nebenverwandt $N = R \circ L \circ P$）
    case nebenverwandtN = "N"
    /// 滑动同三音变换（Slide $S = L \circ P \circ R$：保持中间三音完全静止，外框五度反向滑移）
    case slideS = "S"
    /// 六声音阶对极极点变换（Hexatonic Pole $H = L \circ P \circ L$）
    case hexatonicPoleH = "H"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 学术英文说明名
    public var academicTitle: String {
        switch self {
        case .parallelP: return "Parallel (P: Preserve Perfect Fifth)"
        case .leadingToneL: return "Leittonwechsel (L: Preserve Minor Third)"
        case .relativeR: return "Relative (R: Preserve Major Third)"
        case .nebenverwandtN: return "Nebenverwandt (N = R·L·P)"
        case .slideS: return "Slide (S = L·P·R: Freeze Third)"
        case .hexatonicPoleH: return "Hexatonic Pole (H = L·P·L)"
        }
    }
}

/// 【职责说明】：表示连续微音律音级环 $\mathbb{R} / P\mathbb{Z}$ 上的三和弦值对象（根音音分与大/小性质）。
/// 【设计模式】：微音律三和弦几何状态对象（Continuous Pitch-Class Triad Value Object）。
/// 【设计原则】：遵循单一职责原则（SRP），支持纯律与任意等分律三和弦的统一群作用运算。
public struct MicrotonalTriadState: Equatable, Codable, Sendable {
    /// 和弦根音在 `[0.0, 1200.0)` 内的连续音分位置
    public let rootCents: Double
    /// `true` 为正纯律大三和弦 $(0, M_3, P_5)$，`false` 为倒影小三和弦 $(0, P_5 - M_3, P_5)$
    public let isMajorOtonal: Bool
    /// 大三度音分宽度（默认五限纯律 $5/4 = 386.313714$ 音分）
    public let majorThirdSpanCents: Double
    /// 纯五度外框音分宽度（默认 $3/2 = 701.955001$ 音分）
    public let fifthSpanCents: Double

    /// 构造连续微音律三和弦状态
    public init(
        rootCents: Double,
        isMajorOtonal: Bool,
        majorThirdSpanCents: Double = 1200.0 * Foundation.log2(1.25),
        fifthSpanCents: Double = 1200.0 * Foundation.log2(1.5)
    ) {
        var r = (rootCents.isFinite ? rootCents : 0.0).truncatingRemainder(dividingBy: 1200.0)
        if r < 0.0 { r += 1200.0 }
        self.rootCents = r
        self.isMajorOtonal = isMajorOtonal
        self.majorThirdSpanCents = majorThirdSpanCents
        self.fifthSpanCents = fifthSpanCents
    }

    /// 小三度互补宽度 $m_3 = P_5 - M_3$
    public var minorThirdSpanCents: Double {
        fifthSpanCents - majorThirdSpanCents
    }

    /// 返回和弦三个声部在 `[0.0, 1200.0)` 内的有序音分三元组
    public var orderedPitchClassesCents: [Double] {
        let thirdOffset = isMajorOtonal ? majorThirdSpanCents : minorThirdSpanCents
        return [
            Self.wrap1200(rootCents),
            Self.wrap1200(rootCents + thirdOffset),
            Self.wrap1200(rootCents + fifthSpanCents)
        ]
    }

    /// 施加单个基本或复合新黎曼群算子，返回变换后的精确微音律三和弦
    public func applying(_ op: NeoRiemannianOperation) -> MicrotonalTriadState {
        switch op {
        case .parallelP:
            return MicrotonalTriadState(
                rootCents: rootCents,
                isMajorOtonal: !isMajorOtonal,
                majorThirdSpanCents: majorThirdSpanCents,
                fifthSpanCents: fifthSpanCents
            )
        case .leadingToneL:
            let nextRoot = isMajorOtonal ? (rootCents + majorThirdSpanCents) : (rootCents - majorThirdSpanCents)
            return MicrotonalTriadState(
                rootCents: nextRoot,
                isMajorOtonal: !isMajorOtonal,
                majorThirdSpanCents: majorThirdSpanCents,
                fifthSpanCents: fifthSpanCents
            )
        case .relativeR:
            let nextRoot = isMajorOtonal ? (rootCents - minorThirdSpanCents) : (rootCents + minorThirdSpanCents)
            return MicrotonalTriadState(
                rootCents: nextRoot,
                isMajorOtonal: !isMajorOtonal,
                majorThirdSpanCents: majorThirdSpanCents,
                fifthSpanCents: fifthSpanCents
            )
        case .nebenverwandtN:
            return self.applying(.parallelP).applying(.leadingToneL).applying(.relativeR)
        case .slideS:
            return self.applying(.relativeR).applying(.parallelP).applying(.leadingToneL)
        case .hexatonicPoleH:
            return self.applying(.leadingToneL).applying(.parallelP).applying(.leadingToneL)
        }
    }

    private static func wrap1200(_ v: Double) -> Double {
        var r = v.truncatingRemainder(dividingBy: 1200.0)
        if r < 0.0 { r += 1200.0 }
        return r
    }
}

/// 【职责说明】：汇总 Dmitri Tymoczko 商轨道流形（Quotient Orbifold $\mathbb{T}^N / \mathcal{S}_N$）最小声部导向测地线路径与位移向量的计算报告。
/// 【设计模式】：几何声部导向测地线结果值对象（Orbifold Geodesic Voice-Leading Report）。
/// 【设计原则】：遵循单一职责原则（SRP），同时给出 $L_1$ 曼哈顿总声部移动音分、$L_2$ 欧氏测地距离以及每个源声部到目标声部的最优双射配对位移向量。
public struct OrbifoldVoiceLeadingGeodesic: Equatable, Codable, Sendable {
    /// 源和弦各声部音分（长度 $N$）
    public let sourcePitchClassesCents: [Double]
    /// 最优声部配对后的目标和弦各声部音分（长度 $N$）
    public let matchedTargetPitchClassesCents: [Double]
    /// 各声部带符号最小环面移动向量（音分 cents）
    public let signedVoiceDisplacementsCents: [Double]
    /// 商流形 $L_1$ 总声部做功距离 $\sum |\Delta c_i|$（音分 cents）
    public let l1TaxicabDistanceCents: Double
    /// 商流形 $L_2$ 欧几里得测地线距离 $\sqrt{\sum \Delta c_i^2}$（音分 cents）
    public let l2EuclideanDistanceCents: Double
    /// 是否存在声部交叉（`false` 代表保持严格良序无交叉测地线）
    public let hasVoiceCrossing: Bool

    /// 构造商流形最小声部导向测地线报告
    public init(
        sourcePitchClassesCents: [Double],
        matchedTargetPitchClassesCents: [Double],
        signedVoiceDisplacementsCents: [Double],
        l1TaxicabDistanceCents: Double,
        l2EuclideanDistanceCents: Double,
        hasVoiceCrossing: Bool
    ) {
        self.sourcePitchClassesCents = sourcePitchClassesCents
        self.matchedTargetPitchClassesCents = matchedTargetPitchClassesCents
        self.signedVoiceDisplacementsCents = signedVoiceDisplacementsCents
        self.l1TaxicabDistanceCents = l1TaxicabDistanceCents
        self.l2EuclideanDistanceCents = l2EuclideanDistanceCents
        self.hasVoiceCrossing = hasVoiceCrossing
    }
}

/// 【职责说明】：描述微音律对位法审计器（Fuxian Microtonal Species Counterpoint Auditor）发现的单条声部写作违规或协和度警告记录。
/// 【设计模式】：规则审计诊断项值对象（Counterpoint Rule Violation Finding）。
/// 【设计原则】：遵循单一职责原则（SRP），显式定位步序号、违规类别与物理声学数值依据。
public struct CounterpointAuditFinding: Equatable, Codable, Sendable, Identifiable {
    /// 【职责说明】：对位法违规与声学粗糙度超限的规则分类枚举。
    /// 【设计模式】：诊断规则分类枚举（Audit Rule Kind）。
    /// 【设计原则】：遵循单一职责原则（SRP）。
    public enum RuleKind: String, Codable, Sendable {
        /// 平行纯八度或同度
        case parallelOctaveOrUnison
        /// 平行纯五度
        case parallelPerfectFifth
        /// 隐伏五度或隐伏八度
        case directHiddenPerfectInterval
        /// 声部超越或交叉
        case voiceCrossing
        /// 强拍心理声学拍频粗糙度超限
        case excessiveStrongBeatRoughness
        /// 旋律增四减五禁跳
        case unrecoveredMelodicTritoneLeap
    }

    /// 唯一标识键
    public let id: UUID
    /// 发生的垂直对位时间步索引（0-based）
    public let stepIndex: Int
    /// 违规规则类别
    public let ruleKind: RuleKind
    /// 面向英文理论工作台的精确物理声学诊断描述
    public let diagnosticMessage: String

    /// 构造对位审计发现项
    public init(id: UUID = UUID(), stepIndex: Int, ruleKind: RuleKind, diagnosticMessage: String) {
        self.id = id
        self.stepIndex = stepIndex
        self.ruleKind = ruleKind
        self.diagnosticMessage = diagnosticMessage
    }
}

/// 【职责说明】：汇总双声部微音律对位（Cantus Firmus vs Counterpoint）在 Fuxian 声部独立性准则与 Plomp-Levelt/Sethares 泛音粗糙度模型下的综合评分报告。
/// 【设计模式】：对位审计汇总报告对象（Microtonal Counterpoint Audit Summary）。
/// 【设计原则】：遵循开闭原则（OCP），可审计任意微音律（包括 Bohlen-Pierce 3:5:7 或 31-EDO 七限纯律）的双声部进行。
public struct MicrotonalCounterpointAuditReport: Equatable, Codable, Sendable {
    /// 总对位时间步数
    public let evaluatedStepCount: Int
    /// 反向运动（Contrary Motion）占比（`0.0 ... 1.0`）
    public let contraryMotionRatio: Double
    /// 斜向保持运动（Oblique Motion）占比
    public let obliqueMotionRatio: Double
    /// 全部垂直音程的平均感觉粗糙度（`0.0 ... 1.0`）
    public let meanVerticalRoughness: Double
    /// 检测到的全部规则违规明细
    public let findings: [CounterpointAuditFinding]
    /// 综合对位独立性与声学纯净度得分（`0.0 ... 100.0`）
    public let overallIndependenceScore: Double

    /// 构造微音律对位审计汇总报告
    public init(
        evaluatedStepCount: Int,
        contraryMotionRatio: Double,
        obliqueMotionRatio: Double,
        meanVerticalRoughness: Double,
        findings: [CounterpointAuditFinding],
        overallIndependenceScore: Double
    ) {
        self.evaluatedStepCount = evaluatedStepCount
        self.contraryMotionRatio = contraryMotionRatio
        self.obliqueMotionRatio = obliqueMotionRatio
        self.meanVerticalRoughness = meanVerticalRoughness
        self.findings = findings
        self.overallIndependenceScore = overallIndependenceScore
    }
}

/// 【职责说明】：实现 Dmitri Tymoczko $\mathbb{T}^N / \mathcal{S}_N$ 商轨道流形最小声部导向测地线求解、新黎曼微音律群作用轨迹及 Fuxian 微音律对位与 Sethares 多泛音感觉粗糙度审计的核心音乐几何引擎。
/// 【设计模式】：计算音乐理论与几何拓扑求解引擎（Geometric Music Theory & Counterpoint Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），通过定理证明的升序循环移位算法在 $O(N^2)$ 内找到全局最优无声部交叉商流形测地线。
public struct TymoczkoOrbifoldAndCounterpointAuditor: Sendable {

    /// 构造无状态几何音乐理论求解器
    public init() {}

    /// 在周期为 `periodCents` 的 $N$ 维音级环面商空间 $\mathbb{T}^N / \mathcal{S}_N$ 中精确求解全局最小 $L_2$ 与 $L_1$ 无交叉声部导向测地线
    public static func solveMinimalVoiceLeadingGeodesic(
        sourceChordCents: [Double],
        targetChordCents: [Double],
        periodCents: Double = 1200.0
    ) -> OrbifoldVoiceLeadingGeodesic {
        let safeP = max(100.0, periodCents.isFinite ? periodCents : 1200.0)
        let n = min(sourceChordCents.count, targetChordCents.count)
        guard n > 0 else {
            return OrbifoldVoiceLeadingGeodesic(
                sourcePitchClassesCents: [],
                matchedTargetPitchClassesCents: [],
                signedVoiceDisplacementsCents: [],
                l1TaxicabDistanceCents: 0.0,
                l2EuclideanDistanceCents: 0.0,
                hasVoiceCrossing: false
            )
        }

        func normalizeAndSort(_ arr: [Double]) -> [Double] {
            arr.prefix(n).map { raw in
                var r = (raw.isFinite ? raw : 0.0).truncatingRemainder(dividingBy: safeP)
                if r < 0.0 { r += safeP }
                return r
            }.sorted()
        }

        let src = normalizeAndSort(sourceChordCents)
        let tgt = normalizeAndSort(targetChordCents)

        var bestL2Sq = Double.greatestFiniteMagnitude
        var bestL1 = Double.greatestFiniteMagnitude
        var bestMatchedTgt: [Double] = tgt
        var bestDisplacements: [Double] = Array(repeating: 0.0, count: n)

        for shift in 0..<n {
            var candidateUnwrapped: [Double] = []
            candidateUnwrapped.reserveCapacity(n)
            for i in 0..<n {
                let idx = (i + shift) % n
                let wrapAdd = (i + shift >= n) ? safeP : 0.0
                candidateUnwrapped.append(tgt[idx] + wrapAdd)
            }

            for globalOctaveOffset in -2...1 {
                let offsetCents = Double(globalOctaveOffset) * safeP
                var l1 = 0.0
                var l2Sq = 0.0
                var deltas: [Double] = []
                var matched: [Double] = []
                deltas.reserveCapacity(n)
                matched.reserveCapacity(n)

                for i in 0..<n {
                    let y = candidateUnwrapped[i] + offsetCents
                    let d = y - src[i]
                    deltas.append(d)
                    var wrappedY = y.truncatingRemainder(dividingBy: safeP)
                    if wrappedY < 0.0 { wrappedY += safeP }
                    matched.append(wrappedY)
                    l1 += abs(d)
                    l2Sq += d * d
                }

                if l2Sq + 1.0e-9 < bestL2Sq || (abs(l2Sq - bestL2Sq) <= 1.0e-9 && l1 < bestL1) {
                    bestL2Sq = l2Sq
                    bestL1 = l1
                    bestDisplacements = deltas
                    bestMatchedTgt = matched
                }
            }
        }

        var crossing = false
        for i in 0..<(n - 1) {
            let endLo = src[i] + bestDisplacements[i]
            let endHi = src[i + 1] + bestDisplacements[i + 1]
            if endLo > endHi + 1.0e-7 {
                crossing = true
                break
            }
        }

        return OrbifoldVoiceLeadingGeodesic(
            sourcePitchClassesCents: src,
            matchedTargetPitchClassesCents: bestMatchedTgt,
            signedVoiceDisplacementsCents: bestDisplacements,
            l1TaxicabDistanceCents: bestL1,
            l2EuclideanDistanceCents: Foundation.sqrt(bestL2Sq),
            hasVoiceCrossing: crossing
        )
    }

    /// 沿新黎曼变换序列推演微音律三和弦链并累计每一步的商流形声部导向距离与纯律音差漂移（Syntonic Comma Pump）
    public static func traceNeoRiemannianProgression(
        initialTriad: MicrotonalTriadState,
        operations: [NeoRiemannianOperation]
    ) -> (triadChain: [MicrotonalTriadState], stepGeodesics: [OrbifoldVoiceLeadingGeodesic], netRootCommaPumpCents: Double) {
        var chain: [MicrotonalTriadState] = [initialTriad]
        var geodesics: [OrbifoldVoiceLeadingGeodesic] = []
        var cur = initialTriad

        for op in operations {
            let next = cur.applying(op)
            let geo = solveMinimalVoiceLeadingGeodesic(
                sourceChordCents: cur.orderedPitchClassesCents,
                targetChordCents: next.orderedPitchClassesCents
            )
            chain.append(next)
            geodesics.append(geo)
            cur = next
        }

        var pump = cur.rootCents - initialTriad.rootCents
        while pump > 600.0 { pump -= 1200.0 }
        while pump < -600.0 { pump += 1200.0 }

        return (chain, geodesics, pump)
    }

    /// 计算两个任意物理频率在给定泛音结构下的归一化 Plomp-Levelt / Sethares 拍频感觉粗糙度（`0.0 ... 1.0`）
    public static func computeDyadicSensoryRoughness(
        lowerHz: Double,
        upperHz: Double,
        oddHarmonicsOnly: Bool = false
    ) -> Double {
        let fA = max(20.0, lowerHz.isFinite ? lowerHz : 220.0)
        let fB = max(20.0, upperHz.isFinite ? upperHz : 330.0)

        let partialsCount = 8
        var partialsA: [(freq: Double, amp: Double)] = []
        var partialsB: [(freq: Double, amp: Double)] = []
        partialsA.reserveCapacity(partialsCount)
        partialsB.reserveCapacity(partialsCount)

        for idx in 0..<partialsCount {
            let mult = oddHarmonicsOnly ? Double(2 * idx + 1) : Double(idx + 1)
            let amp = Foundation.pow(0.84, Double(idx))
            partialsA.append((fA * mult, amp))
            partialsB.append((fB * mult, amp))
        }

        var rawRoughness = 0.0
        for p1 in partialsA {
            for p2 in partialsB {
                let fMin = min(p1.freq, p2.freq)
                let diff = abs(p2.freq - p1.freq)
                let s = 0.24 / (0.0207 * fMin + 18.96)
                let kernel = Foundation.exp(-3.5 * s * diff) - Foundation.exp(-5.75 * s * diff)
                if kernel > 0.0 {
                    rawRoughness += min(p1.amp, p2.amp) * kernel
                }
            }
        }

        return min(max(rawRoughness * 0.42, 0.0), 1.0)
    }

    /// 审计一对等长微音律频率序列（`cantusFirmusHz` vs `counterpointHz`）是否符合 Fuxian 声部独立性规范及强拍协和粗糙度门禁
    public static func auditTwoVoiceMicrotonalCounterpoint(
        cantusFirmusHz: [Double],
        counterpointHz: [Double],
        maxAllowedStrongBeatRoughness: Double = 0.28,
        oddHarmonicsOnly: Bool = false
    ) -> MicrotonalCounterpointAuditReport {
        let count = min(cantusFirmusHz.count, counterpointHz.count)
        guard count >= 2 else {
            return MicrotonalCounterpointAuditReport(
                evaluatedStepCount: count,
                contraryMotionRatio: 1.0,
                obliqueMotionRatio: 0.0,
                meanVerticalRoughness: 0.0,
                findings: [],
                overallIndependenceScore: 100.0
            )
        }

        var findings: [CounterpointAuditFinding] = []
        var roughnessSum = 0.0
        var contraryTransitions = 0
        var obliqueTransitions = 0
        let totalTransitions = count - 1

        func intervalCentsModOctave(low: Double, high: Double) -> Double {
            let raw = 1200.0 * Foundation.log2(max(1.0, high) / max(1.0, low))
            var mod = raw.truncatingRemainder(dividingBy: 1200.0)
            if mod < 0.0 { mod += 1200.0 }
            return mod
        }

        func isPerfectOctaveOrUnison(_ modCents: Double) -> Bool {
            modCents <= 18.0 || modCents >= 1182.0
        }

        func isPerfectFifth(_ modCents: Double) -> Bool {
            abs(modCents - 701.955) <= 20.0
        }

        for i in 0..<count {
            let cf = max(20.0, cantusFirmusHz[i])
            let cp = max(20.0, counterpointHz[i])

            if cp < cf - 0.5 {
                findings.append(
                    CounterpointAuditFinding(
                        stepIndex: i,
                        ruleKind: .voiceCrossing,
                        diagnosticMessage: String(format: "Step %d: Upper counterpoint (%.1f Hz) crossed below Cantus Firmus (%.1f Hz).", i + 1, cp, cf)
                    )
                )
            }

            let r = computeDyadicSensoryRoughness(lowerHz: min(cf, cp), upperHz: max(cf, cp), oddHarmonicsOnly: oddHarmonicsOnly)
            roughnessSum += r
            if (i % 2 == 0) && r > maxAllowedStrongBeatRoughness {
                findings.append(
                    CounterpointAuditFinding(
                        stepIndex: i,
                        ruleKind: .excessiveStrongBeatRoughness,
                        diagnosticMessage: String(format: "Step %d (Strong Beat): Sensory roughness %.3f exceeds consonance ceiling %.3f.", i + 1, r, maxAllowedStrongBeatRoughness)
                    )
                )
            }

            guard i > 0 else { continue }
            let prevCf = max(20.0, cantusFirmusHz[i - 1])
            let prevCp = max(20.0, counterpointHz[i - 1])

            let dCfCents = 1200.0 * Foundation.log2(cf / prevCf)
            let dCpCents = 1200.0 * Foundation.log2(cp / prevCp)

            let cfMoved = abs(dCfCents) > 6.0
            let cpMoved = abs(dCpCents) > 6.0

            if (cfMoved && !cpMoved) || (!cfMoved && cpMoved) {
                obliqueTransitions += 1
            } else if cfMoved && cpMoved && (dCfCents * dCpCents < 0.0) {
                contraryTransitions += 1
            }

            let prevMod = intervalCentsModOctave(low: prevCf, high: prevCp)
            let currMod = intervalCentsModOctave(low: cf, high: cp)

            if (cfMoved || cpMoved) {
                if isPerfectOctaveOrUnison(prevMod) && isPerfectOctaveOrUnison(currMod) {
                    findings.append(
                        CounterpointAuditFinding(
                            stepIndex: i,
                            ruleKind: .parallelOctaveOrUnison,
                            diagnosticMessage: "Step \(i + 1): Parallel octave/unison motion detected across consecutive verticals."
                        )
                    )
                } else if isPerfectFifth(prevMod) && isPerfectFifth(currMod) {
                    findings.append(
                        CounterpointAuditFinding(
                            stepIndex: i,
                            ruleKind: .parallelPerfectFifth,
                            diagnosticMessage: String(format: "Step %d: Parallel fifth motion (%.1fc -> %.1fc) undermines voice independence.", i + 1, prevMod, currMod)
                        )
                    )
                } else if cfMoved && cpMoved && (dCfCents * dCpCents > 0.0)
                            && (isPerfectOctaveOrUnison(currMod) || isPerfectFifth(currMod))
                            && abs(dCpCents) > 235.0 {
                    findings.append(
                        CounterpointAuditFinding(
                            stepIndex: i,
                            ruleKind: .directHiddenPerfectInterval,
                            diagnosticMessage: String(format: "Step %d: Direct (hidden) motion with %.0fc upper leap into perfect consonance.", i + 1, abs(dCpCents))
                        )
                    )
                }
            }

            if abs(abs(dCpCents) - 600.0) <= 24.0 {
                findings.append(
                    CounterpointAuditFinding(
                        stepIndex: i,
                        ruleKind: .unrecoveredMelodicTritoneLeap,
                        diagnosticMessage: String(format: "Step %d: Melodic tritone leap (%.1f cents) in upper voice.", i + 1, abs(dCpCents))
                    )
                )
            }
        }

        let contraryRatio = Double(contraryTransitions) / Double(max(1, totalTransitions))
        let obliqueRatio = Double(obliqueTransitions) / Double(max(1, totalTransitions))
        let meanRough = roughnessSum / Double(count)

        let penalty = Double(findings.count) * 14.5 + max(0.0, (0.40 - (contraryRatio + 0.5 * obliqueRatio)) * 40.0)
        let score = min(max(100.0 - penalty, 0.0), 100.0)

        return MicrotonalCounterpointAuditReport(
            evaluatedStepCount: count,
            contraryMotionRatio: contraryRatio,
            obliqueMotionRatio: obliqueRatio,
            meanVerticalRoughness: meanRough,
            findings: findings,
            overallIndependenceScore: score
        )
    }
}
