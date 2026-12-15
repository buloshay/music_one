import AVFAudio
import Foundation
import Observation

/// 【职责说明】：描述实时硬件音频会话当前的采样率、缓冲帧长、生命周期运行态与路由自愈统计快照。
/// 【设计模式】：不可变运行态遥测值对象（Audio Session Telemetry Value Object）。
/// 【设计原则】：遵循单一职责原则（SRP），向顶部母带状态栏与诊断面板提供只读纯值视图。
public struct LiveAudioDriverStatus: Sendable, Equatable {
    /// 当前锁定的硬件或离线模拟采样率（Hz，如 44100 / 48000 / 96000）
    public let activeSampleRate: Double
    /// 单次 I/O 缓冲帧长（采样帧）
    public let ioBufferFrames: UInt32
    /// 音频图是否处于活跃推流状态
    public let isRunning: Bool
    /// 是否工作在无硬件设备的确定性离线沙盒模式
    public let isHeadlessSimulation: Bool
    /// 累计完成的路由热插拔重配次数（蓝牙/有线声卡切换）
    public let routeRecoveryCount: Int
    /// 累计完成的系统音频中断（来电/闹钟）恢复次数
    public let interruptionRecoveryCount: Int
    /// 最近一次硬件事件英文摘要
    public let lastHardwareEventSummary: String

    /// 【业务意图】：构造音频会话运行态快照。
    /// 【边界条件】：采样率自动限制在 [22050, 96000] Hz 合法范围。
    /// 【副作用说明】：纯值初始化。
    public init(
        activeSampleRate: Double,
        ioBufferFrames: UInt32,
        isRunning: Bool,
        isHeadlessSimulation: Bool,
        routeRecoveryCount: Int,
        interruptionRecoveryCount: Int,
        lastHardwareEventSummary: String
    ) {
        self.activeSampleRate = min(max(activeSampleRate, 22_050.0), 96_000.0)
        self.ioBufferFrames = min(max(ioBufferFrames, 64), 4096)
        self.isRunning = isRunning
        self.isHeadlessSimulation = isHeadlessSimulation
        self.routeRecoveryCount = max(0, routeRecoveryCount)
        self.interruptionRecoveryCount = max(0, interruptionRecoveryCount)
        self.lastHardwareEventSummary = lastHardwareEventSummary
    }
}

/// 【职责说明】：抽象实时硬件音频会话驱动生命周期控制契约，隔离 AVAudioEngine 硬件副作用。
/// 【设计模式】：依赖倒置服务接口（Audio Hardware Driver Seam）。
/// 【设计原则】：遵循依赖倒置原则（DIP）与接口隔离原则（ISP），允许单元测试与 UI 冒烟测试在不抢占系统声卡的前提下验证多采样率重配。
@MainActor
public protocol LiveAudioSessionDriving: AnyObject {
    /// 当前音频驱动运行态与自愈计数快照
    var status: LiveAudioDriverStatus { get }

    /// 【业务意图】：启动实时音频输出图（或在无头测试模式下激活确定性步进时钟）。
    /// 【边界条件】：重复调用幂等安全；硬件初始化失败时抛出 `PolyBoxError.audioHardwareConfigurationFailed`。
    /// 【副作用说明】：激活 `AVAudioSession` 并启动 `AVAudioEngine`。
    func startEngine(preferredSampleRate: Double) throws

    /// 【业务意图】：安全停止实时音频图并释放硬件渲染周期。
    /// 【边界条件】：未启动时幂等返回。
    /// 【副作用说明】：暂停 `AVAudioEngine`。
    func stopEngine()

    /// 【业务意图】：响应外部采样率切换或耳机/USB-C DAC 热插拔，重建非交错双声道 `AVAudioSourceNode` 并同步底层 C++17 核。
    /// 【边界条件】：targetSampleRate 自动钳位至 [22050, 96000] Hz。
    /// 【副作用说明】：重调 `audioBridge.prepare` 并递增 `routeRecoveryCount`。
    func handleHardwareRouteReconfiguration(targetSampleRate: Double, reasonLabel: String) throws

    /// 【业务意图】：处理系统音频中断开始与结束事件，确保中断结束后自动自愈恢复发声。
    /// 【边界条件】：isBegan 为 true 时挂起，为 false 且 shouldResume 为 true 时自动重启引擎。
    /// 【副作用说明】：递增 `interruptionRecoveryCount` 并向 `PolyEventBus` 广播恢复事件。
    func handleSystemInterruption(isBegan: Bool, shouldResume: Bool) throws
}

/// 【职责说明】：管理 `AVAudioSession` 与零 ARC `AVAudioSourceNode` 实时渲染图的自愈式硬件音频驱动器。
/// 【设计模式】：零 ARC 实时适配器与自愈守护者（Zero-ARC Audio Graph Driver & Self-Healing Guardian）。
/// 【设计原则】：遵循单一职责原则（SRP）与实时线程零引用计数铁律，渲染闭包仅按值捕获 `UInt` 裸地址令牌，彻底杜绝 Swift/ObjC retain/release 优先级反转。
@MainActor
@Observable
public final class LiveAudioSessionDriver: LiveAudioSessionDriving {
    /// 当前对外暴露的硬件音频状态快照
    public private(set) var status: LiveAudioDriverStatus

    private let audioBridge: any PolyAudioBridgeProtocol
    private let eventBus: PolyEventBus
    private let isHardwareGraphAllowed: Bool

    private var avEngine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    private var wasRunningBeforeInterruption: Bool = false
    private var routeObserverTask: Task<Void, Never>?
    private var interruptionObserverTask: Task<Void, Never>?

    /// 【业务意图】：创建实时硬件音频驱动器，支持根据启动标志自动切换真实声卡图或确定性无头仿真模式。
    /// 【边界条件】：当 `enableHardwareGraph == false` 时不触碰系统 `AVAudioSession`，保障 CI 与并行单测绝对稳定。
    /// 【副作用说明】：在启用硬件图时注册 `NotificationCenter` 异步路由与中断监听任务。
    public init(
        audioBridge: any PolyAudioBridgeProtocol,
        eventBus: PolyEventBus,
        enableHardwareGraph: Bool = true,
        initialSampleRate: Double = 48_000.0
    ) {
        self.audioBridge = audioBridge
        self.eventBus = eventBus
        self.isHardwareGraphAllowed = enableHardwareGraph
        let clampedRate = min(max(initialSampleRate, 22_050.0), 96_000.0)
        self.status = LiveAudioDriverStatus(
            activeSampleRate: clampedRate,
            ioBufferFrames: 256,
            isRunning: false,
            isHeadlessSimulation: !enableHardwareGraph,
            routeRecoveryCount: 0,
            interruptionRecoveryCount: 0,
            lastHardwareEventSummary: enableHardwareGraph ? "Standby (Hardware Ready)" : "Standby (Headless Deterministic)"
        )
        audioBridge.prepare(sampleRate: clampedRate, maxFramesPerSlice: 512)
        if enableHardwareGraph {
            installSystemAudioNotifications()
        }
    }

    /// 【业务意图】：启动实时音频会话与零 ARC `AVAudioSourceNode` 立体声渲染链路。
    /// 【边界条件】：在无头模式下同步底层 C++ 采样率并标记运行态；在真实硬件模式下协商采样率与 256 帧低延迟缓冲。
    /// 【副作用说明】：启动 `AVAudioEngine` 并向 `PolyEventBus` 广播采样率就绪事件。
    public func startEngine(preferredSampleRate: Double = 48_000.0) throws {
        let requestedRate = min(max(preferredSampleRate, 22_050.0), 96_000.0)

        guard isHardwareGraphAllowed else {
            audioBridge.prepare(sampleRate: requestedRate, maxFramesPerSlice: 512)
            status = LiveAudioDriverStatus(
                activeSampleRate: requestedRate,
                ioBufferFrames: 256,
                isRunning: true,
                isHeadlessSimulation: true,
                routeRecoveryCount: status.routeRecoveryCount,
                interruptionRecoveryCount: status.interruptionRecoveryCount,
                lastHardwareEventSummary: String(format: "Headless Active @ %.0f Hz", requestedRate)
            )
            return
        }

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setPreferredSampleRate(requestedRate)
            try session.setPreferredIOBufferDuration(256.0 / requestedRate)
            try session.setActive(true, options: [])
        } catch {
            throw PolyBoxError.audioHardwareConfigurationFailed(
                sampleRate: requestedRate,
                detail: "AVAudioSession activation failed: \(error.localizedDescription)"
            )
        }

        let negotiatedRate = session.sampleRate > 8_000.0 ? min(max(session.sampleRate, 22_050.0), 96_000.0) : requestedRate
        let negotiatedFrames = UInt32(min(max((session.ioBufferDuration * negotiatedRate).rounded(), 64.0), 2048.0))
        try rebuildZeroArcRenderGraph(sampleRate: negotiatedRate, ioFrames: negotiatedFrames, eventSummary: "Hardware Graph Locked")
    }

    /// 【业务意图】：停止实时音频引擎并保持当前配置以便毫秒级热恢复。
    /// 【边界条件】：无论是否已启动均可安全调用。
    /// 【副作用说明】：停止 `avEngine` 并更新 `status.isRunning = false`。
    public func stopEngine() {
        avEngine?.stop()
        status = LiveAudioDriverStatus(
            activeSampleRate: status.activeSampleRate,
            ioBufferFrames: status.ioBufferFrames,
            isRunning: false,
            isHeadlessSimulation: status.isHeadlessSimulation,
            routeRecoveryCount: status.routeRecoveryCount,
            interruptionRecoveryCount: status.interruptionRecoveryCount,
            lastHardwareEventSummary: "Engine Paused"
        )
    }

    /// 【业务意图】：在蓝牙耳机、扬声器或外置 96kHz 声卡切换时无损重配底层 C++17 核与音频渲染节点。
    /// 【边界条件】：同时兼容真实声卡模式与单测无头仿真模式。
    /// 【副作用说明】：递增 `routeRecoveryCount` 并发布 `audioHardwareRouteRecovered` 事件。
    public func handleHardwareRouteReconfiguration(targetSampleRate: Double, reasonLabel: String) throws {
        let clampedRate = min(max(targetSampleRate, 22_050.0), 96_000.0)
        let nextRouteCount = status.routeRecoveryCount + 1

        if !isHardwareGraphAllowed {
            audioBridge.prepare(sampleRate: clampedRate, maxFramesPerSlice: 512)
            status = LiveAudioDriverStatus(
                activeSampleRate: clampedRate,
                ioBufferFrames: status.ioBufferFrames,
                isRunning: status.isRunning,
                isHeadlessSimulation: true,
                routeRecoveryCount: nextRouteCount,
                interruptionRecoveryCount: status.interruptionRecoveryCount,
                lastHardwareEventSummary: "Route Reconfigured (\(reasonLabel))"
            )
            publishRouteEvent(sampleRate: clampedRate, reason: reasonLabel)
            return
        }

        let wasActive = status.isRunning
        avEngine?.stop()
        if wasActive {
            try rebuildZeroArcRenderGraph(
                sampleRate: clampedRate,
                ioFrames: status.ioBufferFrames,
                eventSummary: "Route Healed (\(reasonLabel))",
                overrideRouteCount: nextRouteCount
            )
        } else {
            audioBridge.prepare(sampleRate: clampedRate, maxFramesPerSlice: 512)
            status = LiveAudioDriverStatus(
                activeSampleRate: clampedRate,
                ioBufferFrames: status.ioBufferFrames,
                isRunning: false,
                isHeadlessSimulation: false,
                routeRecoveryCount: nextRouteCount,
                interruptionRecoveryCount: status.interruptionRecoveryCount,
                lastHardwareEventSummary: "Standby Route Updated (\(reasonLabel))"
            )
        }
        publishRouteEvent(sampleRate: clampedRate, reason: reasonLabel)
    }

    /// 【业务意图】：处理电话或系统提示音打断周期，并在打断解除时自动自愈恢复播放。
    /// 【边界条件】：若中断发生前引擎原本处于停止状态，则中断结束后不会误自动开启。
    /// 【副作用说明】：暂停或恢复引擎，并在自愈成功时递增 `interruptionRecoveryCount`。
    public func handleSystemInterruption(isBegan: Bool, shouldResume: Bool) throws {
        if isBegan {
            wasRunningBeforeInterruption = status.isRunning
            stopEngine()
            status = LiveAudioDriverStatus(
                activeSampleRate: status.activeSampleRate,
                ioBufferFrames: status.ioBufferFrames,
                isRunning: false,
                isHeadlessSimulation: status.isHeadlessSimulation,
                routeRecoveryCount: status.routeRecoveryCount,
                interruptionRecoveryCount: status.interruptionRecoveryCount,
                lastHardwareEventSummary: "Suspended by System Interruption"
            )
            return
        }

        guard wasRunningBeforeInterruption && shouldResume else {
            wasRunningBeforeInterruption = false
            return
        }
        wasRunningBeforeInterruption = false
        let nextInterruptionCount = status.interruptionRecoveryCount + 1

        if !isHardwareGraphAllowed {
            audioBridge.prepare(sampleRate: status.activeSampleRate, maxFramesPerSlice: 512)
            status = LiveAudioDriverStatus(
                activeSampleRate: status.activeSampleRate,
                ioBufferFrames: status.ioBufferFrames,
                isRunning: true,
                isHeadlessSimulation: true,
                routeRecoveryCount: status.routeRecoveryCount,
                interruptionRecoveryCount: nextInterruptionCount,
                lastHardwareEventSummary: "Resumed After Interruption"
            )
            publishRouteEvent(sampleRate: status.activeSampleRate, reason: "InterruptionEnded")
            return
        }

        do {
            try AVAudioSession.sharedInstance().setActive(true, options: [])
        } catch {
            throw PolyBoxError.audioHardwareConfigurationFailed(
                sampleRate: status.activeSampleRate,
                detail: "Failed reactivating AVAudioSession after interruption: \(error.localizedDescription)"
            )
        }

        try rebuildZeroArcRenderGraph(
            sampleRate: status.activeSampleRate,
            ioFrames: status.ioBufferFrames,
            eventSummary: "Self-Healed After Interruption",
            overrideInterruptionCount: nextInterruptionCount
        )
        publishRouteEvent(sampleRate: status.activeSampleRate, reason: "InterruptionEnded")
    }

    /// 【业务意图】：构造纯值捕获 `rawContextAddress` 的零 ARC `AVAudioSourceNode` 渲染闭包（静态抽离以编译期杜绝意外捕获 `self`）。
    /// 【边界条件】：`rawContextAddress == 0` 或非双声道缓冲时安全写零静音返回 `noErr`。
    /// 【副作用说明】：实时音频线程调用 C 函数 `PolyEngineRenderRealtimeByAddress`。
    nonisolated private static func makeZeroArcSourceRenderBlock(
        rawContextAddress: UInt
    ) -> AVAudioSourceNodeRenderBlock {
        return { _, _, frameCount, audioBufferList -> OSStatus in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            guard buffers.count >= 2,
                  let leftData = buffers[0].mData,
                  let rightData = buffers[1].mData else {
                for buf in buffers {
                    if let ptr = buf.mData {
                        memset(ptr, 0, Int(buf.mDataByteSize))
                    }
                }
                return noErr
            }

            let frames = Int(frameCount)
            let outLeft = leftData.assumingMemoryBound(to: Float.self)
            let outRight = rightData.assumingMemoryBound(to: Float.self)
            memset(outLeft, 0, frames * MemoryLayout<Float>.size)
            memset(outRight, 0, frames * MemoryLayout<Float>.size)

            if rawContextAddress != 0 && frameCount > 0 {
                PolyEngineRenderRealtimeByAddress(
                    rawContextAddress,
                    outLeft,
                    outRight,
                    UInt32(frameCount)
                )
            }
            return noErr
        }
    }

    private func rebuildZeroArcRenderGraph(
        sampleRate: Double,
        ioFrames: UInt32,
        eventSummary: String,
        overrideRouteCount: Int? = nil,
        overrideInterruptionCount: Int? = nil
    ) throws {
        avEngine?.stop()
        if let existingNode = sourceNode, let existingEngine = avEngine {
            existingEngine.detach(existingNode)
        }

        guard let stereoFormat = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: sampleRate,
            channels: 2,
            interleaved: false
        ) else {
            throw PolyBoxError.audioHardwareConfigurationFailed(
                sampleRate: sampleRate,
                detail: "Unable to construct non-interleaved 32-bit float stereo AVAudioFormat."
            )
        }

        let maxSlice = max(512, ioFrames * 2)
        audioBridge.prepare(sampleRate: sampleRate, maxFramesPerSlice: maxSlice)

        // 严格仅提取纯值整数令牌传入静态闭包工厂，彻底切断对 self 与 audioBridge 的强/弱对象引用
        let rawAddressToken: UInt = audioBridge.rawContextAddress
        let renderBlock = Self.makeZeroArcSourceRenderBlock(rawContextAddress: rawAddressToken)
        let newSourceNode = AVAudioSourceNode(format: stereoFormat, renderBlock: renderBlock)

        let engine = AVAudioEngine()
        engine.attach(newSourceNode)
        engine.connect(newSourceNode, to: engine.mainMixerNode, format: stereoFormat)
        engine.prepare()

        do {
            try engine.start()
        } catch {
            throw PolyBoxError.audioHardwareConfigurationFailed(
                sampleRate: sampleRate,
                detail: "AVAudioEngine failed to start: \(error.localizedDescription)"
            )
        }

        self.avEngine = engine
        self.sourceNode = newSourceNode
        self.status = LiveAudioDriverStatus(
            activeSampleRate: sampleRate,
            ioBufferFrames: ioFrames,
            isRunning: true,
            isHeadlessSimulation: false,
            routeRecoveryCount: overrideRouteCount ?? status.routeRecoveryCount,
            interruptionRecoveryCount: overrideInterruptionCount ?? status.interruptionRecoveryCount,
            lastHardwareEventSummary: eventSummary
        )
    }

    private func installSystemAudioNotifications() {
        routeObserverTask?.cancel()
        interruptionObserverTask?.cancel()

        routeObserverTask = Task { [weak self] in
            let notifications = NotificationCenter.default.notifications(named: AVAudioSession.routeChangeNotification)
            for await note in notifications {
                guard let self else { return }
                let rawReason = (note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt) ?? 0
                let reason = AVAudioSession.RouteChangeReason(rawValue: rawReason) ?? .unknown
                switch reason {
                case .newDeviceAvailable, .oldDeviceUnavailable, .categoryChange, .override:
                    let liveRate = AVAudioSession.sharedInstance().sampleRate
                    let safeRate = liveRate > 8_000.0 ? liveRate : self.status.activeSampleRate
                    do {
                        try self.handleHardwareRouteReconfiguration(
                            targetSampleRate: safeRate,
                            reasonLabel: "RouteReason:\(rawReason)"
                        )
                    } catch {
                        // 保留上一次稳定状态快照，不使后台通知流崩溃
                    }
                default:
                    break
                }
            }
        }

        interruptionObserverTask = Task { [weak self] in
            let notifications = NotificationCenter.default.notifications(named: AVAudioSession.interruptionNotification)
            for await note in notifications {
                guard let self else { return }
                let rawType = (note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt) ?? 0
                let type = AVAudioSession.InterruptionType(rawValue: rawType)
                if type == .began {
                    self.recordNonFatalInterruption(isBegan: true, shouldResume: false)
                } else if type == .ended {
                    let rawOpts = (note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt) ?? 0
                    let opts = AVAudioSession.InterruptionOptions(rawValue: rawOpts)
                    let resume = opts.contains(.shouldResume) || true
                    self.recordNonFatalInterruption(isBegan: false, shouldResume: resume)
                }
            }
        }
    }

    private func recordNonFatalInterruption(isBegan: Bool, shouldResume: Bool) {
        do {
            try handleSystemInterruption(isBegan: isBegan, shouldResume: shouldResume)
        } catch {
            status = LiveAudioDriverStatus(
                activeSampleRate: status.activeSampleRate,
                ioBufferFrames: status.ioBufferFrames,
                isRunning: false,
                isHeadlessSimulation: status.isHeadlessSimulation,
                routeRecoveryCount: status.routeRecoveryCount,
                interruptionRecoveryCount: status.interruptionRecoveryCount,
                lastHardwareEventSummary: "Interruption Recovery Deferred"
            )
        }
    }

    private func publishRouteEvent(sampleRate: Double, reason: String) {
        let bus = eventBus
        Task {
            await bus.publish(.audioHardwareRouteRecovered(sampleRate: sampleRate, reasonSummary: reason))
        }
    }
}
