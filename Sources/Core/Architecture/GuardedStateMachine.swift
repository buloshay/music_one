import Foundation

/// 【职责说明】：定义通用受保护有限状态机的状态枚举契约。
/// 【设计模式】：状态模式（GoF State Pattern Contract）。
/// 【设计原则】：遵循开闭原则（OCP）与里氏替换原则（LSP），所有状态均具备确定性英文标识与有序步骤编号。
public protocol HorologyStageIdentifier: Hashable, Sendable, CaseIterable {
    /// 面向英文界面展示的阶段名称
    var englishDisplayTitle: String { get }
    /// 从 1 开始的有序步骤序号
    var ordinalStep: Int { get }
}

/// 【职责说明】：定义带前置业务守卫谓词的通用有限状态机引擎，拒绝任何绕过中间门槛的非法阶段跳转。
/// 【设计模式】：表驱动受保护状态模式（Table-Driven Guarded State Machine）。
/// 【设计原则】：遵循单一职责原则（SRP），将状态流转合法性校验与 UI 表现层彻底剥离。
public struct GuardedStateMachine<Stage: HorologyStageIdentifier, Context: Sendable>: Sendable {
    /// 单条状态迁移守卫规则：返回 nil 表示允许跳转，返回非空英文原因字符串则拦截并抛出错误
    public typealias GuardEvaluator = @Sendable (Context) -> String?

    /// 【职责说明】：标识有限状态机有向迁移边（起始阶段与目标阶段对）的内部哈希键。
    /// 【设计模式】：复合字典键模式（Composite Transition Key）。
    /// 【设计原则】：遵循单一职责原则（SRP），确保每条有向状态边 O(1) 匹配唯一守卫函数。
    private struct TransitionKey: Hashable, Sendable {
        let from: Stage
        let to: Stage
    }

    /// 状态机诊断名称（用于构造清晰的 PolyBoxError）
    public let machineName: String
    /// 当前所处状态
    public private(set) var currentStage: Stage
    /// 本轮会话已成功走过的状态轨迹
    public private(set) var transitionTrail: [Stage]
    private var rules: [TransitionKey: GuardEvaluator] = [:]

    /// 【业务意图】：初始化状态机并指定起始阶段。
    /// 【边界条件】：transitionTrail 初始包含 initialStage 单元素。
    /// 【副作用说明】：初始化内部状态与空规则表。
    public init(machineName: String, initialStage: Stage) {
        self.machineName = machineName
        self.currentStage = initialStage
        self.transitionTrail = [initialStage]
    }

    /// 【业务意图】：注册一条从 source 到 destination 的合法有向边及可选前置守卫条件。
    /// 【边界条件】：若同一对 (source, destination) 重复注册，新守卫覆盖旧守卫。
    /// 【副作用说明】：更新内部转移图字典。
    public mutating func allowTransition(
        from source: Stage,
        to destination: Stage,
        guardEvaluator: @escaping GuardEvaluator = { _ in nil }
    ) {
        let key = TransitionKey(from: source, to: destination)
        rules[key] = guardEvaluator
    }

    /// 【业务意图】：探测在给定业务上下文下是否可无错跳转至目标阶段。
    /// 【边界条件】：不存在有向边或守卫返回非空阻塞原因时均返回 false。
    /// 【副作用说明】：纯只读评估，不改变 currentStage。
    public func canTransition(to destination: Stage, context: Context) -> Bool {
        let key = TransitionKey(from: currentStage, to: destination)
        guard let evaluator = rules[key] else {
            return false
        }
        return evaluator(context) == nil
    }

    /// 【业务意图】：验证守卫条件并原子推进状态机至目标阶段。
    /// 【边界条件】：非法有向边或未满足守卫门槛时显式抛出 PolyBoxError.stateTransitionDenied，原状态保持不变。
    /// 【副作用说明】：更新 currentStage 并追加至 transitionTrail。
    public mutating func transition(to destination: Stage, context: Context) throws {
        let key = TransitionKey(from: currentStage, to: destination)
        guard let evaluator = rules[key] else {
            throw PolyBoxError.stateTransitionDenied(
                machineName: machineName,
                fromStage: currentStage.englishDisplayTitle,
                attemptedStage: destination.englishDisplayTitle,
                reason: "Direct transition path is not permitted by protocol."
            )
        }
        if let rejectionReason = evaluator(context) {
            throw PolyBoxError.stateTransitionDenied(
                machineName: machineName,
                fromStage: currentStage.englishDisplayTitle,
                attemptedStage: destination.englishDisplayTitle,
                reason: rejectionReason
            )
        }
        currentStage = destination
        transitionTrail.append(destination)
    }

    /// 【业务意图】：将状态机强制复位至指定起始状态并清空历史轨迹。
    /// 【边界条件】：任意时刻均可安全调用。
    /// 【副作用说明】：重置 currentStage 与 transitionTrail。
    public mutating func reset(to initial: Stage) {
        currentStage = initial
        transitionTrail = [initial]
    }
}

/// 【职责说明】：定义复合律动道场（Piece 5）五阶听觉内化与双垫相位校准阶段枚举。
/// 【设计模式】：状态枚举（Polyrhythm Pedagogy Stages）。
/// 【设计原则】：遵循单一职责原则（SRP），固化“示范 -> 跟拍 -> 静音内化 -> 相位审计 -> 元认知校准”五步教学闭环。
public enum PolyrhythmDrillStage: String, HorologyStageIdentifier, Codable {
    /// 阶段 1：声光旋转几何示范观察
    case preview = "Preview"
    /// 阶段 2：开启参考脉冲双手同步跟敲
    case synchronize = "Synchronize"
    /// 阶段 3：静音遮蔽 Gap-Click 听觉内化盲敲
    case gapAudiation = "Gap Audiation"
    /// 阶段 4：360 度玫瑰相位误差直方图诊断
    case phaseAudit = "Phase Audit"
    /// 阶段 5：提交把握度投注并更新 FSRS v4.5 与 Murphy-Brier 账本
    case calibrated = "Calibrated"

    /// 面向英文 UI 的标准阶段名
    public var englishDisplayTitle: String { rawValue }

    /// 阶段序号（1..5）
    public var ordinalStep: Int {
        switch self {
        case .preview: return 1
        case .synchronize: return 2
        case .gapAudiation: return 3
        case .phaseAudit: return 4
        case .calibrated: return 5
        }
    }
}

/// 【职责说明】：承载复合律动五阶状态机守卫判定所需的实时练习证据快照。
/// 【设计模式】：状态守卫上下文值对象（State Guard Context DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP），仅包含判定是否允许进入下一阶段所需的定量指标。
public struct PolyrhythmDrillGuardContext: Sendable, Equatable {
    /// 跟拍阶段已采集的有效双手敲击总次数
    public var synchronizedTapCount: Int
    /// 静音盲敲阶段已完成的完整复合周期小节数
    public var completedGapBars: Int
    /// 是否已生成非空玫瑰相位统计报告
    public var hasComputedPhaseReport: Bool
    /// 用户选择的元认知把握度投注概率（nil 表示尚未投注）
    public var selectedConfidenceBet: Double?

    /// 【业务意图】：构造复合律动练习守卫证据快照。
    /// 【边界条件】：计数字段默认从 0 起步。
    /// 【副作用说明】：纯值初始化。
    public init(
        synchronizedTapCount: Int = 0,
        completedGapBars: Int = 0,
        hasComputedPhaseReport: Bool = false,
        selectedConfidenceBet: Double? = nil
    ) {
        self.synchronizedTapCount = synchronizedTapCount
        self.completedGapBars = completedGapBars
        self.hasComputedPhaseReport = hasComputedPhaseReport
        self.selectedConfidenceBet = selectedConfidenceBet
    }
}

/// 【职责说明】：组装符合教学法门槛的复合律动五阶受保护状态机工厂与无缝磁带循环机状态定义。
/// 【设计模式】：状态机工厂模式（Guarded State Machine Factory）。
/// 【设计原则】：遵循开闭原则（OCP），集中声明所有阶段转换守卫规则以便单元测试 100% 覆盖证伪。
public enum HorologyStateMachines {
    /// 【业务意图】：创建配置完整守卫门槛的复合律动道场五阶状态机。
    /// 【边界条件】：未完成 >= 6 次跟拍禁止进 GapAudiation；未完成 >= 2 小节静音盲敲禁止进 PhaseAudit；未投注把握度禁止进 Calibrated。
    /// 【副作用说明】：返回独立值类型状态机实例。
    public static func makePolyrhythmDrillMachine() -> GuardedStateMachine<PolyrhythmDrillStage, PolyrhythmDrillGuardContext> {
        var machine = GuardedStateMachine<PolyrhythmDrillStage, PolyrhythmDrillGuardContext>(
            machineName: "PolyrhythmDrillStateMachine",
            initialStage: .preview
        )
        machine.allowTransition(from: .preview, to: .synchronize)
        machine.allowTransition(from: .synchronize, to: .gapAudiation) { ctx in
            ctx.synchronizedTapCount >= 6
                ? nil
                : "Complete at least 6 synchronized two-hand strikes before entering muted gap audiation."
        }
        machine.allowTransition(from: .gapAudiation, to: .phaseAudit) { ctx in
            ctx.completedGapBars >= 2
                ? nil
                : "Sustain internal pulse across at least 2 muted cycle bars before opening phase audit."
        }
        machine.allowTransition(from: .phaseAudit, to: .calibrated) { ctx in
            guard ctx.hasComputedPhaseReport else {
                return "Circular phase rose telemetry must be evaluated first."
            }
            guard let bet = ctx.selectedConfidenceBet, bet >= 0.05, bet <= 0.99 else {
                return "Select a metacognitive confidence bet (25% to 95%) before committing FSRS calibration."
            }
            return nil
        }
        machine.allowTransition(from: .calibrated, to: .preview)
        machine.allowTransition(from: .phaseAudit, to: .synchronize)
        return machine
    }
}
