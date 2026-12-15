import Foundation

/// MIDI 2.0 通用数据包（UMP）64 位通道语音消息结构体（Message Type 0x4）。
/// 【职责说明】封装符合 MIDI 2.0 规范的两个 32 位无符号字（`word0` 与 `word1`），用于高分辨率音符触发、单音弯音与单音控制器编码。
/// 【设计模式】不可变值对象（Value Object），可直接序列化为网络或 CoreMIDI `UMP` 字节流。
/// 【设计原则】单一职责原则（SRP），严格按比特位定义 UMP 帧布局。
public struct Midi2UmpPacket64: Sendable, Equatable, Hashable {
    /// UMP 高 32 位字（包含 Message Type `0x4`、Group、Status、Channel 及 Index 字节）。
    public let word0: UInt32
    /// UMP 低 32 位字（包含 16 位或 32 位高精度参数载荷）。
    public let word1: UInt32

    /// 初始化 64 位 MIDI 2.0 UMP 数据包。
    public init(word0: UInt32, word1: UInt32) {
        self.word0 = word0
        self.word1 = word1
    }

    /// 提取 4-bit UMP 消息类型字段（MIDI 2.0 通道语音固定为 `0x4`）。
    public var messageType: UInt8 {
        UInt8((word0 >> 28) & 0x0F)
    }

    /// 提取 4-bit UMP Group 编号（0...15）。
    public var group: UInt8 {
        UInt8((word0 >> 24) & 0x0F)
    }

    /// 提取 4-bit 状态高半字节（如 `0x9` Note On、`0x6` Per-Note Pitch Bend、`0x2` Per-Note Registered Controller）。
    public var statusNibble: UInt8 {
        UInt8((word0 >> 20) & 0x0F)
    }

    /// 提取 4-bit MIDI 通道编号（0...15）。
    public var channel: UInt8 {
        UInt8((word0 >> 16) & 0x0F)
    }
}

/// MPE（MIDI Polyphonic Expression）声部区域配置结构体。
/// 【职责说明】定义 Lower Zone（主通道 0，成员通道 1...N）或 Upper Zone（主通道 15，成员通道 14...15-N）及弯音范围（半音）。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），封装 MPE 1.0 规范的通道拓扑约束。
public struct MpeZoneConfiguration: Sendable, Equatable, Hashable {
    /// 是否为下区（Lower Zone，主通道为 Channel 1 / 索引 0）；`false` 表示上区（Upper Zone，主通道为 Channel 16 / 索引 15）。
    public let isLowerZone: Bool
    /// 分配给复音表达的成员通道数（1...14）。
    public let memberChannelCount: Int
    /// 成员通道单音弯音范围（半音，MPE 默认 ±48 半音）。
    public let memberPitchBendRangeSemitones: Double
    /// 主通道全局弯音范围（半音，MPE 默认 ±2 半音）。
    public let masterPitchBendRangeSemitones: Double

    /// 初始化 MPE 声部区域配置。
    public init(
        isLowerZone: Bool,
        memberChannelCount: Int,
        memberPitchBendRangeSemitones: Double = 48.0,
        masterPitchBendRangeSemitones: Double = 2.0
    ) {
        self.isLowerZone = isLowerZone
        self.memberChannelCount = max(1, min(14, memberChannelCount))
        self.memberPitchBendRangeSemitones = max(1.0, min(96.0, memberPitchBendRangeSemitones))
        self.masterPitchBendRangeSemitones = max(0.0, min(24.0, masterPitchBendRangeSemitones))
    }

    /// 返回该区域的主控通道索引（0 或 15）。
    public var masterChannelIndex: UInt8 {
        isLowerZone ? 0 : 15
    }

    /// 返回该区域所有成员通道索引数组。
    public var memberChannelIndices: [UInt8] {
        if isLowerZone {
            return (1...memberChannelCount).map { UInt8($0) }
        } else {
            return (0..<memberChannelCount).map { UInt8(14 - $0) }
        }
    }
}

/// MPE 通道分配快照结构体，用于无副作用地追踪复音音符与成员通道绑定。
/// 【职责说明】记录各成员通道当前承载的音符编号、触发序号及分配结果，支持确定性轮转与最老声部窃取。
/// 【设计模式】不可变状态快照（Immutable State Snapshot）。
/// 【设计原则】纯函数状态演进原则，适合单元测试与 Swift 6 并发隔离。
public struct MpeAllocatorState: Sendable, Equatable {
    /// 区域配置。
    public let configuration: MpeZoneConfiguration
    /// 成员通道当前占用表（键为通道索引 0...15，值为 `(noteNumber, ageSequence)`；`nil` 表示空闲）。
    public let activeVoicesByChannel: [UInt8: (noteNumber: UInt8, ageSequence: UInt64)]
    /// 单调递增的分配年龄计数器。
    public let nextAgeSequence: UInt64

    /// 初始化空闲 MPE 通道分配器状态。
    public init(configuration: MpeZoneConfiguration) {
        self.configuration = configuration
        self.activeVoicesByChannel = [:]
        self.nextAgeSequence = 1
    }

    /// 内部全参数构造器。
    public init(
        configuration: MpeZoneConfiguration,
        activeVoicesByChannel: [UInt8: (noteNumber: UInt8, ageSequence: UInt64)],
        nextAgeSequence: UInt64
    ) {
        self.configuration = configuration
        self.activeVoicesByChannel = activeVoicesByChannel
        self.nextAgeSequence = nextAgeSequence
    }

    /// 自定义等价比较实现（因元组不自动合成 Equatable）。
    public static func == (lhs: MpeAllocatorState, rhs: MpeAllocatorState) -> Bool {
        guard lhs.configuration == rhs.configuration,
              lhs.nextAgeSequence == rhs.nextAgeSequence,
              lhs.activeVoicesByChannel.count == rhs.activeVoicesByChannel.count else {
            return false
        }
        for (k, v) in lhs.activeVoicesByChannel {
            guard let rv = rhs.activeVoicesByChannel[k],
                  rv.noteNumber == v.noteNumber,
                  rv.ageSequence == v.ageSequence else {
                return false
            }
        }
        return true
    }
}

/// MIDI Tuning Standard（MTS）21 位微调音高数据字结构体。
/// 【职责说明】将任意微调频率编码为 MTS 标准 3 字节（7 位半音 + 14 位小数半音，分辨率 0.0061 音分），或从 3 字节解码回精确频率。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），保证无损双向微调换算。
public struct MtsTuningDataWord: Sendable, Equatable, Hashable {
    /// 基准 MIDI 半音号（0...127）。
    public let semitoneByte: UInt8
    /// 14 位小数半音高 7 位字节（0...127）。
    public let fractionMsbByte: UInt8
    /// 14 位小数半音低 7 位字节（0...127）。
    public let fractionLsbByte: UInt8

    /// 初始化 MTS 21 位微调数据字。
    public init(semitoneByte: UInt8, fractionMsbByte: UInt8, fractionLsbByte: UInt8) {
        self.semitoneByte = semitoneByte & 0x7F
        self.fractionMsbByte = fractionMsbByte & 0x7F
        self.fractionLsbByte = fractionLsbByte & 0x7F
    }

    /// 返回相对基准半音的小数音分偏移（0.0..<100.0 cents）。
    public var fractionalCents: Double {
        let fraction14Bit = (Int(fractionMsbByte) << 7) | Int(fractionLsbByte)
        return (Double(fraction14Bit) / 16384.0) * 100.0
    }
}

/// MIDI 2.0 UMP 编码器、MPE 复音通道分配器与 MTS 微调 SysEx 引擎。
/// 【职责说明】实现 MIDI 2.0 64-bit UMP 音符触发、32-bit 单音弯音与单音控制器编解码、MPE 轮转/窃取声部分配算法、以及 MTS 21-bit 实时单音微调与 128 音全表 SysEx 校验和构建。
/// 【设计模式】无状态纯函数协议引擎（Stateless Protocol Engine）。
/// 【设计原则】位级确定性与并发安全原则（Bit-Exact & Sendable），无外部 I/O 依赖。
public enum Midi2UmpPerNoteControllersAndMpeMicrotuningEngine: Sendable {
    /// 编码 MIDI 2.0 64-bit UMP Note On 数据包（含 16 位高精度力度与可选 7.9 固定点音高属性）。
    /// - Parameters:
    ///   - group: UMP 组号（0...15）。
    ///   - channel: MIDI 通道（0...15）。
    ///   - noteNumber: MIDI 音符编号（0...127）。
    ///   - normalizedVelocity: 归一化力度（0.0...1.0，自动量化至 16-bit `1...65535`）。
    ///   - pitchAttributeSemitones: 可选单音直接音高属性（0.0...127.998 半音，`nil` 表示无属性 Type 0）。
    /// - Returns: 构造完成的 `Midi2UmpPacket64`。
    public static func encodeMidi2NoteOn(
        group: UInt8,
        channel: UInt8,
        noteNumber: UInt8,
        normalizedVelocity: Double,
        pitchAttributeSemitones: Double? = nil
    ) -> Midi2UmpPacket64 {
        let g = UInt32(group & 0x0F)
        let ch = UInt32(channel & 0x0F)
        let note = UInt32(noteNumber & 0x7F)
        let clampedVel = max(0.0, min(1.0, normalizedVelocity))
        // MIDI 2.0 规范规定 Note On 16-bit 力度 0x0000 须提升为 0x0001
        let vel16 = max(UInt32(1), UInt32((clampedVel * 65535.0).rounded()))

        let attrType: UInt32
        let attrData: UInt32
        if let pitch = pitchAttributeSemitones {
            attrType = 0x03 // Pitch 7.9 attribute
            let clampedPitch = max(0.0, min(127.998046875, pitch))
            attrData = UInt32((clampedPitch * 512.0).rounded()) & 0xFFFF
        } else {
            attrType = 0x00
            attrData = 0x0000
        }

        let word0 = (0x4 << 28) | (g << 24) | (0x9 << 20) | (ch << 16) | (note << 8) | attrType
        let word1 = (vel16 << 16) | attrData
        return Midi2UmpPacket64(word0: word0, word1: word1)
    }

    /// 编码 MIDI 2.0 64-bit UMP 单音 32 位高分辨率弯音消息（Per-Note Pitch Bend，状态 `0x6`）。
    /// - Parameters:
    ///   - group: UMP 组号（0...15）。
    ///   - channel: MIDI 通道（0...15）。
    ///   - noteNumber: 目标音符编号（0...127）。
    ///   - normalizedBend: 归一化弯音值（-1.0...1.0，0.0 映射至中心值 `0x80000000`）。
    /// - Returns: 64-bit UMP 单音弯音数据包。
    public static func encodePerNotePitchBend(
        group: UInt8,
        channel: UInt8,
        noteNumber: UInt8,
        normalizedBend: Double
    ) -> Midi2UmpPacket64 {
        let g = UInt32(group & 0x0F)
        let ch = UInt32(channel & 0x0F)
        let note = UInt32(noteNumber & 0x7F)
        let clamped = max(-1.0, min(1.0, normalizedBend))
        let center: Double = 2_147_483_648.0
        let scaled = clamped >= 0.0
            ? center + clamped * (center - 1.0)
            : center + clamped * center
        let data32 = UInt32(max(0.0, min(4_294_967_295.0, scaled.rounded())))
        let word0 = (0x4 << 28) | (g << 24) | (0x6 << 20) | (ch << 16) | (note << 8)
        return Midi2UmpPacket64(word0: word0, word1: data32)
    }

    /// 解码 MIDI 2.0 32 位单音弯音数据字回归一化弯音值（-1.0...1.0）。
    /// - Parameter packet: 64-bit UMP 数据包。
    /// - Returns: 归一化弯音值（-1.0...1.0）。
    public static func decodePerNotePitchBend(_ packet: Midi2UmpPacket64) -> Double {
        let center: Double = 2_147_483_648.0
        let raw = Double(packet.word1)
        if raw >= center {
            return (raw - center) / (center - 1.0)
        } else {
            return (raw - center) / center
        }
    }

    /// 在 MPE 区域状态中为新按下的音符分配最佳成员通道（优先空闲通道，满载时窃取最老通道）。
    /// - Parameters:
    ///   - state: 当前 MPE 通道分配快照。
    ///   - noteNumber: 新触发的 MIDI 音符编号（0...127）。
    /// - Returns: 元组（分配到的成员通道 `assignedChannel`、是否触发了声部窃取 `stoleVoice`、更新后的 `nextState`）。
    public static func allocateMpeChannel(
        in state: MpeAllocatorState,
        for noteNumber: UInt8
    ) -> (assignedChannel: UInt8, stoleVoice: Bool, nextState: MpeAllocatorState) {
        let members = state.configuration.memberChannelIndices
        var voices = state.activeVoicesByChannel

        // 优先查找完全空闲的成员通道
        if let freeCh = members.first(where: { voices[$0] == nil }) {
            voices[freeCh] = (noteNumber, state.nextAgeSequence)
            let updated = MpeAllocatorState(
                configuration: state.configuration,
                activeVoicesByChannel: voices,
                nextAgeSequence: state.nextAgeSequence + 1
            )
            return (freeCh, false, updated)
        }

        // 所有成员通道均被占用：窃取 ageSequence 最小的最老声部
        let oldestChannel = members.min { lhs, rhs in
            let ageL = voices[lhs]?.ageSequence ?? UInt64.max
            let ageR = voices[rhs]?.ageSequence ?? UInt64.max
            return ageL < ageR
        } ?? members[0]

        voices[oldestChannel] = (noteNumber, state.nextAgeSequence)
        let updated = MpeAllocatorState(
            configuration: state.configuration,
            activeVoicesByChannel: voices,
            nextAgeSequence: state.nextAgeSequence + 1
        )
        return (oldestChannel, true, updated)
    }

    /// 释放 MPE 区域中指定成员通道的音符占用。
    /// - Parameters:
    ///   - state: 当前 MPE 分配状态。
    ///   - channel: 要释放的成员通道索引。
    /// - Returns: 释放后的新状态快照。
    public static func releaseMpeChannel(
        in state: MpeAllocatorState,
        channel: UInt8
    ) -> MpeAllocatorState {
        var voices = state.activeVoicesByChannel
        voices.removeValue(forKey: channel)
        return MpeAllocatorState(
            configuration: state.configuration,
            activeVoicesByChannel: voices,
            nextAgeSequence: state.nextAgeSequence
        )
    }

    /// 将任意微调频率（Hz）编码为 MTS 21 位标准微调数据字（A4 = 440 Hz 对应 MIDI 69.0000）。
    /// - Parameters:
    ///   - frequencyHz: 目标音频频率（Hz）。
    ///   - concertA4Hz: 基准 A4 频率（默认 440.0 Hz）。
    /// - Returns: `MtsTuningDataWord` 3 字节微调编码。
    public static func encodeMtsFrequency(
        _ frequencyHz: Double,
        concertA4Hz: Double = 440.0
    ) -> MtsTuningDataWord {
        let safeF = max(8.1758, frequencyHz)
        let exactMidi = 69.0 + 12.0 * log2(safeF / max(100.0, concertA4Hz))
        let clampedMidi = max(0.0, min(127.9999, exactMidi))
        let baseSemitone = Int(floor(clampedMidi))
        let frac = clampedMidi - Double(baseSemitone)
        let frac14 = min(16383, max(0, Int((frac * 16384.0).rounded())))
        let msb = UInt8((frac14 >> 7) & 0x7F)
        let lsb = UInt8(frac14 & 0x7F)
        return MtsTuningDataWord(
            semitoneByte: UInt8(baseSemitone & 0x7F),
            fractionMsbByte: msb,
            fractionLsbByte: lsb
        )
    }

    /// 将 MTS 21 位微调数据字解码还原为精确频率（Hz）。
    /// - Parameters:
    ///   - word: MTS 3 字节微调数据字。
    ///   - concertA4Hz: 基准 A4 频率（默认 440.0 Hz）。
    /// - Returns: 解码后的精确频率（Hz）。
    public static func decodeMtsFrequency(
        _ word: MtsTuningDataWord,
        concertA4Hz: Double = 440.0
    ) -> Double {
        let exactMidi = Double(word.semitoneByte) + word.fractionalCents / 100.0
        return max(100.0, concertA4Hz) * pow(2.0, (exactMidi - 69.0) / 12.0)
    }

    /// 计算 MTS Bulk Tuning Dump（`F0 7E <devID> 08 01 ... F7`）的 7-bit XOR 校验和字节。
    /// - Parameter payloadBytes: 从 `0x7E` 起至最后一个音符微调字节止的 SysEx 主体字节数组。
    /// - Returns: 符合 MIDI 规范的 7-bit 校验和字节（`0x00...0x7F`）。
    public static func computeMtsSysExXorChecksum(payloadBytes: [UInt8]) -> UInt8 {
        var xorAcc: UInt8 = 0
        for byte in payloadBytes {
            xorAcc ^= byte
        }
        return xorAcc & 0x7F
    }
}
