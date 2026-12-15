import Foundation

/// 【职责说明】：定义无缝循环磁带工作台（`SeamlessTapeLooperDeck`）支持的四档标准 4/4 拍小节循环跨度。
/// 【设计模式】：强类型小节跨度描述符（Tape Loop Bar Span Descriptor）。
/// 【设计原则】：遵循单一职责原则（SRP），杜绝魔法整数并直接提供节拍总数与 UI 短徽章。
public enum TapeLoopBarSpan: Int, CaseIterable, Codable, Sendable, Identifiable {
    case oneBar = 1
    case twoBars = 2
    case fourBars = 4
    case eightBars = 8

    /// Identifiable 协议唯一小节整数键
    public var id: Int { rawValue }

    /// 面向磁带机按钮的紧凑英文标签（如 `"1 BAR"`, `"4 BARS"`）
    public var buttonTitle: String {
        rawValue == 1 ? "1 BAR" : "\(rawValue) BARS"
    }

    /// 对应的四分音符总拍数（4/4 拍制）
    public var totalQuarterBeats: Int {
        rawValue * 4
    }
}

/// 【职责说明】：定义循环磁带机（Piece 4）的五阶受保护工作状态枚举。
/// 【设计模式】：状态模式阶段标识（GoF State Identifier — `HorologyStageIdentifier`）。
/// 【设计原则】：遵循单一职责原则（SRP），统一覆盖待机预备、实时小节内录、超高速离线并轨、母带过零校验与可分享就绪五态。
public enum TapeLooperTransportStage: String, HorologyStageIdentifier, Codable {
    /// 待机就绪态（可随时调整小节数、位深或启动实时/离线内录）
    case idleReady = "Standby Ready"
    /// 实时小节量化内录态（跟随主舞台旋转周期同步走带采样）
    case liveRecording = "Live Bar Capture"
    /// 超高速离线克隆并轨态（1 秒内完成预热、周期交叉淡化与多轨 SMF 编码）
    case offlineBouncing = "High-Speed Bounce"
    /// 母带双声道解码与过零衔接（`< 1e-4`）质量校验态
    case masteringAudit = "Seam & SMF Audit"
    /// 校验通过、双声道波形与分享导出就绪态
    case readyToShare = "Master Ready"

    /// 面向英文磁带机荧光屏的标准状态名称
    public var englishDisplayTitle: String { rawValue }

    /// 有序阶段编号（`1..5`）
    public var ordinalStep: Int {
        switch self {
        case .idleReady: return 1
        case .liveRecording: return 2
        case .offlineBouncing: return 3
        case .masteringAudit: return 4
        case .readyToShare: return 5
        }
    }
}

/// 【职责说明】：承载 `TapeLooperStateMachine` 状态流转守卫判定所需的定量音频与 MIDI 完整性证据快照。
/// 【设计模式】：状态守卫上下文值对象（Tape Looper Guard Context DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP），未通过 `< 1e-4` 过零跳变门禁或 SMF `MThd/MTrk` 配对门禁时严禁放行至 `readyToShare`。
public struct TapeLooperGuardContext: Sendable, Equatable {
    /// 请求录制的小节数（必须属于 `{1, 2, 4, 8}`）
    public var requestedBars: Int
    /// 实时走带已完成的小节进度比例 `[0.0, 1.0]`
    public var liveCaptureProgress: Double
    /// 解码验证得到的立体声总采样帧数
    public var decodedStereoFrames: Int
    /// 首尾过零衔接最大双声道幅值跃变差（门禁 `< 1.0e-4`）
    public var measuredSeamJump: Double
    /// 标准 Format-1 多轨 `.mid` 是否通过无损回读校验
    public var isMidiVerified: Bool

    /// 【业务意图】：构造循环磁带状态机守卫证据上下文。
    /// 【边界条件】：默认处于尚未生成母带产物的安全初始值。
    /// 【副作用说明】：纯值初始化。
    public init(
        requestedBars: Int = 4,
        liveCaptureProgress: Double = 0.0,
        decodedStereoFrames: Int = 0,
        measuredSeamJump: Double = 1.0,
        isMidiVerified: Bool = false
    ) {
        self.requestedBars = requestedBars
        self.liveCaptureProgress = liveCaptureProgress
        self.decodedStereoFrames = decodedStereoFrames
        self.measuredSeamJump = measuredSeamJump
        self.isMidiVerified = isMidiVerified
    }
}

/// 【职责说明】：管理无缝循环磁带工作台的受保护有限状态机封装，确保实时走带与离线超高速导出均严格履行过零衔接与多轨 MIDI 审计门禁。
/// 【设计模式】：受保护有限状态机服务（Guarded Tape Transport State Machine）。
/// 【设计原则】：遵循开闭原则（OCP）与单一职责原则（SRP），复用通用 `GuardedStateMachine` 基础设施并暴露领域语义化转换接口。
public struct TapeLooperStateMachine: Sendable {
    private static let allowedBarCounts: Set<Int> = [1, 2, 4, 8]

    /// 底层表驱动受保护状态机实例
    public private(set) var machine: GuardedStateMachine<TapeLooperTransportStage, TapeLooperGuardContext>
    /// 当前累计守卫证据上下文
    public private(set) var context: TapeLooperGuardContext

    /// 当前磁带机所处的传输状态
    public var currentStage: TapeLooperTransportStage {
        machine.currentStage
    }

    /// 【业务意图】：创建并注册全部合法走带、离线并轨、母带过零审计与复位规则的磁带状态机。
    /// 【边界条件】：未满足 `decodedStereoFrames > 0`、`measuredSeamJump < 1e-4` 或 `isMidiVerified == true` 时禁止跃迁至 `.readyToShare`。
    /// 【副作用说明】：初始化值类型状态机。
    public init(initialBars: Int = 4) {
        self.context = TapeLooperGuardContext(requestedBars: initialBars)
        var fsm = GuardedStateMachine<TapeLooperTransportStage, TapeLooperGuardContext>(
            machineName: "TapeLooperStateMachine",
            initialStage: .idleReady
        )

        let validBarGuard: GuardedStateMachine<TapeLooperTransportStage, TapeLooperGuardContext>.GuardEvaluator = { ctx in
            Self.allowedBarCounts.contains(ctx.requestedBars)
                ? nil
                : "Loop span must be 1, 2, 4, or 8 bars."
        }

        // 从待机或已就绪母带均可直接发起新一轮离线超高速导出或实时走带内录
        fsm.allowTransition(from: .idleReady, to: .offlineBouncing, guardEvaluator: validBarGuard)
        fsm.allowTransition(from: .readyToShare, to: .offlineBouncing, guardEvaluator: validBarGuard)

        fsm.allowTransition(from: .idleReady, to: .liveRecording, guardEvaluator: validBarGuard)
        fsm.allowTransition(from: .readyToShare, to: .liveRecording, guardEvaluator: validBarGuard)
        fsm.allowTransition(from: .liveRecording, to: .idleReady)

        fsm.allowTransition(from: .liveRecording, to: .masteringAudit) { ctx in
            ctx.liveCaptureProgress >= 0.999
                ? nil
                : "Live bar-quantized capture must complete 100% of the bar cycle before mastering."
        }
        fsm.allowTransition(from: .offlineBouncing, to: .masteringAudit)
        fsm.allowTransition(from: .offlineBouncing, to: .idleReady)

        fsm.allowTransition(from: .masteringAudit, to: .readyToShare) { ctx in
            guard ctx.decodedStereoFrames >= 1024 else {
                return "Decoded stereo WAV buffer contains insufficient frames."
            }
            guard ctx.measuredSeamJump < 1.0e-4 else {
                return String(format: "Loop boundary amplitude jump %.6f exceeds 1e-4 zero-click threshold.", ctx.measuredSeamJump)
            }
            guard ctx.isMidiVerified else {
                return "Standard Format-1 multi-track MIDI failed round-trip integrity check."
            }
            return nil
        }
        fsm.allowTransition(from: .masteringAudit, to: .idleReady)
        fsm.allowTransition(from: .readyToShare, to: .idleReady)

        self.machine = fsm
    }

    /// 【业务意图】：启动指定小节跨度（`1 / 2 / 4 / 8 Bars`）的离线超高速并轨流程。
    /// 【边界条件】：非法小节数将触发 `PolyBoxError.stateTransitionDenied`。
    /// 【副作用说明】：状态跃迁至 `.offlineBouncing`。
    public mutating func beginOfflineBounce(bars: Int) throws {
        context = TapeLooperGuardContext(requestedBars: bars)
        try machine.transition(to: .offlineBouncing, context: context)
    }

    /// 【业务意图】：启动跟随主舞台节拍量化的实时走带内录流程。
    /// 【边界条件】：非法小节数将触发 `PolyBoxError.stateTransitionDenied`。
    /// 【副作用说明】：状态跃迁至 `.liveRecording`。
    public mutating func beginLiveCapture(bars: Int) throws {
        context = TapeLooperGuardContext(requestedBars: bars, liveCaptureProgress: 0.0)
        try machine.transition(to: .liveRecording, context: context)
    }

    /// 【业务意图】：推进实时走带归一化进度 `[0.0, 1.0]`。
    /// 【边界条件】：仅在 `.liveRecording` 状态下有效。
    /// 【副作用说明】：更新 `context.liveCaptureProgress`。
    public mutating func updateLiveCaptureProgress(_ fraction: Double) {
        guard currentStage == .liveRecording else { return }
        context.liveCaptureProgress = min(max(fraction, 0.0), 1.0)
    }

    /// 【业务意图】：提交离线或实时并轨产物进入母带过零与多轨 MIDI 完整性审计，并在达标后推进至 `.readyToShare`。
    /// 【边界条件】：若过零误差 `>= 1e-4` 或 MIDI 损坏，将停留在 `.masteringAudit` 并抛出 `PolyBoxError.stateTransitionDenied`。
    /// 【副作用说明】：依次经过 `.masteringAudit` 跃迁至 `.readyToShare`。
    public mutating func completeAuditAndPublish(
        decodedFrames: Int,
        seamJump: Double,
        midiVerified: Bool
    ) throws {
        if currentStage == .liveRecording {
            context.liveCaptureProgress = 1.0
        }
        context.decodedStereoFrames = decodedFrames
        context.measuredSeamJump = seamJump
        context.isMidiVerified = midiVerified
        try machine.transition(to: .masteringAudit, context: context)
        try machine.transition(to: .readyToShare, context: context)
    }

    /// 【业务意图】：取消进行中的走带或复位回待机态。
    /// 【边界条件】：任意阶段均可安全复位。
    /// 【副作用说明】：重置状态至 `.idleReady`。
    public mutating func resetToStandby(bars: Int = 4) {
        context = TapeLooperGuardContext(requestedBars: bars)
        machine.reset(to: .idleReady)
    }
}
