import CoreMIDI
import Foundation

/// 【职责说明】：定义 5 通道 `CoreMIDI` 路由矩阵为每个旋转多边形转子提供的四档力度映射响应曲线。
/// 【设计模式】：力度整形策略枚举（MIDI Velocity Shaping Curve Enum）。
/// 【设计原则】：遵循开闭原则（OCP），支持从轻柔指数触感到天文钟恒定标定力度的无损实时整形。
public enum MidiVelocityResponseCurve: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 1:1 线性映射物理撞击冲量
    case linearDirect = "linear"
    /// 对数压缩曲线（抬升轻柔擦边碰撞的可听度）
    case logarithmicSoftBoost = "logarithmic"
    /// 指数扩张曲线（突出重锤钨钢珠强拍重音）
    case exponentialAccent = "exponential"
    /// 恒定天文钟基准力度（固定 `velocity = 104`）
    case fixedChronometer104 = "fixed_104"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 面向纯英文矩阵胶囊的短标题
    public var shortTitle: String {
        switch self {
        case .linearDirect: return "Linear"
        case .logarithmicSoftBoost: return "Log+"
        case .exponentialAccent: return "Exp"
        case .fixedChronometer104: return "Fix104"
        }
    }

    /// 【业务意图】：将归一化物理法向碰撞冲量 `[0.0, 1.0]` 映射为合法 7-bit MIDI 力度字节 `[1, 127]`。
    /// 【边界条件】：任意非有限或边界输入均严格钳位至 `1...127`。
    /// 【副作用说明】：纯函数无状态计算。
    public func transformToMidiVelocity127(normalizedImpulse: Double) -> UInt8 {
        let x = normalizedImpulse.isFinite ? min(max(normalizedImpulse, 0.01), 1.0) : 0.75
        let shaped: Double
        switch self {
        case .linearDirect:
            shaped = x
        case .logarithmicSoftBoost:
            shaped = Foundation.sqrt(x)
        case .exponentialAccent:
            shaped = x * x
        case .fixedChronometer104:
            return 104
        }
        let rawInt = Int((1.0 + shaped * 126.0).rounded())
        return UInt8(min(max(rawInt, 1), 127))
    }
}

/// 【职责说明】：定义外部 MIDI 键盘或宿主音序器输入字节流进入 PolyBox 时的响应路由模式。
/// 【设计模式】：外部 MIDI 输入路由策略枚举（Inbound MIDI Routing Mode Enum）。
/// 【设计原则】：遵循单一职责原则（SRP），同时覆盖直接弹奏 24×8 物理制琴模态池与实时移调全局多腔根音两大演奏场景。
public enum ExternalMidiInboundMode: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 外接 Note-On 直接激发底层 C++17 `ModalPercussionPool` 多复音制琴声部
    case triggerModalPercussionPool = "modal_synth"
    /// 外接 Note-On 实时移调全局 `rootNoteMidi`（`[36, 84]`），驱动整个旋转齿轮系转调
    case transposeGlobalRootPitch = "transpose_root"
    /// 双路并发：既移调全局根音又立即敲响制琴模态根音共鸣
    case dualTransposeAndStrike = "dual_omni"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 面向英文切换器的精炼名称
    public var displayTitle: String {
        switch self {
        case .triggerModalPercussionPool: return "Modal Synth"
        case .transposeGlobalRootPitch: return "Root Transpose"
        case .dualTransposeAndStrike: return "Synth + Root"
        }
    }
}

/// 【职责说明】：描述单个旋转音腔（`Rotor 0..4`）在 5 通道 `CoreMIDI` 跳线矩阵中的输出通道、力度曲线、半音移调与闸门时长配置。
/// 【设计模式】：单通道 MIDI 路由配置值对象（Per-Rotor MIDI Patch Route DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），支持完整序列化进 SHA-256 `.pbx` 全量备份包。
public struct RotorMIDIChannelRoute: Codable, Sendable, Equatable, Identifiable {
    /// 绑定的物理转子索引 `0...4`
    public let rotorIndex: Int
    /// 唯一稳定标识符
    public var id: Int { rotorIndex }
    /// 该转子 MIDI 发送开关
    public var isEnabled: Bool
    /// 1-Based 标准 MIDI 通道号（`1...16`，默认 `Rotor k -> Ch k+1`）
    public var midiChannel1Based: Int
    /// 该转子专属力度映射曲线
    public var velocityCurve: MidiVelocityResponseCurve
    /// 输出音符半音移调偏移（`-24...+24`）
    public var transposeSemitones: Int
    /// 自动配对 Note-Off 闸门持续毫秒数（`40...600 ms`）
    public var gateDurationMs: Double

    /// 【业务意图】：构造经过 MIDI 规范区间清洗的单转子通道路由配置。
    /// 【边界条件】：转子索引钳位在 `0...4`，MIDI 通道严格钳位在 `1...16`。
    /// 【副作用说明】：纯值初始化。
    public init(
        rotorIndex: Int,
        isEnabled: Bool = true,
        midiChannel1Based: Int? = nil,
        velocityCurve: MidiVelocityResponseCurve = .linearDirect,
        transposeSemitones: Int = 0,
        gateDurationMs: Double = 120.0
    ) {
        let safeRotor = min(max(rotorIndex, 0), 4)
        self.rotorIndex = safeRotor
        self.isEnabled = isEnabled
        self.midiChannel1Based = min(max(midiChannel1Based ?? (safeRotor + 1), 1), 16)
        self.velocityCurve = velocityCurve
        self.transposeSemitones = min(max(transposeSemitones, -24), 24)
        self.gateDurationMs = gateDurationMs.isFinite ? min(max(gateDurationMs, 40.0), 600.0) : 120.0
    }
}

/// 【职责说明】：聚合全部 5 个转子（`Rotor 0..4`）独立通道配置与外接键盘输入响应模式的完整 `CoreMIDI` 矩阵快照。
/// 【设计模式】：聚合配置值对象（5-Channel CoreMIDI Patch Matrix Config DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），确保 `routes` 恒定按 `0..<5` 索引一一对齐。
public struct FiveChannelMIDIMatrixConfig: Codable, Sendable, Equatable {
    /// 长度恒为 5 的转子路由配置表
    public var rotorRoutes: [RotorMIDIChannelRoute]
    /// 外接 MIDI 输入响应模式
    public var inboundMode: ExternalMidiInboundMode
    /// 外接 MIDI 监听通道过滤（`0` 代表 Omni 全通道接收，`1...16` 代表锁定特定通道）
    public var inboundOmniOrChannel1Based: Int

    /// 【业务意图】：构造默认 `Rotor 0..4 -> Ch 1..5` 一一映射的 5 通道 MIDI 矩阵配置。
    /// 【边界条件】：若传入数组不足 5 项则自动按默认通道补齐。
    /// 【副作用说明】：纯值初始化。
    public init(
        rotorRoutes: [RotorMIDIChannelRoute]? = nil,
        inboundMode: ExternalMidiInboundMode = .triggerModalPercussionPool,
        inboundOmniOrChannel1Based: Int = 0
    ) {
        if let provided = rotorRoutes, provided.count == 5 {
            self.rotorRoutes = (0..<5).map { idx in
                var item = provided[idx]
                item.midiChannel1Based = min(max(item.midiChannel1Based, 1), 16)
                return item
            }
        } else {
            self.rotorRoutes = (0..<5).map { RotorMIDIChannelRoute(rotorIndex: $0) }
        }
        self.inboundMode = inboundMode
        self.inboundOmniOrChannel1Based = min(max(inboundOmniOrChannel1Based, 0), 16)
    }
}

/// 【职责说明】：记录一条经 5 通道 `CoreMIDI` 矩阵过滤、整形并实际派发的标准 3 字节 MIDI 1.0 短消息，供实时监视器 LED 与自动化单测零歧义断言。
/// 【设计模式】：不可变协议报文审计记录（Dispatched MIDI Short Message Record DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），完整捕获状态字节、1-Based 通道、音符、力度与来源转子。
public struct DispatchedMidiMessageRecord: Codable, Sendable, Equatable, Identifiable {
    /// 唯一自增序号
    public let sequenceID: UInt64
    /// Identifiable 协议唯一键
    public var id: UInt64 { sequenceID }
    /// 来源转子索引 `0...4`
    public let rotorIndex: Int
    /// 来源多边形边索引 `0...15`
    public let edgeIndex: Int
    /// 实际发送的 1-Based MIDI 通道（`1...16`）
    public let midiChannel1Based: Int
    /// 标准 MIDI 状态字节（`0x90 | ch0` 为 Note On，`0x80 | ch0` 为 Note Off）
    public let statusByte: UInt8
    /// 7-bit MIDI 音符号（`0...127`）
    public let noteNumber: UInt8
    /// 7-bit MIDI 力度值（`0...127`）
    public let velocity127: UInt8
    /// 是否为 Note-On 消息（`false` 表示配对的闸门 Note-Off 消息）
    public let isNoteOn: Bool
    /// 相对调度时间戳（秒）
    public let timestampSeconds: Double

    /// 紧凑十六进制报文摘要（如 `"CH2 ON  N64 V98 [91 40 62]"`）
    public var hexMonitorReadout: String {
        let kindTag = isNoteOn ? "ON " : "OFF"
        return String(
            format: "R%d->CH%d %@ N%02d V%03d [%02X %02X %02X]",
            rotorIndex + 1,
            midiChannel1Based,
            kindTag,
            noteNumber,
            velocity127,
            statusByte,
            noteNumber,
            velocity127
        )
    }
}

/// 【职责说明】：管理 `PolyBox Virtual Out` / `PolyBox Virtual In` 5 通道 `CoreMIDI` 虚拟端口、转子独立通道分发、`MutedRubber` 静音休止边零消息泄漏防火墙及外接键盘实时演奏/移调路由的核心引擎。
/// 【设计模式】：中介者与协议路由器模式（5-Channel CoreMIDI Patch Matrix & Firewall Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与硬件隔离原则，支持无硬件测试模式确定性验证 `Rotor 0..4` Note On/Off 配对、`MutedRubber` 零泄漏及外接 MIDI 实时激发。
@MainActor
public final class FiveChannelCoreMIDIMatrixEngine {
    /// C++17 底层定义的静音橡皮休止边枚举值（`EdgeAcousticMode::SilentAbsorber == 1`）
    public static let mutedRubberEdgeModeRaw: UInt8 = 1

    /// 当前生效的 5 通道跳线矩阵配置
    public private(set) var matrixConfig: FiveChannelMIDIMatrixConfig
    /// 最近派发的 MIDI 报文环形审计日志（上限 128 条）
    public private(set) var recentDispatchedMessages: [DispatchedMidiMessageRecord] = []
    /// 被 `MutedRubber` 休止边防火墙成功拦截的静音碰撞计数（证明零消息外泄）
    public private(set) var blockedMutedRubberStrikeCount: Int = 0
    /// 累计通过外接 MIDI 输入处理的有效 Note-On 计数
    public private(set) var inboundProcessedNoteCount: Int = 0
    /// 硬件 `CoreMIDI` 虚拟端点是否已成功挂载在线
    public private(set) var isVirtualPortOnline: Bool = false

    private let audioBridge: any PolyAudioBridgeProtocol
    private let onExternalRootTranspose: (@MainActor (Int) -> Void)?
    private var nextSequenceID: UInt64 = 1
    private var midiClient: MIDIClientRef = 0
    private var virtualSourceOut: MIDIEndpointRef = 0
    private var virtualDestinationIn: MIDIEndpointRef = 0

    /// 【业务意图】：初始化 5 通道 `CoreMIDI` 路由矩阵并按需创建系统级虚拟 MIDI 1.0 输入/输出端口。
    /// 【边界条件】：在 `-ui-testing` 或沙盒受限未挂载 `MIDIServer` 时优雅降级至纯内存报文总线，零崩溃、零阻塞。
    /// 【副作用说明】：当 `enableHardwarePorts == true` 时向 macOS/iOS 注册虚拟 MIDI 源与目标端点。
    public init(
        initialConfig: FiveChannelMIDIMatrixConfig = FiveChannelMIDIMatrixConfig(),
        audioBridge: any PolyAudioBridgeProtocol,
        enableHardwarePorts: Bool = true,
        onExternalRootTranspose: (@MainActor (Int) -> Void)? = nil
    ) {
        self.matrixConfig = initialConfig
        self.audioBridge = audioBridge
        self.onExternalRootTranspose = onExternalRootTranspose

        if enableHardwarePorts {
            setupCoreMIDIVirtualEndpoints()
        }
    }

    /// 【业务意图】：整体应用新的 5 通道 MIDI 矩阵配置（如从 `.pbx` 备份包恢复或 UI 修改）。
    /// 【边界条件】：自动保证 5 个转子通道均处于 `1...16` 合法区间。
    /// 【副作用说明】：更新 `matrixConfig`。
    public func applyMatrixConfig(_ config: FiveChannelMIDIMatrixConfig) {
        self.matrixConfig = FiveChannelMIDIMatrixConfig(
            rotorRoutes: config.rotorRoutes,
            inboundMode: config.inboundMode,
            inboundOmniOrChannel1Based: config.inboundOmniOrChannel1Based
        )
    }

    /// 【业务意图】：修改指定转子（`0...4`）的输出开关、MIDI 通道（`1...16`）、力度曲线或移调半音数。
    /// 【边界条件】：越界转子索引安全忽略。
    /// 【副作用说明】：原地更新对应 `RotorMIDIChannelRoute`。
    public func updateRotorRoute(
        rotorIndex: Int,
        isEnabled: Bool? = nil,
        channel1Based: Int? = nil,
        velocityCurve: MidiVelocityResponseCurve? = nil,
        transposeSemitones: Int? = nil,
        gateDurationMs: Double? = nil
    ) {
        guard rotorIndex >= 0 && rotorIndex < matrixConfig.rotorRoutes.count else { return }
        var route = matrixConfig.rotorRoutes[rotorIndex]
        if let en = isEnabled { route.isEnabled = en }
        if let ch = channel1Based { route.midiChannel1Based = min(max(ch, 1), 16) }
        if let curve = velocityCurve { route.velocityCurve = curve }
        if let semi = transposeSemitones { route.transposeSemitones = min(max(semi, -24), 24) }
        if let gate = gateDurationMs { route.gateDurationMs = min(max(gate, 40.0), 600.0) }
        matrixConfig.rotorRoutes[rotorIndex] = route
    }

    /// 【业务意图】：切换外接 MIDI 键盘输入的工作模式（直接激发模态合成池 / 移调全局根音 / 双路联动）。
    /// 【边界条件】：即时生效。
    /// 【副作用说明】：更新 `matrixConfig.inboundMode`。
    public func setInboundMode(_ mode: ExternalMidiInboundMode, listenChannel1Based: Int? = nil) {
        matrixConfig.inboundMode = mode
        if let ch = listenChannel1Based {
            matrixConfig.inboundOmniOrChannel1Based = min(max(ch, 0), 16)
        }
    }

    /// 【业务意图】：排空底层无锁打击环并结合当前帧腔壁声学状态，按 `Rotor 0..4` 路由表分发 Note On / Note Off 报文。
    /// 【边界条件】：若命中边处于 `MutedRubber`（`edgeModeRaw == 1`）或转子通道关闭，严格拦截并实现零 MIDI 消息泄漏。
    /// 【副作用说明】：向虚拟 MIDI 源发送报文并写入 `recentDispatchedMessages`。
    @discardableResult
    public func drainAndRoutePendingEngineStrikes(nowSeconds: Double) -> [DispatchedMidiMessageRecord] {
        let telemetry = audioBridge.pullLatestTelemetry()
        var emitted: [DispatchedMidiMessageRecord] = []

        while let evt = audioBridge.popStrikeEvent() {
            let edgeMode = Self.extractEdgeMode(
                from: telemetry,
                rotorIndex: Int(evt.rotorIndex),
                edgeIndex: Int(evt.edgeIndex)
            )
            let pair = routeSingleStrikeEvent(evt, resolvedEdgeModeRaw: edgeMode, nowSeconds: nowSeconds)
            emitted.append(contentsOf: pair)
        }
        return emitted
    }

    /// 【业务意图】：对单条底层刚体撞壁事件执行 `MutedRubber` 休止边防火墙审查、转子通道重映射、力度曲线整形及 Note-On / 定时 Note-Off 成对生成。
    /// 【边界条件】：`resolvedEdgeModeRaw == 1`（`MutedRubber`）时立即递增 `blockedMutedRubberStrikeCount` 并返回空数组，绝不产生任何 MIDI 字节。
    /// 【副作用说明】：发送虚拟 MIDI 1.0 UMP 报文并记录至有界环形缓冲。
    @discardableResult
    public func routeSingleStrikeEvent(
        _ event: PolyOutgoingStrikeEventC,
        resolvedEdgeModeRaw: UInt8 = 0,
        nowSeconds: Double = 0.0
    ) -> [DispatchedMidiMessageRecord] {
        // 防火墙第 1 层：MutedRubber 吸音休止边严格零 MIDI 消息外泄
        if resolvedEdgeModeRaw == Self.mutedRubberEdgeModeRaw {
            blockedMutedRubberStrikeCount += 1
            return []
        }

        let rIdx = Int(event.rotorIndex)
        guard rIdx >= 0 && rIdx < matrixConfig.rotorRoutes.count else {
            return []
        }
        let route = matrixConfig.rotorRoutes[rIdx]

        // 防火墙第 2 层：转子独立静音开关与无效零冲量过滤
        guard route.isEnabled, event.normalizedImpulse > 0.001, event.velocity127 > 0 else {
            return []
        }

        let ch1 = min(max(route.midiChannel1Based, 1), 16)
        let ch0 = UInt8(ch1 - 1)
        let transposedNote = min(max(Int(event.midiNote) + route.transposeSemitones, 0), 127)
        let noteByte = UInt8(transposedNote)
        let shapedVel = route.velocityCurve.transformToMidiVelocity127(
            normalizedImpulse: Double(event.normalizedImpulse)
        )

        let statusOn: UInt8 = 0x90 | ch0
        let statusOff: UInt8 = 0x80 | ch0

        let onRecord = DispatchedMidiMessageRecord(
            sequenceID: nextSequenceID,
            rotorIndex: rIdx,
            edgeIndex: Int(event.edgeIndex),
            midiChannel1Based: ch1,
            statusByte: statusOn,
            noteNumber: noteByte,
            velocity127: shapedVel,
            isNoteOn: true,
            timestampSeconds: nowSeconds
        )
        nextSequenceID += 1

        let offRecord = DispatchedMidiMessageRecord(
            sequenceID: nextSequenceID,
            rotorIndex: rIdx,
            edgeIndex: Int(event.edgeIndex),
            midiChannel1Based: ch1,
            statusByte: statusOff,
            noteNumber: noteByte,
            velocity127: 0,
            isNoteOn: false,
            timestampSeconds: nowSeconds + (route.gateDurationMs / 1000.0)
        )
        nextSequenceID += 1

        appendAuditRecord(onRecord)
        appendAuditRecord(offRecord)

        transmitHardwareMidiShortMessage(status: statusOn, data1: noteByte, data2: shapedVel)
        transmitHardwareMidiShortMessage(status: statusOff, data1: noteByte, data2: 0)

        return [onRecord, offRecord]
    }

    /// 【业务意图】：解析并处理外接 MIDI 键盘或 DAW 输入的原始 MIDI 1.0 字节流（支持多条连续 3 字节 Note-On `0x9n` 消息），实时激发制琴模态池或移调全局根音。
    /// 【边界条件】：`velocity == 0` 的 `0x9n` 按 MIDI 1.0 规范视为 Note-Off 忽略；非监听通道消息精准过滤。
    /// 【副作用说明】：向无锁音频桥投递 `TriggerExternalMidiNote` 或更新全局 `rootNoteMidi`。
    @discardableResult
    public func handleInboundMidiBytes(_ bytes: [UInt8]) -> Int {
        var idx = 0
        var handledNotes = 0

        while idx + 2 < bytes.count {
            let status = bytes[idx]
            guard (status & 0x80) != 0 else {
                idx += 1
                continue
            }
            let commandNibble = status & 0xF0
            let incomingCh1 = Int(status & 0x0F) + 1
            let note = bytes[idx + 1] & 0x7F
            let vel127 = bytes[idx + 2] & 0x7F

            let channelAllowed = (matrixConfig.inboundOmniOrChannel1Based == 0)
                || (matrixConfig.inboundOmniOrChannel1Based == incomingCh1)

            if commandNibble == 0x90 && vel127 > 0 && channelAllowed {
                let normVel = Float(min(max(Double(vel127) / 127.0, 0.08), 1.0))
                let clampedRoot = min(max(Int(note), 36), 84)

                switch matrixConfig.inboundMode {
                case .triggerModalPercussionPool:
                    do {
                        try audioBridge.pushExternalAuditionNote(midiNote: Int(note), velocity: normVel)
                    } catch {}

                case .transposeGlobalRootPitch:
                    onExternalRootTranspose?(clampedRoot)
                    do {
                        try audioBridge.pushParameter(.rootNoteMidi, value: Double(clampedRoot))
                    } catch {}

                case .dualTransposeAndStrike:
                    onExternalRootTranspose?(clampedRoot)
                    do {
                        try audioBridge.pushParameter(.rootNoteMidi, value: Double(clampedRoot))
                        try audioBridge.pushExternalAuditionNote(midiNote: Int(note), velocity: normVel)
                    } catch {}
                }

                inboundProcessedNoteCount += 1
                handledNotes += 1
            }
            idx += 3
        }
        return handledNotes
    }

    /// 【业务意图】：清空已记录的 MIDI 监视器报文日志与拦截计数。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：重置 `recentDispatchedMessages` 与统计计数器。
    public func clearMidiMonitorHistory() {
        recentDispatchedMessages.removeAll()
        blockedMutedRubberStrikeCount = 0
        inboundProcessedNoteCount = 0
    }

    // MARK: - Private CoreMIDI Endpoint & Telemetry Helpers

    private func appendAuditRecord(_ record: DispatchedMidiMessageRecord) {
        if recentDispatchedMessages.count >= 128 {
            recentDispatchedMessages.removeFirst(recentDispatchedMessages.count - 127)
        }
        recentDispatchedMessages.append(record)
    }

    private func setupCoreMIDIVirtualEndpoints() {
        var client: MIDIClientRef = 0
        let clientStatus = MIDIClientCreateWithBlock("com.polybox.horology.midiClient" as CFString, &client) { _ in }
        guard clientStatus == noErr else {
            isVirtualPortOnline = false
            return
        }
        self.midiClient = client

        var srcOut: MIDIEndpointRef = 0
        let srcStatus = MIDISourceCreateWithProtocol(
            client,
            "PolyBox 5-Rotor Virtual Out" as CFString,
            ._1_0,
            &srcOut
        )

        var dstIn: MIDIEndpointRef = 0
        let dstStatus = MIDIDestinationCreateWithProtocol(
            client,
            "PolyBox Modal & Root Virtual In" as CFString,
            ._1_0,
            &dstIn
        ) { [weak self] eventListPtr, _ in
            let extracted = Self.extractMidi1ShortBytes(from: eventListPtr)
            guard !extracted.isEmpty else { return }
            Task { @MainActor [weak self] in
                _ = self?.handleInboundMidiBytes(extracted)
            }
        }

        self.virtualSourceOut = srcStatus == noErr ? srcOut : 0
        self.virtualDestinationIn = dstStatus == noErr ? dstIn : 0
        self.isVirtualPortOnline = (srcStatus == noErr || dstStatus == noErr)
    }

    private func transmitHardwareMidiShortMessage(status: UInt8, data1: UInt8, data2: UInt8) {
        guard isVirtualPortOnline, virtualSourceOut != 0 else { return }
        // 组装 MIDI 1.0 Universal MIDI Packet (UMP Message Type 0x2: 32-bit MIDI 1.0 Channel Voice)
        let umpWord: UInt32 = (UInt32(0x20) << 24)
            | (UInt32(status) << 16)
            | (UInt32(data1 & 0x7F) << 8)
            | UInt32(data2 & 0x7F)

        var eventList = MIDIEventList()
        var packet = MIDIEventListInit(&eventList, ._1_0)
        var words: [UInt32] = [umpWord]
        packet = MIDIEventListAdd(&eventList, MemoryLayout<MIDIEventList>.size, packet, 0, 1, &words)
        _ = MIDIReceivedEventList(virtualSourceOut, &eventList)
    }

    private nonisolated static func extractMidi1ShortBytes(from eventListPtr: UnsafePointer<MIDIEventList>) -> [UInt8] {
        let list = eventListPtr.pointee
        guard list.numPackets > 0 else { return [] }
        var outBytes: [UInt8] = []
        var packet = list.packet
        let wordCount = Int(min(packet.wordCount, 16))
        withUnsafeBytes(of: &packet.words) { rawBuf in
            let uint32Ptr = rawBuf.bindMemory(to: UInt32.self)
            for i in 0..<wordCount {
                let word = uint32Ptr[i]
                let messageType = UInt8((word >> 28) & 0x0F)
                if messageType == 0x02 {
                    let st = UInt8((word >> 16) & 0xFF)
                    let d1 = UInt8((word >> 8) & 0x7F)
                    let d2 = UInt8(word & 0x7F)
                    outBytes.append(contentsOf: [st, d1, d2])
                }
            }
        }
        return outBytes
    }

    private static func extractEdgeMode(
        from frame: PolyArenaTelemetryFrameC,
        rotorIndex: Int,
        edgeIndex: Int
    ) -> UInt8 {
        let rotor: PolyRotorVisualC
        switch rotorIndex {
        case 0: rotor = frame.rotors.0
        case 1: rotor = frame.rotors.1
        case 2: rotor = frame.rotors.2
        case 3: rotor = frame.rotors.3
        case 4: rotor = frame.rotors.4
        default: return 0
        }
        var modesCopy = rotor.edgeModes
        let clampedEdge = min(max(edgeIndex, 0), 15)
        return withUnsafeBytes(of: &modesCopy) { raw in
            raw[clampedEdge]
        }
    }
}
