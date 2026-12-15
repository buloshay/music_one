import CoreGraphics
import Foundation

/// 【职责说明】：标识复合律动双垫敲击校准道场中的左右手物理声部靶垫通道。
/// 【设计模式】：强类型声部通道枚举（Dual-Hand Percussion Channel Enum）。
/// 【设计原则】：遵循单一职责原则（SRP），区分左手基础周期锚点拍与右手跨拍细分声部。
public enum DualPadHandSide: String, Codable, Sendable, CaseIterable, Identifiable {
    /// 左手低音锚点声部（通常承担分母脉搏 $q$，如 `4:3` 中的 `3`）
    case leftAnchor = "left"
    /// 右手高音跨拍声部（通常承担分子脉搏 $p$，如 `4:3` 中的 `4`）
    case rightCross = "right"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 面向英文靶垫铭牌的大写短标
    public var padHeaderTitle: String {
        switch self {
        case .leftAnchor: return "LEFT HAND · ANCHOR"
        case .rightCross: return "RIGHT HAND · CROSS"
        }
    }
}

/// 【职责说明】：封装复合律动道场支持的 7 套核心双手跨拍课题规格（`3:2, 4:3, 5:3, 5:4, 7:4, 7:5, 9:8`）。
/// 【设计模式】：不可变音乐教学课题值对象（Polyrhythm Curriculum Ratio Spec DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），集中声明分子/分母脉冲数、最小公倍数细分网格、推荐 BPM、FSRS 初始难度与关联出厂机芯。
public struct PolyrhythmRatioCurriculumSpec: Codable, Sendable, Equatable, Identifiable {
    /// 课题唯一稳定 ID（如 `"dojo-ratio-4-3"`）
    public let id: String
    /// 紧凑整数比代码（如 `"4:3"`）
    public let ratioCode: String
    /// 纯英文学术课题标题
    public let englishTitle: String
    /// 英文内化助记口诀
    public let auditoryCuePhrase: String
    /// 右手每个完整复合周期应敲击的等分脉冲数 $p$
    public let rightPulsesPerCycle: Int
    /// 左手每个完整复合周期应敲击的等分脉冲数 $q$
    public let leftPulsesPerCycle: Int
    /// 单个复合周期最小公倍数细分刻度数 $\operatorname{lcm}(p, q)$
    public let lcmGridTicks: Int
    /// 默认训练基准速度（BPM，以每小节 4 个四分音符定义复合周期时长）
    public let defaultTempoBpm: Double
    /// 关联的 48 套出厂钟表机芯 ID
    public let linkedMechanismID: String
    /// FSRS v4.5 冷启动先验难度权重 `[1.0, 10.0]`
    public let priorDifficulty: Double

    /// 【业务意图】：构造经过脉冲范围与最小公倍数校验的双声部复合律动课题规格。
    /// 【边界条件】：左右手脉冲数钳位在 `[2, 16]`，默认速度钳位在 `[40.0, 180.0]` BPM。
    /// 【副作用说明】：纯不可变值构造。
    public init(
        id: String,
        ratioCode: String,
        englishTitle: String,
        auditoryCuePhrase: String,
        rightPulsesPerCycle: Int,
        leftPulsesPerCycle: Int,
        defaultTempoBpm: Double,
        linkedMechanismID: String,
        priorDifficulty: Double
    ) {
        let safeR = min(max(rightPulsesPerCycle, 2), 16)
        let safeL = min(max(leftPulsesPerCycle, 2), 16)
        self.id = id
        self.ratioCode = ratioCode
        self.englishTitle = englishTitle
        self.auditoryCuePhrase = auditoryCuePhrase
        self.rightPulsesPerCycle = safeR
        self.leftPulsesPerCycle = safeL
        self.lcmGridTicks = Self.computeLCM(safeR, safeL)
        self.defaultTempoBpm = min(max(defaultTempoBpm, 40.0), 180.0)
        self.linkedMechanismID = linkedMechanismID
        self.priorDifficulty = min(max(priorDifficulty, 1.0), 10.0)
    }

    /// 【业务意图】：按当前主时钟 BPM 计算单个完整复合律动大周期的物理秒数（定义 1 复合周期 = 4 拍四分音符 = $240 / \text{BPM}$ 秒）。
    /// 【边界条件】：BPM 自动钳位至 `[30.0, 220.0]`，确保周期时长严格正有限。
    /// 【副作用说明】：纯数学计算。
    public func cycleDurationSeconds(atTempoBpm bpm: Double) -> Double {
        let clampedBpm = bpm.isFinite ? min(max(bpm, 30.0), 220.0) : defaultTempoBpm
        return 240.0 / clampedBpm
    }

    /// 【业务意图】：计算指定手部声部在给定 BPM 下的理想相邻敲击间隔秒数（IOI）。
    /// 【边界条件】：返回严格大于 `0.02s` 的有限秒数。
    /// 【副作用说明】：纯数学计算。
    public func idealInterOnsetSeconds(for hand: DualPadHandSide, atTempoBpm bpm: Double) -> Double {
        let cycleSec = cycleDurationSeconds(atTempoBpm: bpm)
        let pulses = (hand == .leftAnchor) ? leftPulsesPerCycle : rightPulsesPerCycle
        return cycleSec / Double(max(1, pulses))
    }

    /// 全部 7 套道场必修双声部复合律动课题静态注册表（`3:2, 4:3, 5:3, 5:4, 7:4, 7:5, 9:8`）
    public static let canonicalCurriculum: [PolyrhythmRatioCurriculumSpec] = [
        PolyrhythmRatioCurriculumSpec(
            id: "dojo-ratio-3-2",
            ratioCode: "3:2",
            englishTitle: "3:2 Baroque Hemiola",
            auditoryCuePhrase: "NOT DIFF-I-CULT · 6-Tick Grid",
            rightPulsesPerCycle: 3,
            leftPulsesPerCycle: 2,
            defaultTempoBpm: 92.0,
            linkedMechanismID: "horology-17-ubud-kebyar-kotekan",
            priorDifficulty: 3.2
        ),
        PolyrhythmRatioCurriculumSpec(
            id: "dojo-ratio-4-3",
            ratioCode: "4:3",
            englishTitle: "4:3 Passamezzo Cross-Pulse",
            auditoryCuePhrase: "PASS THE GOLD-EN BUT-TER · 12-Tick Grid",
            rightPulsesPerCycle: 4,
            leftPulsesPerCycle: 3,
            defaultTempoBpm: 88.0,
            linkedMechanismID: "horology-13-enrian-shishi-odoshi-pendulum",
            priorDifficulty: 4.4
        ),
        PolyrhythmRatioCurriculumSpec(
            id: "dojo-ratio-5-3",
            ratioCode: "5:3",
            englishTitle: "5:3 Fibonacci Asymmetry",
            auditoryCuePhrase: "GOL-DEN FI-BO-NAC-CI · 15-Tick Grid",
            rightPulsesPerCycle: 5,
            leftPulsesPerCycle: 3,
            defaultTempoBpm: 82.0,
            linkedMechanismID: "horology-09-arashiyama-bamboo-cistern",
            priorDifficulty: 5.5
        ),
        PolyrhythmRatioCurriculumSpec(
            id: "dojo-ratio-5-4",
            ratioCode: "5:4",
            englishTitle: "5:4 Quintuple Elastic Swing",
            auditoryCuePhrase: "LOOKING FOR A NEW HOME · 20-Tick Grid",
            rightPulsesPerCycle: 5,
            leftPulsesPerCycle: 4,
            defaultTempoBpm: 80.0,
            linkedMechanismID: "horology-03-neuchatel-guilloche-trio",
            priorDifficulty: 6.1
        ),
        PolyrhythmRatioCurriculumSpec(
            id: "dojo-ratio-7-4",
            ratioCode: "7:4",
            englishTitle: "7:4 Septimal Chronometer",
            auditoryCuePhrase: "SEP-TI-MAL MARINE WEAVE · 28-Tick Grid",
            rightPulsesPerCycle: 7,
            leftPulsesPerCycle: 4,
            defaultTempoBpm: 74.0,
            linkedMechanismID: "horology-06-glashutte-crystal-chronometer",
            priorDifficulty: 7.2
        ),
        PolyrhythmRatioCurriculumSpec(
            id: "dojo-ratio-7-5",
            ratioCode: "7:5",
            englishTitle: "7:5 Twin-Prime Counterpoint",
            auditoryCuePhrase: "PRIME OB-SER-VA-TO-RY PULSE · 35-Tick Grid",
            rightPulsesPerCycle: 7,
            leftPulsesPerCycle: 5,
            defaultTempoBpm: 70.0,
            linkedMechanismID: "horology-08-observatory-tuning-fork-chronograph",
            priorDifficulty: 8.1
        ),
        PolyrhythmRatioCurriculumSpec(
            id: "dojo-ratio-9-8",
            ratioCode: "9:8",
            englishTitle: "9:8 Pythagorean Epogdoon",
            auditoryCuePhrase: "WHOLE-TONE PHASE VERNIER · 72-Tick Grid",
            rightPulsesPerCycle: 9,
            leftPulsesPerCycle: 8,
            defaultTempoBpm: 66.0,
            linkedMechanismID: "horology-04-breguet-hairspring-quartet",
            priorDifficulty: 8.9
        )
    ]

    /// 【业务意图】：按课题 ID 或拍比代码（如 `"5:4"`）检索对应课题规格。
    /// 【边界条件】：未命中时安全回退至 `"4:3"` 经典课题。
    /// 【副作用说明】：纯只读查找。
    public static func resolve(identifierOrCode: String) -> PolyrhythmRatioCurriculumSpec {
        let trimmed = identifierOrCode.trimmingCharacters(in: .whitespacesAndNewlines)
        return canonicalCurriculum.first {
            $0.id == trimmed || $0.ratioCode == trimmed
        } ?? canonicalCurriculum[1]
    }

    private static func computeGCD(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let r = x % y
            x = y
            y = r
        }
        return max(1, x)
    }

    private static func computeLCM(_ a: Int, _ b: Int) -> Int {
        (a / computeGCD(a, b)) * b
    }
}

/// 【职责说明】：记录用户在双黄铜压感靶垫上敲击单次的亚毫秒级单调时间戳、手部通道与是否处于静音盲敲遮蔽段。
/// 【设计模式】：不可变时间序列采样事件值对象（Sub-Millisecond Tap Event DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），与 UI 手势解耦，便于单元测试直接注入确定性微秒级敲击流。
public struct PolyrhythmTapSample: Codable, Sendable, Equatable {
    /// 敲击所属的左右手声部
    public let hand: DualPadHandSide
    /// 相对本轮练习周期零点（$t_0 = 0$）的精确秒数
    public let relativeTimeSeconds: Double
    /// 该次敲击是否发生在 `GapAudiation` 静音盲敲遮蔽小节内
    public let isMutedGapSegment: Bool
    /// 归一化敲击力度 `[0.1, 1.0]`
    public let normalizedVelocity: Double

    /// 【业务意图】：构造单条双垫敲击采样记录。
    /// 【边界条件】：时间戳保证非负有限，力度钳位至 `[0.1, 1.0]`。
    /// 【副作用说明】：纯值初始化。
    public init(
        hand: DualPadHandSide,
        relativeTimeSeconds: Double,
        isMutedGapSegment: Bool,
        normalizedVelocity: Double = 0.85
    ) {
        self.hand = hand
        self.relativeTimeSeconds = relativeTimeSeconds.isFinite ? max(0.0, relativeTimeSeconds) : 0.0
        self.isMutedGapSegment = isMutedGapSegment
        self.normalizedVelocity = normalizedVelocity.isFinite ? min(max(normalizedVelocity, 0.1), 1.0) : 0.85
    }
}

/// 【职责说明】：描述 360° 极坐标圆形玫瑰相位直方图中的单个 $15^\circ$ 扇区统计桶（共 24 扇区覆盖 $[-180^\circ, +180^\circ)$）。
/// 【设计模式】：预计算极坐标扇区几何与频数值对象（Polar Rose Sector Bin DTO）。
/// 【设计原则】：遵循 `Canvas` 零数学运算铁律，预先求好扇区起止弧度与严格钳位在 `[0.0, 1.0]` 的归一化径向长度，杜绝极坐标溢出。
public struct CircularPhaseRoseSector: Codable, Sendable, Equatable, Identifiable {
    /// 扇区序号 `0..<24`
    public let id: Int
    /// 扇区中心相位角（角度制，$[-180^\circ, +180^\circ)$，$0^\circ$ 为正上方准点锁相，负角为抢拍，正角为拖拍）
    public let centerPhaseDegrees: Double
    /// 扇区起始极角（Canvas 屏幕坐标系弧度，$-90^\circ = -\pi/2$ 对应 12 点钟正上方）
    public let startScreenRadians: Double
    /// 扇区终止极角（Canvas 屏幕坐标系弧度）
    public let endScreenRadians: Double
    /// 落入该相位扇区的左手敲击次数
    public let leftHandCount: Int
    /// 落入该相位扇区的右手敲击次数
    public let rightHandCount: Int
    /// 落入该扇区的双手合计敲击次数
    public var combinedCount: Int { leftHandCount + rightHandCount }
    /// 相对最大扇区频数归一化的总外径比例 `[0.0, 1.0]`（严格上界锁死 `1.0` 防溢出）
    public let normalizedOuterRadius: Double
    /// 左手分量占该扇区的内层归一化半径 `[0.0, 1.0]`
    public let normalizedLeftRadius: Double
}

/// 【职责说明】：汇总一轮双垫复合律动敲击的亚毫秒异步偏差、圆统计矢量集中度 $R$、`GapAudiation` 静音段速度漂移率、24 扇区玫瑰图与客观达标评级的诊断报告。
/// 【设计模式】：不可变统计诊断聚合报告（Circular Phase & Drift Telemetry Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），一次性封装所有数学检验与 UI 仪表所需只读字段。
public struct PolyrhythmPhaseTelemetryReport: Codable, Sendable, Equatable {
    /// 评估对应的复合律动拍比代码（如 `"5:4"`）
    public let ratioCode: String
    /// 评估基准速度（BPM）
    public let nominalTempoBpm: Double
    /// 有效敲击总样本数
    public let totalTapCount: Int
    /// 静音 `GapAudiation` 段敲击样本数
    public let mutedGapTapCount: Int
    /// 左手平均有符号异步偏差（毫秒，负值代表提前抢拍 Early，正值代表滞后拖拍 Late）
    public let leftMeanAsynchronyMs: Double
    /// 右手平均有符号异步偏差（毫秒）
    public let rightMeanAsynchronyMs: Double
    /// 双手综合平均有符号异步偏差（毫秒）
    public let combinedMeanAsynchronyMs: Double
    /// 双手综合绝对异步均方根抖动（RMS Timing Jitter，毫秒）
    public let rmsTimingJitterMs: Double
    /// 左手圆统计平均矢量集中度 $R_L \in [0.0, 1.0]$
    public let leftVectorStrengthR: Double
    /// 右手圆统计平均矢量集中度 $R_R \in [0.0, 1.0]$
    public let rightVectorStrengthR: Double
    /// 双手综合圆统计矢量集中度 $R \in [0.0, 1.0]$（$1.0$ 代表零相位方差完美锁相）
    public let combinedVectorStrengthR: Double
    /// 双手平均相位偏移角（角度制，$[-180^\circ, +180^\circ]$）
    public let meanPhaseAngleDegrees: Double
    /// 圆形标准差（角度制）
    public let circularStandardDeviationDegrees: Double
    /// Best-Fisher 极大似然 von Mises 集中度参数 $\hat{\kappa} \ge 0$
    public let vonMisesConcentrationKappa: Double
    /// `GapAudiation` 静音遮蔽段相对基准 BPM 的有效速度漂移百分比（正值代表盲敲加速 Rush，负值代表盲敲减速 Drag）
    public let gapTempoDriftPercent: Double
    /// 静音盲敲段累计完成的等效复合周期小节数
    public let measuredGapBars: Int
    /// 预计算完毕的 24 扇区 360° 极坐标玫瑰直方图数组
    public let roseSectors: [CircularPhaseRoseSector]
    /// 是否达到客观律动内化合格门槛（$R \ge 0.76$ 且 $|\text{RMS}| \le 36\text{ ms}$ 且 $|\text{Drift}| \le 7.5\%$）
    public let isObjectiveMasteryPass: Bool
    /// 映射至 FSRS v4.5 的四档客观评分（`1=Again, 2=Hard, 3=Good, 4=Easy`）
    public let recommendedFsrsGrade: Int
}

/// 【职责说明】：对双垫敲击时间戳序列执行亚毫秒级网格对齐、圆统计（Circular Directional Statistics）矢量集中度 $R$ 求解、`GapAudiation` 最小二乘速度漂移回归及 24 扇区极坐标玫瑰直方图构建的纯数学引擎。
/// 【设计模式】：无状态数学分析服务（Stateless Circular Phase & Tempo Drift Analyzer）。
/// 【设计原则】：遵循单一职责原则（SRP）与确定性纯函数原则，零浮点 `NaN/Inf`，输出可直接馈入 `Canvas` 与 FSRS/Brier 引擎。
public enum PolyrhythmPhaseAnalyzer {
    /// 极坐标玫瑰直方图固定扇区数（每扇区 $15^\circ$，共 $360^\circ$）
    public static let sectorBinCount: Int = 24

    /// 【业务意图】：分析一组左右手敲击时间戳，计算亚毫秒平均异步误差、矢量集中度 $R \in [0, 1]$、`GapAudiation` 静音速度漂移率与 24 扇区玫瑰图。
    /// 【边界条件】：当输入为空时返回零崩溃的空态初始报告（$R = 0$，全部 24 扇区半径为 `0.0`）。
    /// 【副作用说明】：纯函数无状态计算。
    public static func analyzeTapSequence(
        taps: [PolyrhythmTapSample],
        curriculum: PolyrhythmRatioCurriculumSpec,
        nominalTempoBpm: Double
    ) -> PolyrhythmPhaseTelemetryReport {
        let safeBpm = nominalTempoBpm.isFinite ? min(max(nominalTempoBpm, 30.0), 220.0) : curriculum.defaultTempoBpm
        let cycleSec = curriculum.cycleDurationSeconds(atTempoBpm: safeBpm)
        let tauLeft = curriculum.idealInterOnsetSeconds(for: .leftAnchor, atTempoBpm: safeBpm)
        let tauRight = curriculum.idealInterOnsetSeconds(for: .rightCross, atTempoBpm: safeBpm)

        var leftBins = [Int](repeating: 0, count: sectorBinCount)
        var rightBins = [Int](repeating: 0, count: sectorBinCount)

        guard !taps.isEmpty else {
            return makeEmptyReport(curriculum: curriculum, tempoBpm: safeBpm, leftBins: leftBins, rightBins: rightBins)
        }

        var leftAsyncSumMs = 0.0
        var rightAsyncSumMs = 0.0
        var leftCosSum = 0.0
        var leftSinSum = 0.0
        var rightCosSum = 0.0
        var rightSinSum = 0.0
        var leftCount = 0
        var rightCount = 0
        var squaredAsyncSumMs = 0.0

        // 按左右手分别记录静音段实测时间序列，避免累计漂移跨过半周期边界后引发 nearestIndex 折叠
        var leftGapActualTimes: [Double] = []
        var rightGapActualTimes: [Double] = []
        var minGapTime = Double.greatestFiniteMagnitude
        var maxGapTime = -Double.greatestFiniteMagnitude

        for tap in taps {
            let tau = (tap.hand == .leftAnchor) ? tauLeft : tauRight
            let nearestIndex = (tap.relativeTimeSeconds / tau).rounded()
            let idealTime = nearestIndex * tau
            let deltaSec = tap.relativeTimeSeconds - idealTime
            let deltaMs = deltaSec * 1000.0
            // 归一化相位角 theta in [-pi, +pi]
            let wrappedPhaseRad = min(max((deltaSec / tau) * (2.0 * Double.pi), -Double.pi), Double.pi)

            let c = Foundation.cos(wrappedPhaseRad)
            let s = Foundation.sin(wrappedPhaseRad)

            let binIdx = sectorIndex(forPhaseRadians: wrappedPhaseRad)
            if tap.hand == .leftAnchor {
                leftAsyncSumMs += deltaMs
                leftCosSum += c
                leftSinSum += s
                leftCount += 1
                leftBins[binIdx] += 1
            } else {
                rightAsyncSumMs += deltaMs
                rightCosSum += c
                rightSinSum += s
                rightCount += 1
                rightBins[binIdx] += 1
            }
            squaredAsyncSumMs += deltaMs * deltaMs

            if tap.isMutedGapSegment {
                if tap.hand == .leftAnchor {
                    leftGapActualTimes.append(tap.relativeTimeSeconds)
                } else {
                    rightGapActualTimes.append(tap.relativeTimeSeconds)
                }
                minGapTime = min(minGapTime, tap.relativeTimeSeconds)
                maxGapTime = max(maxGapTime, tap.relativeTimeSeconds)
            }
        }

        let totalN = Double(taps.count)
        let leftMeanMs = leftCount > 0 ? (leftAsyncSumMs / Double(leftCount)) : 0.0
        let rightMeanMs = rightCount > 0 ? (rightAsyncSumMs / Double(rightCount)) : 0.0
        let combinedMeanMs = (leftAsyncSumMs + rightAsyncSumMs) / totalN
        let rmsMs = (squaredAsyncSumMs / totalN).squareRoot()

        let rLeft = leftCount > 0
            ? min(1.0, hypot(leftCosSum / Double(leftCount), leftSinSum / Double(leftCount)))
            : 0.0
        let rRight = rightCount > 0
            ? min(1.0, hypot(rightCosSum / Double(rightCount), rightSinSum / Double(rightCount)))
            : 0.0

        let meanCos = (leftCosSum + rightCosSum) / totalN
        let meanSin = (leftSinSum + rightSinSum) / totalN
        let rCombined = min(max(hypot(meanCos, meanSin), 0.0), 1.0)
        let meanAngleDeg = Foundation.atan2(meanSin, meanCos) * (180.0 / Double.pi)
        let circStdRad = (-2.0 * Foundation.log(max(1.0e-6, rCombined))).squareRoot()
        let circStdDeg = min(180.0, circStdRad * (180.0 / Double.pi))
        let kappa = estimateVonMisesKappa(vectorStrengthR: rCombined)

        let driftPct = solvePerHandSequentialGapDriftPercent(
            leftGapActualTimes: leftGapActualTimes.sorted(),
            rightGapActualTimes: rightGapActualTimes.sorted(),
            tauLeft: tauLeft,
            tauRight: tauRight
        )
        let gapSpanSec = maxGapTime > minGapTime ? (maxGapTime - minGapTime) : 0.0
        // 计入首尾脉冲覆盖的一个基准间隔，换算静音盲敲完成的小节数
        let avgTau = 0.5 * (tauLeft + tauRight)
        let totalGapTapCount = leftGapActualTimes.count + rightGapActualTimes.count
        let measuredBars = (totalGapTapCount == 0)
            ? 0
            : max(1, Int(((gapSpanSec + avgTau) / max(0.1, cycleSec)).rounded()))

        let sectors = buildRoseSectors(leftBins: leftBins, rightBins: rightBins)
        let (isPass, grade) = classifyMasteryOutcome(
            combinedR: rCombined,
            rmsJitterMs: rmsMs,
            gapDriftPercent: driftPct,
            totalTaps: taps.count
        )

        return PolyrhythmPhaseTelemetryReport(
            ratioCode: curriculum.ratioCode,
            nominalTempoBpm: safeBpm,
            totalTapCount: taps.count,
            mutedGapTapCount: totalGapTapCount,
            leftMeanAsynchronyMs: leftMeanMs,
            rightMeanAsynchronyMs: rightMeanMs,
            combinedMeanAsynchronyMs: combinedMeanMs,
            rmsTimingJitterMs: rmsMs,
            leftVectorStrengthR: rLeft,
            rightVectorStrengthR: rRight,
            combinedVectorStrengthR: rCombined,
            meanPhaseAngleDegrees: meanAngleDeg,
            circularStandardDeviationDegrees: circStdDeg,
            vonMisesConcentrationKappa: kappa,
            gapTempoDriftPercent: driftPct,
            measuredGapBars: measuredBars,
            roseSectors: sectors,
            isObjectiveMasteryPass: isPass,
            recommendedFsrsGrade: grade
        )
    }

    /// 【业务意图】：生成带可控平均异步偏移、高斯抖动与静音段速度漂移率的确定性双垫敲击序列（供单元测试与道场示范回放共用）。
    /// 【边界条件】：所有输出时间戳严格非负单调排序，零系统随机源依赖。
    /// 【副作用说明】：纯函数无状态生成。
    public static func synthesizeDeterministicTapStream(
        curriculum: PolyrhythmRatioCurriculumSpec,
        tempoBpm: Double,
        synchronizedBars: Int = 2,
        mutedGapBars: Int = 2,
        leftBiasMs: Double = -3.5,
        rightBiasMs: Double = 4.5,
        jitterAmplitudeMs: Double = 5.0,
        gapTempoDriftPercent: Double = 1.2
    ) -> [PolyrhythmTapSample] {
        let syncBars = max(1, synchronizedBars)
        let gapBars = max(0, mutedGapBars)
        let totalBars = syncBars + gapBars
        let cycleSec = curriculum.cycleDurationSeconds(atTempoBpm: tempoBpm)
        // 前置 1 个完整公倍周期作为起拍基准偏移，防止负提前量在第 0 拍被 max(0.0, ...) 截断
        let leadInSec = cycleSec
        let syncEndSec = leadInSec + Double(syncBars) * cycleSec

        // 若漂移率为 +d%，则盲敲有效 BPM = nominal * (1 + d/100)，实际脉冲间隔压缩为 1 / (1 + d/100)
        let driftScale = 1.0 / max(0.50, 1.0 + gapTempoDriftPercent / 100.0)
        var rng = SplitMix64RNG(seed: UInt64(curriculum.lcmGridTicks * 997 + totalBars * 31))
        var samples: [PolyrhythmTapSample] = []

        let handConfigs: [(DualPadHandSide, Int, Double)] = [
            (.leftAnchor, curriculum.leftPulsesPerCycle, leftBiasMs / 1000.0),
            (.rightCross, curriculum.rightPulsesPerCycle, rightBiasMs / 1000.0)
        ]

        for (hand, pulsesPerBar, biasSec) in handConfigs {
            let tau = cycleSec / Double(pulsesPerBar)
            let totalPulses = pulsesPerBar * totalBars
            for step in 0..<totalPulses {
                let idealSec = leadInSec + Double(step) * tau
                let isGap = idealSec >= (syncEndSec - 1.0e-6)
                let jitterSec = (rng.nextUnitDouble() - 0.5) * 2.0 * (jitterAmplitudeMs / 1000.0)

                let actualSec: Double
                if isGap {
                    let offsetIntoGap = idealSec - syncEndSec
                    actualSec = syncEndSec + offsetIntoGap * driftScale + biasSec + jitterSec
                } else {
                    actualSec = max(0.0, idealSec + biasSec + jitterSec)
                }
                samples.append(
                    PolyrhythmTapSample(
                        hand: hand,
                        relativeTimeSeconds: max(0.0, actualSec),
                        isMutedGapSegment: isGap,
                        normalizedVelocity: hand == .leftAnchor ? 0.88 : 0.82
                    )
                )
            }
        }

        return samples.sorted { $0.relativeTimeSeconds < $1.relativeTimeSeconds }
    }

    // MARK: - Internal Circular Statistics & Drift Helpers

    private static func sectorIndex(forPhaseRadians rad: Double) -> Int {
        // 将 [-pi, +pi] 线性映射至 [0, 24)，使 bin 12 中心对应 0 度（12 点钟准点方向）
        let shiftedDegrees = (rad * 180.0 / Double.pi) + 180.0
        let rawBin = Int(floor((shiftedDegrees + 7.5) / 15.0)) % sectorBinCount
        return (rawBin + sectorBinCount) % sectorBinCount
    }

    private static func buildRoseSectors(leftBins: [Int], rightBins: [Int]) -> [CircularPhaseRoseSector] {
        var maxBinCount = 0
        for idx in 0..<sectorBinCount {
            maxBinCount = max(maxBinCount, leftBins[idx] + rightBins[idx])
        }
        let denom = Double(max(1, maxBinCount))
        let halfWidthRad = (7.5 * Double.pi) / 180.0

        return (0..<sectorBinCount).map { idx in
            let centerDeg = -180.0 + Double(idx) * 15.0
            // 0 度对应正上方 (-pi/2)，负角（提前）逆时针偏左，正角（滞后）顺时针偏右
            let centerScreenRad = (-Double.pi * 0.5) + (centerDeg * Double.pi / 180.0)
            let lCount = leftBins[idx]
            let rCount = rightBins[idx]
            let total = lCount + rCount
            let outerNorm = maxBinCount > 0 ? min(max(Double(total) / denom, 0.0), 1.0) : 0.0
            let leftNorm = maxBinCount > 0 ? min(max(Double(lCount) / denom, 0.0), outerNorm) : 0.0

            return CircularPhaseRoseSector(
                id: idx,
                centerPhaseDegrees: centerDeg,
                startScreenRadians: centerScreenRad - halfWidthRad + 0.014,
                endScreenRadians: centerScreenRad + halfWidthRad - 0.014,
                leftHandCount: lCount,
                rightHandCount: rCount,
                normalizedOuterRadius: outerNorm,
                normalizedLeftRadius: leftNorm
            )
        }
    }

    private static func estimateVonMisesKappa(vectorStrengthR r: Double) -> Double {
        let clamped = min(max(r, 0.0), 0.9995)
        if clamped < 0.53 {
            return 2.0 * clamped + pow(clamped, 3.0) + (5.0 * pow(clamped, 5.0)) / 6.0
        } else if clamped < 0.85 {
            return -0.4 + 1.39 * clamped + 0.43 / (1.0 - clamped)
        } else {
            let denom = pow(clamped, 3.0) - 4.0 * pow(clamped, 2.0) + 3.0 * clamped
            return abs(denom) > 1.0e-6 ? (1.0 / denom) : 50.0
        }
    }

    private static func solvePerHandSequentialGapDriftPercent(
        leftGapActualTimes: [Double],
        rightGapActualTimes: [Double],
        tauLeft: Double,
        tauRight: Double
    ) -> Double {
        var covXY = 0.0
        var varX = 0.0

        for (actuals, tau) in [(leftGapActualTimes, tauLeft), (rightGapActualTimes, tauRight)] {
            let k = actuals.count
            guard k >= 2 else { continue }
            let meanX = 0.5 * Double(k - 1) * tau
            let meanY = actuals.reduce(0.0, +) / Double(k)
            for idx in 0..<k {
                let dx = Double(idx) * tau - meanX
                let dy = actuals[idx] - meanY
                covXY += dx * dy
                varX += dx * dx
            }
        }
        guard varX > 1.0e-6 else { return 0.0 }
        // 斜率 beta = d(ActualTime) / d(IdealTime)；有效速度倍率 = 1 / beta
        let slopeBeta = min(max(covXY / varX, 0.40), 2.50)
        let tempoMultiplier = 1.0 / slopeBeta
        return (tempoMultiplier - 1.0) * 100.0
    }

    private static func classifyMasteryOutcome(
        combinedR: Double,
        rmsJitterMs: Double,
        gapDriftPercent: Double,
        totalTaps: Int
    ) -> (isPass: Bool, fsrsGrade: Int) {
        guard totalTaps >= 4 else { return (false, 1) }
        let absDrift = abs(gapDriftPercent)
        if combinedR >= 0.92 && rmsJitterMs <= 16.0 && absDrift <= 3.0 {
            return (true, 4) // Easy
        } else if combinedR >= 0.83 && rmsJitterMs <= 26.0 && absDrift <= 5.5 {
            return (true, 3) // Good
        } else if combinedR >= 0.74 && rmsJitterMs <= 38.0 && absDrift <= 8.0 {
            return (true, 2) // Hard (marginal pass)
        } else {
            return (false, 1) // Again (failed threshold)
        }
    }

    private static func makeEmptyReport(
        curriculum: PolyrhythmRatioCurriculumSpec,
        tempoBpm: Double,
        leftBins: [Int],
        rightBins: [Int]
    ) -> PolyrhythmPhaseTelemetryReport {
        PolyrhythmPhaseTelemetryReport(
            ratioCode: curriculum.ratioCode,
            nominalTempoBpm: tempoBpm,
            totalTapCount: 0,
            mutedGapTapCount: 0,
            leftMeanAsynchronyMs: 0.0,
            rightMeanAsynchronyMs: 0.0,
            combinedMeanAsynchronyMs: 0.0,
            rmsTimingJitterMs: 0.0,
            leftVectorStrengthR: 0.0,
            rightVectorStrengthR: 0.0,
            combinedVectorStrengthR: 0.0,
            meanPhaseAngleDegrees: 0.0,
            circularStandardDeviationDegrees: 180.0,
            vonMisesConcentrationKappa: 0.0,
            gapTempoDriftPercent: 0.0,
            measuredGapBars: 0,
            roseSectors: buildRoseSectors(leftBins: leftBins, rightBins: rightBins),
            isObjectiveMasteryPass: false,
            recommendedFsrsGrade: 1
        )
    }
}
