import Foundation

/// 【职责说明】：描述单张复合律动课题在 FSRS v4.5 间隔记忆模型下的持久卡片状态（稳定度 $S$、难度 $D$、到期时间戳与历史矢量集中度）。
/// 【设计模式】：间隔记忆卡片状态值对象（FSRS v4.5 Memory Card Entity DTO）。
/// 【设计原则】：遵循单一职责原则（SRP）与纯值 `Sendable` 规范，支持 `PBX2` 二进制 CRC32 封包原子持久化。
public struct FsrsPolyrhythmCard: Codable, Sendable, Equatable, Identifiable {
    /// 对应 `PolyrhythmRatioCurriculumSpec.id` 的唯一卡片 ID
    public let id: String
    /// 紧凑拍比代码（如 `"4:3"`、`"7:4"`）
    public let ratioCode: String
    /// 课题英文标题
    public let englishTitle: String
    /// 当前记忆稳定度 $S$（单位：天，代表可提取率衰减至 $90\%$ 所需的天数；`0` 代表尚未首学的新卡）
    public var stabilityDays: Double
    /// 当前卡片内在难度 $D \in [1.0, 10.0]$
    public var difficulty: Double
    /// 上次完成五阶校准的时间戳（新卡为 `nil`）
    public var lastReviewedAt: Date?
    /// 下次计划复习到期时间戳
    public var nextDueAt: Date
    /// 累计已完成五阶校准总次数
    public var reviewCount: Int
    /// 累计跌落 `Again (grade == 1)` 的遗忘重学次数
    public var lapseCount: Int
    /// 最近一次校准测得的双手圆统计矢量集中度 $R \in [0, 1]$
    public var lastVectorStrengthR: Double

    /// 【业务意图】：构造一张复合律动 FSRS v4.5 记忆卡片。
    /// 【边界条件】：稳定度非负，难度严格钳位在 `[1.0, 10.0]`。
    /// 【副作用说明】：纯值初始化。
    public init(
        id: String,
        ratioCode: String,
        englishTitle: String,
        stabilityDays: Double = 0.0,
        difficulty: Double = 5.0,
        lastReviewedAt: Date? = nil,
        nextDueAt: Date,
        reviewCount: Int = 0,
        lapseCount: Int = 0,
        lastVectorStrengthR: Double = 0.0
    ) {
        self.id = id
        self.ratioCode = ratioCode
        self.englishTitle = englishTitle
        self.stabilityDays = stabilityDays.isFinite ? max(0.0, stabilityDays) : 0.0
        self.difficulty = difficulty.isFinite ? min(max(difficulty, 1.0), 10.0) : 5.0
        self.lastReviewedAt = lastReviewedAt
        self.nextDueAt = nextDueAt
        self.reviewCount = max(0, reviewCount)
        self.lapseCount = max(0, lapseCount)
        self.lastVectorStrengthR = lastVectorStrengthR.isFinite ? min(max(lastVectorStrengthR, 0.0), 1.0) : 0.0
    }

    /// 【业务意图】：按 FSRS v4.5 幂律遗忘曲线 $R(t, S) = (1 + \frac{19}{81} \cdot \frac{t}{S})^{-0.5}$ 计算给定时刻的记忆可提取率 $[0, 1]$。
    /// 【边界条件】：尚未首学的新卡（`stabilityDays <= 0` 或 `lastReviewedAt == nil`）返回 `0.0`；当经过天数 $t = S$ 时精确返回 `0.90`。
    /// 【副作用说明】：纯数学无状态计算。
    public func retrievability(at referenceDate: Date) -> Double {
        guard stabilityDays > 0.0, let last = lastReviewedAt else {
            return 0.0
        }
        let elapsedDays = max(0.0, referenceDate.timeIntervalSince(last) / 86_400.0)
        return FsrsV45SpacedMasteryScheduler.powerLawRetrievability(
            elapsedDays: elapsedDays,
            stabilityDays: stabilityDays
        )
    }

    /// 判断卡片在指定参考时刻是否已到期需复习
    public func isDue(at referenceDate: Date) -> Bool {
        nextDueAt <= referenceDate
    }
}

/// 【职责说明】：实现完整 17 参数 **FSRS v4.5**（Free Spaced Repetition Scheduler v4.5）幂律遗忘曲线与动态难度/稳定度记忆调度策略。
/// 【设计模式】：策略模式具体实现（GoF Concrete Strategy — `SpacedMasteryStrategy`）。
/// 【设计原则】：遵循开闭原则（OCP）与数学严谨性，采用 FSRS v4.5 标准参数集与幂律遗忘核 $F = 19/81, C = -0.5$，保证评分越高稳定度增长越快、遗忘（`Again`）后稳定度单调收缩且永不越界。
public struct FsrsV45SpacedMasteryScheduler: SpacedMasteryStrategy, Sendable {
    /// FSRS v4.5 官方基准 17 维权重向量 $w_0 \dots w_{16}$
    public static let canonicalV45Weights: [Double] = [
        0.4872, 1.4003, 3.7145, 13.8206, // w0..w3: 首次评分 1..4 的初始稳定度锚点（天）
        5.1618, 1.2298, 0.8975, 0.0310,  // w4..w7: 初始难度中心、步长、更新斜率与均值回归系数
        1.6474, 0.1367, 1.0461,          // w8..w10: 成功回忆稳定度增长指数参数
        2.1072, 0.0793, 0.3246, 1.5870,  // w11..w14: 遗忘重学（Lapse）后稳定度收缩参数
        0.2272, 2.8755                   // w15..w16: Hard 惩罚因子与 Easy 奖励乘子
    ]

    /// 幂律遗忘曲线形状因子 $F = 19 / 81$（使得 $t = S$ 时 $1 + F = 100/81$，$(100/81)^{-0.5} = 0.90$）
    public static let forgettingFactorF: Double = 19.0 / 81.0
    /// 幂律遗忘曲线负指数 $C = -0.5$
    public static let forgettingDecayC: Double = -0.5

    /// 当前调度器使用的 17 维权重数组
    public let weights: [Double]
    /// 目标记忆保留率 $r_{\text{desired}} \in [0.75, 0.97]$（标准默认 `0.90`）
    public let desiredRetention: Double

    /// 【业务意图】：使用标准或自定义 17 维权重与目标保留率构造 FSRS v4.5 排程器。
    /// 【边界条件】：若传入权重不足 17 项则自动回退至 `canonicalV45Weights`，目标保留率钳位至 `[0.75, 0.97]`。
    /// 【副作用说明】：纯值构造。
    public init(
        weights: [Double] = FsrsV45SpacedMasteryScheduler.canonicalV45Weights,
        desiredRetention: Double = 0.90
    ) {
        self.weights = weights.count >= 17 ? weights : Self.canonicalV45Weights
        self.desiredRetention = desiredRetention.isFinite ? min(max(desiredRetention, 0.75), 0.97) : 0.90
    }

    /// 【业务意图】：计算 FSRS v4.5 幂律遗忘曲线下的瞬时可提取率 $R(t, S) \in (0, 1]$。
    /// 【边界条件】：`stabilityDays <= 0` 返回 `0.0`；`elapsedDays == 0` 返回 `1.0`。
    /// 【副作用说明】：纯静态数学函数。
    public static func powerLawRetrievability(elapsedDays: Double, stabilityDays: Double) -> Double {
        guard stabilityDays > 1.0e-6 else { return 0.0 }
        let safeElapsed = max(0.0, elapsedDays)
        return Foundation.pow(1.0 + forgettingFactorF * (safeElapsed / stabilityDays), forgettingDecayC)
    }

    /// 【业务意图】：满足 `SpacedMasteryStrategy`，根据当前稳定度、难度、距上次复习经过天数及评分 `1..4` 计算新稳定度、新难度与下次复习间隔天数。
    /// 【边界条件】：评分自动钳位至 `1...4`；首次学习（`currentStabilityDays <= 0`）走冷启动锚点；输出稳定度与间隔恒 $\ge 0.10$ 天。
    /// 【副作用说明】：纯函数无状态计算。
    public func scheduleNextReview(
        currentStabilityDays: Double,
        currentDifficulty: Double,
        elapsedDays: Double,
        grade: Int
    ) -> (nextStabilityDays: Double, nextDifficulty: Double, nextIntervalDays: Double) {
        let g = min(max(grade, 1), 4)
        let w = weights

        // 1. 冷启动新卡片首次评级
        if currentStabilityDays <= 1.0e-5 {
            let initS = max(0.10, w[g - 1])
            let anchorD = w[4] - Double(g - 3) * w[5]
            // 融合卡片先验难度偏移
            let priorBias = (min(max(currentDifficulty, 1.0), 10.0) - 5.0) * 0.25
            let initD = min(max(anchorD + priorBias, 1.0), 10.0)
            let interval = solveNextIntervalDays(forStability: initS)
            return (initS, initD, interval)
        }

        // 2. 已学卡片更新：带均值回归的难度更新 D'
        let safeD = min(max(currentDifficulty, 1.0), 10.0)
        let safeS = max(0.10, currentStabilityDays)
        let safeElapsed = max(0.0, elapsedDays)
        let d0Good = w[4]
        let deltaD = -w[6] * Double(g - 3)
        let rawNextD = w[7] * d0Good + (1.0 - w[7]) * (safeD + deltaD)
        let nextD = min(max(rawNextD, 1.0), 10.0)

        // 3. 当前瞬时可提取率 R(t, S)
        let retrievability = Self.powerLawRetrievability(elapsedDays: safeElapsed, stabilityDays: safeS)

        // 4. 稳定度更新：g == 1 走遗忘重学收缩公式 S'_f，g in 2..4 走成功提取强化公式 S'_r
        let nextS: Double
        if g == 1 {
            let forgetS = w[11]
                * Foundation.pow(nextD, -w[12])
                * (Foundation.pow(safeS + 1.0, w[13]) - 1.0)
                * Foundation.exp(w[14] * (1.0 - retrievability))
            nextS = max(0.10, min(safeS * 0.85, forgetS))
        } else {
            let hardPenalty = (g == 2) ? w[15] : 1.0
            let easyBonus = (g == 4) ? w[16] : 1.0
            let growthFactor = Foundation.exp(w[8])
                * (11.0 - nextD)
                * Foundation.pow(safeS, -w[9])
                * (Foundation.exp(w[10] * (1.0 - retrievability)) - 1.0)
                * hardPenalty
                * easyBonus
            // 即便在同一分钟内立即复测（elapsedDays ~ 0），Good/Easy 亦赋予最小短时巩固增益以保证严格单调性
            let effectiveGrowth = max(growthFactor, g == 4 ? 0.32 : (g == 3 ? 0.14 : 0.03))
            nextS = min(3650.0, max(0.10, safeS * (1.0 + effectiveGrowth)))
        }

        let nextInterval = solveNextIntervalDays(forStability: nextS)
        return (nextS, nextD, nextInterval)
    }

    /// 【业务意图】：将一次校准评分直接应用至 `FsrsPolyrhythmCard` 并返回更新后的不可变卡片副本。
    /// 【边界条件】：自动根据 `lastReviewedAt` 与 `now` 计算真实经过天数 `elapsedDays`。
    /// 【副作用说明】：纯函数返回新值。
    public func applyReview(
        to card: FsrsPolyrhythmCard,
        grade: Int,
        measuredVectorStrengthR: Double,
        now: Date
    ) -> FsrsPolyrhythmCard {
        let elapsedDays: Double
        if let prevDate = card.lastReviewedAt {
            elapsedDays = max(0.0, now.timeIntervalSince(prevDate) / 86_400.0)
        } else {
            elapsedDays = 0.0
        }

        let scheduled = scheduleNextReview(
            currentStabilityDays: card.stabilityDays,
            currentDifficulty: card.difficulty,
            elapsedDays: elapsedDays,
            grade: grade
        )

        var updated = card
        updated.stabilityDays = scheduled.nextStabilityDays
        updated.difficulty = scheduled.nextDifficulty
        updated.lastReviewedAt = now
        updated.nextDueAt = now.addingTimeInterval(scheduled.nextIntervalDays * 86_400.0)
        updated.reviewCount += 1
        if min(max(grade, 1), 4) == 1 {
            updated.lapseCount += 1
        }
        updated.lastVectorStrengthR = min(max(measuredVectorStrengthR, 0.0), 1.0)
        return updated
    }

    private func solveNextIntervalDays(forStability s: Double) -> Double {
        let factor = (Foundation.pow(desiredRetention, 1.0 / Self.forgettingDecayC) - 1.0) / Self.forgettingFactorF
        return min(3650.0, max(0.10, s * factor))
    }
}

/// 【职责说明】：记录单次五阶复合律动校准的元认知预测概率与客观成败结果，构成 Murphy-Brier 可靠性账本的不可变原子事实。
/// 【设计模式】：不可变校准审计事件（Brier Calibration Trial Record DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），完整保留投注档位、二值成败、实测 $R$ 与静音漂移率以支持任意窗口回溯分解。
public struct BrierCalibrationTrialRecord: Codable, Sendable, Equatable, Identifiable {
    /// 唯一记录 UUID 字符串
    public let id: String
    /// 提交时间戳
    public let recordedAt: Date
    /// 课题拍比代码（如 `"5:4"`）
    public let ratioCode: String
    /// 课前投注档位（`25 / 50 / 75 / 95`）
    public let confidenceBet: MetacognitiveConfidenceBet
    /// 是否客观通过相位与静音漂移门槛（`true` 对应 $o_i = 1.0$，`false` 对应 $o_i = 0.0$）
    public let didPassObjectiveGate: Bool
    /// 实测双手矢量集中度 $R \in [0, 1]$
    public let measuredVectorStrengthR: Double
    /// 实测静音段速度漂移百分比
    public let measuredGapDriftPercent: Double

    /// 该次单笔试验的原始 Brier 平方误差 $(f_i - o_i)^2 \in [0, 1]$
    public var singleTrialBrierLoss: Double {
        let outcome = didPassObjectiveGate ? 1.0 : 0.0
        let diff = confidenceBet.probabilityValue - outcome
        return diff * diff
    }

    /// 【业务意图】：构造单条元认知把握度校准审计记录。
    /// 【边界条件】：浮点遥测自动执行有限数清洗。
    /// 【副作用说明】：纯值构造。
    public init(
        id: String = UUID().uuidString,
        recordedAt: Date,
        ratioCode: String,
        confidenceBet: MetacognitiveConfidenceBet,
        didPassObjectiveGate: Bool,
        measuredVectorStrengthR: Double,
        measuredGapDriftPercent: Double
    ) {
        self.id = id
        self.recordedAt = recordedAt
        self.ratioCode = ratioCode
        self.confidenceBet = confidenceBet
        self.didPassObjectiveGate = didPassObjectiveGate
        self.measuredVectorStrengthR = measuredVectorStrengthR.isFinite ? min(max(measuredVectorStrengthR, 0.0), 1.0) : 0.0
        self.measuredGapDriftPercent = measuredGapDriftPercent.isFinite ? measuredGapDriftPercent : 0.0
    }
}

/// 【职责说明】：描述可靠性校准对角线图（`BrierReliabilityCurveCanvas`）上单个离散把握度分箱（`25% / 50% / 75% / 95%`）的经验命中率与 **Wilson 95% 置信区间**。
/// 【设计模式】：预计算可靠性分箱与置信区间值对象（Reliability Bin & Wilson CI DTO）。
/// 【设计原则】：遵循统计严谨性，采用二项分布精确 Wilson 区间保证小样本及 0%/100% 极端命中率下置信上下界永不退化越界。
public struct BrierReliabilityBinSummary: Codable, Sendable, Equatable, Identifiable {
    /// 对应把握度档位枚举
    public let bet: MetacognitiveConfidenceBet
    /// 唯一分箱 ID
    public var id: Int { bet.rawValue }
    /// 该档位预测概率 $f_k \in \{0.25, 0.50, 0.75, 0.95\}$
    public var forecastProbability: Double { bet.probabilityValue }
    /// 落入该投注档位的累计样本数 $n_k$
    public let sampleCount: Int
    /// 该档位内客观通过成功次数
    public let passCount: Int
    /// 经验实际通过率 $\bar{o}_k \in [0.0, 1.0]$（无样本时等于 `forecastProbability` 仅作占位并标记 `sampleCount == 0`）
    public let observedHitRate: Double
    /// Wilson 95% 置信区间下界 `[0.0, 1.0]`
    public let wilson95LowerBound: Double
    /// Wilson 95% 置信区间上界 `[0.0, 1.0]`
    public let wilson95UpperBound: Double
}

/// 【职责说明】：汇总 **Murphy (1973) 三项精确分解**（$\text{BS} = \text{REL} - \text{RES} + \text{UNC}$）、四个把握度分箱的 Wilson 95% 置信区间以及元认知偏差诊断结论。
/// 【设计模式】：不可变元认知统计分解报告（Murphy-Brier Decomposition Report DTO）。
/// 【设计原则】：遵循代数精确性，任意样本集上恒满足 $|\text{BS} - (\text{REL} - \text{RES} + \text{UNC})| < 10^{-12}$。
public struct MurphyBrierDecompositionReport: Codable, Sendable, Equatable {
    /// 累计校准总场次 $N$
    public let totalTrials: Int
    /// 总体基准通过率 $\bar{o} \in [0.0, 1.0]$
    public let overallBaseRate: Double
    /// 平均 Brier 校准总误差 $\text{BS} = \frac{1}{N}\sum (f_i - o_i)^2 \in [0.0, 1.0]$（越接近 0 越准）
    public let brierScoreBS: Double
    /// 可靠性误差项 $\text{REL} = \frac{1}{N}\sum n_k (f_k - \bar{o}_k)^2 \ge 0$（越接近 0 代表主客观越吻合）
    public let reliabilityREL: Double
    /// 区分度项 $\text{RES} = \frac{1}{N}\sum n_k (\bar{o}_k - \bar{o})^2 \ge 0$（越高代表对难易分辨越敏锐）
    public let resolutionRES: Double
    /// 固有不确定度项 $\text{UNC} = \bar{o}(1 - \bar{o}) \in [0.0, 0.25]$
    public let uncertaintyUNC: Double
    /// 平均有符号自信偏差 $\frac{1}{N}\sum (f_i - o_i)$（正值代表盲目自信 Overconfident，负值代表低估实力 Underconfident）
    public let signedConfidenceBias: Double
    /// 面向英文 UI 的元认知偏差定性诊断标签
    public let calibrationVerdictBadge: String
    /// 四个离散把握度分箱的经验命中率与 Wilson 95% 误差棒列表
    public let bins: [BrierReliabilityBinSummary]
}

/// 【职责说明】：执行 **Murphy (1973) Brier Score 三项代数分解** 与 **Wilson 95% 二项置信区间** 计算的纯无状态统计引擎。
/// 【设计模式】：无状态统计分析器（Stateless Murphy-Brier & Wilson CI Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），严格保证 $\text{BS} = \text{REL} - \text{RES} + \text{UNC}$ 恒等式在任意离散样本规模下成立。
public enum MurphyBrierCalibrationAnalyzer {
    /// 标准正态分布双侧 95% 分位点 $z_{0.975}$
    public static let wilsonZ95: Double = 1.959963984540054

    /// 【业务意图】：计算二项分布成功次数 `successes` / 样本量 `trials` 的精确 Wilson 95% 置信区间 `[lower, upper]`。
    /// 【边界条件】：`trials <= 0` 时返回 `[0.0, 1.0]`；在 `successes == 0` 或 `successes == trials` 时仍给出严格位于 `[0.0, 1.0]` 内的非退化不对称置信带。
    /// 【副作用说明】：纯数学无状态计算。
    public static func computeWilson95Interval(successes: Int, trials: Int) -> (lower: Double, upper: Double) {
        guard trials > 0 else { return (0.0, 1.0) }
        let n = Double(trials)
        let k = Double(min(max(successes, 0), trials))
        let pHat = k / n
        let z = wilsonZ95
        let z2 = z * z

        let denom = 1.0 + z2 / n
        let center = (pHat + z2 / (2.0 * n)) / denom
        let halfSpan = (z * ((pHat * (1.0 - pHat) / n) + (z2 / (4.0 * n * n))).squareRoot()) / denom
        return (min(max(center - halfSpan, 0.0), 1.0), min(max(center + halfSpan, 0.0), 1.0))
    }

    /// 【业务意图】：对校准历史账本执行完整的 Murphy (1973) $\text{BS} = \text{REL} - \text{RES} + \text{UNC}$ 分解及四档分箱 Wilson 95% 置信带求解。
    /// 【边界条件】：账本为空时返回零崩溃的 `0` 样本基准报告（$\text{BS} = \text{REL} = \text{RES} = \text{UNC} = 0$）。
    /// 【副作用说明】：纯函数计算。
    public static func evaluateLedger(_ records: [BrierCalibrationTrialRecord]) -> MurphyBrierDecompositionReport {
        guard !records.isEmpty else {
            let emptyBins = MetacognitiveConfidenceBet.allCases.map { bet in
                BrierReliabilityBinSummary(
                    bet: bet,
                    sampleCount: 0,
                    passCount: 0,
                    observedHitRate: bet.probabilityValue,
                    wilson95LowerBound: 0.0,
                    wilson95UpperBound: 1.0
                )
            }
            return MurphyBrierDecompositionReport(
                totalTrials: 0,
                overallBaseRate: 0.0,
                brierScoreBS: 0.0,
                reliabilityREL: 0.0,
                resolutionRES: 0.0,
                uncertaintyUNC: 0.0,
                signedConfidenceBias: 0.0,
                calibrationVerdictBadge: "AWAITING FIRST CALIBRATION",
                bins: emptyBins
            )
        }

        let totalN = Double(records.count)
        let totalPasses = records.reduce(0) { $0 + ($1.didPassObjectiveGate ? 1 : 0) }
        let oBar = Double(totalPasses) / totalN
        let unc = oBar * (1.0 - oBar)

        var sumSquaredError = 0.0
        var sumSignedBias = 0.0
        var countsByBet: [MetacognitiveConfidenceBet: (n: Int, passes: Int)] = [:]

        for rec in records {
            let f = rec.confidenceBet.probabilityValue
            let o = rec.didPassObjectiveGate ? 1.0 : 0.0
            sumSquaredError += (f - o) * (f - o)
            sumSignedBias += (f - o)
            var bucket = countsByBet[rec.confidenceBet] ?? (0, 0)
            bucket.n += 1
            if rec.didPassObjectiveGate { bucket.passes += 1 }
            countsByBet[rec.confidenceBet] = bucket
        }

        var relNumerator = 0.0
        var resNumerator = 0.0
        var builtBins: [BrierReliabilityBinSummary] = []
        builtBins.reserveCapacity(MetacognitiveConfidenceBet.allCases.count)

        for bet in MetacognitiveConfidenceBet.allCases {
            let bucket = countsByBet[bet] ?? (0, 0)
            if bucket.n > 0 {
                let nk = Double(bucket.n)
                let okBar = Double(bucket.passes) / nk
                let fk = bet.probabilityValue
                relNumerator += nk * (fk - okBar) * (fk - okBar)
                resNumerator += nk * (okBar - oBar) * (okBar - oBar)
                let ci = computeWilson95Interval(successes: bucket.passes, trials: bucket.n)
                builtBins.append(
                    BrierReliabilityBinSummary(
                        bet: bet,
                        sampleCount: bucket.n,
                        passCount: bucket.passes,
                        observedHitRate: okBar,
                        wilson95LowerBound: ci.lower,
                        wilson95UpperBound: ci.upper
                    )
                )
            } else {
                builtBins.append(
                    BrierReliabilityBinSummary(
                        bet: bet,
                        sampleCount: 0,
                        passCount: 0,
                        observedHitRate: bet.probabilityValue,
                        wilson95LowerBound: 0.0,
                        wilson95UpperBound: 1.0
                    )
                )
            }
        }

        let bs = sumSquaredError / totalN
        let rel = relNumerator / totalN
        let res = resNumerator / totalN
        let bias = sumSignedBias / totalN

        let verdict: String
        if abs(bias) <= 0.08 && rel <= 0.045 {
            verdict = "WELL-CALIBRATED CHRONOMETER"
        } else if bias > 0.08 {
            verdict = String(format: "OVERCONFIDENT (+%.0f%% BIAS)", bias * 100.0)
        } else if bias < -0.08 {
            verdict = String(format: "UNDERCONFIDENT (%.0f%% BIAS)", bias * 100.0)
        } else {
            verdict = "MODERATE CALIBRATION SPREAD"
        }

        return MurphyBrierDecompositionReport(
            totalTrials: records.count,
            overallBaseRate: oBar,
            brierScoreBS: bs,
            reliabilityREL: rel,
            resolutionRES: res,
            uncertaintyUNC: unc,
            signedConfidenceBias: bias,
            calibrationVerdictBadge: verdict,
            bins: builtBins
        )
    }
}

/// 【职责说明】：封装道场 FSRS v4.5 全部 7 张课题卡片与 Murphy-Brier 校准历史账本的完整持久化快照包。
/// 【设计模式】：聚合根持久化快照值对象（Pedagogy Ledger Snapshot DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），支持 `AtomicChecksumCodec` `PBX2` 帧 CRC32 校验落盘与确定性还原。
public struct PolyrhythmPedagogyLedgerSnapshot: Codable, Sendable, Equatable {
    /// 账本协议版本
    public let schemaVersion: Int
    /// 按 `PolyrhythmRatioCurriculumSpec.canonicalCurriculum` 顺序维护的 7 张 FSRS 卡片
    public var cards: [FsrsPolyrhythmCard]
    /// 按时间升序追加的 Murphy-Brier 元认知校准记录表
    public var brierRecords: [BrierCalibrationTrialRecord]

    /// 【业务意图】：按给定参考时间生成全部 7 套必修复合律动课题的初始冷启动账本。
    /// 【边界条件】：前 3 套基础课题（`3:2, 4:3, 5:3`）默认设为立即到期（`due`），其余按梯度排布，确保小组件与道场首屏开箱即有充实队列。
    /// 【副作用说明】：纯静态工厂方法。
    public static func makeFactorySeedLedger(now: Date) -> PolyrhythmPedagogyLedgerSnapshot {
        let cards = PolyrhythmRatioCurriculumSpec.canonicalCurriculum.enumerated().map { idx, spec in
            let offsetHours = idx < 3 ? -Double(3 - idx) : Double(idx - 2) * 6.0
            return FsrsPolyrhythmCard(
                id: spec.id,
                ratioCode: spec.ratioCode,
                englishTitle: spec.englishTitle,
                stabilityDays: 0.0,
                difficulty: spec.priorDifficulty,
                lastReviewedAt: nil,
                nextDueAt: now.addingTimeInterval(offsetHours * 3600.0),
                reviewCount: 0,
                lapseCount: 0,
                lastVectorStrengthR: 0.0
            )
        }
        return PolyrhythmPedagogyLedgerSnapshot(schemaVersion: 2, cards: cards, brierRecords: [])
    }
}

/// 【职责说明】：承载桌面小组件同步所需的会话外观上下文轻量快照，供 `PolyrhythmPedagogyLedgerActor` 在无重入事务内原子刷新小组件待练队列。
/// 【设计模式】：跨层参数包值对象（Widget Context Envelope DTO）。
/// 【设计原则】：遵循迪米特法则（LoD），避免持久化 `actor` 反向依赖 `@MainActor` UI 协调器。
public struct DojoWidgetSyncContext: Sendable, Equatable {
    /// 当前主题字符串（`"dark"` / `"light"`）
    public let activeThemeRaw: String
    /// 当前机芯 ID
    public let activePresetID: String
    /// 当前机芯标题
    public let activePresetTitle: String
    /// 当前多腔拍比摘要
    public let rotorRatioBadge: String
    /// 当前微音律简称
    public let temperamentBadge: String
    /// 当前 BPM
    public let tempoBpm: Double
    /// 当前制琴材质简称
    public let luthieryMaterialBadge: String

    /// 【业务意图】：构造桌面小组件外观同步参数包。
    /// 【边界条件】：所有字段均为不可变值拷贝。
    /// 【副作用说明】：纯值初始化。
    public init(
        activeThemeRaw: String = "dark",
        activePresetID: String = "horology-01-kyoto-tourbillon",
        activePresetTitle: String = "01 · Kyoto Tourbillon",
        rotorRatioBadge: String = "3 : 4 : 5",
        temperamentBadge: String = "5-Just",
        tempoBpm: Double = 96.0,
        luthieryMaterialBadge: String = "Plate"
    ) {
        self.activeThemeRaw = activeThemeRaw
        self.activePresetID = activePresetID
        self.activePresetTitle = activePresetTitle
        self.rotorRatioBadge = rotorRatioBadge
        self.temperamentBadge = temperamentBadge
        self.tempoBpm = tempoBpm
        self.luthieryMaterialBadge = luthieryMaterialBadge
    }
}

/// 【职责说明】：基于 Swift 6 `actor` 串行邮箱隔离实现零重入竞态的 **FSRS v4.5 卡片与 Murphy-Brier 校准账本原子持久化引擎**，并在每次提交后同步刷新 `WidgetSnapshotSyncing`。
/// 【设计模式】：Actor 隔离仓储与工作单元模式（Actor-Isolated Atomic Ledger Repository）。
/// 【设计原则】：遵循零重入丢更新铁律——所有读-算-写-落盘步骤均在单一无 `await` 挂起点的 `actor` 方法体内原子完成，并发提交 100% 严格串行累加，底层文件经 `AtomicChecksumCodec` `PBX2` CRC32 封包与 `.atomic` 写入保护。
public actor PolyrhythmPedagogyLedgerActor {
    private let storageFileURL: URL
    private let scheduler: any SpacedMasteryStrategy
    private let widgetBridge: any WidgetSnapshotSyncing
    private var ledger: PolyrhythmPedagogyLedgerSnapshot

    /// 【业务意图】：初始化道场持久化账本 `actor`，若磁盘已有 `PBX2` 校验账本则自动解封恢复，否则初始化 7 套必修课题种子卡片。
    /// 【边界条件】：当自定义路径未指定时默认存入应用 `Application Support/PolyBoxPedagogy/pedagogy_ledger_v2.pbx`（沙盒不可达时回退 `temporaryDirectory`）。
    /// 【副作用说明】：按需执行首次只读磁盘恢复。
    public init(
        customStorageFileURL: URL? = nil,
        scheduler: any SpacedMasteryStrategy = FsrsV45SpacedMasteryScheduler(),
        widgetBridge: any WidgetSnapshotSyncing = AppGroupWidgetSnapshotBridge(),
        seedReferenceDate: Date = Date()
    ) {
        let resolvedURL = customStorageFileURL ?? Self.defaultStorageURL()
        self.storageFileURL = resolvedURL
        self.scheduler = scheduler
        self.widgetBridge = widgetBridge

        if FileManager.default.fileExists(atPath: resolvedURL.path) {
            do {
                let rawBytes = try Data(contentsOf: resolvedURL)
                self.ledger = try AtomicChecksumCodec.unsealBinaryEnvelope(
                    rawBytes,
                    as: PolyrhythmPedagogyLedgerSnapshot.self,
                    artifactName: "PolyrhythmPedagogyLedger"
                )
            } catch {
                self.ledger = PolyrhythmPedagogyLedgerSnapshot.makeFactorySeedLedger(now: seedReferenceDate)
            }
        } else {
            self.ledger = PolyrhythmPedagogyLedgerSnapshot.makeFactorySeedLedger(now: seedReferenceDate)
        }
    }

    /// 【业务意图】：读取当前内存账本快照及实时计算的 Murphy-Brier 分解报告。
    /// 【边界条件】：零挂起点原子快照拷贝。
    /// 【副作用说明】：纯只读查询。
    public func currentSnapshotAndBrierReport() -> (
        ledger: PolyrhythmPedagogyLedgerSnapshot,
        brierReport: MurphyBrierDecompositionReport
    ) {
        (ledger, MurphyBrierCalibrationAnalyzer.evaluateLedger(ledger.brierRecords))
    }

    /// 【业务意图】：在单一无 `await` 挂起点的原子事务内更新指定课题的 FSRS v4.5 稳定度/下次复习时间、追加 Murphy-Brier 校准记录、执行 `PBX2` CRC32 落盘并刷新 `WidgetSnapshotSyncing` 待练队列。
    /// 【边界条件】：因方法体内无任何 `await` 悬浮点，Swift 6 Actor 隔离从编译期与运行期双重杜绝并发重入丢更新竞态。
    /// 【副作用说明】：更新内存账本、写入 `.atomic` 校验文件并通知 `widgetBridge`。
    @discardableResult
    public func commitCalibrationSession(
        curriculum: PolyrhythmRatioCurriculumSpec,
        confidenceBet: MetacognitiveConfidenceBet,
        telemetryReport: PolyrhythmPhaseTelemetryReport,
        reviewedAt: Date,
        widgetContext: DojoWidgetSyncContext
    ) throws -> (
        updatedCard: FsrsPolyrhythmCard,
        brierReport: MurphyBrierDecompositionReport,
        dueCardCount: Int
    ) {
        // 1. 定位或补齐目标 FSRS 卡片（全程零 await 同步内存变更）
        let idx = ledger.cards.firstIndex { $0.id == curriculum.id }
        let existingCard = idx.map { ledger.cards[$0] } ?? FsrsPolyrhythmCard(
            id: curriculum.id,
            ratioCode: curriculum.ratioCode,
            englishTitle: curriculum.englishTitle,
            stabilityDays: 0.0,
            difficulty: curriculum.priorDifficulty,
            lastReviewedAt: nil,
            nextDueAt: reviewedAt
        )

        let elapsedDays: Double
        if let last = existingCard.lastReviewedAt {
            elapsedDays = max(0.0, reviewedAt.timeIntervalSince(last) / 86_400.0)
        } else {
            elapsedDays = 0.0
        }

        let grade = min(max(telemetryReport.recommendedFsrsGrade, 1), 4)
        let scheduled = scheduler.scheduleNextReview(
            currentStabilityDays: existingCard.stabilityDays,
            currentDifficulty: existingCard.difficulty,
            elapsedDays: elapsedDays,
            grade: grade
        )

        var nextCard = existingCard
        nextCard.stabilityDays = scheduled.nextStabilityDays
        nextCard.difficulty = scheduled.nextDifficulty
        nextCard.lastReviewedAt = reviewedAt
        nextCard.nextDueAt = reviewedAt.addingTimeInterval(scheduled.nextIntervalDays * 86_400.0)
        nextCard.reviewCount += 1
        if grade == 1 {
            nextCard.lapseCount += 1
        }
        nextCard.lastVectorStrengthR = telemetryReport.combinedVectorStrengthR

        if let cardIndex = idx {
            ledger.cards[cardIndex] = nextCard
        } else {
            ledger.cards.append(nextCard)
        }

        // 2. 追加 Murphy-Brier 校准记录并计算最新三项分解
        let trialRecord = BrierCalibrationTrialRecord(
            recordedAt: reviewedAt,
            ratioCode: curriculum.ratioCode,
            confidenceBet: confidenceBet,
            didPassObjectiveGate: telemetryReport.isObjectiveMasteryPass,
            measuredVectorStrengthR: telemetryReport.combinedVectorStrengthR,
            measuredGapDriftPercent: telemetryReport.gapTempoDriftPercent
        )
        ledger.brierRecords.append(trialRecord)
        let brierReport = MurphyBrierCalibrationAnalyzer.evaluateLedger(ledger.brierRecords)

        // 3. 封装 PBX2 CRC32 二进制帧并原子落盘
        try persistLedgerAtomically()

        // 4. 统计到期卡片与优先待练课题，立即同步刷新 WidgetSnapshotBridge
        let sortedByDue = ledger.cards.sorted { $0.nextDueAt < $1.nextDueAt }
        let dueCards = sortedByDue.filter { $0.isDue(at: reviewedAt) }
        let nextPriorityCard = dueCards.first ?? sortedByDue.first ?? nextCard
        let recentRValues = ledger.brierRecords.suffix(14).map(\.measuredVectorStrengthR)
        let avgR = recentRValues.isEmpty
            ? telemetryReport.combinedVectorStrengthR
            : (recentRValues.reduce(0.0, +) / Double(recentRValues.count))

        let widgetSnap = WidgetHorologyBundleSnapshot(
            generatedAt: reviewedAt,
            activeThemeRaw: widgetContext.activeThemeRaw,
            activePresetID: widgetContext.activePresetID,
            activePresetTitle: widgetContext.activePresetTitle,
            rotorRatioBadge: widgetContext.rotorRatioBadge,
            temperamentBadge: widgetContext.temperamentBadge,
            tempoBpm: widgetContext.tempoBpm,
            luthieryMaterialBadge: widgetContext.luthieryMaterialBadge,
            duePolyrhythmCardCount: dueCards.count,
            nextDuePolyrhythmTitle: nextPriorityCard.englishTitle,
            averagePhaseCoherenceR: avgR,
            recentBrierCalibrationScore: brierReport.brierScoreBS
        )
        try widgetBridge.writeSnapshot(widgetSnap)

        return (nextCard, brierReport, dueCards.count)
    }

    /// 【业务意图】：重置全部 FSRS 卡片与 Brier 校准历史至出厂种子状态（供测试与用户显式重置调用）。
    /// 【边界条件】：同样执行原子覆写落盘。
    /// 【副作用说明】：重置内存与磁盘账本。
    public func resetLedger(now: Date = Date()) throws {
        ledger = PolyrhythmPedagogyLedgerSnapshot.makeFactorySeedLedger(now: now)
        try persistLedgerAtomically()
    }

    private func persistLedgerAtomically() throws {
        let dirURL = storageFileURL.deletingLastPathComponent()
        if !FileManager.default.fileExists(atPath: dirURL.path) {
            do {
                try FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)
            } catch {
                throw PolyBoxError.storageContainerUnavailable(identifier: dirURL.path)
            }
        }
        let sealedBytes = try AtomicChecksumCodec.sealBinaryEnvelope(
            ledger,
            artifactName: "PolyrhythmPedagogyLedger"
        )
        do {
            try sealedBytes.write(to: storageFileURL, options: [.atomic])
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "PolyrhythmPedagogyLedger.atomicWrite",
                underlyingDetail: error.localizedDescription
            )
        }
    }

    private static func defaultStorageURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base
            .appendingPathComponent("PolyBoxPedagogy", isDirectory: true)
            .appendingPathComponent("pedagogy_ledger_v2.pbx", isDirectory: false)
    }
}
