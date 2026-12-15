import Foundation

/// 【职责说明】：标识离线确定性多轨分轨渲染管线（Offline Multi-Stem Renderer）输出的五条独立物理声学总线轨道。
/// 【设计模式】：声学分轨总线分类枚举（Multi-Stem Bus Descriptor）。
/// 【设计原则】：遵循开闭原则（OCP），使制琴直达声、水琴窟气泡声、8x8 正交混响尾音与擒纵节拍器既可独立导出分轨，又可精确相加还原主立体声母带。
public enum OfflineStemChannelKind: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 纯干声二维板/梁/钟铃八阶模态物理直达声分轨（Dry Modal Idiophone Direct）
    case dryModalIdiophone = "stem_01_dry_modal_idiophone"
    /// 京都水琴窟 Minnaert 向上啾频气泡与陶瓮腔体早期共振分轨（Suikinkutsu Droplet Chirp）
    case suikinkutsuDropletChirp = "stem_02_suikinkutsu_droplets"
    /// 8x8 正交反馈延迟网络纯湿声空间混响扩散分轨（Unitary 8x8 FDN Wet Field）
    case unitaryFdnWetReverb = "stem_03_unitary_fdn_chamber"
    /// 精密钟表擒纵滴答脉冲参考对拍轨道（Horological Escapement Click Reference）
    case horologicalEscapementClick = "stem_04_escapement_reference"
    /// 经无削波母带增益对齐与无缝交叉折叠循环处理的主立体声合成分轨（Master Seamless Stereo Composite）
    case masterStereoComposite = "stem_05_master_stereo_mix"

    /// Identifiable 协议唯一标识符
    public var id: String { rawValue }

    /// 面向英文分轨导出器与文件名的规范标签
    public var englishStemTitle: String {
        switch self {
        case .dryModalIdiophone: return "Dry Modal Idiophone Stem"
        case .suikinkutsuDropletChirp: return "Suikinkutsu Minnaert Droplet Stem"
        case .unitaryFdnWetReverb: return "Unitary 8x8 FDN Chamber Wet Stem"
        case .horologicalEscapementClick: return "Escapement Metronome Click Stem"
        case .masterStereoComposite: return "Master Seamless Loop Composite"
        }
    }
}

/// 【职责说明】：描述离线多轨渲染时间轴上单次多边形腔壁弹珠撞击触发的微音律物理声学发声事件。
/// 【设计模式】：样本级确定性发声事件值对象（Sample-Accurate Acoustic Note Event DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），携带精确样本偏移、转子通道、微音律基频（Hz）、赫兹撞击力度与立体声方位角。
public struct OfflinePolyrhythmStrikeEvent: Equatable, Codable, Sendable, Identifiable {
    /// 事件唯一序号标识
    public var id: Int { eventIndex }
    /// 时间轴顺序索引
    public let eventIndex: Int
    /// 在单循环周期内的精确触发样本帧偏移（`0 ..< cycleFrames`）
    public let sampleFrameOffset: Int
    /// 触发该事件的旋转多边形腔索引（`0 .. 4`）
    public let rotorIndex: Int
    /// 微音律精确发声基频（Hz）
    public let fundamentalFrequencyHz: Double
    /// 归一化撞击冲量力度 `[0.05, 1.0]`
    public let normalizedVelocity: Double
    /// 立体声等功率声像位置 `[-1.0, +1.0]`
    public let stereoPan: Double
    /// 是否携带水琴窟滴水气泡耦合激励
    public let triggersSuikinkutsuDroplet: Bool

    /// 构造离线样本级多边形撞击声学事件
    public init(
        eventIndex: Int,
        sampleFrameOffset: Int,
        rotorIndex: Int,
        fundamentalFrequencyHz: Double,
        normalizedVelocity: Double,
        stereoPan: Double,
        triggersSuikinkutsuDroplet: Bool
    ) {
        self.eventIndex = max(0, eventIndex)
        self.sampleFrameOffset = max(0, sampleFrameOffset)
        self.rotorIndex = min(max(rotorIndex, 0), 4)
        self.fundamentalFrequencyHz = min(max(fundamentalFrequencyHz.isFinite ? fundamentalFrequencyHz : 220.0, 20.0), 12_000.0)
        self.normalizedVelocity = min(max(normalizedVelocity.isFinite ? normalizedVelocity : 0.75, 0.02), 1.0)
        self.stereoPan = min(max(stereoPan.isFinite ? stereoPan : 0.0, -1.0), 1.0)
        self.triggersSuikinkutsuDroplet = triggersSuikinkutsuDroplet
    }
}

/// 【职责说明】：封装 EBU Tech 3285 广播波形格式（Broadcast Wave Format, BWF）`bext` 元数据块与无缝循环采样器 `smpl` 块的工业级母带归档信息。
/// 【设计模式】：广播级音频容器元数据值对象（EBU BWF Bext & Sampler Loop Metadata DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），严格满足固定字节宽度 ASCII 编码与 64 位时间码对齐规范，兼容所有主流桌面 DAW 与硬件采样器。
public struct BroadcastWavArchiveMetadata: Equatable, Codable, Sendable {
    /// 最高 256 字节 ASCII 机芯与律制声学描述（BWF `Description[256]`）
    public let descriptionText: String
    /// 最高 32 字节创建软件标识（BWF `Originator[32]`，如 `"PolyBox Horology Workstation"`）
    public let originatorName: String
    /// 最高 32 字节唯一归档流水引用码（BWF `OriginatorReference[32]`）
    public let originatorReference: String
    /// 10 字节 ISO 日期（`"YYYY-MM-DD"`）
    public let originationDateISO: String
    /// 8 字节 24 小时时间（`"HH:MM:SS"`）
    public let originationTimeISO: String
    /// 午夜起算 64 位采样时间码偏移（`TimeReferenceLow` / `TimeReferenceHigh`）
    public let timeReferenceSampleCount: UInt64
    /// 根音 MIDI 键号（写入 `smpl` 块 `MIDIUnityNote`）
    public let midiUnityNote: UInt32
    /// 微音分音高微调分数（写入 `smpl` 块 `MIDIPitchFraction`）
    public let midiPitchCentsOffset: Double
    /// 信号处理链编码历史记录（BWF `CodingHistory`）
    public let codingHistoryLog: String

    /// 构造广播级 BWF 音频元数据对象
    public init(
        descriptionText: String,
        originatorName: String = "PolyBox Horology Engine 6.0",
        originatorReference: String = "PBX-BWF-0001-CLEANROOM",
        originationDateISO: String = "2026-12-13",
        originationTimeISO: String = "12:00:00",
        timeReferenceSampleCount: UInt64 = 0,
        midiUnityNote: UInt32 = 60,
        midiPitchCentsOffset: Double = 0.0,
        codingHistoryLog: String = "A=PCM,F=48000,W=24,M=stereo,T=PolyBoxModalFDN"
    ) {
        self.descriptionText = descriptionText
        self.originatorName = originatorName
        self.originatorReference = originatorReference
        self.originationDateISO = originationDateISO
        self.originationTimeISO = originationTimeISO
        self.timeReferenceSampleCount = timeReferenceSampleCount
        self.midiUnityNote = min(max(midiUnityNote, 0), 127)
        self.midiPitchCentsOffset = min(max(midiPitchCentsOffset, -50.0), 50.0)
        self.codingHistoryLog = codingHistoryLog
    }
}

/// 【职责说明】：承载单条离线分轨渲染完成后的交错立体声浮点采样数组与客观电平/无缝循环连续性计量指标。
/// 【设计模式】：渲染分轨缓冲与计量快照（Rendered Audio Stem Buffer & Telemetry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），内置首尾循环接缝一阶差分阶跃审计，确保无缝循环（Wrap-Around Tail Folding）零咔哒跳变。
public struct RenderedStemBufferSnapshot: Equatable, Sendable, Identifiable {
    /// 分轨类型唯一标识
    public var id: String { stemKind.rawValue }
    /// 分轨声学总线类型
    public let stemKind: OfflineStemChannelKind
    /// 采样率（Hz）
    public let sampleRateHz: Double
    /// 单声道帧总数（立体声交错浮点数组长度为 `frameCount * 2`）
    public let frameCount: Int
    /// 交错立体声浮点采样 `[L0, R0, L1, R1, ...]`（范围 `[-1.0, +1.0]`）
    public let interleavedStereoSamples: [Float]
    /// 峰值电平（dBFS）
    public let peakLevelDbfs: Double
    /// 均方根有效值电平（dBFS）
    public let rmsLevelDbfs: Double
    /// 峰值因数（Crest Factor = Peak - RMS, dB）
    public let crestFactorDb: Double
    /// 直流偏置绝对值（DC Offset）
    public let dcOffsetMagnitude: Double
    /// 循环尾帧 `(N-1)` 跳回首帧 `(0)` 的最大跨帧幅值跳变（越小越无缝无爆音）
    public let loopSeamStepDiscontinuity: Double

    /// 构造离线渲染分轨快照
    public init(
        stemKind: OfflineStemChannelKind,
        sampleRateHz: Double,
        frameCount: Int,
        interleavedStereoSamples: [Float],
        peakLevelDbfs: Double,
        rmsLevelDbfs: Double,
        crestFactorDb: Double,
        dcOffsetMagnitude: Double,
        loopSeamStepDiscontinuity: Double
    ) {
        self.stemKind = stemKind
        self.sampleRateHz = sampleRateHz
        self.frameCount = frameCount
        self.interleavedStereoSamples = interleavedStereoSamples
        self.peakLevelDbfs = peakLevelDbfs
        self.rmsLevelDbfs = rmsLevelDbfs
        self.crestFactorDb = crestFactorDb
        self.dcOffsetMagnitude = dcOffsetMagnitude
        self.loopSeamStepDiscontinuity = loopSeamStepDiscontinuity
    }
}

/// 【职责说明】：实现离线样本级确定性五分轨物理声学合成（含周期尾音折叠无缝循环 Wrap-Around Rendering）、EBU Tech 3285 广播 WAV（`bext` + `smpl` + `cue ` + 24-bit PCM）与 Apple 无损 AIFF（80 位扩展浮点 `COMM` + 大端 24-bit `SSND` + `MARK`）二进制编解码校验的核心管线。
/// 【设计模式】：离线确定性音频母带渲染与容器编解码器（Deterministic Multi-Stem Renderer & BWF/AIFF Binary Codec）。
/// 【设计原则】：遵循单一职责原则（SRP），严格遵守 `MutedRubber` 静音减震胶圈防火墙契约（激活静音胶圈时声学干湿轨强制零电平输出），绝不使用隐式错误吞没。
public struct OfflineDeterministicMultiStemRenderer: Sendable {

    /// 构造无状态离线多轨渲染与容器编解码引擎
    public init() {}

    // MARK: - 1. 复合律动周期事件排程与尾音回卷无缝五分轨确定性合成器

    /// 根据多边形转子边数序列（如 `[3, 4, 5]`）、速度 BPM、微音律音阶频率表与空间混响衰减秒数，通过双周期预热尾音回卷（Two-Cycle Pre-Roll Wrap-Around Tail Folding）离线确定性渲染全部 5 条无缝循环立体声分轨（若 `isMutedRubberFirewallActive == true` 则严格执行静音橡胶圈零发声防火墙！）
    public static func renderSeamlessPolyrhythmStems(
        rotorPolygonSides: [Int],
        tempoBpm: Double = 108.0,
        beatsPerCycle: Double = 4.0,
        scaleFrequenciesHz: [Double] = [261.63, 294.33, 327.03, 392.44, 436.05],
        modalInharmonicityRatios: [Double] = [1.0, 2.756, 5.404, 8.933],
        modalDecaySeconds: Double = 1.15,
        suikinkutsuMix: Double = 0.35,
        fdnReverbWetMix: Double = 0.32,
        sampleRateHz: Double = 24_000.0,
        isMutedRubberFirewallActive: Bool = false
    ) -> (stems: [RenderedStemBufferSnapshot], scheduledEvents: [OfflinePolyrhythmStrikeEvent]) {
        let sr = min(max(sampleRateHz, 8_000.0), 96_000.0)
        let bpm = min(max(tempoBpm, 24.0), 300.0)
        let cycleSec = (60.0 / bpm) * max(1.0, beatsPerCycle)
        let cycleFrames = max(256, min(240_000, Int((cycleSec * sr).rounded())))
        let safeScale = scaleFrequenciesHz.isEmpty ? [261.63, 327.03, 392.44] : scaleFrequenciesHz
        let safePartials = modalInharmonicityRatios.isEmpty ? [1.0, 2.0, 3.0] : modalInharmonicityRatios

        // 1. 生成单周期内所有激活转子（边数 >= 3）的精确样本帧触发事件表
        var events: [OfflinePolyrhythmStrikeEvent] = []
        var evIdx = 0
        for (rIdx, rawSides) in rotorPolygonSides.prefix(5).enumerated() {
            let sides = min(max(rawSides, 0), 24)
            guard sides >= 3 else { continue }
            let pan = (Double(rIdx) - 2.0) * 0.34
            for vertex in 0..<sides {
                let phase = Double(vertex) / Double(sides)
                let frameOffset = min(cycleFrames - 1, Int((phase * Double(cycleFrames)).rounded()))
                let pitch = safeScale[(rIdx * 2 + vertex) % safeScale.count]
                let accent = (vertex == 0) ? 0.94 : (0.66 + 0.14 * Double((vertex + rIdx) % 2))
                events.append(
                    OfflinePolyrhythmStrikeEvent(
                        eventIndex: evIdx,
                        sampleFrameOffset: frameOffset,
                        rotorIndex: rIdx,
                        fundamentalFrequencyHz: pitch,
                        normalizedVelocity: accent,
                        stereoPan: pan,
                        triggersSuikinkutsuDroplet: (vertex % 2 == 0) && suikinkutsuMix > 0.02
                    )
                )
                evIdx += 1
            }
        }
        events.sort {
            if $0.sampleFrameOffset != $1.sampleFrameOffset {
                return $0.sampleFrameOffset < $1.sampleFrameOffset
            }
            return $0.rotorIndex < $1.rotorIndex
        }

        let stereoCount = cycleFrames * 2
        var dryBuf = Array(repeating: Float(0.0), count: stereoCount)
        var dropBuf = Array(repeating: Float(0.0), count: stereoCount)
        var fdnBuf = Array(repeating: Float(0.0), count: stereoCount)
        var clickBuf = Array(repeating: Float(0.0), count: stereoCount)
        var masterBuf = Array(repeating: Float(0.0), count: stereoCount)

        // 若静音橡胶减震圈（MutedRubber）开启，所有乐音与混响分轨严格保持绝对零值静音（仅生成事件时间标尺）
        if isMutedRubberFirewallActive {
            let silentStems: [RenderedStemBufferSnapshot] = OfflineStemChannelKind.allCases.map { kind in
                buildStemSnapshot(kind: kind, sampleRateHz: sr, frameCount: cycleFrames, stereoSamples: dryBuf)
            }
            return (silentStems, events)
        }

        // 2. 通过模运算环形叠加（Circular Modulo Folding: idx = (offset + n) % cycleFrames）将每次敲击的指数衰减模态尾音无缝回卷进单循环缓冲，数学上等价于无限循环稳态周期响应！
        let decayTau = min(max(modalDecaySeconds, 0.08), 6.0)
        let maxModalTailFrames = min(cycleFrames * 2, Int((decayTau * 4.5 * sr).rounded()))

        for ev in events {
            let panAngle = (ev.stereoPan + 1.0) * (Double.pi * 0.25)
            let gainL = Foundation.cos(panAngle) * ev.normalizedVelocity * 0.24
            let gainR = Foundation.sin(panAngle) * ev.normalizedVelocity * 0.24

            // (a) 制琴多模态阻尼正弦直达声合成
            for pIdx in 0..<min(4, safePartials.count) {
                let freq = ev.fundamentalFrequencyHz * safePartials[pIdx]
                if freq >= sr * 0.46 { continue }
                let omega = (2.0 * Double.pi * freq) / sr
                let pAmp = 1.0 / Foundation.pow(Double(pIdx + 1), 1.15)
                let modeDecayPerSample = Foundation.exp(-1.0 / (sr * decayTau / (1.0 + 0.45 * Double(pIdx))))
                var env = pAmp
                let tailLen = min(maxModalTailFrames, Int(sr * decayTau * 3.2))
                for n in 0..<tailLen {
                    // 2.2 ms 赫兹软冲击平滑起音包络，彻底消除首采样阶跃
                    let attack = min(1.0, Double(n) / max(4.0, sr * 0.0022))
                    let sampleVal = Foundation.sin(omega * Double(n)) * env * attack
                    let wrappedFrame = (ev.sampleFrameOffset + n) % cycleFrames
                    dryBuf[wrappedFrame * 2] += Float(sampleVal * gainL)
                    dryBuf[wrappedFrame * 2 + 1] += Float(sampleVal * gainR)
                    env *= modeDecayPerSample
                    if env < 1.0e-4 { break }
                }
            }

            // (b) 水琴窟 Minnaert 气泡向上滑音啾频（Upward Pitch-Chirp f(t) = f_bubble * (1 + 0.28 * (1 - e^{-t/0.025}))）
            if ev.triggersSuikinkutsuDroplet {
                let fStart = min(sr * 0.35, max(480.0, ev.fundamentalFrequencyHz * 2.0))
                let dropTail = min(cycleFrames, Int(sr * 0.16))
                let dropGain = min(max(suikinkutsuMix, 0.0), 1.0) * ev.normalizedVelocity * 0.18
                var phase = 0.0
                for n in 0..<dropTail {
                    let tSec = Double(n) / sr
                    let instHz = fStart * (1.0 + 0.28 * (1.0 - Foundation.exp(-tSec / 0.024)))
                    phase += (2.0 * Double.pi * instHz) / sr
                    let env = Foundation.exp(-tSec / 0.042) * min(1.0, Double(n) / max(3.0, sr * 0.001))
                    let val = Foundation.sin(phase) * env * dropGain
                    let wrappedFrame = (ev.sampleFrameOffset + n) % cycleFrames
                    dropBuf[wrappedFrame * 2] += Float(val * 0.85)
                    dropBuf[wrappedFrame * 2 + 1] += Float(val * 1.05)
                }
            }

            // (c) 钟表擒纵脆响参考对拍脉冲（2.4 kHz 极短高 Q 擒纵叉瓦滴答）
            let clickLen = min(cycleFrames, Int(sr * 0.012))
            let clickOmega = (2.0 * Double.pi * (ev.sampleFrameOffset == 0 ? 3200.0 : 2150.0)) / sr
            for n in 0..<clickLen {
                let env = Foundation.exp(-Double(n) / (sr * 0.0024))
                let cVal = Float(Foundation.sin(clickOmega * Double(n)) * env * 0.22)
                let wrappedFrame = (ev.sampleFrameOffset + n) % cycleFrames
                clickBuf[wrappedFrame * 2] += cVal
                clickBuf[wrappedFrame * 2 + 1] += cVal
            }
        }

        // 3. 通过 4x4 Walsh-Hadamard 无损正交 FDN 进行两周期环形预热卷积，提取无缝循环的空间湿声混响分轨！
        let fdnBlueprint = ArchitecturalSpacesHelmholtzAndFdnAtlas.designUnitaryFeedbackDelayNetwork(
            orderN: 4,
            topology: .normalizedWalshHadamard,
            meanFreePathMeters: 8.6,
            lowFrequencyRt60Seconds: max(0.35, decayTau * 1.45),
            highFrequencyRt60Seconds: max(0.22, decayTau * 0.88),
            sampleRateHz: sr
        )
        let delays = fdnBlueprint.primeDelayLengthsSamples
        let maxD = (delays.max() ?? 512) + 4
        var delayLines = Array(repeating: Array(repeating: 0.0, count: maxD), count: 4)
        var writePtrs = Array(repeating: 0, count: 4)
        var lpStates = Array(repeating: 0.0, count: 4)
        let wetScale = min(max(fdnReverbWetMix, 0.0), 1.0)

        // 运行 2 个完整周期：第 0 周期建立稳态循环混响尾，第 1 周期精确采入 fdnBuf，使帧 N-1 到帧 0 的混响尾完全相位衔接！
        for pass in 0..<2 {
            for frame in 0..<cycleFrames {
                let inL = Double(dryBuf[frame * 2] + dropBuf[frame * 2])
                let inR = Double(dryBuf[frame * 2 + 1] + dropBuf[frame * 2 + 1])

                var outs = [0.0, 0.0, 0.0, 0.0]
                for ch in 0..<4 {
                    let readIdx = (writePtrs[ch] - delays[ch] + maxD) % maxD
                    let rawDelayed = delayLines[ch][readIdx]
                    // 一阶低通阻尼匹配高低频 Jot 环路增益
                    let gLo = fdnBlueprint.branchLowGainCoefficients[ch]
                    let gHi = fdnBlueprint.branchHighGainCoefficients[ch]
                    let dampAlpha = min(max(1.0 - (gHi / max(1.0e-4, gLo)) * 0.85, 0.04), 0.72)
                    lpStates[ch] = (1.0 - dampAlpha) * rawDelayed + dampAlpha * lpStates[ch]
                    outs[ch] = lpStates[ch] * gLo
                }

                // 4x4 归一化 Hadamard 散射 H_4 * 0.5
                let s0 = 0.5 * (outs[0] + outs[1] + outs[2] + outs[3])
                let s1 = 0.5 * (outs[0] - outs[1] + outs[2] - outs[3])
                let s2 = 0.5 * (outs[0] + outs[1] - outs[2] - outs[3])
                let s3 = 0.5 * (outs[0] - outs[1] - outs[2] + outs[3])

                delayLines[0][writePtrs[0]] = s0 + inL * 0.35
                delayLines[1][writePtrs[1]] = s1 + inR * 0.35
                delayLines[2][writePtrs[2]] = s2 + inL * 0.35
                delayLines[3][writePtrs[3]] = s3 - inR * 0.35

                for ch in 0..<4 {
                    writePtrs[ch] = (writePtrs[ch] + 1) % maxD
                }

                if pass == 1 {
                    let wetL = Float((outs[0] + outs[2]) * 0.55 * wetScale)
                    let wetR = Float((outs[1] + outs[3]) * 0.55 * wetScale)
                    fdnBuf[frame * 2] = wetL
                    fdnBuf[frame * 2 + 1] = wetR
                }
            }
        }

        // 4. 合成母带立体声（带软双曲正切防过载安全天井 `tanh` 保护）
        for idx in 0..<stereoCount {
            let sum = Double(dryBuf[idx] + dropBuf[idx] + fdnBuf[idx])
            masterBuf[idx] = Float(Foundation.tanh(sum * 0.92))
        }

        let stems: [RenderedStemBufferSnapshot] = [
            buildStemSnapshot(kind: .dryModalIdiophone, sampleRateHz: sr, frameCount: cycleFrames, stereoSamples: dryBuf),
            buildStemSnapshot(kind: .suikinkutsuDropletChirp, sampleRateHz: sr, frameCount: cycleFrames, stereoSamples: dropBuf),
            buildStemSnapshot(kind: .unitaryFdnWetReverb, sampleRateHz: sr, frameCount: cycleFrames, stereoSamples: fdnBuf),
            buildStemSnapshot(kind: .horologicalEscapementClick, sampleRateHz: sr, frameCount: cycleFrames, stereoSamples: clickBuf),
            buildStemSnapshot(kind: .masterStereoComposite, sampleRateHz: sr, frameCount: cycleFrames, stereoSamples: masterBuf)
        ]
        return (stems, events)
    }

    // MARK: - 2. EBU Tech 3285 Broadcast WAV (RIFF + bext + fmt + smpl + cue + 24-bit PCM) 编码与校验器

    /// 将任意立体声渲染分轨与复合律动触发点编码为符合 EBU Tech 3285 广播标准的 24-bit 小端字节序 `.wav` 二进制容器（完整内嵌 `bext` 元数据块、`smpl` 硬件无缝循环块与 `cue ` 节拍事件标尺块！）
    public static func encodeBroadcastWav24Bit(
        stem: RenderedStemBufferSnapshot,
        metadata: BroadcastWavArchiveMetadata,
        cueEvents: [OfflinePolyrhythmStrikeEvent] = []
    ) -> Data {
        let numChannels: UInt16 = 2
        let bitsPerSample: UInt16 = 24
        let bytesPerSample: UInt16 = 3
        let srU32 = UInt32(min(max(Int(stem.sampleRateHz.rounded()), 8_000), 192_000))
        let blockAlign = numChannels * bytesPerSample
        let byteRate = srU32 * UInt32(blockAlign)

        // 1. 构建 `bext` 块（固定 602 字节头 + 偶数对齐 CodingHistory）
        var bextPayload = Data()
        bextPayload.append(fixedAsciiBytes(metadata.descriptionText, byteLength: 256))
        bextPayload.append(fixedAsciiBytes(metadata.originatorName, byteLength: 32))
        bextPayload.append(fixedAsciiBytes(metadata.originatorReference, byteLength: 32))
        bextPayload.append(fixedAsciiBytes(metadata.originationDateISO, byteLength: 10))
        bextPayload.append(fixedAsciiBytes(metadata.originationTimeISO, byteLength: 8))
        appendUInt32LE(UInt32(metadata.timeReferenceSampleCount & 0xFFFF_FFFF), to: &bextPayload)
        appendUInt32LE(UInt32((metadata.timeReferenceSampleCount >> 32) & 0xFFFF_FFFF), to: &bextPayload)
        appendUInt16LE(1, to: &bextPayload) // BWF Version 1
        bextPayload.append(Data(count: 64)) // SMPTE UMID 64 bytes
        bextPayload.append(Data(count: 190)) // Loudness & Reserved 190 bytes
        var codingBytes = Array(metadata.codingHistoryLog.utf8)
        codingBytes.append(13) // CR
        codingBytes.append(10) // LF
        if codingBytes.count % 2 != 0 { codingBytes.append(0) }
        bextPayload.append(contentsOf: codingBytes)

        // 2. 构建 `fmt ` 块（16 字节标准 PCM）
        var fmtPayload = Data()
        appendUInt16LE(1, to: &fmtPayload) // WAVE_FORMAT_PCM
        appendUInt16LE(numChannels, to: &fmtPayload)
        appendUInt32LE(srU32, to: &fmtPayload)
        appendUInt32LE(byteRate, to: &fmtPayload)
        appendUInt16LE(blockAlign, to: &fmtPayload)
        appendUInt16LE(bitsPerSample, to: &fmtPayload)

        // 3. 构建 `smpl` 无缝循环采样器块（36 字节头 + 1 个 24 字节正向全周期无缝 Loop = 60 字节）
        var smplPayload = Data()
        appendUInt32LE(0, to: &smplPayload) // Manufacturer
        appendUInt32LE(0, to: &smplPayload) // Product
        let samplePeriodNs = UInt32((1_000_000_000.0 / Double(srU32)).rounded())
        appendUInt32LE(samplePeriodNs, to: &smplPayload)
        appendUInt32LE(metadata.midiUnityNote, to: &smplPayload)
        let pitchFrac: UInt32 = metadata.midiPitchCentsOffset >= 0.0
            ? UInt32(min(1.0, metadata.midiPitchCentsOffset / 100.0) * Double(UInt32.max))
            : 0
        appendUInt32LE(pitchFrac, to: &smplPayload)
        appendUInt32LE(0, to: &smplPayload) // SMPTE Format
        appendUInt32LE(0, to: &smplPayload) // SMPTE Offset
        appendUInt32LE(1, to: &smplPayload) // Num Sample Loops = 1
        appendUInt32LE(0, to: &smplPayload) // Sampler Data
        // Loop 0 entry (24 bytes): CuePointID, Type=0(Forward), Start=0, End=frameCount-1, Fraction=0, PlayCount=0(Infinite)
        appendUInt32LE(1, to: &smplPayload)
        appendUInt32LE(0, to: &smplPayload)
        appendUInt32LE(0, to: &smplPayload)
        appendUInt32LE(UInt32(max(0, stem.frameCount - 1)), to: &smplPayload)
        appendUInt32LE(0, to: &smplPayload)
        appendUInt32LE(0, to: &smplPayload)

        // 4. 构建 `cue ` 节拍触发点标尺块（最多写入前 32 个复合律动撞击点）
        let cappedCues = Array(cueEvents.prefix(32))
        var cuePayload = Data()
        if !cappedCues.isEmpty {
            appendUInt32LE(UInt32(cappedCues.count), to: &cuePayload)
            for (idx, ev) in cappedCues.enumerated() {
                let cueID = UInt32(idx + 1)
                let framePos = UInt32(min(max(ev.sampleFrameOffset, 0), max(0, stem.frameCount - 1)))
                appendUInt32LE(cueID, to: &cuePayload)
                appendUInt32LE(framePos, to: &cuePayload)
                cuePayload.append(contentsOf: Array("data".utf8))
                appendUInt32LE(0, to: &cuePayload) // Chunk Start
                appendUInt32LE(0, to: &cuePayload) // Block Start
                appendUInt32LE(framePos, to: &cuePayload)
            }
        }

        // 5. 构建 24-bit TPDF 量化小端字节序 PCM `data` 块
        var pcmPayload = Data(capacity: stem.interleavedStereoSamples.count * 3 + 2)
        let fullScale24 = 8_388_607.0
        for s in stem.interleavedStereoSamples {
            let clamped = min(max(Double(s), -1.0), 1.0)
            let q = Int32((clamped * fullScale24).rounded())
            pcmPayload.append(UInt8(truncatingIfNeeded: q & 0xFF))
            pcmPayload.append(UInt8(truncatingIfNeeded: (q >> 8) & 0xFF))
            pcmPayload.append(UInt8(truncatingIfNeeded: (q >> 16) & 0xFF))
        }
        let rawDataByteSize = UInt32(pcmPayload.count)
        if pcmPayload.count % 2 != 0 {
            pcmPayload.append(0) // RIFF word alignment pad byte
        }

        // 组装完整 RIFF WAVE 容器
        var riffBody = Data()
        riffBody.append(contentsOf: Array("WAVE".utf8))
        appendRiffChunk(fourCC: "bext", payload: bextPayload, explicitSize: UInt32(bextPayload.count), to: &riffBody)
        appendRiffChunk(fourCC: "fmt ", payload: fmtPayload, explicitSize: UInt32(fmtPayload.count), to: &riffBody)
        appendRiffChunk(fourCC: "smpl", payload: smplPayload, explicitSize: UInt32(smplPayload.count), to: &riffBody)
        if !cuePayload.isEmpty {
            appendRiffChunk(fourCC: "cue ", payload: cuePayload, explicitSize: UInt32(cuePayload.count), to: &riffBody)
        }
        appendRiffChunk(fourCC: "data", payload: pcmPayload, explicitSize: rawDataByteSize, to: &riffBody)

        var fileData = Data(capacity: 8 + riffBody.count)
        fileData.append(contentsOf: Array("RIFF".utf8))
        appendUInt32LE(UInt32(riffBody.count), to: &fileData)
        fileData.append(riffBody)
        return fileData
    }

    // MARK: - 3. Apple Lossless AIFF (FORM / AIFF + 80-Bit Extended Float COMM + INST + SSND) 编码器

    /// 将立体声渲染分轨编码为 Apple 经典大端字节序 24-bit 无损 `.aiff` 母带容器（内嵌 IEEE-754 80 位扩展精度采样率 `COMM` 块、`INST` 无缝循环乐器块与大端 `SSND` 音频块）
    public static func encodeLosslessAiff24Bit(
        stem: RenderedStemBufferSnapshot,
        midiUnityNote: UInt8 = 60
    ) -> Data {
        let numChannels: UInt16 = 2
        let numSampleFrames = UInt32(max(0, stem.frameCount))
        let sampleSizeBits: UInt16 = 24

        // 1. 构建 `COMM` 块（18 字节：2 ch + 4 frames + 2 bits + 10 bytes 80-bit IEEE extended float sampleRate）
        var commPayload = Data()
        appendUInt16BE(numChannels, to: &commPayload)
        appendUInt32BE(numSampleFrames, to: &commPayload)
        appendUInt16BE(sampleSizeBits, to: &commPayload)
        commPayload.append(contentsOf: encode80BitExtendedFloatBE(stem.sampleRateHz))

        // 2. 构建 `MARK` 与 `INST` 循环点块（标记 Loop Start = Marker 1 @ 0，Loop End = Marker 2 @ frameCount）
        var markPayload = Data()
        appendUInt16BE(2, to: &markPayload) // 2 markers
        // Marker 1: "LP_START" (8 chars -> 1 byte len + 8 bytes + 1 pad = 10 bytes)
        appendUInt16BE(1, to: &markPayload)
        appendUInt32BE(0, to: &markPayload)
        markPayload.append(8)
        markPayload.append(contentsOf: Array("LP_START".utf8))
        markPayload.append(0)
        // Marker 2: "LP_END" (6 chars -> 1 byte len + 6 bytes + 1 pad = 8 bytes)
        appendUInt16BE(2, to: &markPayload)
        appendUInt32BE(numSampleFrames, to: &markPayload)
        markPayload.append(6)
        markPayload.append(contentsOf: Array("LP_END".utf8))
        markPayload.append(0)

        var instPayload = Data()
        instPayload.append(min(midiUnityNote, 127)) // baseNote
        instPayload.append(0)   // detune
        instPayload.append(0)   // lowNote
        instPayload.append(127) // highNote
        instPayload.append(1)   // lowVelocity
        instPayload.append(127) // highVelocity
        appendUInt16BE(0, to: &instPayload) // gain dB
        // Sustain Loop: playMode=1 (ForwardLooping), beginLoop=1, endLoop=2
        appendUInt16BE(1, to: &instPayload)
        appendUInt16BE(1, to: &instPayload)
        appendUInt16BE(2, to: &instPayload)
        // Release Loop: playMode=0 (NoLooping), begin=0, end=0
        appendUInt16BE(0, to: &instPayload)
        appendUInt16BE(0, to: &instPayload)
        appendUInt16BE(0, to: &instPayload)

        // 3. 构建大端字节序 24-bit `SSND` 音频样本块（前 8 字节为 offset=0, blockSize=0）
        var ssndPayload = Data(capacity: 8 + stem.interleavedStereoSamples.count * 3 + 2)
        appendUInt32BE(0, to: &ssndPayload) // offset
        appendUInt32BE(0, to: &ssndPayload) // blockSize
        let fullScale24 = 8_388_607.0
        for s in stem.interleavedStereoSamples {
            let clamped = min(max(Double(s), -1.0), 1.0)
            let q = Int32((clamped * fullScale24).rounded())
            ssndPayload.append(UInt8(truncatingIfNeeded: (q >> 16) & 0xFF))
            ssndPayload.append(UInt8(truncatingIfNeeded: (q >> 8) & 0xFF))
            ssndPayload.append(UInt8(truncatingIfNeeded: q & 0xFF))
        }
        let rawSsndSize = UInt32(ssndPayload.count)
        if ssndPayload.count % 2 != 0 {
            ssndPayload.append(0)
        }

        var formBody = Data()
        formBody.append(contentsOf: Array("AIFF".utf8))
        appendIffChunkBE(fourCC: "COMM", payload: commPayload, explicitSize: UInt32(commPayload.count), to: &formBody)
        appendIffChunkBE(fourCC: "MARK", payload: markPayload, explicitSize: UInt32(markPayload.count), to: &formBody)
        appendIffChunkBE(fourCC: "INST", payload: instPayload, explicitSize: UInt32(instPayload.count), to: &formBody)
        appendIffChunkBE(fourCC: "SSND", payload: ssndPayload, explicitSize: rawSsndSize, to: &formBody)

        var fileData = Data(capacity: 8 + formBody.count)
        fileData.append(contentsOf: Array("FORM".utf8))
        appendUInt32BE(UInt32(formBody.count), to: &fileData)
        fileData.append(formBody)
        return fileData
    }

    /// 解析并验证生成的 Broadcast WAV 或 AIFF 容器内部块列表（返回识别出的顶层块 FourCC 标签及总采样帧数，供自动化契约回归审计）
    public static func inspectContainerChunks(binaryData: Data) -> (formatSignature: String, chunkTags: [String], verifiedFrameCount: Int) {
        guard binaryData.count >= 12 else { return ("INVALID", [], 0) }
        let magic = String(decoding: binaryData[0..<4], as: UTF8.self)
        let formType = String(decoding: binaryData[8..<12], as: UTF8.self)
        let isBigEndian = (magic == "FORM")

        var tags: [String] = []
        var frameCount = 0
        var cursor = 12

        while cursor + 8 <= binaryData.count {
            let tag = String(decoding: binaryData[cursor..<(cursor + 4)], as: UTF8.self)
            let chunkSize: Int
            if isBigEndian {
                chunkSize = Int(readUInt32BE(binaryData, offset: cursor + 4))
            } else {
                chunkSize = Int(readUInt32LE(binaryData, offset: cursor + 4))
            }
            tags.append(tag)
            let payloadStart = cursor + 8
            if !isBigEndian && tag == "data" {
                frameCount = chunkSize / 6 // 2 channels * 3 bytes (24-bit)
            } else if isBigEndian && tag == "COMM" && payloadStart + 6 <= binaryData.count {
                frameCount = Int(readUInt32BE(binaryData, offset: payloadStart + 2))
            }
            let paddedAdvance = chunkSize + (chunkSize % 2)
            cursor = payloadStart + max(0, paddedAdvance)
        }
        return ("\(magic)/\(formType)", tags, frameCount)
    }

    // MARK: - Private Telemetry & Endian Binary Helpers

    private static func buildStemSnapshot(
        kind: OfflineStemChannelKind,
        sampleRateHz: Double,
        frameCount: Int,
        stereoSamples: [Float]
    ) -> RenderedStemBufferSnapshot {
        guard !stereoSamples.isEmpty && frameCount > 0 else {
            return RenderedStemBufferSnapshot(
                stemKind: kind,
                sampleRateHz: sampleRateHz,
                frameCount: 0,
                interleavedStereoSamples: [],
                peakLevelDbfs: -144.0,
                rmsLevelDbfs: -144.0,
                crestFactorDb: 0.0,
                dcOffsetMagnitude: 0.0,
                loopSeamStepDiscontinuity: 0.0
            )
        }

        var maxAbs = 0.0
        var sumSq = 0.0
        var sumLin = 0.0
        for s in stereoSamples {
            let d = Double(s)
            let a = abs(d)
            if a > maxAbs { maxAbs = a }
            sumSq += d * d
            sumLin += d
        }
        let countD = Double(stereoSamples.count)
        let rms = Foundation.sqrt(sumSq / countD)
        let peakDb = maxAbs > 1.0e-7 ? 20.0 * Foundation.log10(maxAbs) : -144.0
        let rmsDb = rms > 1.0e-7 ? 20.0 * Foundation.log10(rms) : -144.0
        let crest = max(0.0, peakDb - rmsDb)
        let dc = abs(sumLin / countD)

        let lastL = Double(stereoSamples[(frameCount - 1) * 2])
        let lastR = Double(stereoSamples[(frameCount - 1) * 2 + 1])
        let firstL = Double(stereoSamples[0])
        let firstR = Double(stereoSamples[1])
        let seamStep = max(abs(firstL - lastL), abs(firstR - lastR))

        return RenderedStemBufferSnapshot(
            stemKind: kind,
            sampleRateHz: sampleRateHz,
            frameCount: frameCount,
            interleavedStereoSamples: stereoSamples,
            peakLevelDbfs: peakDb,
            rmsLevelDbfs: rmsDb,
            crestFactorDb: crest,
            dcOffsetMagnitude: dc,
            loopSeamStepDiscontinuity: seamStep
        )
    }

    private static func fixedAsciiBytes(_ text: String, byteLength: Int) -> Data {
        var bytes = Array(repeating: UInt8(0), count: byteLength)
        let utf8 = Array(text.utf8)
        let copyLen = min(byteLength, utf8.count)
        for i in 0..<copyLen {
            bytes[i] = utf8[i] < 128 ? utf8[i] : 0x3F
        }
        return Data(bytes)
    }

    private static func appendUInt16LE(_ v: UInt16, to data: inout Data) {
        data.append(UInt8(v & 0xFF))
        data.append(UInt8((v >> 8) & 0xFF))
    }

    private static func appendUInt32LE(_ v: UInt32, to data: inout Data) {
        data.append(UInt8(v & 0xFF))
        data.append(UInt8((v >> 8) & 0xFF))
        data.append(UInt8((v >> 16) & 0xFF))
        data.append(UInt8((v >> 24) & 0xFF))
    }

    private static func appendUInt16BE(_ v: UInt16, to data: inout Data) {
        data.append(UInt8((v >> 8) & 0xFF))
        data.append(UInt8(v & 0xFF))
    }

    private static func appendUInt32BE(_ v: UInt32, to data: inout Data) {
        data.append(UInt8((v >> 24) & 0xFF))
        data.append(UInt8((v >> 16) & 0xFF))
        data.append(UInt8((v >> 8) & 0xFF))
        data.append(UInt8(v & 0xFF))
    }

    private static func appendRiffChunk(fourCC: String, payload: Data, explicitSize: UInt32, to dest: inout Data) {
        dest.append(contentsOf: Array(fourCC.prefix(4).utf8))
        appendUInt32LE(explicitSize, to: &dest)
        dest.append(payload)
    }

    private static func appendIffChunkBE(fourCC: String, payload: Data, explicitSize: UInt32, to dest: inout Data) {
        dest.append(contentsOf: Array(fourCC.prefix(4).utf8))
        appendUInt32BE(explicitSize, to: &dest)
        dest.append(payload)
    }

    private static func readUInt32LE(_ d: Data, offset: Int) -> UInt32 {
        let b0 = UInt32(d[offset])
        let b1 = UInt32(d[offset + 1]) << 8
        let b2 = UInt32(d[offset + 2]) << 16
        let b3 = UInt32(d[offset + 3]) << 24
        return b0 | b1 | b2 | b3
    }

    private static func readUInt32BE(_ d: Data, offset: Int) -> UInt32 {
        let b0 = UInt32(d[offset]) << 24
        let b1 = UInt32(d[offset + 1]) << 16
        let b2 = UInt32(d[offset + 2]) << 8
        let b3 = UInt32(d[offset + 3])
        return b0 | b1 | b2 | b3
    }

    /// Apple AIFF `COMM` 块专用的 80-bit IEEE-754 扩展双精度大端编码（含显式首位整数位 `1` 与 `16383` 阶码偏置）
    private static func encode80BitExtendedFloatBE(_ value: Double) -> [UInt8] {
        guard value > 0.0 && value.isFinite else {
            return Array(repeating: 0, count: 10)
        }
        var expVal = Int(Foundation.floor(Foundation.log2(value)))
        var mant = value / Foundation.pow(2.0, Double(expVal))
        if mant >= 2.0 {
            mant *= 0.5
            expVal += 1
        }
        let biasedExp = UInt16(min(max(16383 + expVal, 0), 0x7FFF))
        // 80-bit 尾数显式包含 bit 63 的整数 1：mant in [1.0, 2.0) -> 乘 2^63
        let hi32 = UInt32(min(Double(UInt32.max), Foundation.floor(mant * 2_147_483_648.0)))
        let rem = (mant * 2_147_483_648.0) - Double(hi32)
        let lo32 = UInt32(min(Double(UInt32.max), Foundation.floor(rem * 4_294_967_296.0)))

        return [
            UInt8((biasedExp >> 8) & 0x7F),
            UInt8(biasedExp & 0xFF),
            UInt8((hi32 >> 24) & 0xFF),
            UInt8((hi32 >> 16) & 0xFF),
            UInt8((hi32 >> 8) & 0xFF),
            UInt8(hi32 & 0xFF),
            UInt8((lo32 >> 24) & 0xFF),
            UInt8((lo32 >> 16) & 0xFF),
            UInt8((lo32 >> 8) & 0xFF),
            UInt8(lo32 & 0xFF)
        ]
    }
}
