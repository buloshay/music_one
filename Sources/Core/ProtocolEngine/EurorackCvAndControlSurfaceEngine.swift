import Foundation

/// 【职责说明】：标识模块化模拟合成器直流耦合音频接口（DC-Coupled Audio Interface）的三类工业音高控制电压（Control Voltage）电气标准枚举。
/// 【设计模式】：硬件电气传输曲线策略枚举（Analog CV Scaling Standard Selector）。
/// 【设计原则】：遵循开闭原则（OCP），无分支统一涵盖 Doepfer Eurorack `1.00 V/Oct`、Buchla `1.20 V/Oct` 与 Korg/Yamaha 线性 `Hz/V` 标准。
public enum ModularCvPitchStandard: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Doepfer / Moog / Eurorack 指数标准：`1.000 V / Octave`（基准 `0.000 V = C1 [32.7032 Hz]` 或 `C4` 可配）
    case eurorackOneVoltPerOctave = "1V_OCT"
    /// Don Buchla 200e 指数标准：`1.200 V / Octave`（每半音精确 `100.0 mV`！）
    case buchlaOnePointTwoVoltPerOctave = "1.2V_OCT"
    /// Korg MS-20 / Yamaha CS-80 线性赫兹电压标准：`V = V_ref * (f / f_ref)`
    case linearHertzPerVolt = "HZ_PER_VOLT"

    /// Identifiable 唯一标识键
    public var id: String { rawValue }

    /// 面向硬件校准控制台的英文规格全称
    public var displaySpecificationTitle: String {
        switch self {
        case .eurorackOneVoltPerOctave:
            return "Eurorack Exponential (1.000 V/Oct)"
        case .buchlaOnePointTwoVoltPerOctave:
            return "Buchla West-Coast (1.200 V/Oct · 100 mV/st)"
        case .linearHertzPerVolt:
            return "Korg / Yamaha Linear (Hz/V)"
        }
    }
}

/// 【职责说明】：承载 11 点（`-5.0 V ... +5.0 V` 每 `1.0 V` 一档）直流耦合声卡 DAC 非线性偏置校准查找表与三次分段单调插值器。
/// 【设计模式】：硬件校准查找表值对象（11-Point Piecewise-Monotone DAC Calibration LUT）。
/// 【设计原则】：遵循单一职责原则（SRP），补偿真实声卡（如 Expert Sleepers ES-8 / MOTU Ultralite）输出运放的零点偏移与增益温漂，达成 `< 0.2` 音分模拟跟踪精度。
public struct DcCoupledDacCalibrationTable: Equatable, Codable, Sendable {
    /// DAC 满量程浮点输出范围（`±1.0` 浮点数字满刻度对应的理想硬件峰对峰输出半幅电压，典型 `5.0 V` 或 `10.0 V`）
    public let fullScalePeakVolts: Double
    /// 对应 `-5V, -4V, -3V, -2V, -1V, 0V, +1V, +2V, +3V, +4V, +5V` 十一档目标电压的实测 DAC 归一化数字码字（`[-1.0, +1.0]`）
    public let calibratedNormalizedCodes11: [Double]

    /// 构造 11 点直流耦合 DAC 校准表（若传入数组长度不为 11 则自动回退至理想线性斜坡）
    public init(
        fullScalePeakVolts: Double = 5.0,
        calibratedNormalizedCodes11: [Double]? = nil
    ) {
        let safeFs = min(max(fullScalePeakVolts.isFinite ? fullScalePeakVolts : 5.0, 2.0), 12.0)
        self.fullScalePeakVolts = safeFs

        if let custom = calibratedNormalizedCodes11, custom.count == 11 {
            // 强制单调非减钳位防止硬件噪声导致插值折叠
            var mono: [Double] = []
            mono.reserveCapacity(11)
            var prev = -1.0
            for raw in custom {
                let c = min(max(raw.isFinite ? raw : prev, prev), 1.0)
                mono.append(c)
                prev = c
            }
            self.calibratedNormalizedCodes11 = mono
        } else {
            self.calibratedNormalizedCodes11 = (-5...5).map { v in
                min(max(Double(v) / safeFs, -1.0), 1.0)
            }
        }
    }

    /// 将目标物理控制电压（Volts）经分段保单调三次 Fritsch-Carlson Hermite 插值转换为 16 位/24 位声卡所需的归一化浮点采样值（`[-1.0, +1.0]`）
    public func normalizedAudioSample(forTargetVolts volts: Double) -> Float {
        guard volts.isFinite else { return 0.0 }
        let clampedV = min(max(volts, -5.0), 5.0)
        // 映射 [-5.0, +5.0] -> 连续索引 [0.0, 10.0]
        let pos = clampedV + 5.0
        let idx = min(max(Int(Foundation.floor(pos)), 0), 9)
        let t = pos - Double(idx)

        let y0 = calibratedNormalizedCodes11[idx]
        let y1 = calibratedNormalizedCodes11[idx + 1]
        let secant = y1 - y0

        let m0: Double
        if idx == 0 {
            m0 = secant
        } else {
            let prevSec = y0 - calibratedNormalizedCodes11[idx - 1]
            m0 = (prevSec * secant > 0.0) ? (0.5 * (prevSec + secant)) : 0.0
        }

        let m1: Double
        if idx == 9 {
            m1 = secant
        } else {
            let nextSec = calibratedNormalizedCodes11[idx + 2] - y1
            m1 = (secant * nextSec > 0.0) ? (0.5 * (secant + nextSec)) : 0.0
        }

        let t2 = t * t
        let t3 = t2 * t
        let h00 = 2.0 * t3 - 3.0 * t2 + 1.0
        let h10 = t3 - 2.0 * t2 + t
        let h01 = -2.0 * t3 + 3.0 * t2
        let h11 = t3 - t2

        let interp = h00 * y0 + h10 * m0 + h01 * y1 + h11 * m1
        return Float(min(max(interp, -1.0), 1.0))
    }
}

/// 【职责说明】：描述分布式电子乐器同步网络（兼容 Ableton Link 相位量子语义）的时间线节拍-相位映射与量子交汇点快照。
/// 【设计模式】：分布式时钟相位量子值对象（Quantum Tempo-Phase Timeline Snapshot）。
/// 【设计原则】：遵循单一职责原则（SRP），通过单调主机微秒时钟保证多个复合节奏客户端在量子边界（Quantum Boundary）上零跳变相位对齐。
public struct QuantumLinkTimelineState: Equatable, Codable, Sendable {
    /// 会话共享速度（BPM，`20.0 ... 320.0`）
    public let tempoBpm: Double
    /// 相位对齐量子拍数（Quantum，例如 `3:4:5` 复合公倍周期可设为 `4.0`、`12.0` 或 `15.0` 拍）
    public let quantumBeats: Double
    /// 锚点主机单调时间戳（微秒 us）
    public let anchorHostTimeMicros: UInt64
    /// 锚点时刻对应的累计连续拍数（Beats）
    public let anchorBeatPosition: Double

    /// 构造量子同步时钟时间线状态
    public init(
        tempoBpm: Double = 96.0,
        quantumBeats: Double = 4.0,
        anchorHostTimeMicros: UInt64 = 0,
        anchorBeatPosition: Double = 0.0
    ) {
        self.tempoBpm = min(max(tempoBpm.isFinite ? tempoBpm : 96.0, 20.0), 320.0)
        self.quantumBeats = min(max(quantumBeats.isFinite ? quantumBeats : 4.0, 1.0), 64.0)
        self.anchorHostTimeMicros = anchorHostTimeMicros
        self.anchorBeatPosition = anchorBeatPosition.isFinite ? anchorBeatPosition : 0.0
    }

    /// 计算任意查询主机微秒时刻上的连续累计拍数 $b(t)$
    public func beat(atHostTimeMicros hostMicros: UInt64) -> Double {
        let deltaSec: Double
        if hostMicros >= anchorHostTimeMicros {
            deltaSec = Double(hostMicros - anchorHostTimeMicros) * 1.0e-6
        } else {
            deltaSec = -Double(anchorHostTimeMicros - hostMicros) * 1.0e-6
        }
        return anchorBeatPosition + deltaSec * (tempoBpm / 60.0)
    }

    /// 计算任意查询主机微秒时刻在当前量子周期 `[0, quantumBeats)` 内的瞬时相位
    public func phaseInQuantum(atHostTimeMicros hostMicros: UInt64) -> Double {
        let b = beat(atHostTimeMicros: hostMicros)
        let rem = b.truncatingRemainder(dividingBy: quantumBeats)
        return rem < 0.0 ? (rem + quantumBeats) : rem
    }

    /// 计算从给定主机时刻起到达下一个整量子边界（Downbeat Quantum Zero）所需的精确主机微秒时间戳（用于无点击无缝预约转子切入）
    public func nextQuantumBoundaryHostTimeMicros(afterHostTimeMicros hostMicros: UInt64) -> UInt64 {
        let currentPhase = phaseInQuantum(atHostTimeMicros: hostMicros)
        let remainingBeats = (currentPhase < 1.0e-9) ? quantumBeats : (quantumBeats - currentPhase)
        let waitMicros = UInt64(((remainingBeats * 60.0 / tempoBpm) * 1.0e6).rounded())
        return hostMicros &+ waitMicros
    }

    /// 执行非破坏性相位保真变速更新（在 `transitionHostMicros` 改变 BPM 而不发生瞬时拍位跳变！）
    public func changingTempoPreservingBeat(newTempoBpm: Double, atHostTimeMicros transitionHostMicros: UInt64) -> QuantumLinkTimelineState {
        let preservedBeat = beat(atHostTimeMicros: transitionHostMicros)
        return QuantumLinkTimelineState(
            tempoBpm: newTempoBpm,
            quantumBeats: quantumBeats,
            anchorHostTimeMicros: transitionHostMicros,
            anchorBeatPosition: preservedBeat
        )
    }

    /// 执行非破坏性量子相位对齐合并（当加入远端对等节点时，仅平移 `anchorBeatPosition` 以匹配远端量子相位，绝不倒退本地单调拍号超过半个量子）
    public func aligningPhase(toRemoteState remote: QuantumLinkTimelineState, atHostTimeMicros syncHostMicros: UInt64) -> QuantumLinkTimelineState {
        let localBeat = beat(atHostTimeMicros: syncHostMicros)
        let localPhase = phaseInQuantum(atHostTimeMicros: syncHostMicros)
        let remotePhase = remote.phaseInQuantum(atHostTimeMicros: syncHostMicros)

        var phaseDiff = remotePhase - localPhase
        if phaseDiff > 0.5 * quantumBeats {
            phaseDiff -= quantumBeats
        } else if phaseDiff < -0.5 * quantumBeats {
            phaseDiff += quantumBeats
        }

        return QuantumLinkTimelineState(
            tempoBpm: remote.tempoBpm,
            quantumBeats: quantumBeats,
            anchorHostTimeMicros: syncHostMicros,
            anchorBeatPosition: localBeat + phaseDiff
        )
    }
}

/// 【职责说明】：描述 Mackie Control Universal (MCU) 硬件电动推子控台单个通道条（14 位电动推子、V-Pot 11 段环形 LED 与双行 7 字符 LCD 墨水屏标签）的双向同步帧。
/// 【设计模式】：硬件控台状态投影值对象（Hardware Control Surface Strip Frame）。
/// 【设计原则】：遵循单一职责原则（SRP），将 `PolyParameterAddress` 精确映射为标准 MCU MIDI 协议（Pitch-Wheel Fader + CC 48..55 LED Ring + `F0 00 00 66 14 12` LCD SysEx）。
public struct MackieControlChannelStripFrame: Equatable, Sendable, Identifiable {
    /// 通道条物理槽号（0..7，对应 MCU 8 推子组 Bank）
    public let stripIndex: Int
    /// 当前绑定受控的 PolyBox 强类型参数地址
    public let boundParameter: PolyParameterAddress
    /// 14 位高分辨率电动推子目标码值（`0 .. 16383`）
    public let motorizedFader14Bit: UInt16
    /// V-Pot 旋钮周围 11 段 LED 光环编码字节（MCU CC `0x30 + strip`，0x01..0x0B 单点或扇形扩束模式）
    public let vPotLedRingByte: UInt8
    /// LCD 顶部第一行 7 字符定宽参数铭牌（如 `"ROTOR 1"`）
    public let lcdTopRow7Chars: String
    /// LCD 底部第二行 7 字符定宽物理读数（如 `"  5-Gon"` 或 `"96.0BPM"`）
    public let lcdBottomRow7Chars: String
    /// 组装完毕的可直接下发至硬件 MIDI 端口的完整反馈字节流（PitchWheel + CC Ring + LCD SysEx）
    public let serializedFeedbackMidiBytes: [UInt8]

    /// Identifiable 协议通道槽号键
    public var id: Int { stripIndex }

    /// 构造 MCU 硬件控台单通道反馈帧
    public init(
        stripIndex: Int,
        boundParameter: PolyParameterAddress,
        motorizedFader14Bit: UInt16,
        vPotLedRingByte: UInt8,
        lcdTopRow7Chars: String,
        lcdBottomRow7Chars: String,
        serializedFeedbackMidiBytes: [UInt8]
    ) {
        self.stripIndex = stripIndex
        self.boundParameter = boundParameter
        self.motorizedFader14Bit = motorizedFader14Bit
        self.vPotLedRingByte = vPotLedRingByte
        self.lcdTopRow7Chars = lcdTopRow7Chars
        self.lcdBottomRow7Chars = lcdBottomRow7Chars
        self.serializedFeedbackMidiBytes = serializedFeedbackMidiBytes
    }
}

/// 【职责说明】：统一驱动直流耦合 Eurorack/Buchla/MS-20 CV/Gate 模拟电压发生、伯努利时钟分频门控、量子相位网络同步与 Mackie Control Universal (MCU) 8 推子硬件控台双向映射的核心引擎。
/// 【设计模式】：硬件桥接与多协议适配器引擎（Hardware CV & Control Surface Adapter Engine）。
/// 【设计原则】：遵循开闭原则（OCP）与零阻塞确定性原则，所有电压换算与 MIDI 控制帧生成均为无堆竞争纯值计算。
public struct EurorackCvAndControlSurfaceEngine: Sendable {

    /// 构造无状态硬件 CV 与控台协议引擎
    public init() {}

    // MARK: - 1. Eurorack / Buchla / Hz-per-Volt 精确控制电压换算与缓冲渲染

    /// 将物理频率（Hz）按所选模块化电气标准换算为精确控制电压（Volts，默认以 `C2 = 65.4063913 Hz` 为 `0.000 V` 零点）
    public static func targetControlVolts(
        forFrequencyHz frequencyHz: Double,
        standard: ModularCvPitchStandard,
        zeroVoltReferenceHz: Double = 65.40639132514966
    ) -> Double {
        let safeHz = max(4.0, frequencyHz.isFinite ? frequencyHz : zeroVoltReferenceHz)
        let safeRef = max(4.0, zeroVoltReferenceHz.isFinite ? zeroVoltReferenceHz : 65.40639132514966)

        switch standard {
        case .eurorackOneVoltPerOctave:
            return Foundation.log2(safeHz / safeRef) * 1.0
        case .buchlaOnePointTwoVoltPerOctave:
            return Foundation.log2(safeHz / safeRef) * 1.2
        case .linearHertzPerVolt:
            // Korg MS-20 线性标尺：C2 (65.4 Hz) 对应 0.50 V，每升高一八度电压翻倍（C3=1.0V, C4=2.0V, C5=4.0V, C6=8.0V）
            return 0.5 * (safeHz / safeRef)
        }
    }

    /// 反向将输入控制电压（Volts）按所选模块化电气标准还原为物理频率（Hz）
    public static func frequencyHz(
        forControlVolts volts: Double,
        standard: ModularCvPitchStandard,
        zeroVoltReferenceHz: Double = 65.40639132514966
    ) -> Double {
        let safeV = min(max(volts.isFinite ? volts : 0.0, -8.0), 12.0)
        let safeRef = max(4.0, zeroVoltReferenceHz.isFinite ? zeroVoltReferenceHz : 65.40639132514966)

        switch standard {
        case .eurorackOneVoltPerOctave:
            return safeRef * Foundation.pow(2.0, safeV / 1.0)
        case .buchlaOnePointTwoVoltPerOctave:
            return safeRef * Foundation.pow(2.0, safeV / 1.2)
        case .linearHertzPerVolt:
            return safeRef * max(0.03125, safeV / 0.5)
        }
    }

    /// 为单次微音律转子棱边撞击渲染一对直流耦合音频控制缓冲（Channel A: 经 11 点 DAC 校准表映射的 Pitch CV；Channel B: `+5.0 V` 硬边 Gate/Trigger 矩形脉冲，撞击 `MutedRubber` 时严格保持 `0.0 V` 静默！）
    public static func renderDcCoupledCvAndGateBlock(
        frequencyHz: Double,
        isSoundingStrike: Bool,
        gateDurationMilliseconds: Double = 8.0,
        blockFrameCount: Int = 128,
        sampleRateHz: Double = 48000.0,
        standard: ModularCvPitchStandard = .eurorackOneVoltPerOctave,
        calibration: DcCoupledDacCalibrationTable = DcCoupledDacCalibrationTable()
    ) -> (pitchCvSamples: [Float], gateTriggerSamples: [Float]) {
        let count = min(max(blockFrameCount, 16), 2048)
        let sr = min(max(sampleRateHz.isFinite ? sampleRateHz : 48000.0, 8000.0), 192000.0)

        let targetVolts = targetControlVolts(forFrequencyHz: frequencyHz, standard: standard)
        let calibratedPitchCode = calibration.normalizedAudioSample(forTargetVolts: targetVolts)
        let pitchBuf = Array(repeating: calibratedPitchCode, count: count)

        guard isSoundingStrike else {
            let zeroCode = calibration.normalizedAudioSample(forTargetVolts: 0.0)
            return (pitchBuf, Array(repeating: zeroCode, count: count))
        }

        let highGateCode = calibration.normalizedAudioSample(forTargetVolts: 5.0)
        let lowGateCode = calibration.normalizedAudioSample(forTargetVolts: 0.0)
        let highSamples = min(count, max(1, Int(((gateDurationMilliseconds * 0.001) * sr).rounded())))

        var gateBuf = Array(repeating: lowGateCode, count: count)
        for i in 0..<highSamples {
            gateBuf[i] = highGateCode
        }
        return (pitchBuf, gateBuf)
    }

    /// 生成确定性伯努利分支时钟门控序列（Mutable Instruments Branches 风格：用确定性 SplitMix64 哈希将输入复合节奏脉冲按概率 $p$ 路由至输出轨 A 或互补轨 B）
    public static func routeBernoulliClockGates(
        stepCount: Int,
        probabilityForBranchA: Double,
        deterministicSeed: UInt64 = 0x504F4C59_43564754
    ) -> (branchAGates: [Bool], branchBGates: [Bool]) {
        let n = min(max(stepCount, 1), 128)
        let prob = min(max(probabilityForBranchA.isFinite ? probabilityForBranchA : 0.5, 0.0), 1.0)

        var state = deterministicSeed
        var outA: [Bool] = []
        var outB: [Bool] = []
        outA.reserveCapacity(n)
        outB.reserveCapacity(n)

        for _ in 0..<n {
            state &+= 0x9E3779B97F4A7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
            z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
            z = z ^ (z >> 31)
            let u01 = Double(z >> 11) * (1.0 / 9_007_199_254_740_992.0)

            let chooseA = u01 < prob
            outA.append(chooseA)
            outB.append(!chooseA)
        }
        return (outA, outB)
    }

    // MARK: - 2. Mackie Control Universal (MCU) 8 推子控台双向编解码

    /// 按页索引（`bankPageIndex` `0..2` 共 3 页 × 8 推子 = 完整覆盖 PolyBox 全部 24 项 `PolyParameterAddress`！）生成 8 通道 MCU 硬件反馈帧数组
    public static func buildMackieControlBankFrames(
        bankPageIndex: Int,
        parameterLookup: (PolyParameterAddress) -> Double
    ) -> [MackieControlChannelStripFrame] {
        let page = min(max(bankPageIndex, 0), 2)
        let baseRaw = UInt16(page * 8)

        var frames: [MackieControlChannelStripFrame] = []
        frames.reserveCapacity(8)

        for strip in 0..<8 {
            guard let param = PolyParameterAddress(rawValue: baseRaw + UInt16(strip)) else { continue }
            let rawVal = param.clamp(parameterLookup(param))
            let range = param.validRange
            let span = max(1.0e-9, range.upperBound - range.lowerBound)
            let norm = min(max((rawVal - range.lowerBound) / span, 0.0), 1.0)

            // 1) MCU 14 位电动推子报文：使用通道 0..7 的 Pitch Wheel `E0+strip <lsb> <msb>`
            let fader14 = UInt16(min(max(Int((norm * 16383.0).rounded()), 0), 16383))
            let faderLsb = UInt8(fader14 & 0x7F)
            let faderMsb = UInt8((fader14 >> 7) & 0x7F)

            // 2) MCU V-Pot 11 段环形 LED：CC `0x30 + strip`
            // 双极性重力倾角参数使用中心对称模式 (`mode = 1 << 4`)，单极性参数使用左起扇形填充模式 (`mode = 2 << 4`)
            let isBipolar = (param == .gravityTiltX || param == .gravityTiltY)
            let ringPos = UInt8(min(max(Int((norm * 10.0).rounded()) + 1, 1), 11)) // 1..11
            let modeBits: UInt8 = isBipolar ? (0x01 << 4) : (0x02 << 4)
            let ledRingByte = modeBits | ringPos

            // 3) MCU 双行 56 字符 LCD 墨水条中该通道独占的 7 字符窗口（偏移顶行 `strip * 7`，底行 `56 + strip * 7`）
            let top7 = fitFixed7Ascii(param.compactKnobLabel)
            let bot7 = fitFixed7Ascii(param.formattedReadout(for: rawVal))

            var midiBytes: [UInt8] = [
                0xE0 | UInt8(strip), faderLsb, faderMsb,
                0xB0, UInt8(0x30 + strip), ledRingByte
            ]
            // MCU LCD SysEx: F0 00 00 66 14 12 <offset> <ascii bytes...> F7
            let topOffset = UInt8(strip * 7)
            midiBytes.append(contentsOf: [0xF0, 0x00, 0x00, 0x66, 0x14, 0x12, topOffset])
            midiBytes.append(contentsOf: top7.utf8.map { $0 & 0x7F })
            midiBytes.append(0xF7)

            let botOffset = UInt8(56 + strip * 7)
            midiBytes.append(contentsOf: [0xF0, 0x00, 0x00, 0x66, 0x14, 0x12, botOffset])
            midiBytes.append(contentsOf: bot7.utf8.map { $0 & 0x7F })
            midiBytes.append(0xF7)

            frames.append(
                MackieControlChannelStripFrame(
                    stripIndex: strip,
                    boundParameter: param,
                    motorizedFader14Bit: fader14,
                    vPotLedRingByte: ledRingByte,
                    lcdTopRow7Chars: top7,
                    lcdBottomRow7Chars: bot7,
                    serializedFeedbackMidiBytes: midiBytes
                )
            )
        }

        return frames
    }

    /// 解析从外部 Mackie Control Universal 硬件控台传回的 3 字节短 MIDI 报文（14 位电动推子移动 `E0..E7` 或 V-Pot 增量编码器 `B0 10..17`），输出目标 `PolyParameterAddress` 与更新后的物理值
    public static func decodeIncomingMackieControlMidi3Bytes(
        status: UInt8,
        data1: UInt8,
        data2: UInt8,
        activeBankPageIndex: Int,
        currentParameterLookup: (PolyParameterAddress) -> Double
    ) -> (parameter: PolyParameterAddress, updatedPhysicalValue: Double)? {
        let page = min(max(activeBankPageIndex, 0), 2)
        let highNibble = status & 0xF0
        let lowChannel = Int(status & 0x0F)

        // 1) 14 位电动推子绝对位置事件：0xE0 .. 0xE7
        if highNibble == 0xE0 && (0..<8).contains(lowChannel) {
            let rawParamIdx = UInt16(page * 8 + lowChannel)
            guard let param = PolyParameterAddress(rawValue: rawParamIdx) else { return nil }
            let raw14 = (Int(data2 & 0x7F) << 7) | Int(data1 & 0x7F)
            let norm = Double(raw14) / 16383.0
            let range = param.validRange
            let physical = range.lowerBound + norm * (range.upperBound - range.lowerBound)
            return (param, param.clamp(physical))
        }

        // 2) V-Pot 无极增量旋转编码器事件：status == 0xB0, CC 16..23 (0x10..0x17)
        // MCU 符号幅度编码（Sign-Magnitude）：bit 6 == 0 为顺时针正增量 `ticks = data2 & 0x3F`，bit 6 == 1 为逆时针负增量 `ticks = -(data2 & 0x3F)`
        if status == 0xB0 && (0x10...0x17).contains(data1) {
            let strip = Int(data1 - 0x10)
            let rawParamIdx = UInt16(page * 8 + strip)
            guard let param = PolyParameterAddress(rawValue: rawParamIdx) else { return nil }

            let magnitude = Int(data2 & 0x3F)
            guard magnitude > 0 else { return nil }
            let signedTicks = ((data2 & 0x40) != 0) ? -magnitude : magnitude

            let currentVal = param.clamp(currentParameterLookup(param))
            let range = param.validRange
            let span = range.upperBound - range.lowerBound

            // 整数边数/拓扑档位参数按精确整数步进，连续物理参数按全量程 1/200 细微游标步进
            let isDiscreteSteps: Bool
            switch param {
            case .temperamentIndex, .arenaTopologyMode, .rotor0Sides, .rotor1Sides, .rotor2Sides, .rotor3Sides, .rotor4Sides, .resonatorBodyKind:
                isDiscreteSteps = true
            default:
                isDiscreteSteps = false
            }

            let delta = isDiscreteSteps ? Double(signedTicks) : (Double(signedTicks) * (span / 200.0))
            return (param, param.clamp(currentVal + delta))
        }

        return nil
    }

    private static func fitFixed7Ascii(_ raw: String) -> String {
        var clean: [Character] = []
        clean.reserveCapacity(7)
        for scalar in raw.unicodeScalars {
            if clean.count >= 7 { break }
            if scalar.value >= 0x20 && scalar.value <= 0x7E {
                clean.append(Character(scalar))
            }
        }
        while clean.count < 7 {
            clean.append(" ")
        }
        return String(clean)
    }
}
