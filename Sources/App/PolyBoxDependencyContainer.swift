import Foundation
import Observation

/// 【职责说明】：抽象实时 C++17 物理声学桥接器的控制写入、单珠精确增删、切向角冲量、离线无缝循环渲染与遥测拉取窄协议，解除 Swift 编排层对 ObjC++ 具体类的直接耦合。
/// 【设计模式】：依赖倒置适配器接口（Audio Bridge Dependency Inversion Seam）。
/// 【设计原则】：遵循接口隔离原则（ISP）与依赖倒置原则（DIP），支持离线单元测试注入纯内存确定性音频桥桩。
public protocol PolyAudioBridgeProtocol: AnyObject {
    /// 可供实时渲染回调零 ARC 按值捕获的底层上下文整数地址
    var rawContextAddress: UInt { get }
    /// 无锁 SPSC 指令环最大可用槽位数（恒为 1023）
    var usableCommandCapacity: Int { get }
    /// 当前待音频线程排空的指令数量
    var pendingCommandsCount: Int { get }
    /// 单个 `PolyRealtimeContext` 实例编译期静态内存占用字节数（严格 `< 512 KB`）
    var realtimeContextStaticBytes: Int { get }

    /// 【业务意图】：配置硬件采样率与单次最大渲染帧长。
    /// 【边界条件】：采样率自动钳位在 [22050, 96000] Hz。
    /// 【副作用说明】：重算内部采样率相关步长。
    func prepare(sampleRate: Double, maxFramesPerSlice: UInt32)

    /// 【业务意图】：清空队列并复位全部转子与参数至出厂初始态。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：重置底层 C++ 实时上下文。
    func resetState()

    /// 【业务意图】：向无锁 SPSC 指令环非阻塞压入一条参数更新指令。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：更新原子参数镜像并入队。
    func pushParameter(_ address: PolyParameterAddress, value: Double) throws

    /// 【业务意图】：读取指定参数的当前原子镜像值。
    /// 【边界条件】：始终返回合法区间内的有限浮点数。
    /// 【副作用说明】：原子只读查询。
    func readParameter(_ address: PolyParameterAddress) -> Double

    /// 【业务意图】：向指定旋转腔发射一颗新声学弹珠。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：向 SPSC 队列投递 `SpawnMarble` 指令。
    func pushSpawnMarble(rotorIndex: Int, massProfileRaw: Int, posX: Float, posY: Float, velX: Float, velY: Float) throws

    /// 【业务意图】：向指定旋转腔发射附带显式自旋角速度的弹珠以激发马格努斯弧线轨迹。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：向 SPSC 队列投递带自旋掩码的 `SpawnMarble` 指令。
    func pushSpinningMarble(rotorIndex: Int, massProfileRaw: Int, posX: Float, posY: Float, velX: Float, velY: Float, spinRadPerSec: Float) throws

    /// 【业务意图】：按转子内活跃相对槽位移除单颗弹珠（传入 `254` 表示精确移除该转子最新投入的一颗弹珠，支撑投珠一键撤销）。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：投递 `RemoveMarble` 指令。
    func pushRemoveMarble(rotorIndex: Int, slotWithinRotor: Int) throws

    /// 【业务意图】：清空指定转子（255 表示全部转子）内的全部弹珠。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：投递 `ClearRotorMarbles` 指令。
    func pushClearMarbles(rotorIndex: Int) throws

    /// 【业务意图】：将指定转子重塑为 Bjorklund 欧几里得异形或星形多边形谐振腔。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：投递 `ConfigureEuclideanRotor` 指令。
    func pushEuclideanRotor(rotorIndex: Int, pulses: Int, steps: Int, starIndentation: Float) throws

    /// 【业务意图】：循环切换或指定某条多边形腔壁边的五态声学模式。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：向 SPSC 队列投递边状态指令。
    func pushEdgeMode(rotorIndex: Int, edgeIndex: Int, modeRaw: Int, cycleNext: Bool) throws

    /// 【业务意图】：向外圈切向搓盘聚焦的转子施加瞬时角速度冲量 `deltaOmegaRadPerSec`。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：向 SPSC 队列投递 `ApplyRotorAngularImpulse` 指令。
    func pushRotorAngularImpulse(rotorIndex: Int, deltaOmegaRadPerSec: Float) throws

    /// 【业务意图】：向制琴模态复音池直接投递单次外部试听音符敲击指令。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：向 SPSC 队列投递 `TriggerExternalMidiNote` 指令。
    func pushExternalAuditionNote(midiNote: Int, velocity: Float) throws

    /// 【业务意图】：向制琴模态复音池直接投递精确微音律/纯律赫兹频率与声像位置试听指令。
    /// 【边界条件】：频率自动钳位在 `[24.0, 12500.0]` Hz；队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：向 SPSC 队列投递带精确 Hz 载荷的模态激发指令。
    func pushExternalFrequencyHz(_ frequencyHz: Double, velocity: Float, stereoPan: Float) throws

    /// 【业务意图】：实时覆写 8x8 FDN 共鸣箱壁面木质/石材高频阻尼吸收系数（传负值恢复随容积自动耦合）。
    /// 【边界条件】：队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：向 SPSC 队列投递 `SetChamberWallDamping` 指令。
    func pushChamberWallDamping(_ dampingCoeff: Float) throws

    /// 【业务意图】：实时向水琴窟信乐烧陶瓮投射一颗指定等效半径的向上频率啁啾水滴。
    /// 【边界条件】：半径自动限制在 `[1.35, 5.40]` mm；队列满载时抛出 `PolyBoxError.commandQueueSaturated`。
    /// 【副作用说明】：向 SPSC 队列投递 `TriggerSuikinkutsuDroplet` 指令。
    func pushSuikinkutsuDroplet(radiusMm: Float, velocity: Float, stereoPan: Float) throws

    /// 【业务意图】：从无锁打击事件环非阻塞弹出一条刚体撞壁 MIDI/触觉事件。
    /// 【边界条件】：环为空时返回 nil。
    /// 【副作用说明】：消费 `SpscStrikeEventRing` 一条记录。
    func popStrikeEvent() -> PolyOutgoingStrikeEventC?

    /// 【业务意图】：在离线测试或基准模式下手动推进指定帧数的音频渲染以排空指令队列。
    /// 【边界条件】：numFrames 限制在 [1, 4096]。
    /// 【副作用说明】：推进底层 C++ 渲染并发布新遥测帧。
    func stepOfflineRender(frames: UInt32) -> (rmsLeft: Float, rmsRight: Float)

    /// 【业务意图】：离线克隆当前引擎参数快照，执行预热与周期余弦交叉淡化并同步导出无缝 `.wav` 与标准 Format-1 多轨 `.mid`。
    /// 【边界条件】：bars 限制在 `[1, 32]`，失败时抛出 `PolyBoxError.serializationFailure`。
    /// 【副作用说明】：在独立离线副本上计算，零阻塞主实时渲染线程。
    func exportOfflineSeamlessLoop(
        bars: Int,
        sampleRate: Double,
        bitDepthRaw: UInt8
    ) throws -> (wavData: Data, midiData: Data, totalFrames: Int, maxBoundaryJump: Double)

    /// 【业务意图】：从三槽位无锁快照总线拉取最新完整视觉遥测帧。
    /// 【边界条件】：零阻塞零锁返回。
    /// 【副作用说明】：可能交换三缓冲只读槽索引。
    func pullLatestTelemetry() -> PolyArenaTelemetryFrameC

    /// 【业务意图】：运行底层 C++17 无锁队列满载与三缓冲高频交错自检。
    /// 【边界条件】：iterations >= 256。
    /// 【副作用说明】：在独立栈实例上校验无锁不变量，不污染当前活跃会话。
    func verifyLockFreeInvariants(iterations: UInt32) -> Bool
}

/// 【职责说明】：包装 Objective-C++ `PolyAudioBridge` 的生产环境具体适配器。
/// 【设计模式】：对象适配器模式（GoF Object Adapter）。
/// 【设计原则】：遵循里氏替换原则（LSP），将底层 BOOL 返回码转化为显式类型化 `PolyBoxError`。
public final class NativePolyAudioBridgeAdapter: PolyAudioBridgeProtocol {
    private let bridge: PolyAudioBridge

    /// 供实时音频渲染闭包零 ARC 按值捕获的底层上下文整数地址
    public var rawContextAddress: UInt { UInt(bridge.rawContextAddress) }
    /// SPSC 无锁指令队列最大可用槽位数（1023）
    public var usableCommandCapacity: Int { Int(bridge.commandQueueUsableCapacity) }
    /// 当前待音频线程消费的指令条数
    public var pendingCommandsCount: Int { Int(bridge.pendingCommandCount()) }
    /// 单个 `PolyRealtimeContext` 编译期静态字节体积（严格低于 512 KB）
    public var realtimeContextStaticBytes: Int { Int(bridge.realtimeContextStaticBytes) }

    /// 【业务意图】：创建绑定底层 C++17 `PolyRealtimeContext` 的原生音频桥适配器。
    /// 【边界条件】：初始化即完成默认 48kHz / 512 帧配置。
    /// 【副作用说明】：分配固定大小静态实时引擎上下文。
    public init(sampleRate: Double = 48_000.0, maxFramesPerSlice: UInt32 = 512) {
        self.bridge = PolyAudioBridge()
        self.bridge.prepare(withSampleRate: sampleRate, maxFramesPerSlice: maxFramesPerSlice)
    }

    /// 配置底层 C++17 引擎硬件采样率与单次最大帧长
    public func prepare(sampleRate: Double, maxFramesPerSlice: UInt32) {
        bridge.prepare(withSampleRate: sampleRate, maxFramesPerSlice: maxFramesPerSlice)
    }

    /// 清空积压队列并复位底层实时状态
    public func resetState() {
        bridge.resetRealtimeState()
    }

    /// 非阻塞压入参数变更指令并在队列满载时抛出类型化错误
    public func pushParameter(_ address: PolyParameterAddress, value: Double) throws {
        let clamped = Float(address.clamp(value))
        guard bridge.enqueueParameterAddress(address.rawValue, value: clamped) else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 读取底层原子参数镜像当前值
    public func readParameter(_ address: PolyParameterAddress) -> Double {
        Double(bridge.currentParameterValue(forAddress: address.rawValue))
    }

    /// 向指定旋转腔压入新弹珠发射指令
    public func pushSpawnMarble(
        rotorIndex: Int,
        massProfileRaw: Int,
        posX: Float,
        posY: Float,
        velX: Float,
        velY: Float
    ) throws {
        let ok = bridge.enqueueSpawnMarble(
            inRotor: UInt8(max(0, rotorIndex) % 5),
            massProfile: UInt8(max(0, massProfileRaw) % 6),
            posX: posX,
            posY: posY,
            velX: velX,
            velY: velY
        )
        guard ok else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 向指定旋转腔压入带自旋角速度的新弹珠发射指令
    public func pushSpinningMarble(
        rotorIndex: Int,
        massProfileRaw: Int,
        posX: Float,
        posY: Float,
        velX: Float,
        velY: Float,
        spinRadPerSec: Float
    ) throws {
        let ok = bridge.enqueueSpawnSpinningMarble(
            inRotor: UInt8(max(0, rotorIndex) % 5),
            massProfile: UInt8(max(0, massProfileRaw) % 6),
            posX: posX,
            posY: posY,
            velX: velX,
            velY: velY,
            spinRadPerSec: spinRadPerSec
        )
        guard ok else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 按转子内槽位精确移除单颗弹珠（254 移除最新投入弹珠）
    public func pushRemoveMarble(rotorIndex: Int, slotWithinRotor: Int) throws {
        let clampedSlot = (slotWithinRotor == 254) ? UInt8(254) : UInt8(min(max(slotWithinRotor, 0), 15))
        let ok = bridge.enqueueRemoveMarble(
            inRotor: UInt8(max(0, rotorIndex) % 5),
            slotWithinRotor: clampedSlot
        )
        guard ok else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 清空指定转子（255 代表全部转子）内的全部弹珠
    public func pushClearMarbles(rotorIndex: Int) throws {
        let clamped = rotorIndex == 255 ? UInt8(255) : UInt8(max(0, rotorIndex) % 5)
        guard bridge.enqueueClearMarbles(inRotor: clamped) else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 配置指定转子为 Bjorklund 欧几里得异形/星形多边形腔体（支持 k in 2...12 双极与星形腔）
    public func pushEuclideanRotor(rotorIndex: Int, pulses: Int, steps: Int, starIndentation: Float) throws {
        let ok = bridge.enqueueEuclideanRotor(
            UInt8(max(0, rotorIndex) % 5),
            pulses: UInt8(min(max(pulses, 2), 12)),
            steps: UInt8(min(max(steps, 3), 16)),
            starIndentation: starIndentation
        )
        guard ok else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 向指定多边形边压入声学响应状态切换指令
    public func pushEdgeMode(rotorIndex: Int, edgeIndex: Int, modeRaw: Int, cycleNext: Bool) throws {
        let ok = bridge.enqueueEdgeMode(
            forRotor: UInt8(max(0, rotorIndex) % 5),
            edgeIndex: UInt8(max(0, edgeIndex) % 16),
            mode: UInt8(max(0, modeRaw) % 5),
            cycleNext: cycleNext
        )
        guard ok else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 向指定转子压入外圈切向搓盘角速度冲量
    public func pushRotorAngularImpulse(rotorIndex: Int, deltaOmegaRadPerSec: Float) throws {
        let ok = bridge.enqueueRotorAngularImpulse(
            UInt8(max(0, rotorIndex) % 5),
            deltaOmegaRadPerSec: deltaOmegaRadPerSec
        )
        guard ok else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 向底层模态复音池压入单次制琴敲击试听指令
    public func pushExternalAuditionNote(midiNote: Int, velocity: Float) throws {
        let clampedMidi = UInt8(min(max(midiNote, 24), 108))
        let clampedVel = min(max(velocity, 0.05), 1.0)
        guard bridge.enqueueExternalMidiNote(clampedMidi, normalizedVelocity: clampedVel) else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 向底层模态复音池压入精确赫兹频率与立体声声像的纯律/微音律敲击指令
    public func pushExternalFrequencyHz(_ frequencyHz: Double, velocity: Float, stereoPan: Float = 0.0) throws {
        let clampedHz = Float(min(max(frequencyHz, 24.0), 12_500.0))
        let clampedVel = min(max(velocity, 0.05), 1.0)
        let clampedPan = min(max(stereoPan, -0.85), 0.85)
        guard bridge.enqueueExternalFrequencyHz(clampedHz, normalizedVelocity: clampedVel, stereoPan: clampedPan) else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 向底层 8x8 FDN 共鸣箱压入壁面高频阻尼覆写系数
    public func pushChamberWallDamping(_ dampingCoeff: Float) throws {
        guard bridge.enqueueChamberWallDamping(dampingCoeff) else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 向底层水琴窟流体气泡池压入单颗向上啁啾水滴激发指令
    public func pushSuikinkutsuDroplet(radiusMm: Float, velocity: Float, stereoPan: Float = 0.0) throws {
        let safeR = min(max(radiusMm, 1.35), 5.40)
        let safeV = min(max(velocity, 0.10), 1.0)
        let safeP = min(max(stereoPan, -0.85), 0.85)
        guard bridge.enqueueSuikinkutsuDroplet(withRadiusMm: safeR, normalizedVelocity: safeV, stereoPan: safeP) else {
            throw PolyBoxError.commandQueueSaturated(capacity: usableCommandCapacity)
        }
    }

    /// 从无锁打击事件环非阻塞弹出一条撞壁音符与冲量事件
    public func popStrikeEvent() -> PolyOutgoingStrikeEventC? {
        var evt = PolyOutgoingStrikeEventC()
        return bridge.popOutgoingStrikeEvent(&evt) ? evt : nil
    }

    /// 在离线验证模式下手动驱动指定帧数渲染并返回双声道 RMS 能量
    public func stepOfflineRender(frames: UInt32) -> (rmsLeft: Float, rmsRight: Float) {
        let count = Int(min(max(frames, 1), 4096))
        var left = [Float](repeating: 0.0, count: count)
        var right = [Float](repeating: 0.0, count: count)
        bridge.renderOfflineFrames(UInt32(count), outLeft: &left, outRight: &right)

        var sumL: Float = 0.0
        var sumR: Float = 0.0
        for i in 0..<count {
            sumL += left[i] * left[i]
            sumR += right[i] * right[i]
        }
        return ((sumL / Float(count)).squareRoot(), (sumR / Float(count)).squareRoot())
    }

    /// 调用底层 C++17 `SeamlessLoopTapeRecorder` 离线导出无缝 `.wav` 与 Format-1 多轨 `.mid`
    public func exportOfflineSeamlessLoop(
        bars: Int,
        sampleRate: Double,
        bitDepthRaw: UInt8
    ) throws -> (wavData: Data, midiData: Data, totalFrames: Int, maxBoundaryJump: Double) {
        var outWav: NSData?
        var outMidi: NSData?
        var outFrames: UInt32 = 0
        var outJump: Float = 0.0

        let ok = bridge.exportOfflineSeamlessLoop(
            withBars: UInt32(min(max(bars, 1), 32)),
            sampleRate: sampleRate,
            bitDepthFormat: bitDepthRaw,
            outWavData: &outWav,
            outMidiData: &outMidi,
            outTotalFrames: &outFrames,
            outMaxBoundaryJump: &outJump
        )

        guard ok, let wav = outWav as Data?, let midi = outMidi as Data?, !wav.isEmpty, !midi.isEmpty else {
            throw PolyBoxError.serializationFailure(
                context: "SeamlessLoopTapeRecorder",
                underlyingDetail: "Offline seamless WAV/MIDI bounce returned empty buffers."
            )
        }
        return (wav, midi, Int(outFrames), Double(outJump))
    }

    /// 从三槽位无锁快照总线拉取最新完整视觉遥测帧
    public func pullLatestTelemetry() -> PolyArenaTelemetryFrameC {
        var frame = PolyArenaTelemetryFrameC()
        bridge.pullLatestTelemetryFrame(&frame)
        return frame
    }

    /// 执行底层 C++17 无锁队列满载与三缓冲交替读写自检
    public func verifyLockFreeInvariants(iterations: UInt32) -> Bool {
        bridge.runLockFreeBusSelfVerification(withIterations: iterations)
    }
}

/// 【职责说明】：统一编排当前活跃机械工作舱、双主题外观、48 套机芯载入、24 项实时声学参数、可逆命令栈与领域事件广播的顶层主线程协调器。
/// 【设计模式】：外观模式与中介者模式（GoF Facade & Session Mediator）。
/// 【设计原则】：遵循迪米特法则（LoD）与单一职责原则（SRP），使 SwiftUI 表现层仅通过单一窄入口读取状态并提交可撤销意图。
@MainActor
@Observable
public final class PolyBoxSessionCoordinator {
    /// 当前激活的双主题枚举
    public private(set) var themeMode: HorologyThemeMode
    /// 当前聚焦的六档机械工作舱
    public private(set) var activeWorkbench: HorologyWorkbenchID
    /// 当前聚焦编辑的转子索引（0..4）
    public var focusedRotorIndex: Int = 0
    /// 当前激活的出厂或用户机芯唯一 ID
    public private(set) var activePresetID: String = CuratedHorologyCatalog.defaultFlagshipMechanism.id
    /// 当前激活的机芯编号标题
    public private(set) var activePresetTitle: String = CuratedHorologyCatalog.defaultFlagshipMechanism.numberedDisplayTitle
    /// 最近一次非阻塞错误提示横幅（nil 表示一切正常）
    public private(set) var activeAlertBanner: PolyBoxError?

    private var parameterCache: [PolyParameterAddress: Double] = [:]
    private let isThemeLockedByLaunchFlag: Bool
    /// 标记用户在当前活跃编辑会话中是否已手动调整过未归档的主题偏好（深链唤醒时严禁静默覆盖）
    public private(set) var hasUnsavedUserThemeEdit: Bool = false
    private let audioBridge: any PolyAudioBridgeProtocol
    private let eventBus: PolyEventBus
    private let widgetBridge: any WidgetSnapshotSyncing
    private let clock: any HorologyClockProtocol

    /// 供顶部工具栏绑定的命令撤销/重做历史栈
    public let commandHistory: HorologyCommandHistory

    /// 当前活跃的具体主题抽象工厂
    public var activeThemeFactory: any PolyThemeFactory {
        PolyThemeFactoryResolver.resolve(for: themeMode)
    }

    /// 【业务意图】：通过构造器依赖注入组装会话协调器并初始化全部 24 项参数缓存及指定启动机芯。
    /// 【边界条件】：若启动参数指定了 `-ui-theme`、`-ui-screen` 或 `-ui-preset`，严格优先锁定该配置。
    /// 【副作用说明】：读取底层引擎初始原子参数镜像并按需刷入启动机芯。
    public init(
        launchConfig: PolyBoxLaunchConfig,
        audioBridge: any PolyAudioBridgeProtocol,
        eventBus: PolyEventBus,
        commandHistory: HorologyCommandHistory,
        widgetBridge: any WidgetSnapshotSyncing,
        clock: any HorologyClockProtocol
    ) {
        self.themeMode = launchConfig.lockedThemeOverride ?? .smokedObsidian
        self.isThemeLockedByLaunchFlag = (launchConfig.lockedThemeOverride != nil)
        self.activeWorkbench = launchConfig.initialWorkbenchOverride ?? .kineticArena
        self.audioBridge = audioBridge
        self.eventBus = eventBus
        self.commandHistory = commandHistory
        self.widgetBridge = widgetBridge
        self.clock = clock

        for addr in PolyParameterAddress.allCases {
            self.parameterCache[addr] = audioBridge.readParameter(addr)
        }

        if let initialID = launchConfig.initialPresetID,
           let startupPreset = CuratedHorologyCatalog.mechanism(withID: initialID) {
            applyPresetSnapshot(startupPreset)
        }
    }

    /// 【业务意图】：读取指定引擎参数的当前主线程响应式数值。
    /// 【边界条件】：缓存未命中时安全返回该参数出厂默认值。
    /// 【副作用说明】：纯只读字典查询。
    public func value(for address: PolyParameterAddress) -> Double {
        parameterCache[address] ?? address.defaultValue
    }

    /// 【业务意图】：原子载入一套大师级出厂机芯并同步主线程缓存、无锁音频桥、领域事件总线与桌面小组件快照。
    /// 【边界条件】：若指令环瞬时满载则将结构化错误记录至 `activeAlertBanner` 而不崩溃。
    /// 【副作用说明】：刷新全部 24 项参数、异形转子几何与预置弹珠轨道。
    public func loadMechanismPreset(_ preset: HorologyMechanismPreset) {
        applyPresetSnapshot(preset)
        syncWidgetSnapshotNonBlocking()
        let bus = eventBus
        Task {
            await bus.publish(
                .presetActivated(
                    presetID: preset.id,
                    displayName: preset.numberedDisplayTitle
                )
            )
        }
    }

    /// 【业务意图】：重新装载当前激活机芯的出厂弹珠轨道与边参数（供快捷命令面板一键复位轨道调用）。
    /// 【边界条件】：若当前 ID 为自定义机芯则回退至 `#01 Kyoto Tourbillon`。
    /// 【副作用说明】：重刷弹珠轨道并清空错误横幅。
    public func reloadActiveMechanismOrbits() {
        let preset = CuratedHorologyCatalog.mechanism(withID: activePresetID)
            ?? CuratedHorologyCatalog.defaultFlagshipMechanism
        loadMechanismPreset(preset)
    }

    /// 【业务意图】：实时更新参数（用于旋钮拖拽过程中的高频连续无锁写入，不立即压入撤销栈）。
    /// 【边界条件】：参数值自动钳位；若指令环满载则记录非阻塞 `activeAlertBanner`。
    /// 【副作用说明】：更新 `parameterCache` 并压入底层 `SpscCommandQueue`。
    public func setParameterLive(_ address: PolyParameterAddress, rawValue: Double) {
        let clamped = address.clamp(rawValue)
        parameterCache[address] = clamped
        do {
            try audioBridge.pushParameter(address, value: clamped)
            activeAlertBanner = nil
        } catch let polyErr as PolyBoxError {
            activeAlertBanner = polyErr
        } catch {
            activeAlertBanner = .audioHardwareConfigurationFailed(sampleRate: 48_000, detail: error.localizedDescription)
        }
    }

    /// 【业务意图】：在手势结束或离散点击时通过 `HorologyCommandHistory` 正式提交一次可撤销/重做的参数变更。
    /// 【边界条件】：起止数值差小于 1e-7 时自动跳过无意义入栈。
    /// 【副作用说明】：入栈 `ValueSnapshotCommand`、推送无锁指令并异步广播 `parameterMutated` 领域事件。
    public func commitParameterMutation(
        _ address: PolyParameterAddress,
        from previousValue: Double,
        to targetValue: Double
    ) {
        let cleanPrev = address.clamp(previousValue)
        let cleanTarget = address.clamp(targetValue)
        guard abs(cleanTarget - cleanPrev) > 1.0e-7 else { return }

        let cmd = ValueSnapshotCommand<Double>(
            actionTitle: "Set \(address.englishName)",
            coalescingKey: "param.\(address.rawValue)",
            timestampSeconds: clock.monotonicSeconds(),
            previousValue: cleanPrev,
            targetValue: cleanTarget
        ) { [weak self] appliedVal in
            guard let self else { return }
            self.parameterCache[address] = appliedVal
            try self.audioBridge.pushParameter(address, value: appliedVal)
        }

        do {
            try commandHistory.execute(cmd)
            activeAlertBanner = nil
            let bus = eventBus
            Task {
                await bus.publish(
                    .parameterMutated(
                        address: address.rawValue,
                        normalizedOrPhysicalValue: cleanTarget,
                        sourceTag: "HorologySession"
                    )
                )
            }
            syncWidgetSnapshotNonBlocking()
        } catch let polyErr as PolyBoxError {
            activeAlertBanner = polyErr
        } catch {
            activeAlertBanner = .serializationFailure(context: "CommandCommit", underlyingDetail: error.localizedDescription)
        }
    }

    /// 【业务意图】：切换当前活跃的六档机械工作舱。
    /// 【边界条件】：目标与当前一致时幂等跳过。
    /// 【副作用说明】：更新 `activeWorkbench` 并向 `PolyEventBus` 广播切换事件。
    public func selectWorkbench(_ destination: HorologyWorkbenchID) {
        guard activeWorkbench != destination else { return }
        activeWorkbench = destination
        let bus = eventBus
        Task {
            await bus.publish(.activeWorkbenchChanged(workbenchSlug: destination.rawValue))
        }
    }

    /// 【业务意图】：按统一三级主题优先级契约（Tier 1 用户显式点击 `userInitiated: true` > Tier 2 `-ui-theme` 启动锁 `isThemeLockedByLaunchFlag` / 会话内未保存主题编辑 `hasUnsavedUserThemeEdit` > Tier 3 无锁冷态显式 `theme=` 深链与后台回写）切换暗房黑曜石与日光白瓷双主题。
    /// 【边界条件】：当 `userInitiated == true` 时始终生效并置位 `hasUnsavedUserThemeEdit = true`；当 `userInitiated == false` 且 `isThemeLockedByLaunchFlag == true` 或 `hasUnsavedUserThemeEdit == true` 时严格拦截一切后台回写与深链主题覆盖。
    /// 【副作用说明】：在主题实际变更时更新 `themeMode`、保留 FSRS/Brier 指标同步小组件快照并广播 `themeAppearanceSwitched` 事件。
    public func setThemeMode(_ newMode: HorologyThemeMode, userInitiated: Bool = true) {
        if !userInitiated && (isThemeLockedByLaunchFlag || hasUnsavedUserThemeEdit) {
            return
        }
        if userInitiated {
            hasUnsavedUserThemeEdit = true
        }
        guard themeMode != newMode else { return }
        themeMode = newMode
        syncWidgetSnapshotNonBlocking()
        let bus = eventBus
        Task {
            await bus.publish(.themeAppearanceSwitched(isDaylightCeramic: newMode == .ceramicDaylight))
        }
    }

    /// 【业务意图】：响应 `polybox://` 桌面小组件、AppIntent 快捷指令与外部深链唤醒，按三级主题优先级契约（用户显式点击 > `-ui-theme` 启动锁 / 会话内未保存主题编辑 `hasUnsavedUserThemeEdit` > 无锁冷态显式 `theme=` 深链与后台回写）路由目标工作舱与机芯预设；真实桌面小组件与 AppIntent 深链省略 `theme=` 参数以保持当前会话外观。
    /// 【边界条件】：非法 URL 安全忽略；仅当外部深链显式携带 `theme=` 且处于 `!isThemeLockedByLaunchFlag && !hasUnsavedUserThemeEdit` 的无锁冷态会话时，通过 `setThemeMode(th, userInitiated: false)` 应用深链主题（且保持 `hasUnsavedUserThemeEdit == false`）。
    /// 【副作用说明】：按需切换 `activeWorkbench`、`activePresetID`，并在无锁冷态会话下响应显式 `theme=` 参数。
    public func handleIncomingURL(_ url: URL) {
        guard let parsed = PolyBoxLaunchConfig.parseDeepLink(url) else { return }
        if let wb = parsed.workbench {
            selectWorkbench(wb)
        }
        if let pid = parsed.presetID, let matched = CuratedHorologyCatalog.mechanism(withID: pid) {
            loadMechanismPreset(matched)
        }
        if let th = parsed.theme {
            setThemeMode(th, userInitiated: false)
        }
    }

    /// 【业务意图】：执行一步撤销并捕获空栈错误至非阻塞提示条。
    /// 【边界条件】：无历史可撤时安全更新状态而不崩溃。
    /// 【副作用说明】：调用 `commandHistory.undoLast()`。
    public func performUndo() {
        do {
            _ = try commandHistory.undoLast()
            activeAlertBanner = nil
            syncWidgetSnapshotNonBlocking()
        } catch let polyErr as PolyBoxError {
            activeAlertBanner = polyErr
        } catch {
            activeAlertBanner = nil
        }
    }

    /// 【业务意图】：执行一步重做并捕获空栈错误。
    /// 【边界条件】：无历史可重做时安全返回。
    /// 【副作用说明】：调用 `commandHistory.redoNext()`。
    public func performRedo() {
        do {
            _ = try commandHistory.redoNext()
            activeAlertBanner = nil
            syncWidgetSnapshotNonBlocking()
        } catch let polyErr as PolyBoxError {
            activeAlertBanner = polyErr
        } catch {
            activeAlertBanner = nil
        }
    }

    /// 【业务意图】：清除顶部错误提示横幅。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：将 `activeAlertBanner` 置为 nil。
    public func dismissAlertBanner() {
        activeAlertBanner = nil
    }

    /// 【业务意图】：生成当前多腔多边形复合拍比英文摘要（如 "3 : 4 : 5"）。
    /// 【边界条件】：若所有转子均为 OFF 则返回 "STANDBY"。
    /// 【副作用说明】：纯只读格式化。
    public var activePolyrhythmRatioSummary: String {
        let addresses: [PolyParameterAddress] = [.rotor0Sides, .rotor1Sides, .rotor2Sides, .rotor3Sides, .rotor4Sides]
        let activeSides = addresses.compactMap { addr -> String? in
            let s = Int(value(for: addr).rounded())
            return s >= 3 ? "\(s)" : nil
        }
        return activeSides.isEmpty ? "STANDBY" : activeSides.joined(separator: " : ")
    }

    private func applyPresetSnapshot(_ preset: HorologyMechanismPreset) {
        activePresetID = preset.id
        activePresetTitle = preset.numberedDisplayTitle
        for (addr, val) in preset.parameterValues {
            parameterCache[addr] = addr.clamp(val)
        }
        do {
            try preset.applyToAudioBridge(audioBridge)
            activeAlertBanner = nil
        } catch let polyErr as PolyBoxError {
            activeAlertBanner = polyErr
        } catch {
            activeAlertBanner = .serializationFailure(context: "PresetLoad", underlyingDetail: error.localizedDescription)
        }
    }

    /// 【业务意图】：将当前主工作台参数状态同步至桌面小组件快照，同时保留 `PolyrhythmDojo` 最近写入的真实 FSRS / Brier 遥测指标。
    /// 【边界条件】：小组件 I/O 异常仅记录横幅警告，绝不阻塞实时声学主线程。
    /// 【副作用说明】：写入共享 App Group 快照文件。
    public func syncWidgetSnapshotPreservingMetrics() {
        syncWidgetSnapshotNonBlocking()
    }

    private func syncWidgetSnapshotNonBlocking() {
        let existing: WidgetHorologyBundleSnapshot? = {
            do {
                return try widgetBridge.readLatestSnapshot()
            } catch {
                return nil
            }
        }()

        let snapshot = WidgetHorologyBundleSnapshot(
            generatedAt: clock.nowDate(),
            activeThemeRaw: themeMode.rawValue,
            activePresetID: activePresetID,
            activePresetTitle: activePresetTitle,
            rotorRatioBadge: activePolyrhythmRatioSummary,
            temperamentBadge: PolyParameterAddress.temperamentIndex.formattedReadout(for: value(for: .temperamentIndex)),
            tempoBpm: value(for: .masterTempoBpm),
            luthieryMaterialBadge: PolyParameterAddress.resonatorBodyKind.formattedReadout(for: value(for: .resonatorBodyKind)),
            duePolyrhythmCardCount: existing?.duePolyrhythmCardCount ?? 3,
            nextDuePolyrhythmTitle: existing?.nextDuePolyrhythmTitle ?? "5 : 4 Cross-Pulse",
            averagePhaseCoherenceR: existing?.averagePhaseCoherenceR ?? 0.88,
            recentBrierCalibrationScore: existing?.recentBrierCalibrationScore ?? 0.09
        )
        do {
            try widgetBridge.writeSnapshot(snapshot)
        } catch let polyErr as PolyBoxError {
            activeAlertBanner = polyErr
        } catch {
            // 小组件同步失败不得中断实时声学主链路
        }
    }
}

/// 【职责说明】：作为全应用唯一的组合根（Composition Root），负责实例化并连接底层无锁音频桥、零 ARC 硬件音频驱动、倾角/触觉传感器驱动、Piece 1 舞台门面、命令栈、时钟与顶层协调器。
/// 【设计模式】：依赖注入组合根（Single Composition Root — DIP）。
/// 【设计原则】：遵循依赖倒置原则（DIP），将具体实现绑定限制在此单一入口内。
@MainActor
public final class PolyBoxDependencyContainer {
    /// 启动配置快照
    public let launchConfig: PolyBoxLaunchConfig
    /// 实时物理声学音频桥协议实例
    public let audioBridge: any PolyAudioBridgeProtocol
    /// 自愈式零 ARC 硬件音频会话驱动器
    public let audioSessionDriver: any LiveAudioSessionDriving
    /// CoreMotion 重力倾角与 0.8s 桌面磁涡旋驱动器
    public let motionTiltDriver: CoreMotionTiltDriver
    /// CoreHaptics 钟表棘爪与刚体撞壁触觉合成器
    public let hapticsSynthesizer: CoreHapticsTransientSynthesizer
    /// 无缝循环 WAV / Format-1 MIDI 离线磁带导出服务
    public let loopExportService: SeamlessLoopExportService
    /// 领域事件发布订阅总线
    public let eventBus: PolyEventBus
    /// 命令撤销重做历史栈
    public let commandHistory: HorologyCommandHistory
    /// 共享桌面小组件快照同步桥
    public let widgetBridge: any WidgetSnapshotSyncing
    /// 时钟服务
    public let clock: any HorologyClockProtocol
    /// 主工作站会话协调器
    public let sessionCoordinator: PolyBoxSessionCoordinator
    /// Piece 1 多腔陀飞轮与行星齿轮主舞台门面
    public let kineticArenaFacade: KineticArenaFacade
    /// Piece 2 物理模态制琴工坊与二维克拉尼驻波节线门面
    public let modalLuthieryFacade: ModalLuthieryFacade
    /// Piece 3 欧几里得异形锻造、纯律 Tonnetz 晶格与 Sethares 拍频协和度门面
    public let microtonalForgeFacade: MicrotonalForgeFacade
    /// Piece 4 水琴窟/8x8 FDN 空间声学舱、XY 矢量变形与无缝磁带导出门面
    public let soundboxLooperFacade: SoundboxLooperFacade
    /// Piece 5 复合律动听觉内化、360° 玫瑰相位诊断、FSRS v4.5 与 Murphy-Brier 校准门面
    public let polyrhythmDojoFacade: PolyrhythmDojoFacade
    /// Piece 6 典藏馆持久化 Actor 仓储
    public let vaultRepository: HorologyVaultRepositoryActor
    /// 5 通道 `CoreMIDI` 虚拟端口跳线矩阵与静音防火墙引擎
    public let midiMatrixEngine: FiveChannelCoreMIDIMatrixEngine
    /// Piece 6 48 机芯典藏馆、36 节故障课程、CoreMIDI 与 SHA-256 备份门面
    public let horologyVaultFacade: HorologyVaultFacade

    /// 【业务意图】：组装生产环境或自定义测试桩注入的完整依赖图。
    /// 【边界条件】：所有参数均提供生产级默认实现，在 `-ui-testing` 模式下自动关闭真实硬件传感器轮询以确保 100% 确定性。
    /// 【副作用说明】：初始化底层无锁音频桥、硬件驱动器、会话协调器及各工作舱门面。
    public init(
        launchConfig: PolyBoxLaunchConfig = PolyBoxLaunchConfig(),
        audioBridge: (any PolyAudioBridgeProtocol)? = nil,
        audioSessionDriver: (any LiveAudioSessionDriving)? = nil,
        motionTiltDriver: CoreMotionTiltDriver? = nil,
        hapticsSynthesizer: CoreHapticsTransientSynthesizer? = nil,
        loopExportService: SeamlessLoopExportService = SeamlessLoopExportService(),
        pedagogyLedgerActor: PolyrhythmPedagogyLedgerActor? = nil,
        vaultRepository: HorologyVaultRepositoryActor? = nil,
        midiMatrixEngine: FiveChannelCoreMIDIMatrixEngine? = nil,
        eventBus: PolyEventBus = PolyEventBus(),
        commandHistory: HorologyCommandHistory? = nil,
        widgetBridge: any WidgetSnapshotSyncing = AppGroupWidgetSnapshotBridge(),
        clock: any HorologyClockProtocol = SystemHorologyClock()
    ) {
        let resolvedBridge = audioBridge ?? NativePolyAudioBridgeAdapter()
        let resolvedHistory = commandHistory ?? HorologyCommandHistory()
        let enableHardware = !launchConfig.isUITestingSession

        let resolvedDriver = audioSessionDriver ?? LiveAudioSessionDriver(
            audioBridge: resolvedBridge,
            eventBus: eventBus,
            enableHardwareGraph: enableHardware
        )
        let resolvedMotion = motionTiltDriver ?? CoreMotionTiltDriver(
            audioBridge: resolvedBridge,
            allowHardwareSensors: enableHardware
        )
        let resolvedHaptics = hapticsSynthesizer ?? CoreHapticsTransientSynthesizer(
            allowHardwareEngine: enableHardware
        )
        let coordinator = PolyBoxSessionCoordinator(
            launchConfig: launchConfig,
            audioBridge: resolvedBridge,
            eventBus: eventBus,
            commandHistory: resolvedHistory,
            widgetBridge: widgetBridge,
            clock: clock
        )
        let resolvedVaultRepo = vaultRepository ?? HorologyVaultRepositoryActor(now: clock.nowDate())
        let resolvedMidiMatrix = midiMatrixEngine ?? FiveChannelCoreMIDIMatrixEngine(
            audioBridge: resolvedBridge,
            enableHardwarePorts: enableHardware,
            onExternalRootTranspose: { [weak coordinator] newRootMidi in
                coordinator?.setParameterLive(.rootNoteMidi, rawValue: Double(newRootMidi))
            }
        )

        self.launchConfig = launchConfig
        self.audioBridge = resolvedBridge
        self.audioSessionDriver = resolvedDriver
        self.motionTiltDriver = resolvedMotion
        self.hapticsSynthesizer = resolvedHaptics
        self.loopExportService = loopExportService
        self.eventBus = eventBus
        self.commandHistory = resolvedHistory
        self.widgetBridge = widgetBridge
        self.clock = clock
        self.sessionCoordinator = coordinator
        self.vaultRepository = resolvedVaultRepo
        self.midiMatrixEngine = resolvedMidiMatrix
        self.kineticArenaFacade = KineticArenaFacade(
            sessionCoordinator: coordinator,
            audioBridge: resolvedBridge,
            commandHistory: resolvedHistory,
            eventBus: eventBus,
            motionTiltDriver: resolvedMotion,
            hapticsSynthesizer: resolvedHaptics,
            clock: clock
        )
        let luthiery = ModalLuthieryFacade(
            sessionCoordinator: coordinator,
            audioBridge: resolvedBridge,
            commandHistory: resolvedHistory,
            hapticsSynthesizer: resolvedHaptics,
            clock: clock
        )
        self.modalLuthieryFacade = luthiery
        self.microtonalForgeFacade = MicrotonalForgeFacade(
            sessionCoordinator: coordinator,
            luthieryFacade: luthiery,
            audioBridge: resolvedBridge,
            commandHistory: resolvedHistory,
            hapticsSynthesizer: resolvedHaptics,
            clock: clock
        )
        self.soundboxLooperFacade = SoundboxLooperFacade(
            sessionCoordinator: coordinator,
            audioBridge: resolvedBridge,
            loopExportService: loopExportService,
            commandHistory: resolvedHistory,
            hapticsSynthesizer: resolvedHaptics,
            clock: clock
        )
        self.polyrhythmDojoFacade = PolyrhythmDojoFacade(
            sessionCoordinator: coordinator,
            audioBridge: resolvedBridge,
            ledgerActor: pedagogyLedgerActor,
            eventBus: eventBus,
            commandHistory: resolvedHistory,
            widgetBridge: widgetBridge,
            hapticsSynthesizer: resolvedHaptics,
            clock: clock
        )
        self.horologyVaultFacade = HorologyVaultFacade(
            sessionCoordinator: coordinator,
            vaultRepository: resolvedVaultRepo,
            midiMatrixEngine: resolvedMidiMatrix,
            hapticsSynthesizer: resolvedHaptics,
            motionTiltDriver: resolvedMotion,
            widgetBridge: widgetBridge,
            clock: clock
        )
    }
}
