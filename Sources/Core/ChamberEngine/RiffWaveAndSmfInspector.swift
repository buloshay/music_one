import Foundation

/// 【职责说明】：封装对导出的 RIFF WAVE 二进制字节流执行无损 PCM 样本解码后的母带电平、首尾跳变与波峰因数检验报告。
/// 【设计模式】：音频母带质量审计值对象（Decoded WAV Mastering Audit DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），支持在纯 Swift 层独立校验 C++17 导出的 16/24/32-bit `.wav` 真实波形质量。
public struct DecodedWavMasteringAudit: Sendable, Equatable, Codable {
    /// 声道总数（立体声恒为 2）
    public let channelCount: Int
    /// 采样率（Hz）
    public let sampleRateHz: Int
    /// 每样本位深（16、24 或 32）
    public let bitsPerSample: Int
    /// 解码得到的精确立体声采样帧总数
    public let decodedFrameCount: Int
    /// 左声道全段均方根电平（线性幅值）
    public let rmsAmplitudeLeft: Double
    /// 右声道全段均方根电平（线性幅值）
    public let rmsAmplitudeRight: Double
    /// 双声道最大绝对采样峰值 `[0.0, 1.0]`
    public let peakAmplitude: Double
    /// 动态波峰因数（Peak / RMS 的分贝差，健康打击乐通常为 `9 ~ 24 dB`）
    public let crestFactorDecibels: Double
    /// 左声道首帧样本 `L[0]` 与末帧样本 `L[N-1]` 的绝对差值
    public let seamBoundaryJumpLeft: Double
    /// 右声道首帧样本 `R[0]` 与末帧样本 `R[N-1]` 的绝对差值
    public let seamBoundaryJumpRight: Double
    /// 降采样提取的立体声合并峰值包络条（向后兼容预览）
    public let envelopeOverviewBars: [Double]
    /// 左声道独立降采样波形峰值包络条（供双声道磁带示波器上半轴渲染）
    public let leftChannelEnvelopeBars: [Double]
    /// 右声道独立降采样波形峰值包络条（供双声道磁带示波器下半轴镜像渲染）
    public let rightChannelEnvelopeBars: [Double]
}

/// 【职责说明】：描述从标准 SMF Format-1 `.mid` 字节流中反汇编还原出的单条音符矩形块事件（供磁带导出器钢琴卷帘预览与回读验证）。
/// 【设计模式】：MIDI 时间轴音符值对象（Disassembled MIDI Note Event DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），精确保存所在音轨、转子通道、音高、力度及起止 Tick 坐标。
public struct DisassembledMidiNoteSpan: Sendable, Equatable, Codable, Identifiable {
    /// 唯一事件序号键
    public let id: String
    /// 所属 `MTrk` 音轨序号（`1..5` 对应各独立转子轨）
    public let trackIndex: Int
    /// MIDI 通道号（`0..15`）
    public let midiChannel: Int
    /// MIDI 音高编号（`0..127`）
    public let midiNote: Int
    /// 击键力度（`1..127`）
    public let velocity: Int
    /// 起始绝对脉冲位置（Ticks）
    public let startTick: Int
    /// 结束绝对脉冲位置（Ticks）
    public let endTick: Int

    /// 音符持续脉冲长度（Ticks）
    public var durationTicks: Int {
        max(1, endTick - startTick)
    }
}

/// 【职责说明】：在纯 Swift 6 层无损解码校验 16/24-bit PCM 与 32-bit IEEE Float RIFF `.wav` 样本及反汇编 SMF Format-1 多轨 `.mid` 时间轴的二进制检查引擎。
/// 【设计模式】：无状态二进制解码与审计器（Lossless RIFF/SMF Binary Inspector）。
/// 【设计原则】：遵循单一职责原则（SRP），为无缝磁带台 UI 波形/音符卷帘渲染与独立交叉验证提供零外部依赖的纯值工具。
public enum RiffWaveAndSmfInspector {
    /// 【业务意图】：无损解析 RIFF WAVE 二进制数据（支持 PCM 16-bit、24-bit 有符号小端序与 IEEE 32-bit Float），计算真实 RMS、峰值、首尾衔接跳变并提取 `overviewBarCount` 段预览包络。
    /// 【边界条件】：遇到损坏块头、声道数非法或数据截断时显式抛出 `PolyBoxError.serializationFailure`。
    /// 【副作用说明】：纯内存只读解码计算。
    public static func auditRiffWaveAudio(
        _ wavData: Data,
        overviewBarCount: Int = 64
    ) throws -> DecodedWavMasteringAudit {
        guard wavData.count >= 44 else {
            throw PolyBoxError.serializationFailure(
                context: "WAV Audit",
                underlyingDetail: "Data length \(wavData.count) is below 44-byte RIFF WAVE minimum."
            )
        }

        return try wavData.withUnsafeBytes { rawBuffer -> DecodedWavMasteringAudit in
            let ptr = rawBuffer.bindMemory(to: UInt8.self)
            guard readAscii(ptr, offset: 0, length: 4) == "RIFF",
                  readAscii(ptr, offset: 8, length: 4) == "WAVE",
                  readAscii(ptr, offset: 12, length: 4) == "fmt " else {
                throw PolyBoxError.serializationFailure(
                    context: "WAV Chunk Signature",
                    underlyingDetail: "Missing canonical RIFF/WAVE/fmt header markers."
                )
            }

            let audioFormat = Int(readU16LE(ptr, offset: 20))
            let channels = Int(readU16LE(ptr, offset: 22))
            let sampleRate = Int(readU32LE(ptr, offset: 24))
            let bitsPerSample = Int(readU16LE(ptr, offset: 34))

            guard channels == 2, (audioFormat == 1 || audioFormat == 3),
                  (bitsPerSample == 16 || bitsPerSample == 24 || bitsPerSample == 32) else {
                throw PolyBoxError.serializationFailure(
                    context: "WAV Format Tag",
                    underlyingDetail: "Unsupported format=\(audioFormat), channels=\(channels), bits=\(bitsPerSample)."
                )
            }

            // 定位 data 块（兼容标准 16 字节 fmt 块及扩展块偏移）
            let fmtSize = Int(readU32LE(ptr, offset: 16))
            var cursor = 20 + fmtSize
            var dataOffset = -1
            var dataByteLen = 0

            while cursor + 8 <= ptr.count {
                let tag = readAscii(ptr, offset: cursor, length: 4)
                let chunkLen = Int(readU32LE(ptr, offset: cursor + 4))
                if tag == "data" {
                    dataOffset = cursor + 8
                    dataByteLen = chunkLen
                    break
                }
                cursor += 8 + chunkLen + (chunkLen % 2)
            }

            let bytesPerSample = bitsPerSample / 8
            let frameStride = channels * bytesPerSample
            guard dataOffset >= 44, dataOffset + dataByteLen <= ptr.count, frameStride > 0 else {
                throw PolyBoxError.serializationFailure(
                    context: "WAV Data Payload",
                    underlyingDetail: "Truncated or missing PCM data chunk."
                )
            }

            let totalFrames = dataByteLen / frameStride
            guard totalFrames >= 2 else {
                throw PolyBoxError.serializationFailure(
                    context: "WAV Frame Count",
                    underlyingDetail: "Audio stream contains fewer than 2 stereo frames."
                )
            }

            let safeBars = min(max(overviewBarCount, 8), 256)
            var barPeaks = [Double](repeating: 0.0, count: safeBars)
            var leftPeaks = [Double](repeating: 0.0, count: safeBars)
            var rightPeaks = [Double](repeating: 0.0, count: safeBars)
            var sumSqL = 0.0
            var sumSqR = 0.0
            var peak = 0.0
            var firstL = 0.0
            var firstR = 0.0
            var lastL = 0.0
            var lastR = 0.0

            for frame in 0..<totalFrames {
                let base = dataOffset + frame * frameStride
                let sL = decodeSample(ptr, offset: base, bits: bitsPerSample, isFloat: audioFormat == 3)
                let sR = decodeSample(ptr, offset: base + bytesPerSample, bits: bitsPerSample, isFloat: audioFormat == 3)

                if frame == 0 {
                    firstL = sL
                    firstR = sR
                }
                if frame == totalFrames - 1 {
                    lastL = sL
                    lastR = sR
                }

                sumSqL += sL * sL
                sumSqR += sR * sR
                let absL = abs(sL)
                let absR = abs(sR)
                let framePeak = max(absL, absR)
                if framePeak > peak {
                    peak = framePeak
                }
                let barIdx = min(safeBars - 1, (frame * safeBars) / totalFrames)
                if framePeak > barPeaks[barIdx] {
                    barPeaks[barIdx] = framePeak
                }
                if absL > leftPeaks[barIdx] {
                    leftPeaks[barIdx] = absL
                }
                if absR > rightPeaks[barIdx] {
                    rightPeaks[barIdx] = absR
                }
            }

            let invN = 1.0 / Double(totalFrames)
            let rmsL = (sumSqL * invN).squareRoot()
            let rmsR = (sumSqR * invN).squareRoot()
            let avgRms = max(1.0e-9, ((sumSqL + sumSqR) * 0.5 * invN).squareRoot())
            let crestDb = 20.0 * Foundation.log10(max(1.0e-9, peak) / avgRms)

            return DecodedWavMasteringAudit(
                channelCount: channels,
                sampleRateHz: sampleRate,
                bitsPerSample: bitsPerSample,
                decodedFrameCount: totalFrames,
                rmsAmplitudeLeft: rmsL,
                rmsAmplitudeRight: rmsR,
                peakAmplitude: peak,
                crestFactorDecibels: crestDb,
                seamBoundaryJumpLeft: abs(firstL - lastL),
                seamBoundaryJumpRight: abs(firstR - lastR),
                envelopeOverviewBars: barPeaks,
                leftChannelEnvelopeBars: leftPeaks,
                rightChannelEnvelopeBars: rightPeaks
            )
        }
    }

    /// 【业务意图】：按标准大端序 SMF 二进制协议反汇编 Format-1 多轨 `.mid` 数据，提取全部配对完整的转子音符时间轴块。
    /// 【边界条件】：遇到损坏块头时抛出 `PolyBoxError.serializationFailure`。
    /// 【副作用说明】：纯只读内存反汇编，不修改外部状态。
    public static func disassembleMidiNoteTimeline(_ midiData: Data) throws -> [DisassembledMidiNoteSpan] {
        guard midiData.count >= 14 else {
            throw PolyBoxError.serializationFailure(
                context: "SMF Disassembler",
                underlyingDetail: "Buffer shorter than 14-byte MThd header."
            )
        }

        return try midiData.withUnsafeBytes { rawBuf -> [DisassembledMidiNoteSpan] in
            let ptr = rawBuf.bindMemory(to: UInt8.self)
            guard readAscii(ptr, offset: 0, length: 4) == "MThd" else {
                throw PolyBoxError.serializationFailure(
                    context: "SMF Header Magic",
                    underlyingDetail: "Expected MThd chunk signature."
                )
            }

            let headerLen = Int(readU32BE(ptr, offset: 4))
            let numTracks = Int(readU16BE(ptr, offset: 10))
            var cursor = 8 + headerLen
            var completedSpans: [DisassembledMidiNoteSpan] = []
            var spanSeq = 0

            for trk in 0..<numTracks {
                guard cursor + 8 <= ptr.count, readAscii(ptr, offset: cursor, length: 4) == "MTrk" else {
                    throw PolyBoxError.serializationFailure(
                        context: "SMF Track Chunk",
                        underlyingDetail: "Missing MTrk signature at track \(trk)."
                    )
                }
                let trackLen = Int(readU32BE(ptr, offset: cursor + 4))
                let trackEnd = cursor + 8 + trackLen
                guard trackEnd <= ptr.count else {
                    throw PolyBoxError.serializationFailure(
                        context: "SMF Track Bounds",
                        underlyingDetail: "MTrk \(trk) exceeds MIDI data boundary."
                    )
                }

                var pos = cursor + 8
                var absTick = 0
                var runningStatus: UInt8 = 0
                // (channel << 8 | note) -> [(startTick, velocity)]
                var openNotes: [Int: [(Int, Int)]] = [:]

                while pos < trackEnd {
                    let (delta, nextPos) = try readVarLen(ptr, from: pos, limit: trackEnd)
                    pos = nextPos
                    absTick += delta
                    guard pos < trackEnd else { break }

                    var status = ptr[pos]
                    if (status & 0x80) != 0 {
                        pos += 1
                        if status < 0xF0 {
                            runningStatus = status
                        }
                    } else {
                        status = runningStatus
                    }

                    if status == 0xFF {
                        guard pos < trackEnd else { break }
                        pos += 1 // meta type
                        let (metaLen, afterLen) = try readVarLen(ptr, from: pos, limit: trackEnd)
                        pos = min(trackEnd, afterLen + metaLen)
                    } else if status == 0xF0 || status == 0xF7 {
                        let (sysexLen, afterLen) = try readVarLen(ptr, from: pos, limit: trackEnd)
                        pos = min(trackEnd, afterLen + sysexLen)
                    } else {
                        let highNibble = status & 0xF0
                        let chan = Int(status & 0x0F)
                        if highNibble == 0xC0 || highNibble == 0xD0 {
                            pos = min(trackEnd, pos + 1)
                        } else {
                            guard pos + 2 <= trackEnd else { break }
                            let d1 = Int(ptr[pos])
                            let d2 = Int(ptr[pos + 1])
                            pos += 2

                            let key = (chan << 8) | d1
                            if highNibble == 0x90 && d2 > 0 {
                                openNotes[key, default: []].append((absTick, d2))
                            } else if highNibble == 0x80 || (highNibble == 0x90 && d2 == 0) {
                                if var stack = openNotes[key], !stack.isEmpty {
                                    let opened = stack.removeFirst()
                                    openNotes[key] = stack
                                    spanSeq += 1
                                    completedSpans.append(
                                        DisassembledMidiNoteSpan(
                                            id: "midi-span-\(spanSeq)",
                                            trackIndex: trk,
                                            midiChannel: chan,
                                            midiNote: d1,
                                            velocity: opened.1,
                                            startTick: opened.0,
                                            endTick: max(opened.0 + 1, absTick)
                                        )
                                    )
                                }
                            }
                        }
                    }
                }
                cursor = trackEnd
            }

            return completedSpans.sorted { lhs, rhs in
                if lhs.startTick != rhs.startTick { return lhs.startTick < rhs.startTick }
                return lhs.trackIndex < rhs.trackIndex
            }
        }
    }

    private static func readAscii(_ ptr: UnsafeBufferPointer<UInt8>, offset: Int, length: Int) -> String {
        guard offset >= 0 && offset + length <= ptr.count else { return "" }
        return String(decoding: ptr[offset..<(offset + length)], as: UTF8.self)
    }

    private static func readU16LE(_ ptr: UnsafeBufferPointer<UInt8>, offset: Int) -> UInt16 {
        UInt16(ptr[offset]) | (UInt16(ptr[offset + 1]) << 8)
    }

    private static func readU32LE(_ ptr: UnsafeBufferPointer<UInt8>, offset: Int) -> UInt32 {
        UInt32(ptr[offset]) |
        (UInt32(ptr[offset + 1]) << 8) |
        (UInt32(ptr[offset + 2]) << 16) |
        (UInt32(ptr[offset + 3]) << 24)
    }

    private static func readU16BE(_ ptr: UnsafeBufferPointer<UInt8>, offset: Int) -> UInt16 {
        (UInt16(ptr[offset]) << 8) | UInt16(ptr[offset + 1])
    }

    private static func readU32BE(_ ptr: UnsafeBufferPointer<UInt8>, offset: Int) -> UInt32 {
        (UInt32(ptr[offset]) << 24) |
        (UInt32(ptr[offset + 1]) << 16) |
        (UInt32(ptr[offset + 2]) << 8) |
        UInt32(ptr[offset + 3])
    }

    private static func readVarLen(
        _ ptr: UnsafeBufferPointer<UInt8>,
        from start: Int,
        limit: Int
    ) throws -> (value: Int, nextOffset: Int) {
        var acc = 0
        var pos = start
        var bytesRead = 0
        while pos < limit && bytesRead < 4 {
            let b = Int(ptr[pos])
            pos += 1
            bytesRead += 1
            acc = (acc << 7) | (b & 0x7F)
            if (b & 0x80) == 0 {
                return (acc, pos)
            }
        }
        throw PolyBoxError.serializationFailure(
            context: "SMF VLQ",
            underlyingDetail: "Malformed variable-length delta-time near byte \(start)."
        )
    }

    private static func decodeSample(
        _ ptr: UnsafeBufferPointer<UInt8>,
        offset: Int,
        bits: Int,
        isFloat: Bool
    ) -> Double {
        if bits == 16 {
            let u = readU16LE(ptr, offset: offset)
            let s = Int16(bitPattern: u)
            return Double(s) / 32768.0
        } else if bits == 24 {
            let b0 = Int32(ptr[offset])
            let b1 = Int32(ptr[offset + 1]) << 8
            let b2 = Int32(ptr[offset + 2]) << 16
            var combined = b0 | b1 | b2
            if (combined & 0x0080_0000) != 0 {
                combined |= ~0x00FF_FFFF
            }
            return Double(combined) / 8_388_608.0
        } else if isFloat && bits == 32 {
            let u = readU32LE(ptr, offset: offset)
            let f = Float(bitPattern: u)
            return f.isFinite ? Double(f) : 0.0
        }
        return 0.0
    }
}
