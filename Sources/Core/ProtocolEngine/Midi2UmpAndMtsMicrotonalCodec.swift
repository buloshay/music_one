import Foundation

/// 【职责说明】：标识 MIDI 2.0 通用数据包（UMP 64-bit Message Type 0x4 Channel Voice）的核心通道报文操作码枚举。
/// 【设计模式】：协议报文类型判别枚举（Protocol Opcode Discriminator）。
/// 【设计原则】：遵循单一职责原则（SRP），严格对齐 MIDI Association M2-104-UM v1.1 规范的 4 位状态半字节定义。
public enum Midi2ChannelVoiceOpcode: UInt8, Codable, CaseIterable, Sendable, Identifiable {
    /// 注册单音控制器（Registered Per-Note Controller，含 `7.25` 绝对微音律音高 Pitch 7.25 索引 0x03）
    case registeredPerNoteController = 0x0
    /// 可分配单音控制器（Assignable Per-Note Controller）
    case assignablePerNoteController = 0x1
    /// 注册通道参数（RPN）
    case registeredController = 0x2
    /// 可分配通道参数（NRPN）
    case assignableController = 0x3
    /// 相对注册控制器
    case relativeRegisteredController = 0x4
    /// 相对可分配控制器
    case relativeAssignableController = 0x5
    /// 单音独立弯音（Per-Note Pitch Bend，32 位无损分辨率）
    case perNotePitchBend = 0x6
    /// 音符关闭（Note Off，含 16 位释放力度与属性载荷）
    case noteOff = 0x8
    /// 音符开启（Note On，含 16 位敲击力度与 `7.9` 直接音高属性载荷）
    case noteOn = 0x9
    /// 复音触后（Polyphonic Key Pressure，32 位压力值）
    case polyPressure = 0xA
    /// 通道控制变更（Control Change，32 位高精度参数值）
    case controlChange = 0xB
    /// 音色切换（Program Change，含 Bank Select MSB/LSB）
    case programChange = 0xC
    /// 通道触后（Channel Pressure，32 位压力值）
    case channelPressure = 0xD
    /// 通道全局弯音（Channel Pitch Bend，32 位无损弯音）
    case channelPitchBend = 0xE
    /// 单音管理报文（Per-Note Management，重置或解绑单音控制器）
    case perNoteManagement = 0xF

    /// Identifiable 唯一操作码数值键
    public var id: UInt8 { rawValue }

    /// 面向协议监视器的英文报文助记符
    public var englishMnemonic: String {
        switch self {
        case .registeredPerNoteController: return "RPNC (7.25 Pitch)"
        case .assignablePerNoteController: return "APNC"
        case .registeredController: return "RPN"
        case .assignableController: return "NRPN"
        case .relativeRegisteredController: return "REL-RPN"
        case .relativeAssignableController: return "REL-NRPN"
        case .perNotePitchBend: return "PN-BEND"
        case .noteOff: return "NOTE-OFF"
        case .noteOn: return "NOTE-ON"
        case .polyPressure: return "POLY-AT"
        case .controlChange: return "CC-32"
        case .programChange: return "PROG-CHG"
        case .channelPressure: return "CHAN-AT"
        case .channelPitchBend: return "CH-BEND"
        case .perNoteManagement: return "PN-MGMT"
        }
    }
}

/// 【职责说明】：表示单个 64 位 MIDI 2.0 Channel Voice UMP 数据包（两个大端序 32 位字 Word0 与 Word1）的不可变值对象。
/// 【设计模式】：位域不可变协议帧值对象（Immutable 64-Bit Protocol Frame Value Object）。
/// 【设计原则】：遵循值语义与并发安全（Sendable），支持大端字节序序列化、十六进制诊断格式化及无损双向解码。
public struct ProtocolMidi2UmpPacket64: Equatable, Hashable, Codable, Sendable, Identifiable {
    /// 唯一稳定标识符（由组、操作码、通道与时间戳派生）
    public let id: UUID
    /// UMP 第一个 32 位字（包含 MT=0x4、Group、Opcode、Channel、Index/Note 与 AttributeType）
    public let word0: UInt32
    /// UMP 第二个 32 位字（包含 16 位 Velocity + 16 位 AttributeData，或完整 32 位定点微音高/控制器载荷）
    public let word1: UInt32
    /// 采样帧偏移时间戳（相对于当前音频缓冲起始帧）
    public let sampleFrameOffset: UInt32

    /// 构造 64 位 MIDI 2.0 UMP 报文帧
    public init(
        id: UUID = UUID(),
        word0: UInt32,
        word1: UInt32,
        sampleFrameOffset: UInt32 = 0
    ) {
        self.id = id
        self.word0 = word0
        self.word1 = word1
        self.sampleFrameOffset = sampleFrameOffset
    }

    /// 提取 4 位 UMP 消息类型（MIDI 2.0 Channel Voice 固定为 0x4）
    public var messageType: UInt8 {
        UInt8((word0 >> 28) & 0x0F)
    }

    /// 提取 4 位 UMP 组编号（0..15，可映射至独立机芯腔体）
    public var groupIndex: UInt8 {
        UInt8((word0 >> 24) & 0x0F)
    }

    /// 提取 4 位通道语音操作码
    public var opcode: Midi2ChannelVoiceOpcode? {
        Midi2ChannelVoiceOpcode(rawValue: UInt8((word0 >> 20) & 0x0F))
    }

    /// 提取 4 位 MIDI 通道索引（0..15）
    public var channelIndex: UInt8 {
        UInt8((word0 >> 16) & 0x0F)
    }

    /// 提取音符编号或单音控制器目标键号（0..127）
    public var noteNumber: UInt8 {
        UInt8((word0 >> 8) & 0x7F)
    }

    /// 提取属性类型或单音控制器索引字节（如 0x03 代表 Pitch 7.25）
    public var attributeOrIndexByte: UInt8 {
        UInt8(word0 & 0xFF)
    }

    /// 导出符合 CoreMIDI `MIDIEventList` 标准的大端字节数组（8 字节）
    public var bigEndianBytes: [UInt8] {
        [
            UInt8((word0 >> 24) & 0xFF),
            UInt8((word0 >> 16) & 0xFF),
            UInt8((word0 >> 8) & 0xFF),
            UInt8(word0 & 0xFF),
            UInt8((word1 >> 24) & 0xFF),
            UInt8((word1 >> 16) & 0xFF),
            UInt8((word1 >> 8) & 0xFF),
            UInt8(word1 & 0xFF)
        ]
    }

    /// 生成面向协议检查器的定宽十六进制帧摘要文本
    public var formattedHexFrame: String {
        String(format: "UMP64 [%08X %08X] @+%u", word0, word1, sampleFrameOffset)
    }
}

/// 【职责说明】：描述从 MIDI 2.0 `7.25` 或 `7.9` 微音律报文无损解码出的物理频率、MIDI 实数音高与力度信息。
/// 【设计模式】：解码快照数据传输对象（Decoded Microtonal Note Event DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP），使下游模态打击乐合成池直接消费精确 Hz 而无需感知底层定点位宽。
public struct DecodedMidi2MicrotonalNote: Equatable, Sendable {
    /// UMP 组编号（0..15）
    public let group: UInt8
    /// MIDI 通道（0..15）
    public let channel: UInt8
    /// 逻辑锚点键号（0..127，用于关联后续单音触后与 Note Off）
    public let anchorNoteNumber: UInt8
    /// 解码得到的连续实数 MIDI 音高（如 `69.0` 对应 `440.0 Hz`，精度达 $2^{-25}$ 半音）
    public let continuousMidiPitch: Double
    /// 对应的精确物理频率（Hz，以 `A4 = 440.0 Hz` 为标准锚点）
    public let exactFrequencyHz: Double
    /// 相对十二平均律整数锚点键号的微音分偏移（cents）
    public let microtonalDeviationCents: Double
    /// 归一化 16 位敲击或释放力度（`0.0 ... 1.0`）
    public let normalizedVelocity: Double
    /// 是否为音符开启事件（false 代表 Note Off）
    public let isNoteOn: Bool

    /// 构造已解码的 MIDI 2.0 微音律音符事件
    public init(
        group: UInt8,
        channel: UInt8,
        anchorNoteNumber: UInt8,
        continuousMidiPitch: Double,
        exactFrequencyHz: Double,
        microtonalDeviationCents: Double,
        normalizedVelocity: Double,
        isNoteOn: Bool
    ) {
        self.group = group
        self.channel = channel
        self.anchorNoteNumber = anchorNoteNumber
        self.continuousMidiPitch = continuousMidiPitch
        self.exactFrequencyHz = exactFrequencyHz
        self.microtonalDeviationCents = microtonalDeviationCents
        self.normalizedVelocity = normalizedVelocity
        self.isNoteOn = isNoteOn
    }
}

/// 【职责说明】：定义 MPE（MIDI Polyphonic Expression）多维复音表达区域（Lower Zone vs Upper Zone）的拓扑配置。
/// 【设计模式】：通道分区配置值对象（MPE Zone Configuration Value Object）。
/// 【设计原则】：遵循单一职责原则（SRP），严格满足 MPE v1.0 规范（Master Channel 1 或 16 + 连续成员通道池 + 独立弯音范围）。
public struct ProtocolMpeZoneConfiguration: Equatable, Codable, Sendable {
    /// 是否为低区（true: Master = Ch 0 [MIDI Ch 1]，成员向上增长；false: Master = Ch 15 [MIDI Ch 16]，成员向下递减）
    public let isLowerZone: Bool
    /// 分配给该区域的成员复音通道数量（1..15，0 表示禁用该区域）
    public let memberChannelCount: Int
    /// 成员通道单音弯音轮全量程（半音数，MPE 默认 `48.0` 半音，主通道默认 `2.0` 半音）
    public let memberPitchBendRangeSemitones: Double
    /// 主通道全局弯音轮量程（半音数）
    public let masterPitchBendRangeSemitones: Double

    /// 构造标准 MPE 区域配置
    public init(
        isLowerZone: Bool = true,
        memberChannelCount: Int = 7,
        memberPitchBendRangeSemitones: Double = 48.0,
        masterPitchBendRangeSemitones: Double = 2.0
    ) {
        self.isLowerZone = isLowerZone
        self.memberChannelCount = min(max(memberChannelCount, 0), 15)
        self.memberPitchBendRangeSemitones = min(max(memberPitchBendRangeSemitones, 1.0), 96.0)
        self.masterPitchBendRangeSemitones = min(max(masterPitchBendRangeSemitones, 1.0), 24.0)
    }

    /// 主控通道 0-based 索引（低区为 0，高区为 15）
    public var masterChannelIndex: UInt8 {
        isLowerZone ? 0 : 15
    }

    /// 当前区域拥有的全部有序成员通道 0-based 索引数组
    public var memberChannels: [UInt8] {
        guard memberChannelCount > 0 else { return [] }
        if isLowerZone {
            return (1...memberChannelCount).map { UInt8($0) }
        } else {
            return (0..<memberChannelCount).map { UInt8(14 - $0) }
        }
    }
}

/// 【职责说明】：承载分配至某个 MPE 成员通道的单次微音律触键三维表达帧（14 位弯音、CC74 明亮度 Timbre 与通道触后 Pressure）。
/// 【设计模式】：三维多维触控消息组值对象（MPE Member Voice Packet Bundle）。
/// 【设计原则】：遵循单一职责原则（SRP），将任意精确频率无损拆解为最近 MIDI 整数键加 14 位精确弯音预偏置，兼容一切传统 MIDI 1.0 MPE 硬件合成器。
public struct MpeAllocatedVoiceFrame: Equatable, Sendable, Identifiable {
    /// 声部唯一跟踪键
    public let id: UUID
    /// 分配到的 0-based MPE 成员通道（1..15）
    public let memberChannel: UInt8
    /// 最近整数基准 MIDI 音符（0..127）
    public let baseMidiNote: UInt8
    /// 精确实现目标微音律频率所需的 14 位弯音寄存器值（`0 .. 16383`，中心无偏置为 `8192`）
    public let pitchBend14Bit: UInt16
    /// 7 位敲击力度（1..127）
    public let velocity7Bit: UInt8
    /// CC74 Y 轴音色滑动初始值（0..127，对应琴槌硬度或击打坐标）
    public let slideCc74Value: UInt8
    /// Channel Pressure Z 轴持续按压力度（0..127）
    public let channelPressure7Bit: UInt8
    /// 弯音量化后相比目标物理频率的残余误差（音分 cents，在 ±48 半音量程下典型 `< 0.6` cents）
    public let residualQuantizationErrorCents: Double
    /// 组装完成的原始 MIDI 1.0 字节流（PitchBend -> CC74 -> ChPressure -> NoteOn，严格保证在发声前预置好弯音防滑音毛刺）
    public let serializedMidi1Bytes: [UInt8]

    /// 构造已分配的 MPE 成员声部消息组
    public init(
        id: UUID = UUID(),
        memberChannel: UInt8,
        baseMidiNote: UInt8,
        pitchBend14Bit: UInt16,
        velocity7Bit: UInt8,
        slideCc74Value: UInt8,
        channelPressure7Bit: UInt8,
        residualQuantizationErrorCents: Double,
        serializedMidi1Bytes: [UInt8]
    ) {
        self.id = id
        self.memberChannel = memberChannel
        self.baseMidiNote = baseMidiNote
        self.pitchBend14Bit = pitchBend14Bit
        self.velocity7Bit = velocity7Bit
        self.slideCc74Value = slideCc74Value
        self.channelPressure7Bit = channelPressure7Bit
        self.residualQuantizationErrorCents = residualQuantizationErrorCents
        self.serializedMidi1Bytes = serializedMidi1Bytes
    }
}

/// 【职责说明】：描述 MIDI 调音标准（MIDI Tuning Standard, MTS SysEx `F0 7E/7F <dev> 08`）中单个键位的三字节 21 位定点微音高字。
/// 【设计模式】：硬件微音律调音字值对象（MTS 3-Byte Frequency Word Value Object）。
/// 【设计原则】：遵循单一职责原则（SRP），严格遵循 MMA MTS 规范（首字节 `0..127` 半音整数，后两字节 14 位半音分数，分辨率 $100 / 2^{14} \approx 0.0061$ 音分）。
public struct MtsFrequencyWord: Equatable, Hashable, Codable, Sendable {
    /// 目标 MIDI 键位索引（0..127）
    public let keyNumber: UInt8
    /// MTS 第一字节：基准半音编号（`0x00..0x7E`，若为 `0x7F, 0x7F, 0x7F` 则代表保持不重调音 No-Change）
    public let semitoneByteXX: UInt8
    /// MTS 第二字节：高 7 位分数半音 MSB（`0x00..0x7F`）
    public let fractionMsbYY: UInt8
    /// MTS 第三字节：低 7 位分数半音 LSB（`0x00..0x7F`）
    public let fractionLsbZZ: UInt8

    /// 构造 MTS 三字节频率字
    public init(
        keyNumber: UInt8,
        semitoneByteXX: UInt8,
        fractionMsbYY: UInt8,
        fractionLsbZZ: UInt8
    ) {
        self.keyNumber = min(keyNumber, 127)
        self.semitoneByteXX = min(semitoneByteXX, 0x7F)
        self.fractionMsbYY = min(fractionMsbYY, 0x7F)
        self.fractionLsbZZ = min(fractionLsbZZ, 0x7F)
    }

    /// 是否为 MTS 规范定义的保留不修改标记（`7F 7F 7F`）
    public var isNoChangeSentinel: Bool {
        semitoneByteXX == 0x7F && fractionMsbYY == 0x7F && fractionLsbZZ == 0x7F
    }

    /// 将 MTS 三字节还原为连续 MIDI 实数音高（`A4 = 440 Hz` 对应 `69.0`）
    public var decodedContinuousMidiNote: Double {
        if isNoChangeSentinel {
            return Double(keyNumber)
        }
        let frac14 = (Int(fractionMsbYY) << 7) | Int(fractionLsbZZ)
        return Double(semitoneByteXX) + (Double(frac14) / 16384.0)
    }

    /// 将 MTS 三字节还原为精确物理频率（Hz，基准 `C-1` [MIDI 0] = `8.175798915643707 Hz`）
    public var decodedFrequencyHz: Double {
        440.0 * Foundation.pow(2.0, (decodedContinuousMidiNote - 69.0) / 12.0)
    }
}

/// 【职责说明】：承载完整 128 键 MIDI Tuning Standard 批量调音转储（Bulk Tuning Dump `08 01`）或实时单键重调音（Single-Note Retuning `08 02`）的解码快照。
/// 【设计模式】：系统专有报文解析快照（MTS SysEx Payload Snapshot）。
/// 【设计原则】：遵循开闭原则（OCP），包含 7 位异或校验和（XOR Checksum）验证结果以拦截串口传输位翻转错误。
public struct MtsBulkTuningDumpSnapshot: Equatable, Sendable {
    /// 目标设备号（0x00..0x7F，0x7F 代表广播至所有设备）
    public let deviceID: UInt8
    /// 调音程序槽编号（0..127）
    public let tuningProgramNumber: UInt8
    /// 16 字节 ASCII 调音表名称（已去除尾部空格）
    public let tuningName: String
    /// 全部 128 个 MIDI 键位对应的 MTS 三字节频率字数组
    public let keyFrequencyWords: [MtsFrequencyWord]
    /// 报文携带的 7 位异或校验字节
    public let packetChecksum: UInt8
    /// 重新计算的 7 位异或校验字节
    public let computedChecksum: UInt8
    /// 校验和是否完全吻合
    public var isChecksumValid: Bool { packetChecksum == computedChecksum }

    /// 构造 MTS 128 键批量调音表快照
    public init(
        deviceID: UInt8,
        tuningProgramNumber: UInt8,
        tuningName: String,
        keyFrequencyWords: [MtsFrequencyWord],
        packetChecksum: UInt8,
        computedChecksum: UInt8
    ) {
        self.deviceID = deviceID
        self.tuningProgramNumber = tuningProgramNumber
        self.tuningName = tuningName
        self.keyFrequencyWords = keyFrequencyWords
        self.packetChecksum = packetChecksum
        self.computedChecksum = computedChecksum
    }
}

/// 【职责说明】：实现 MIDI 2.0 UMP 64 位 `7.25` / `7.9` 定点微音律编解码、MPE 双区动态复音通道分配以及 MMA MIDI Tuning Standard (MTS SysEx) 编解码的核心协议引擎。
/// 【设计模式】：外观与编解码器模式（Protocol Codec & Voice Allocator Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与零精度损失原则，实现亚音分（`0.000003` 音分 UMP / `0.0061` 音分 MTS）双向往返一致性。
public struct Midi2UmpAndMtsMicrotonalCodec: Sendable {

    /// MIDI 2.0 `7.25` 定点格式的小数位缩放常数 $2^{25} = 33,554,432$
    public static let fixedPoint7_25Scale: Double = 33_554_432.0

    /// MIDI 2.0 `7.9` Note-On 属性定点格式的小数位缩放常数 $2^{9} = 512$
    public static let fixedPoint7_9Scale: Double = 512.0

    /// 标准音乐会音高 `A4 = 440.0 Hz`（MIDI 69）
    public static let concertA4Hz: Double = 440.0

    /// 构造无状态微音律协议编解码器
    public init() {}

    // MARK: - 1. 7.25 & 7.9 定点微音高双向转换

    /// 将物理频率（Hz）无损转换为连续 MIDI 实数音高（钳位于 `[0.0, 127.99999997]`）
    public static func continuousMidiPitch(forFrequencyHz frequencyHz: Double) -> Double {
        guard frequencyHz.isFinite && frequencyHz > 0.1 else { return 0.0 }
        let raw = 69.0 + 12.0 * Foundation.log2(frequencyHz / concertA4Hz)
        return min(max(raw, 0.0), 127.99999997)
    }

    /// 将连续 MIDI 实数音高还原为精确物理频率（Hz）
    public static func frequencyHz(forContinuousMidiPitch midiPitch: Double) -> Double {
        let clamped = min(max(midiPitch.isFinite ? midiPitch : 69.0, 0.0), 128.0)
        return concertA4Hz * Foundation.pow(2.0, (clamped - 69.0) / 12.0)
    }

    /// 将物理频率编码为 MIDI 2.0 标准 32 位无符号 `7.25` 定点字（高 7 位半音整数，低 25 位半音分数）
    public static func encodePitch7_25Word(frequencyHz: Double) -> UInt32 {
        let midi = continuousMidiPitch(forFrequencyHz: frequencyHz)
        let integerPart = min(max(Int(Foundation.floor(midi)), 0), 127)
        let fractionalPart = min(max(midi - Double(integerPart), 0.0), 0.99999997)
        let frac25 = min(UInt32( (fractionalPart * fixedPoint7_25Scale).rounded() ), 0x01FF_FFFF)
        return (UInt32(integerPart) << 25) | frac25
    }

    /// 将 MIDI 2.0 32 位 `7.25` 定点字解码为连续 MIDI 实数音高
    public static func decodePitch7_25Word(_ word: UInt32) -> Double {
        let integerSemitone = Double((word >> 25) & 0x7F)
        let frac25 = Double(word & 0x01FF_FFFF)
        return integerSemitone + (frac25 / fixedPoint7_25Scale)
    }

    /// 将物理频率编码为 MIDI 2.0 Note-On Attribute Type `0x03` 使用的 16 位 `7.9` 定点字（分辨率 $100 / 512 \approx 0.195$ 音分）
    public static func encodePitch7_9Attribute(frequencyHz: Double) -> UInt16 {
        let midi = continuousMidiPitch(forFrequencyHz: frequencyHz)
        let integerPart = min(max(Int(Foundation.floor(midi)), 0), 127)
        let fractionalPart = min(max(midi - Double(integerPart), 0.0), 0.998046875)
        let frac9 = min(UInt16((fractionalPart * fixedPoint7_9Scale).rounded()), 0x01FF)
        return (UInt16(integerPart) << 9) | frac9
    }

    /// 将 MIDI 2.0 16 位 `7.9` 定点属性字解码为连续 MIDI 实数音高
    public static func decodePitch7_9Attribute(_ attr16: UInt16) -> Double {
        let integerSemitone = Double((attr16 >> 9) & 0x7F)
        let frac9 = Double(attr16 & 0x01FF)
        return integerSemitone + (frac9 / fixedPoint7_9Scale)
    }

    // MARK: - 2. MIDI 2.0 UMP 64-Bit 报文对生成与解析

    /// 为单次微音律弹珠撞击编码原子成对的 MIDI 2.0 UMP 报文组：
    /// 1) Registered Per-Note Controller #3 (`Pitch 7.25` 亚音分精确频率预置)；
    /// 2) MIDI 2.0 `Note On`（携带 16 位高精度力度与 `Pitch 7.9` 直接属性回退）。
    public static func encodeMicrotonalNoteOnBundle(
        group: UInt8 = 0,
        channel: UInt8 = 0,
        anchorNoteNumber: UInt8,
        exactFrequencyHz: Double,
        normalizedVelocity: Double,
        sampleFrameOffset: UInt32 = 0
    ) -> [ProtocolMidi2UmpPacket64] {
        let grp = UInt32(group & 0x0F)
        let ch = UInt32(channel & 0x0F)
        let note = UInt32(anchorNoteNumber & 0x7F)
        let clampedVel = min(max(normalizedVelocity.isFinite ? normalizedVelocity : 0.8, 0.0), 1.0)
        let vel16 = max(UInt16(1), UInt16((clampedVel * 65535.0).rounded()))

        // 报文 1：MT=0x4, Opcode=0x0 (Registered Per-Note Controller), Note=anchor, Index=0x03 (Pitch 7.25)
        let rpncWord0: UInt32 = (0x4 << 28)
            | (grp << 24)
            | (UInt32(Midi2ChannelVoiceOpcode.registeredPerNoteController.rawValue) << 20)
            | (ch << 16)
            | (note << 8)
            | 0x03
        let rpncWord1: UInt32 = encodePitch7_25Word(frequencyHz: exactFrequencyHz)

        // 报文 2：MT=0x4, Opcode=0x9 (Note On), Note=anchor, AttributeType=0x03 (Pitch 7.9)
        let noteOnWord0: UInt32 = (0x4 << 28)
            | (grp << 24)
            | (UInt32(Midi2ChannelVoiceOpcode.noteOn.rawValue) << 20)
            | (ch << 16)
            | (note << 8)
            | 0x03
        let pitch79 = encodePitch7_9Attribute(frequencyHz: exactFrequencyHz)
        let noteOnWord1: UInt32 = (UInt32(vel16) << 16) | UInt32(pitch79)

        return [
            ProtocolMidi2UmpPacket64(word0: rpncWord0, word1: rpncWord1, sampleFrameOffset: sampleFrameOffset),
            ProtocolMidi2UmpPacket64(word0: noteOnWord0, word1: noteOnWord1, sampleFrameOffset: sampleFrameOffset)
        ]
    }

    /// 编码 MIDI 2.0 64 位 `Note Off` 与单音状态清理报文
    public static func encodeNoteOffPacket(
        group: UInt8 = 0,
        channel: UInt8 = 0,
        anchorNoteNumber: UInt8,
        releaseVelocity: Double = 0.5,
        sampleFrameOffset: UInt32 = 0
    ) -> ProtocolMidi2UmpPacket64 {
        let grp = UInt32(group & 0x0F)
        let ch = UInt32(channel & 0x0F)
        let note = UInt32(anchorNoteNumber & 0x7F)
        let clampedVel = min(max(releaseVelocity.isFinite ? releaseVelocity : 0.5, 0.0), 1.0)
        let vel16 = UInt16((clampedVel * 65535.0).rounded())

        let w0: UInt32 = (0x4 << 28)
            | (grp << 24)
            | (UInt32(Midi2ChannelVoiceOpcode.noteOff.rawValue) << 20)
            | (ch << 16)
            | (note << 8)
            | 0x00
        let w1: UInt32 = UInt32(vel16) << 16
        return ProtocolMidi2UmpPacket64(word0: w0, word1: w1, sampleFrameOffset: sampleFrameOffset)
    }

    /// 编码 MIDI 2.0 32 位高精度单音独立弯音报文（Per-Note Pitch Bend，`0x80000000` 为零偏中心）
    public static func encodePerNotePitchBendPacket(
        group: UInt8 = 0,
        channel: UInt8 = 0,
        anchorNoteNumber: UInt8,
        bendSemitones: Double,
        maxRangeSemitones: Double = 48.0,
        sampleFrameOffset: UInt32 = 0
    ) -> ProtocolMidi2UmpPacket64 {
        let grp = UInt32(group & 0x0F)
        let ch = UInt32(channel & 0x0F)
        let note = UInt32(anchorNoteNumber & 0x7F)
        let safeRange = max(0.5, maxRangeSemitones)
        let normalized = min(max(bendSemitones / safeRange, -1.0), 1.0)

        let center: Double = 2_147_483_648.0 // 0x80000000
        let rawVal: UInt32
        if normalized >= 0.0 {
            rawVal = UInt32(min(4_294_967_295.0, (center + normalized * 2_147_483_647.0).rounded()))
        } else {
            rawVal = UInt32(max(0.0, (center + normalized * center).rounded()))
        }

        let w0: UInt32 = (0x4 << 28)
            | (grp << 24)
            | (UInt32(Midi2ChannelVoiceOpcode.perNotePitchBend.rawValue) << 20)
            | (ch << 16)
            | (note << 8)
        return ProtocolMidi2UmpPacket64(word0: w0, word1: rawVal, sampleFrameOffset: sampleFrameOffset)
    }

    /// 扫描一串传入的 64 位 MIDI 2.0 UMP 报文序列，结合单音 `7.25` 预置缓存与 `7.9` 内联属性无损提取全部微音律音符事件
    public static func decodeUmpStream(_ packets: [ProtocolMidi2UmpPacket64]) -> [DecodedMidi2MicrotonalNote] {
        /// 【职责说明】：用于索引单音 7.25 定点音高寄存器的内部复合哈希键（组号 + 通道 + 锚点键号）。
        /// 【设计模式】：复合字典索引键（Composite Slot Lookup Key）。
        /// 【设计原则】：遵循单一职责原则（SRP），避免多通道并发单音控制器串扰。
        struct NoteSlotKey: Hashable {
            let group: UInt8
            let channel: UInt8
            let note: UInt8
        }

        var perNotePitch725Cache: [NoteSlotKey: Double] = [:]
        var decodedEvents: [DecodedMidi2MicrotonalNote] = []
        decodedEvents.reserveCapacity(packets.count)

        for pkt in packets {
            guard pkt.messageType == 0x4, let op = pkt.opcode else { continue }
            let slot = NoteSlotKey(group: pkt.groupIndex, channel: pkt.channelIndex, note: pkt.noteNumber)

            switch op {
            case .registeredPerNoteController:
                if pkt.attributeOrIndexByte == 0x03 {
                    perNotePitch725Cache[slot] = decodePitch7_25Word(pkt.word1)
                }

            case .perNoteManagement:
                // D 位 (0x02) 或 S 位 (0x01) 置位时重置该单音控制器缓存
                if (pkt.attributeOrIndexByte & 0x03) != 0 {
                    perNotePitch725Cache.removeValue(forKey: slot)
                }

            case .noteOn:
                let vel16 = UInt16((pkt.word1 >> 16) & 0xFFFF)
                let attrData16 = UInt16(pkt.word1 & 0xFFFF)
                // 注意：在 MIDI 1.0 中 NoteOn vel=0 视同 NoteOff，但在 MIDI 2.0 中 NoteOn vel16=0 仍是合法极轻音，仅在极特殊桥接场景区分；按 M2-104 保持为 NoteOn
                let normVel = Double(vel16) / 65535.0

                let resolvedMidiPitch: Double
                if let exact725 = perNotePitch725Cache[slot] {
                    resolvedMidiPitch = exact725
                } else if pkt.attributeOrIndexByte == 0x03 {
                    resolvedMidiPitch = decodePitch7_9Attribute(attrData16)
                } else {
                    resolvedMidiPitch = Double(pkt.noteNumber)
                }

                let hz = frequencyHz(forContinuousMidiPitch: resolvedMidiPitch)
                let devCents = (resolvedMidiPitch - Double(pkt.noteNumber)) * 100.0
                decodedEvents.append(
                    DecodedMidi2MicrotonalNote(
                        group: pkt.groupIndex,
                        channel: pkt.channelIndex,
                        anchorNoteNumber: pkt.noteNumber,
                        continuousMidiPitch: resolvedMidiPitch,
                        exactFrequencyHz: hz,
                        microtonalDeviationCents: devCents,
                        normalizedVelocity: normVel,
                        isNoteOn: true
                    )
                )

            case .noteOff:
                let vel16 = UInt16((pkt.word1 >> 16) & 0xFFFF)
                let normVel = Double(vel16) / 65535.0
                let resolvedMidiPitch = perNotePitch725Cache[slot] ?? Double(pkt.noteNumber)
                let hz = frequencyHz(forContinuousMidiPitch: resolvedMidiPitch)
                let devCents = (resolvedMidiPitch - Double(pkt.noteNumber)) * 100.0
                decodedEvents.append(
                    DecodedMidi2MicrotonalNote(
                        group: pkt.groupIndex,
                        channel: pkt.channelIndex,
                        anchorNoteNumber: pkt.noteNumber,
                        continuousMidiPitch: resolvedMidiPitch,
                        exactFrequencyHz: hz,
                        microtonalDeviationCents: devCents,
                        normalizedVelocity: normVel,
                        isNoteOn: false
                    )
                )
                perNotePitch725Cache.removeValue(forKey: slot)

            default:
                break
            }
        }

        return decodedEvents
    }

    // MARK: - 3. MPE (MIDI Polyphonic Expression) 复音通道动态声部分配器

    /// 生成 MPE Configuration Message (MCM, RPN `00 06`) 原始 MIDI 1.0 控制字节序列，用于向外部硬件合成器声明 MPE 区域宽度与弯音量程
    public static func encodeMpeZoneConfigurationMidi1Bytes(config: ProtocolMpeZoneConfiguration) -> [UInt8] {
        let masterCh = config.masterChannelIndex & 0x0F
        let ccStatus: UInt8 = 0xB0 | masterCh
        let memberCountByte = UInt8(min(max(config.memberChannelCount, 0), 15))
        let masterBendSemi = UInt8(min(max(Int(config.masterPitchBendRangeSemitones.rounded()), 1), 96))
        let memberBendSemi = UInt8(min(max(Int(config.memberPitchBendRangeSemitones.rounded()), 1), 96))

        // 1) 在主通道发送 RPN 0x0006 (MPE Configuration Message)，Data Entry MSB = memberCount
        var bytes: [UInt8] = [
            ccStatus, 101, 0x00,
            ccStatus, 100, 0x06,
            ccStatus, 6,   memberCountByte,
            ccStatus, 38,  0x00,
            // 2) 在主通道发送 RPN 0x0000 (Pitch Bend Sensitivity) 设置主通道全局弯音量程
            ccStatus, 101, 0x00,
            ccStatus, 100, 0x00,
            ccStatus, 6,   masterBendSemi,
            ccStatus, 38,  0x00,
            // RPN Null 终止防止后续误改参数
            ccStatus, 101, 0x7F,
            ccStatus, 100, 0x7F
        ]

        // 3) 在首个成员通道声明成员单音弯音量程（默认 ±48 半音）
        if let firstMember = config.memberChannels.first {
            let memStatus: UInt8 = 0xB0 | (firstMember & 0x0F)
            bytes.append(contentsOf: [
                memStatus, 101, 0x00,
                memStatus, 100, 0x00,
                memStatus, 6,   memberBendSemi,
                memStatus, 38,  0x00,
                memStatus, 101, 0x7F,
                memStatus, 100, 0x7F
            ])
        }

        return bytes
    }

    // MARK: - 4. MIDI Tuning Standard (MTS SysEx F0 7E/7F <dev> 08) 编解码

    /// 将物理频率编码为 MMA MTS 规范的 3 字节（21 位有效分辨率：`7-bit semitone + 14-bit fraction`）频率字
    public static func encodeMtsFrequencyWord(keyNumber: UInt8, frequencyHz: Double) -> MtsFrequencyWord {
        guard frequencyHz.isFinite && frequencyHz > 0.1 else {
            return MtsFrequencyWord(keyNumber: keyNumber, semitoneByteXX: 0x7F, fractionMsbYY: 0x7F, fractionLsbZZ: 0x7F)
        }
        let midi = continuousMidiPitch(forFrequencyHz: frequencyHz)
        let clamped = min(max(midi, 0.0), 127.9999389)
        let xx = min(max(Int(Foundation.floor(clamped)), 0), 127)
        let frac = min(max(clamped - Double(xx), 0.0), 0.99993896484375)
        let frac14 = min(max(Int((frac * 16384.0).rounded()), 0), 16383)
        let yy = UInt8((frac14 >> 7) & 0x7F)
        let zz = UInt8(frac14 & 0x7F)
        return MtsFrequencyWord(
            keyNumber: keyNumber,
            semitoneByteXX: UInt8(xx),
            fractionMsbYY: yy,
            fractionLsbZZ: zz
        )
    }

    /// 编码完整 408 字节 MIDI Tuning Standard 非实时 128 键批量调音转储 SysEx 帧（`F0 7E <dev> 08 01 <tt> <16-char name> <384 bytes data> <chk> F7`）
    public static func encodeMtsBulkTuningDumpSysEx(
        deviceID: UInt8 = 0x7F,
        tuningProgramNumber: UInt8 = 0x00,
        tuningName: String,
        frequencies128Hz: [Double]
    ) -> [UInt8] {
        let dev = deviceID & 0x7F
        let prog = tuningProgramNumber & 0x7F

        // 严格格式化为 16 个 7-bit ASCII 字符（不足右侧补空格 0x20）
        var nameBytes: [UInt8] = []
        nameBytes.reserveCapacity(16)
        for scalar in tuningName.unicodeScalars {
            if nameBytes.count >= 16 { break }
            let code = scalar.value
            if code >= 0x20 && code <= 0x7E {
                nameBytes.append(UInt8(code))
            } else {
                nameBytes.append(0x5F) // '_'
            }
        }
        while nameBytes.count < 16 {
            nameBytes.append(0x20)
        }

        var packet: [UInt8] = []
        packet.reserveCapacity(408)
        packet.append(0xF0)
        packet.append(0x7E) // Universal Non-Real-Time SysEx
        packet.append(dev)
        packet.append(0x08) // Sub-ID #1: MIDI Tuning Standard
        packet.append(0x01) // Sub-ID #2: Bulk Dump Reply
        packet.append(prog)
        packet.append(contentsOf: nameBytes)

        for key in 0..<128 {
            let hz: Double
            if key < frequencies128Hz.count {
                hz = frequencies128Hz[key]
            } else {
                hz = frequencyHz(forContinuousMidiPitch: Double(key))
            }
            let word = encodeMtsFrequencyWord(keyNumber: UInt8(key), frequencyHz: hz)
            packet.append(word.semitoneByteXX)
            packet.append(word.fractionMsbYY)
            packet.append(word.fractionLsbZZ)
        }

        // MMA MTS 规范校验和：对 `7E <dev> 08 01 <tt> <name> <384 data bytes>`（即索引 1 ..< packet.count）按位异或并掩码 `& 0x7F`
        var xorChecksum: UInt8 = 0
        for idx in 1..<packet.count {
            xorChecksum ^= packet[idx]
        }
        xorChecksum &= 0x7F

        packet.append(xorChecksum)
        packet.append(0xF7)
        return packet
    }

    /// 解码并校验 408 字节 MTS 128 键批量调音转储 SysEx 报文
    public static func decodeMtsBulkTuningDumpSysEx(_ bytes: [UInt8]) throws -> MtsBulkTuningDumpSnapshot {
        guard bytes.count == 408,
              bytes[0] == 0xF0,
              (bytes[1] == 0x7E || bytes[1] == 0x7F),
              bytes[3] == 0x08,
              bytes[4] == 0x01,
              bytes[407] == 0xF7 else {
            throw PolyBoxError.presetCorruptedOrTampered(
                reason: "Invalid MTS Bulk Tuning Dump SysEx length or header signature (expected 408 bytes F0 7E dev 08 01 ... F7)."
            )
        }

        let dev = bytes[2] & 0x7F
        let prog = bytes[5] & 0x7F
        let nameSlice = bytes[6..<22]
        let rawName = String(bytes: nameSlice, encoding: .ascii) ?? "UNTITLED"
        let trimmedName = rawName.trimmingCharacters(in: .whitespaces)

        var words: [MtsFrequencyWord] = []
        words.reserveCapacity(128)
        for key in 0..<128 {
            let base = 22 + key * 3
            words.append(
                MtsFrequencyWord(
                    keyNumber: UInt8(key),
                    semitoneByteXX: bytes[base] & 0x7F,
                    fractionMsbYY: bytes[base + 1] & 0x7F,
                    fractionLsbZZ: bytes[base + 2] & 0x7F
                )
            )
        }

        var computedXor: UInt8 = 0
        for idx in 1..<406 {
            computedXor ^= bytes[idx]
        }
        computedXor &= 0x7F
        let packetChk = bytes[406] & 0x7F

        return MtsBulkTuningDumpSnapshot(
            deviceID: dev,
            tuningProgramNumber: prog,
            tuningName: trimmedName,
            keyFrequencyWords: words,
            packetChecksum: packetChk,
            computedChecksum: computedXor
        )
    }

    /// 编码实时单键/多键动态微音律重调音 SysEx 报文（Real-Time Single-Note Retuning `F0 7F <dev> 08 02 <tt> <ll> [<kk> <xx> <yy> <zz>]... F7`，支持纯律自适应动态漂移）
    public static func encodeMtsRealtimeSingleNoteRetuningSysEx(
        deviceID: UInt8 = 0x7F,
        tuningProgramNumber: UInt8 = 0x00,
        noteEntries: [(keyNumber: UInt8, frequencyHz: Double)]
    ) -> [UInt8] {
        let clampedEntries = Array(noteEntries.prefix(127))
        var bytes: [UInt8] = [
            0xF0,
            0x7F, // Universal Real-Time SysEx
            deviceID & 0x7F,
            0x08, // MIDI Tuning Standard
            0x02, // Real-Time Single Note Tuning Change
            tuningProgramNumber & 0x7F,
            UInt8(clampedEntries.count)
        ]
        bytes.reserveCapacity(8 + clampedEntries.count * 4)

        for entry in clampedEntries {
            let word = encodeMtsFrequencyWord(keyNumber: entry.keyNumber, frequencyHz: entry.frequencyHz)
            bytes.append(word.keyNumber)
            bytes.append(word.semitoneByteXX)
            bytes.append(word.fractionMsbYY)
            bytes.append(word.fractionLsbZZ)
        }
        bytes.append(0xF7)
        return bytes
    }

    /// 解码实时单键/多键微音律重调音 SysEx 报文
    public static func decodeMtsRealtimeSingleNoteRetuningSysEx(_ bytes: [UInt8]) throws -> [MtsFrequencyWord] {
        guard bytes.count >= 8,
              bytes[0] == 0xF0,
              bytes[1] == 0x7F,
              bytes[3] == 0x08,
              bytes[4] == 0x02,
              bytes.last == 0xF7 else {
            throw PolyBoxError.presetCorruptedOrTampered(
                reason: "Invalid MTS Real-Time Single-Note Retuning SysEx frame."
            )
        }

        let count = Int(bytes[6] & 0x7F)
        guard bytes.count == 8 + count * 4 else {
            throw PolyBoxError.presetCorruptedOrTampered(
                reason: "MTS Real-Time Single-Note payload count mismatch."
            )
        }

        var result: [MtsFrequencyWord] = []
        result.reserveCapacity(count)
        for i in 0..<count {
            let base = 7 + i * 4
            result.append(
                MtsFrequencyWord(
                    keyNumber: bytes[base] & 0x7F,
                    semitoneByteXX: bytes[base + 1] & 0x7F,
                    fractionMsbYY: bytes[base + 2] & 0x7F,
                    fractionLsbZZ: bytes[base + 3] & 0x7F
                )
            )
        }
        return result
    }
}

/// 【职责说明】：有状态的 MPE 复音成员通道轮询与最老声部抢占分配器，将任意连续微音律触键流映射至无冲突的 MPE 成员通道字节流。
/// 【设计模式】：资源池与轮询抢占策略模式（Voice Pool & Round-Robin Stealing Allocator）。
/// 【设计原则】：遵循单一职责原则（SRP），确保在并发和弦中每个微音律音符独占一个成员通道弯音寄存器，绝不发生跨音符弯音串扰。
public struct MpePolyphonicVoiceAllocator: Sendable {
    /// 内部声部槽位占用状态记录
    private struct ActiveMemberSlot: Sendable {
        let slotID: UUID
        let memberChannel: UInt8
        var baseMidiNote: UInt8
        var targetFrequencyHz: Double
        var allocationSequence: UInt64
        var isActive: Bool
    }

    /// 绑定的 MPE 区域配置
    public let zoneConfig: ProtocolMpeZoneConfiguration
    private var slots: [ActiveMemberSlot]
    private var roundRobinCursor: Int = 0
    private var monotonicCounter: UInt64 = 0

    /// 以指定 MPE 区域配置初始化复音声部分配池
    public init(zoneConfig: ProtocolMpeZoneConfiguration = ProtocolMpeZoneConfiguration()) {
        self.zoneConfig = zoneConfig
        self.slots = zoneConfig.memberChannels.map { ch in
            ActiveMemberSlot(
                slotID: UUID(),
                memberChannel: ch,
                baseMidiNote: 60,
                targetFrequencyHz: 261.625565,
                allocationSequence: 0,
                isActive: false
            )
        }
    }

    /// 当前正在发声的活跃 MPE 成员通道数量
    public var activeVoiceCount: Int {
        slots.reduce(0) { $0 + ($1.isActive ? 1 : 0) }
    }

    /// 为一颗撞击棱边的微音律弹珠分配独立 MPE 成员通道，计算精确 14 位弯音预置并生成完整 MIDI 1.0 字节帧
    public mutating func allocateMicrotonalVoice(
        targetFrequencyHz: Double,
        normalizedVelocity: Double,
        normalizedTimbreY: Double = 0.5,
        normalizedPressureZ: Double = 0.6
    ) -> MpeAllocatedVoiceFrame? {
        guard !slots.isEmpty else { return nil }
        monotonicCounter += 1

        // 优先挑选空闲成员通道（从轮询游标开始避免紧接着重用刚释放余音未尽的通道）；若全满则抢占最早分配的最老声部
        var chosenIdx: Int?
        for offset in 0..<slots.count {
            let idx = (roundRobinCursor + offset) % slots.count
            if !slots[idx].isActive {
                chosenIdx = idx
                break
            }
        }
        let targetIdx: Int
        if let freeIdx = chosenIdx {
            targetIdx = freeIdx
        } else {
            var oldestIdx = 0
            var oldestSeq = UInt64.max
            for (idx, sl) in slots.enumerated() where sl.allocationSequence < oldestSeq {
                oldestSeq = sl.allocationSequence
                oldestIdx = idx
            }
            targetIdx = oldestIdx
        }
        roundRobinCursor = (targetIdx + 1) % slots.count

        let contMidi = Midi2UmpAndMtsMicrotonalCodec.continuousMidiPitch(forFrequencyHz: targetFrequencyHz)
        let nearestIntNote = min(max(Int(contMidi.rounded()), 0), 127)
        let deltaSemitones = contMidi - Double(nearestIntNote)

        let range = zoneConfig.memberPitchBendRangeSemitones
        let normBend = min(max(deltaSemitones / range, -1.0), 1.0)
        let rawBend: Int
        if normBend >= 0.0 {
            rawBend = 8192 + Int((normBend * 8191.0).rounded())
        } else {
            rawBend = 8192 + Int((normBend * 8192.0).rounded())
        }
        let clampedBend14 = UInt16(min(max(rawBend, 0), 16383))

        // 反算量化后的实际半音偏移以审计 14 位弯音残余误差（音分）
        let realizedNorm = (clampedBend14 >= 8192)
            ? (Double(Int(clampedBend14) - 8192) / 8191.0)
            : (Double(Int(clampedBend14) - 8192) / 8192.0)
        let realizedMidi = Double(nearestIntNote) + realizedNorm * range
        let residualCents = (realizedMidi - contMidi) * 100.0

        let memberCh = slots[targetIdx].memberChannel & 0x0F
        let baseNoteByte = UInt8(nearestIntNote)
        let vel7 = UInt8(min(max(Int((min(max(normalizedVelocity, 0.01), 1.0) * 127.0).rounded()), 1), 127))
        let cc74 = UInt8(min(max(Int((min(max(normalizedTimbreY, 0.0), 1.0) * 127.0).rounded()), 0), 127))
        let press7 = UInt8(min(max(Int((min(max(normalizedPressureZ, 0.0), 1.0) * 127.0).rounded()), 0), 127))

        let bendLsb = UInt8(clampedBend14 & 0x7F)
        let bendMsb = UInt8((clampedBend14 >> 7) & 0x7F)

        var wireBytes: [UInt8] = []
        wireBytes.reserveCapacity(14)
        // 若发生声部抢占，先在被抢占成员通道发送原音符 Note-Off 截断旧声部防止挂音
        if slots[targetIdx].isActive {
            wireBytes.append(contentsOf: [0x80 | memberCh, slots[targetIdx].baseMidiNote, 0x40])
        }
        // MPE 标准发声时序：Pitch Bend -> CC74 Slide -> Channel Pressure -> Note On
        wireBytes.append(contentsOf: [
            0xE0 | memberCh, bendLsb, bendMsb,
            0xB0 | memberCh, 74, cc74,
            0xD0 | memberCh, press7,
            0x90 | memberCh, baseNoteByte, vel7
        ])

        let voiceID = UUID()
        slots[targetIdx] = ActiveMemberSlot(
            slotID: voiceID,
            memberChannel: memberCh,
            baseMidiNote: baseNoteByte,
            targetFrequencyHz: targetFrequencyHz,
            allocationSequence: monotonicCounter,
            isActive: true
        )

        return MpeAllocatedVoiceFrame(
            id: voiceID,
            memberChannel: memberCh,
            baseMidiNote: baseNoteByte,
            pitchBend14Bit: clampedBend14,
            velocity7Bit: vel7,
            slideCc74Value: cc74,
            channelPressure7Bit: press7,
            residualQuantizationErrorCents: residualCents,
            serializedMidi1Bytes: wireBytes
        )
    }

    /// 释放指定声部 ID 并输出对应的成员通道 Note-Off MIDI 1.0 字节序列
    public mutating func releaseVoice(voiceID: UUID, releaseVelocity7Bit: UInt8 = 64) -> [UInt8] {
        guard let idx = slots.firstIndex(where: { $0.slotID == voiceID && $0.isActive }) else {
            return []
        }
        slots[idx].isActive = false
        let ch = slots[idx].memberChannel & 0x0F
        return [0x80 | ch, slots[idx].baseMidiNote, min(releaseVelocity7Bit, 127)]
    }

    /// 紧急复位所有活跃 MPE 成员通道并输出全通道 All-Notes-Off (`CC 123`) 安全清理字节流
    public mutating func panicReleaseAllVoices() -> [UInt8] {
        var bytes: [UInt8] = []
        for idx in slots.indices {
            let ch = slots[idx].memberChannel & 0x0F
            if slots[idx].isActive {
                bytes.append(contentsOf: [0x80 | ch, slots[idx].baseMidiNote, 0x00])
                slots[idx].isActive = false
            }
            bytes.append(contentsOf: [0xB0 | ch, 123, 0x00])
        }
        return bytes
    }
}
