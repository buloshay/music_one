import Foundation

/// 【职责说明】：定义课前/校准前四档元认知把握度投注概率枚举（`25% / 50% / 75% / 95%`）。
/// 【设计模式】：离散概率投注值枚举（Metacognitive Confidence Wager Enum）。
/// 【设计原则】：遵循单一职责原则（SRP），与 `MurphyBrierCalibrationAnalyzer` 的四个可靠性分箱一一精确对齐，确保离散 Murphy 分解恒等式零舍入失真。
public enum MetacognitiveConfidenceBet: Int, Codable, Sendable, CaseIterable, Identifiable {
    /// 探索猜测档（25% 把握通过客观相位门槛）
    case exploratory25 = 25
    /// 半信半疑档（50% 把握通过客观相位门槛）
    case coinFlip50 = 50
    /// 稳健自信档（75% 把握通过客观相位门槛）
    case confident75 = 75
    /// 大师笃定档（95% 把握通过客观相位门槛）
    case certain95 = 95

    /// 唯一稳定整型百分比标识
    public var id: Int { rawValue }

    /// 精确浮点预测概率 $f \in \{0.25, 0.50, 0.75, 0.95\}$
    public var probabilityValue: Double {
        Double(rawValue) / 100.0
    }

    /// 面向英文把握度胶囊的紧凑标签（如 `"75%"`）
    public var capsuleTitle: String {
        "\(rawValue)%"
    }

    /// 面向无障碍与状态栏的英文语义短述
    public var confidenceSubtitle: String {
        switch self {
        case .exploratory25: return "25% · Exploratory"
        case .coinFlip50: return "50% · Uncertain"
        case .confident75: return "75% · Solid Lock"
        case .certain95: return "95% · Chronometer"
        }
    }
}

/// 【职责说明】：封装复合律动道场受保护五阶训练状态机（`Preview -> Synchronize -> GapAudiation -> PhaseAudit -> Calibrated`），管理敲击计数、静音盲敲小节进度与元认知把握度投注守卫。
/// 【设计模式】：受保护状态机领域门面（Domain-Specific Guarded State Machine Wrapper）。
/// 【设计原则】：遵循单一职责原则（SRP）与零崩溃防御式状态迁移，未完成 `GapAudiation` 静音盲敲小节或未选择把握度投注前严禁跳入 `Calibrated`，非法跳转一律抛出类型化 `PolyBoxError.stateTransitionDenied`。
public struct PolyrhythmDrillStateMachine: Sendable {
    /// 跟拍同步阶段解锁 `GapAudiation` 所需的最小有效双手敲击次数
    public static let minimumSynchronizedTaps: Int = 6
    /// 静音内化阶段解锁 `PhaseAudit` 所需的最小盲敲完整复合周期小节数
    public static let minimumMutedGapBars: Int = 2

    private var machine: GuardedStateMachine<PolyrhythmDrillStage, PolyrhythmDrillGuardContext>
    /// 当前累计守卫证据上下文
    public private(set) var guardContext: PolyrhythmDrillGuardContext

    /// 当前所处的五阶训练阶段
    public var currentStage: PolyrhythmDrillStage {
        machine.currentStage
    }

    /// 本轮已走过的完整有序阶段轨迹
    public var transitionTrail: [PolyrhythmDrillStage] {
        machine.transitionTrail
    }

    /// 当前是否处于静音遮蔽 `GapAudiation` 盲敲阶段（主参考脉冲静音，考验内化时钟）
    public var isReferencePulseMuted: Bool {
        machine.currentStage == .gapAudiation
    }

    /// 当前已选择的元认知把握度投注枚举（未投注为 `nil`）
    public private(set) var activeConfidenceBet: MetacognitiveConfidenceBet?

    /// 【业务意图】：初始化处于阶段 1（`Preview` 声光旋转几何示范）的复合律动五阶状态机。
    /// 【边界条件】：所有敲击与盲敲小节证据清零，把握度投注默认未选（强制用户主动元认知评估）。
    /// 【副作用说明】：纯值类型初始化。
    public init() {
        self.machine = HorologyStateMachines.makePolyrhythmDrillMachine()
        self.guardContext = PolyrhythmDrillGuardContext()
        self.activeConfidenceBet = nil
    }

    /// 【业务意图】：记录用户选择的课前或校准前元认知把握度投注（`25% / 50% / 75% / 95%`）。
    /// 【边界条件】：在进入 `Calibrated` 终态前允许调整投注；已进入 `Calibrated` 后保持本轮冻结值。
    /// 【副作用说明】：更新 `activeConfidenceBet` 与 `guardContext.selectedConfidenceBet`。
    public mutating func selectConfidenceBet(_ bet: MetacognitiveConfidenceBet) {
        guard currentStage != .calibrated else { return }
        activeConfidenceBet = bet
        guardContext.selectedConfidenceBet = bet.probabilityValue
    }

    /// 【业务意图】：登记一次跟拍阶段或静音盲敲阶段的新敲击证据并更新静音周期完成小节数。
    /// 【边界条件】：非负累加，确保守卫上下文与实际采样序列 1:1 同步。
    /// 【副作用说明】：更新 `synchronizedTapCount` 或 `completedGapBars`。
    public mutating func recordTapEvidence(
        isMutedGapTap: Bool,
        updatedCompletedGapBars: Int
    ) {
        if isMutedGapTap {
            guardContext.completedGapBars = max(guardContext.completedGapBars, updatedCompletedGapBars)
        } else {
            guardContext.synchronizedTapCount += 1
        }
    }

    /// 【业务意图】：标记 360° 圆形玫瑰相位统计报告已生成就绪（解锁在已选把握度投注前提下向 `Calibrated` 的最终提交）。
    /// 【边界条件】：报告必须包含至少 1 次有效敲击样本才记为 `true`。
    /// 【副作用说明】：更新 `guardContext.hasComputedPhaseReport` 并同步实测静音盲敲小节数。
    public mutating func markPhaseReportEvaluated(_ report: PolyrhythmPhaseTelemetryReport) {
        if report.measuredGapBars > guardContext.completedGapBars {
            guardContext.completedGapBars = report.measuredGapBars
        }
        guardContext.hasComputedPhaseReport = (report.totalTapCount > 0 && guardContext.completedGapBars >= Self.minimumMutedGapBars)
    }

    /// 【业务意图】：探测在当前守卫证据下是否允许无错推进至指定目标阶段。
    /// 【边界条件】：纯只读探测，绝不抛出异常或篡改状态。
    /// 【副作用说明】：无。
    public func canTransition(to destination: PolyrhythmDrillStage) -> Bool {
        machine.canTransition(to: destination, context: guardContext)
    }

    /// 【业务意图】：严格校验前置守卫门槛并将状态机推进至目标阶段。
    /// 【边界条件】：若跳过 `GapAudiation`、盲敲未满 2 小节或未选择把握度投注就试图跳入 `Calibrated`，显式抛出 `PolyBoxError.stateTransitionDenied`。
    /// 【副作用说明】：原子更新 `currentStage` 与 `transitionTrail`。
    public mutating func transition(to destination: PolyrhythmDrillStage) throws {
        try machine.transition(to: destination, context: guardContext)
    }

    /// 【业务意图】：开启新一轮复合律动挑战，将五阶状态机与全部证据上下文重置回 `Preview`（可选保留或清空上一轮把握度偏好）。
    /// 【边界条件】：任意阶段均可安全复位。
    /// 【副作用说明】：重置内部 `GuardedStateMachine` 与 `guardContext`。
    public mutating func resetForNewDrill(preserveConfidenceBet: Bool = false) {
        let keptBet = preserveConfidenceBet ? activeConfidenceBet : nil
        machine.reset(to: .preview)
        activeConfidenceBet = keptBet
        guardContext = PolyrhythmDrillGuardContext(
            synchronizedTapCount: 0,
            completedGapBars: 0,
            hasComputedPhaseReport: false,
            selectedConfidenceBet: keptBet?.probabilityValue
        )
    }
}
