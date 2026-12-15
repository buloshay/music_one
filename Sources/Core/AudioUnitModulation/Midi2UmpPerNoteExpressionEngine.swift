import Foundation

/// 【职责说明】：标识 MIDI 2.0 通用数据包（UMP Type 4, 64-bit Channel Voice）核心操作码，覆盖 16-bit 力度音符开关、逐音色 Q7.25 弯音、逐音色控制器与管理指令。
/// 【设计模式】：协议报文状态码枚举（MIDI 2.0 UMP Type 4 Status Strategy）。
/// 【设计原则】：遵循单一职责原则（SRP），严格对照 MIDI Association M2-104-UM 规范的 4-bit 状态半字节编码。
public enum Midi2UmpChannelVoiceStatus: UInt8, Codable, CaseIterable, Sendable, Identifiable {
    /// 0x8：MIDI 2.0 音符释放（16-bit 释放力度 + 属性类型与 16-bit 属性值）
    case noteOff = 0x8
    /// 0x9：MIDI 2.0 音符触发（16-bit 敲击力度 + 属性类型如 Pitch 7.9）
    case noteOn = 0x9
    /// 0xA：逐音色触后压力（32-bit 精度）
    case polyPressure = 0xA
    /// 0xB：通道控制变更（32-bit 精度）
    case controlChange = 0xB
    /// 0x0：逐音色已注册控制器（Per-Note Registered Controller, 32-bit）
    case perNoteRegisteredController = 0x0
    /// 0x1：逐音色可分配控制器（Per-Note Assignable Controller, 32-bit）
    case perNoteAssignableController = 0x1
    /// 0x6：逐音色高分辨率 Q7.25 弯音（Per-Note Pitch Bend, 32-bit）
    case perNotePitchBend = 0x6
    /// 0xE：通道级 32-bit 弯音
    case channelPitchBend = 0xE
    /// 0xF：逐音色状态管理指令（Detach / Reset Per-Note Controllers）
    case perNoteManagement = 0xF

    /// 唯一稳定标识符
    public var id: UInt8 { rawValue }
}

/// 【职责说明】：标识 MIDI 2.0 逐音色已注册控制器标准编号（音色亮度、发声起音、泛音阻尼、混响发送、立体声声像、微音律音分微调等）。
/// 【设计模式】：已注册控制器索引枚举（MIDI 2.0 Per-Note Registered Controller Index）。
/// 【设计原则】：遵循开闭原则（OCP），直接映射 PolyBox 物理琴弦与编钟声学表达参数。
public enum Midi2PerNoteControllerIndex: UInt8, Codable, CaseIterable, Sendable, Identifiable {
    /// 0x01：调制深度（Vibrato / Escapement Tremolo Depth）
    case modulationDepth = 0x01
    /// 0x07：逐音色音量增益（Per-Note Gain）
    case volume = 0x07
    /// 0x0A：逐音色声像方位角（Per-Note Pan）
    case pan = 0x0A
    /// 0x46：声音变体 / 锤头硬度（Sound Variation / Mallet Hardness）
    case malletHardness = 0x46
    /// 0x47：共鸣谐振峰 / 阻尼品质因数（Timbre / Harmonic Intensity）
    case harmonicTimbre = 0x47
    /// 0x48：释音衰减时间（Release Time）
    case releaseTime = 0x48
    /// 0x49：起音瞬态时间（Attack Time）
    case attackTime = 0x49
    /// 0x4A：高频明亮度（Brightness）
    case brightness = 0x4A
    /// 0x5B：建筑混响发送深度（Reverb Send）
    case reverbSend = 0x5B

    /// 唯一稳定标识符
    public var id: UInt8 { rawValue }

    /// 纯英文控制器工程标签
    public var englishTitle: String {
        switch self {
        case .modulationDepth:
            return "Modulation Depth"
        case .volume:
            return "Per-Note Volume"
        case .pan:
            return "Per-Note Pan"
        case .malletHardness:
            return "Mallet Hardness"
        case .harmonicTimbre:
            return "Harmonic Timbre"
        case .releaseTime:
            return "Release Time"
        case .attackTime:
            return "Attack Time"
        case .brightness:
            return "Brightness"
        case .reverbSend:
            return "Reverb Send"
        }
    }
}

/// 【职责说明】：承载单条 64 位 MIDI 2.0 UMP Type 4 数据包（两个大端语义 32 位字 `word0` 与 `word1`）。
/// 【设计模式】：位域不可变协议帧值对象（64-Bit UMP Packet DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），零堆分配且严格保证位掩码边界。
public struct ExpressionMidi2UmpPacket64: Equatable, Codable, Sendable {
    /// 第一个 32 位字：[31:28]=MT(0x4) | [27:24]=Group | [23:20]=Status | [19:16]=Channel | [15:8]=Index1 | [7:0]=Index2
    public let word0: UInt32
    /// 第二个 32 位字：32-bit 高精度控制载荷或 [31:16]=Velocity16 | [15:0]=Attribute16
    public let word1: UInt32

    /// 构造 64 位 UMP 数据包
    public init(word0: UInt32, word1: UInt32) {
        self.word0 = word0
        self.word1 = word1
    }

    /// 报文类型半字节（MIDI 2.0 通道语音固定为 `0x4`）
    public var messageType: UInt8 { UInt8((word0 >> 28) & 0x0F) }
    /// UMP 端口组号（0..15）
    public var group: UInt8 { UInt8((word0 >> 24) & 0x0F) }
    /// 4-bit 状态操作码
    public var statusNibble: UInt8 { UInt8((word0 >> 20) & 0x0F) }
    /// 通道号（0..15）
    public var channel: UInt8 { UInt8((word0 >> 16) & 0x0F) }
    /// 字节 2（通常为 Note Number 0..127）
    public var byte2NoteOrIndex: UInt8 { UInt8((word0 >> 8) & 0xFF) }
    /// 字节 3（通常为 Attribute Type 或 Per-Note Controller Index）
    public var byte3AttributeOrController: UInt8 { UInt8(word0 & 0xFF) }
}

/// 【职责说明】：描述解码后的 MIDI 2.0 逐音色高精度事件，包含 16 位归一化力度、Q7.25 音分弯音偏移与 32 位控制器浮点值。
/// 【设计模式】：领域协议解码对象（Decoded MIDI 2.0 Event DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将底层位运算与上层音频复音分配解耦。
public struct DecodedMidi2Event: Equatable, Sendable {
    /// 报文组号（0..15）
    public let group: UInt8
    /// 通道号（0..15）
    public let channel: UInt8
    /// 解码出的状态类型
    public let status: Midi2UmpChannelVoiceStatus
    /// 目标音符编号（0..127）
    public let noteNumber: UInt8
    /// 控制器编号或属性类型
    public let controllerOrAttribute: UInt8
    /// 归一化 32 位或 16 位主浮点值（0..1，弯音类为 -1..+1）
    public let normalizedValue: Double
    /// 仅当为 Note-On Pitch 7.9 属性或 Per-Note Pitch Bend 时有效的精确半音偏移（semitones）
    public let exactSemitoneOffset: Double

    /// 构造解码后的 MIDI 2.0 事件
    public init(
        group: UInt8,
        channel: UInt8,
        status: Midi2UmpChannelVoiceStatus,
        noteNumber: UInt8,
        controllerOrAttribute: UInt8,
        normalizedValue: Double,
        exactSemitoneOffset: Double
    ) {
        self.group = group
        self.channel = channel
        self.status = status
        self.noteNumber = noteNumber
        self.controllerOrAttribute = controllerOrAttribute
        self.normalizedValue = normalizedValue
        self.exactSemitoneOffset = exactSemitoneOffset
    }
}

/// 【职责说明】：标识 16 复音多音色物理分配器的抢音淘汰策略（最老音符、最轻音量、最低音高、最高音高）。
/// 【设计模式】：复音抢占策略枚举（Polyphonic Voice Stealing Policy）。
/// 【设计原则】：遵循开闭原则（OCP），确保在满负荷复音演奏时保留最关键旋律或钟声余韵。
public enum PolyphonicVoiceStealingPolicy: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 淘汰最早触发的音符（FIFO）
    case oldestFirst = "Oldest Note"
    /// 淘汰当前振幅最弱或已进入释音尾声的音符
    case quietestOrReleasing = "Quietest / Tail"
    /// 淘汰音高最低的音符（保护高音旋律）
    case lowestPitch = "Lowest Pitch"
    /// 淘汰音高最高的音符（保护低音钟柱）
    case highestPitch = "Highest Pitch"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述 16 复音物理声道槽位的完整瞬时状态（激活标志、通道、音符、精确微音律频偏、16-bit 力度与逐音色表达参数）。
/// 【设计模式】：复音槽位状态值对象（Polyphonic Voice Slot DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），支持 MIDI 2.0 逐音色弯音与 MPE 双区通道独立表达。
public struct PolyphonicVoiceSlotState: Equatable, Codable, Sendable, Identifiable {
    /// 复音槽位编号（0..15）
    public let voiceIndex: Int
    /// 当前是否处于发声激活或释音余韵中
    public var isActive: Bool
    /// 是否正处于释音尾声阶段（优先被抢占）
    public var isReleasing: Bool
    /// 触发时间戳序号（单调递增，用于 Oldest 判定）
    public var ageSequence: UInt64
    /// 所属 MIDI 通道（0..15）
    public var channel: UInt8
    /// 基础 MIDI 音符编号（0..127）
    public var noteNumber: UInt8
    /// 16-bit 归一化敲击力度（0..1）
    public var velocityNormalized: Double
    /// 实时估算包络响度（0..1，用于 Quietest 抢音判定）
    public var estimatedAmplitude: Double
    /// 逐音色微音律半音偏移（由 Q7.25 Pitch Bend 或 Pitch 7.9 注入）
    public var perNoteSemitoneOffset: Double
    /// 逐音色触后压力（0..1）
    public var perNotePressure: Double
    /// 逐音色音色亮度（0..1）
    public var perNoteTimbre: Double

    /// 唯一稳定标识符
    public var id: Int { voiceIndex }

    /// 计算结合基础音符与逐音色 Q7.25 偏置后的实时物理基频（Hz，基准 A4 = 440 Hz）
    public var effectiveFrequencyHz: Double {
        let totalMidi = Double(noteNumber) + perNoteSemitoneOffset
        return 440.0 * Foundation.pow(2.0, (totalMidi - 69.0) / 12.0)
    }

    /// 构造空闲或激活状态的复音槽位
    public init(
        voiceIndex: Int,
        isActive: Bool = false,
        isReleasing: Bool = false,
        ageSequence: UInt64 = 0,
        channel: UInt8 = 0,
        noteNumber: UInt8 = 60,
        velocityNormalized: Double = 0.0,
        estimatedAmplitude: Double = 0.0,
        perNoteSemitoneOffset: Double = 0.0,
        perNotePressure: Double = 0.0,
        perNoteTimbre: Double = 0.5
    ) {
        self.voiceIndex = voiceIndex
        self.isActive = isActive
        self.isReleasing = isReleasing
        self.ageSequence = ageSequence
        self.channel = channel
        self.noteNumber = noteNumber
        self.velocityNormalized = velocityNormalized
        self.estimatedAmplitude = estimatedAmplitude
        self.perNoteSemitoneOffset = perNoteSemitoneOffset
        self.perNotePressure = perNotePressure
        self.perNoteTimbre = perNoteTimbre
    }
}

/// 【职责说明】：描述 MPE（MIDI Polyphonic Expression）下区与上区的通道分配拓扑及每音弯音范围配置。
/// 【设计模式】：MPE 区域协商配置对象（MPE Zone Configuration DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），严格防止下区与上区成员通道发生重叠冲突。
public struct ExpressionMpeZoneConfiguration: Equatable, Codable, Sendable {
    /// 下区成员通道数量（0 表示关闭；1..14 表示通道 1..N 为成员通道，通道 0 为主通道）
    public let lowerZoneMemberCount: Int
    /// 上区成员通道数量（0 表示关闭；通道 15 为主通道，向下分配成员通道）
    public let upperZoneMemberCount: Int
    /// MPE 成员通道弯音范围（默认 +/- 48 半音）
    public let memberPitchBendRangeSemitones: Double

    /// 构造无冲突 MPE 区域配置
    public init(
        lowerZoneMemberCount: Int = 7,
        upperZoneMemberCount: Int = 0,
        memberPitchBendRangeSemitones: Double = 48.0
    ) {
        let clampedLower = min(max(lowerZoneMemberCount, 0), 14)
        let maxUpper = max(0, 14 - clampedLower)
        self.lowerZoneMemberCount = clampedLower
        self.upperZoneMemberCount = min(max(upperZoneMemberCount, 0), maxUpper)
        self.memberPitchBendRangeSemitones = min(max(memberPitchBendRangeSemitones, 1.0), 96.0)
    }

    /// 判定给定 MIDI 通道（0..15）是否属于下区成员通道
    public func isLowerZoneMember(channel: UInt8) -> Bool {
        guard lowerZoneMemberCount > 0 else { return false }
        let ch = Int(channel)
        return ch >= 1 && ch <= lowerZoneMemberCount
    }

    /// 判定给定 MIDI 通道（0..15）是否属于上区成员通道
    public func isUpperZoneMember(channel: UInt8) -> Bool {
        guard upperZoneMemberCount > 0 else { return false }
        let ch = Int(channel)
        return ch <= 14 && ch >= (15 - upperZoneMemberCount)
    }
}

/// 【职责说明】：实现 MIDI 2.0 UMP 64-bit 编解码、Q7.25 固定点微音律弯音转换、Pitch 7.9 音符属性编解码与 16 复音可抢占声道分配引擎。
/// 【设计模式】：协议编解码与确定性复音状态机引擎（MIDI 2.0 UMP & Polyphonic Voice Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与零隐式异常处理准则，确保往返编解码精度误差 `< 0.0001 cents`。
public struct Midi2UmpPerNoteExpressionEngine: Sendable {
    /// Q7.25 固定点每半音刻度常数 $2^{25} = 33,554,432$
    public static let q725ScalePerSemitone: Double = 33_554_432.0

    /// Pitch 7.9 固定点每半音刻度常数 $2^9 = 512$
    public static let pitch79ScalePerSemitone: Double = 512.0

    /// 构造 MIDI 2.0 UMP 表达引擎实例
    public init() {}

    /// 将任意连续半音偏移（范围 `[-64.0, +63.99999997]`）无损编码为 MIDI 2.0 无符号 32 位 Q7.25 弯音字（`0x8000_0000` 为零偏中心）
    public static func encodeSemitonesToQ725(_ semitoneOffset: Double) -> UInt32 {
        let clamped = min(max(semitoneOffset, -64.0), 63.99999997)
        let scaled = clamped * q725ScalePerSemitone
        let centered = scaled + 2_147_483_648.0
        let bounded = min(max(Foundation.floor(centered + 0.5), 0.0), Double(UInt32.max))
        return UInt32(bounded)
    }

    /// 将 MIDI 2.0 无符号 32 位 Q7.25 弯音字精确解码为连续半音偏移（分辨率 `2^-25` 半音）
    public static func decodeQ725ToSemitones(_ rawWord: UInt32) -> Double {
        let centered = Double(rawWord) - 2_147_483_648.0
        return centered / q725ScalePerSemitone
    }

    /// 将目标连续 MIDI 音高（范围 `0.0 ..< 128.0`）编码为 MIDI 2.0 Note-On 16 位 `Pitch 7.9` 属性字
    public static func encodeMidiPitchToPitch79(_ continuousMidiNote: Double) -> UInt16 {
        let clamped = min(max(continuousMidiNote, 0.0), 127.998046875)
        let scaled = Foundation.floor(clamped * pitch79ScalePerSemitone + 0.5)
        return UInt16(min(max(scaled, 0.0), Double(UInt16.max)))
    }

    /// 将 16 位 `Pitch 7.9` 属性字解码为精确连续 MIDI 音高
    public static func decodePitch79ToMidiPitch(_ rawAttribute: UInt16) -> Double {
        Double(rawAttribute) / pitch79ScalePerSemitone
    }

    /// 编码 MIDI 2.0 64-bit UMP Note-On 数据包（可选携带 `Pitch 7.9` 微音律直接发声属性）
    public static func encodeNoteOnPacket(
        group: UInt8 = 0,
        channel: UInt8,
        noteNumber: UInt8,
        velocityNormalized: Double,
        exactMicrotonalMidiPitch: Double? = nil
    ) -> ExpressionMidi2UmpPacket64 {
        let g = UInt32(group & 0x0F)
        let ch = UInt32(channel & 0x0F)
        let note = UInt32(noteNumber & 0x7F)
        let hasPitch79 = (exactMicrotonalMidiPitch != nil)
        let attrType: UInt32 = hasPitch79 ? 0x03 : 0x00

        let vel16 = UInt32(min(max(Foundation.floor(velocityNormalized * 65535.0 + 0.5), 0.0), 65535.0))
        let attrData: UInt32 = hasPitch79
            ? UInt32(encodeMidiPitchToPitch79(exactMicrotonalMidiPitch ?? Double(noteNumber)))
            : 0

        let word0: UInt32 = (0x4 << 28) | (g << 24) | (UInt32(Midi2UmpChannelVoiceStatus.noteOn.rawValue) << 20) | (ch << 16) | (note << 8) | attrType
        let word1: UInt32 = (vel16 << 16) | attrData
        return ExpressionMidi2UmpPacket64(word0: word0, word1: word1)
    }

    /// 编码 MIDI 2.0 64-bit UMP 逐音色 Q7.25 弯音数据包（Per-Note Pitch Bend）
    public static func encodePerNotePitchBendPacket(
        group: UInt8 = 0,
        channel: UInt8,
        noteNumber: UInt8,
        semitoneOffset: Double
    ) -> ExpressionMidi2UmpPacket64 {
        let g = UInt32(group & 0x0F)
        let ch = UInt32(channel & 0x0F)
        let note = UInt32(noteNumber & 0x7F)
        let word0: UInt32 = (0x4 << 28) | (g << 24) | (UInt32(Midi2UmpChannelVoiceStatus.perNotePitchBend.rawValue) << 20) | (ch << 16) | (note << 8)
        let word1: UInt32 = encodeSemitonesToQ725(semitoneOffset)
        return ExpressionMidi2UmpPacket64(word0: word0, word1: word1)
    }

    /// 编码 MIDI 2.0 64-bit UMP 逐音色已注册控制器数据包（32-bit 精度）
    public static func encodePerNoteControllerPacket(
        group: UInt8 = 0,
        channel: UInt8,
        noteNumber: UInt8,
        controller: Midi2PerNoteControllerIndex,
        normalizedValue: Double
    ) -> ExpressionMidi2UmpPacket64 {
        let g = UInt32(group & 0x0F)
        let ch = UInt32(channel & 0x0F)
        let note = UInt32(noteNumber & 0x7F)
        let idx = UInt32(controller.rawValue)
        let clamped = min(max(normalizedValue, 0.0), 1.0)
        let payload = UInt32(min(max(Foundation.floor(clamped * Double(UInt32.max) + 0.5), 0.0), Double(UInt32.max)))
        let word0: UInt32 = (0x4 << 28) | (g << 24) | (UInt32(Midi2UmpChannelVoiceStatus.perNoteRegisteredController.rawValue) << 20) | (ch << 16) | (note << 8) | idx
        return ExpressionMidi2UmpPacket64(word0: word0, word1: payload)
    }

    /// 解码任意 64-bit MIDI 2.0 UMP Type 4 数据包（非 Type 4 或未知操作码返回 nil）
    public static func decodePacket(_ packet: ExpressionMidi2UmpPacket64) -> DecodedMidi2Event? {
        guard packet.messageType == 0x4,
              let status = Midi2UmpChannelVoiceStatus(rawValue: packet.statusNibble) else {
            return nil
        }

        let note = packet.byte2NoteOrIndex & 0x7F
        let attrOrCtrl = packet.byte3AttributeOrController

        switch status {
        case .noteOn, .noteOff:
            let vel16 = Double((packet.word1 >> 16) & 0xFFFF) / 65535.0
            let attr16 = UInt16(packet.word1 & 0xFFFF)
            let semitoneDelta: Double
            if status == .noteOn && attrOrCtrl == 0x03 {
                semitoneDelta = decodePitch79ToMidiPitch(attr16) - Double(note)
            } else {
                semitoneDelta = 0.0
            }
            return DecodedMidi2Event(
                group: packet.group,
                channel: packet.channel,
                status: status,
                noteNumber: note,
                controllerOrAttribute: attrOrCtrl,
                normalizedValue: vel16,
                exactSemitoneOffset: semitoneDelta
            )

        case .perNotePitchBend:
            let semis = decodeQ725ToSemitones(packet.word1)
            return DecodedMidi2Event(
                group: packet.group,
                channel: packet.channel,
                status: status,
                noteNumber: note,
                controllerOrAttribute: 0,
                normalizedValue: min(max(semis / 64.0, -1.0), 1.0),
                exactSemitoneOffset: semis
            )

        case .channelPitchBend:
            let norm = (Double(packet.word1) - 2_147_483_648.0) / 2_147_483_648.0
            return DecodedMidi2Event(
                group: packet.group,
                channel: packet.channel,
                status: status,
                noteNumber: 0,
                controllerOrAttribute: 0,
                normalizedValue: min(max(norm, -1.0), 1.0),
                exactSemitoneOffset: norm * 2.0
            )

        case .polyPressure, .controlChange, .perNoteRegisteredController, .perNoteAssignableController:
            let norm = Double(packet.word1) / Double(UInt32.max)
            return DecodedMidi2Event(
                group: packet.group,
                channel: packet.channel,
                status: status,
                noteNumber: note,
                controllerOrAttribute: attrOrCtrl,
                normalizedValue: min(max(norm, 0.0), 1.0),
                exactSemitoneOffset: 0.0
            )

        case .perNoteManagement:
            return DecodedMidi2Event(
                group: packet.group,
                channel: packet.channel,
                status: status,
                noteNumber: note,
                controllerOrAttribute: attrOrCtrl,
                normalizedValue: 0.0,
                exactSemitoneOffset: 0.0
            )
        }
    }

    /// 针对 16 槽位复音池执行确定性音符分配（优先空闲槽位 -> 优先已释放余韵槽位 -> 按指定淘汰策略抢占）
    public static func allocateVoiceIndex(
        in voices: [PolyphonicVoiceSlotState],
        policy: PolyphonicVoiceStealingPolicy
    ) -> Int {
        guard !voices.isEmpty else { return 0 }

        if let freeSlot = voices.first(where: { !$0.isActive }) {
            return freeSlot.voiceIndex
        }

        let candidates = voices.filter(\.isReleasing)
        let pool = candidates.isEmpty ? voices : candidates

        switch policy {
        case .oldestFirst:
            return pool.min(by: { $0.ageSequence < $1.ageSequence })?.voiceIndex ?? 0
        case .quietestOrReleasing:
            return pool.min(by: { $0.estimatedAmplitude < $1.estimatedAmplitude })?.voiceIndex ?? 0
        case .lowestPitch:
            return pool.min(by: { $0.noteNumber < $1.noteNumber })?.voiceIndex ?? 0
        case .highestPitch:
            return pool.max(by: { $0.noteNumber < $1.noteNumber })?.voiceIndex ?? 0
        }
    }
}
