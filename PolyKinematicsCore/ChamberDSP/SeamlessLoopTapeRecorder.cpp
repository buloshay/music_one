#include "SeamlessLoopTapeRecorder.hpp"
#include "../Public/HarmonicScaleTable.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>

namespace polybox::engine {

namespace {
    inline void appendLittleEndianU16(std::vector<uint8_t>& buf, uint16_t v) {
        buf.push_back(static_cast<uint8_t>(v & 0xFFu));
        buf.push_back(static_cast<uint8_t>((v >> 8u) & 0xFFu));
    }

    inline void appendLittleEndianU32(std::vector<uint8_t>& buf, uint32_t v) {
        buf.push_back(static_cast<uint8_t>(v & 0xFFu));
        buf.push_back(static_cast<uint8_t>((v >> 8u) & 0xFFu));
        buf.push_back(static_cast<uint8_t>((v >> 16u) & 0xFFu));
        buf.push_back(static_cast<uint8_t>((v >> 24u) & 0xFFu));
    }

    inline void appendBigEndianU16(std::vector<uint8_t>& buf, uint16_t v) {
        buf.push_back(static_cast<uint8_t>((v >> 8u) & 0xFFu));
        buf.push_back(static_cast<uint8_t>(v & 0xFFu));
    }

    inline void appendBigEndianU32(std::vector<uint8_t>& buf, uint32_t v) {
        buf.push_back(static_cast<uint8_t>((v >> 24u) & 0xFFu));
        buf.push_back(static_cast<uint8_t>((v >> 16u) & 0xFFu));
        buf.push_back(static_cast<uint8_t>((v >> 8u) & 0xFFu));
        buf.push_back(static_cast<uint8_t>(v & 0xFFu));
    }

    inline void appendMidiVLQ(std::vector<uint8_t>& buf, uint32_t value) {
        uint8_t bytes[5]{};
        int count = 0;
        bytes[count++] = static_cast<uint8_t>(value & 0x7Fu);
        value >>= 7u;
        while (value > 0u && count < 5) {
            bytes[count++] = static_cast<uint8_t>((value & 0x7Fu) | 0x80u);
            value >>= 7u;
        }
        for (int i = count - 1; i >= 0; --i) {
            buf.push_back(bytes[i]);
        }
    }

    inline bool readMidiVLQ(const uint8_t* data, size_t len, size_t& cursor, uint32_t& outVal) noexcept {
        outVal = 0u;
        for (int i = 0; i < 4; ++i) {
            if (cursor >= len) {
                return false;
            }
            const uint8_t b = data[cursor++];
            outVal = (outVal << 7u) | static_cast<uint32_t>(b & 0x7Fu);
            if ((b & 0x80u) == 0u) {
                return true;
            }
        }
        return false;
    }
} // namespace

uint32_t SeamlessLoopTapeRecorder::computeExactBarLoopFrames(
    uint32_t barCount,
    float tempoBpm,
    float sampleRate
) noexcept {
    const uint32_t safeBars = std::clamp(barCount, 1u, 32u);
    const double safeBpm = static_cast<double>(HarmonicScaleTable::clampFinite(tempoBpm, 30.0f, 220.0f));
    const double safeFs = static_cast<double>(HarmonicScaleTable::clampFinite(sampleRate, 22050.0f, 96000.0f));
    const double totalSeconds = 4.0 * static_cast<double>(safeBars) * (60.0 / safeBpm);
    return static_cast<uint32_t>(std::max<int64_t>(64, std::llround(totalSeconds * safeFs)));
}

void SeamlessLoopTapeRecorder::foldPeriodicCrossfadeInPlace(
    std::vector<float>& leftChannel,
    std::vector<float>& rightChannel,
    uint32_t exactLoopFrames,
    uint32_t crossfadeFrames
) noexcept {
    if (exactLoopFrames < 32u ||
        leftChannel.size() < exactLoopFrames ||
        rightChannel.size() < exactLoopFrames) {
        return;
    }

    const uint32_t availableTail = static_cast<uint32_t>(
        std::min(leftChannel.size(), rightChannel.size()) - exactLoopFrames
    );
    const uint32_t actualXfade = std::min({crossfadeFrames, availableTail, exactLoopFrames / 4u});

    if (actualXfade >= 4u) {
        // 将录制末尾超出 exactLoopFrames 的周期自然延续段 [N .. N + K) 与循环头部 [0 .. K) 做等幅余弦平滑融合：
        // 在 k == 0 处：w = 0 => out[0] == tail[N]，与前一个样本 out[N - 1] 在时间上严格连续相邻！
        // 在 k == K - 1 处：w = 1 => out[K - 1] 平滑汇回原始循环主体 head[K - 1]！
        for (uint32_t k = 0u; k < actualXfade; ++k) {
            const float phase = (static_cast<float>(k) / static_cast<float>(actualXfade)) * PolyEngineConstants::kPi;
            const float headWeight = 0.5f * (1.0f - std::cos(phase));
            const float tailWeight = 1.0f - headWeight;

            leftChannel[k]  = leftChannel[k]  * headWeight + leftChannel[exactLoopFrames + k]  * tailWeight;
            rightChannel[k] = rightChannel[k] * headWeight + rightChannel[exactLoopFrames + k] * tailWeight;
        }
    }

    leftChannel.resize(exactLoopFrames);
    rightChannel.resize(exactLoopFrames);

    // 施加 32 样本极窄边界过零包络微收敛（Raised-Cosine Micro-Declick），严格保证首帧与末帧幅值跃变 < 1e-5
    const uint32_t microEdge = std::min<uint32_t>(32u, exactLoopFrames / 8u);
    const float seamMidL = 0.5f * (leftChannel[0] + leftChannel[exactLoopFrames - 1u]);
    const float seamMidR = 0.5f * (rightChannel[0] + rightChannel[exactLoopFrames - 1u]);

    for (uint32_t m = 0u; m < microEdge; ++m) {
        const float alpha = static_cast<float>(m) / static_cast<float>(microEdge);
        const float smooth = alpha * alpha * (3.0f - 2.0f * alpha);

        leftChannel[m] = seamMidL * (1.0f - smooth) + leftChannel[m] * smooth;
        rightChannel[m] = seamMidR * (1.0f - smooth) + rightChannel[m] * smooth;

        const uint32_t tailIdx = exactLoopFrames - 1u - m;
        leftChannel[tailIdx] = seamMidL * (1.0f - smooth) + leftChannel[tailIdx] * smooth;
        rightChannel[tailIdx] = seamMidR * (1.0f - smooth) + rightChannel[tailIdx] * smooth;
    }
}

std::vector<uint8_t> SeamlessLoopTapeRecorder::encodeRiffWaveBytes(
    const float* leftSamples,
    const float* rightSamples,
    uint32_t numFrames,
    uint32_t sampleRateHz,
    WavBitDepthFormat bitDepth
) {
    const uint16_t numChannels = 2u;
    uint16_t audioFormatTag = 1u; // PCM = 1, IEEE Float = 3
    uint16_t bitsPerSample = 24u;

    switch (bitDepth) {
        case WavBitDepthFormat::Pcm16BitInt:
            audioFormatTag = 1u;
            bitsPerSample = 16u;
            break;
        case WavBitDepthFormat::Pcm24BitInt:
            audioFormatTag = 1u;
            bitsPerSample = 24u;
            break;
        case WavBitDepthFormat::Ieee32BitFloat:
            audioFormatTag = 3u;
            bitsPerSample = 32u;
            break;
    }

    const uint16_t bytesPerSample = bitsPerSample / 8u;
    const uint16_t blockAlign = numChannels * bytesPerSample;
    const uint32_t safeRate = std::clamp(sampleRateHz, 22050u, 96000u);
    const uint32_t byteRate = safeRate * static_cast<uint32_t>(blockAlign);
    const uint32_t dataChunkBytes = numFrames * static_cast<uint32_t>(blockAlign);
    const uint32_t riffChunkSize = 36u + dataChunkBytes;

    std::vector<uint8_t> wav;
    wav.reserve(44u + dataChunkBytes);

    // RIFF WAVE Header
    wav.insert(wav.end(), {'R', 'I', 'F', 'F'});
    appendLittleEndianU32(wav, riffChunkSize);
    wav.insert(wav.end(), {'W', 'A', 'V', 'E'});

    // fmt  Subchunk (16 bytes)
    wav.insert(wav.end(), {'f', 'm', 't', ' '});
    appendLittleEndianU32(wav, 16u);
    appendLittleEndianU16(wav, audioFormatTag);
    appendLittleEndianU16(wav, numChannels);
    appendLittleEndianU32(wav, safeRate);
    appendLittleEndianU32(wav, byteRate);
    appendLittleEndianU16(wav, blockAlign);
    appendLittleEndianU16(wav, bitsPerSample);

    // data Subchunk
    wav.insert(wav.end(), {'d', 'a', 't', 'a'});
    appendLittleEndianU32(wav, dataChunkBytes);

    for (uint32_t i = 0u; i < numFrames; ++i) {
        const float chSamples[2] = {
            (leftSamples != nullptr) ? HarmonicScaleTable::clampFinite(leftSamples[i], -1.0f, 1.0f) : 0.0f,
            (rightSamples != nullptr) ? HarmonicScaleTable::clampFinite(rightSamples[i], -1.0f, 1.0f) : 0.0f
        };

        for (int c = 0; c < 2; ++c) {
            if (bitDepth == WavBitDepthFormat::Pcm16BitInt) {
                const int32_t pcm16 = std::clamp<int32_t>(
                    static_cast<int32_t>(std::lround(chSamples[c] * 32767.0f)),
                    -32768,
                    32767
                );
                appendLittleEndianU16(wav, static_cast<uint16_t>(static_cast<int16_t>(pcm16)));
            } else if (bitDepth == WavBitDepthFormat::Pcm24BitInt) {
                const int32_t pcm24 = std::clamp<int32_t>(
                    static_cast<int32_t>(std::lround(chSamples[c] * 8388607.0f)),
                    -8388608,
                    8388607
                );
                const uint32_t u24 = static_cast<uint32_t>(pcm24) & 0x00FFFFFFu;
                wav.push_back(static_cast<uint8_t>(u24 & 0xFFu));
                wav.push_back(static_cast<uint8_t>((u24 >> 8u) & 0xFFu));
                wav.push_back(static_cast<uint8_t>((u24 >> 16u) & 0xFFu));
            } else {
                uint32_t bits = 0u;
                std::memcpy(&bits, &chSamples[c], sizeof(uint32_t));
                appendLittleEndianU32(wav, bits);
            }
        }
    }

    return wav;
}

std::vector<uint8_t> SeamlessLoopTapeRecorder::encodeFormat1MultiTrackMidiBytes(
    const OutgoingStrikeEvent* events,
    size_t eventCount,
    uint32_t barCount,
    float tempoBpm,
    float sampleRate
) {
    constexpr uint16_t kPpqDivision = 960u;
    const uint32_t safeBars = std::clamp(barCount, 1u, 32u);
    const float safeBpm = HarmonicScaleTable::clampFinite(tempoBpm, 30.0f, 220.0f);
    const float safeFs = HarmonicScaleTable::clampFinite(sampleRate, 22050.0f, 96000.0f);

    const uint32_t totalLoopTicks = safeBars * 4u * static_cast<uint32_t>(kPpqDivision);
    const uint32_t totalLoopFrames = computeExactBarLoopFrames(safeBars, safeBpm, safeFs);
    const double ticksPerSample = static_cast<double>(totalLoopTicks) / static_cast<double>(std::max(1u, totalLoopFrames));

    // Track 0 (Conductor Meta Track) + 5 条独立转子音轨 (Rotors 0..4) = 6 Tracks
    constexpr uint16_t kTotalTracks = 6u;

    std::vector<uint8_t> smf;
    smf.reserve(512u + eventCount * 16u);

    // 1. MThd Header Chunk
    smf.insert(smf.end(), {'M', 'T', 'h', 'd'});
    appendBigEndianU32(smf, 6u);
    appendBigEndianU16(smf, 1u); // SMF Format 1 (synchronous multi-track)
    appendBigEndianU16(smf, kTotalTracks);
    appendBigEndianU16(smf, kPpqDivision);

    // 2. Track 0: Conductor Track (Time Signature 4/4 + Set Tempo + End of Track at totalLoopTicks)
    {
        std::vector<uint8_t> trk0;
        // Delta 0: Time Signature 4/4 (FF 58 04 04 02 18 08)
        appendMidiVLQ(trk0, 0u);
        trk0.insert(trk0.end(), {0xFFu, 0x58u, 0x04u, 0x04u, 0x02u, 0x18u, 0x08u});

        // Delta 0: Set Tempo (FF 51 03 tt tt tt microseconds per quarter note)
        const uint32_t usecPerBeat = static_cast<uint32_t>(std::llround(60000000.0 / static_cast<double>(safeBpm)));
        appendMidiVLQ(trk0, 0u);
        trk0.insert(trk0.end(), {
            0xFFu, 0x51u, 0x03u,
            static_cast<uint8_t>((usecPerBeat >> 16u) & 0xFFu),
            static_cast<uint8_t>((usecPerBeat >> 8u) & 0xFFu),
            static_cast<uint8_t>(usecPerBeat & 0xFFu)
        });

        // Delta totalLoopTicks: End of Track (FF 2F 00)
        appendMidiVLQ(trk0, totalLoopTicks);
        trk0.insert(trk0.end(), {0xFFu, 0x2Fu, 0x00u});

        smf.insert(smf.end(), {'M', 'T', 'r', 'k'});
        appendBigEndianU32(smf, static_cast<uint32_t>(trk0.size()));
        smf.insert(smf.end(), trk0.begin(), trk0.end());
    }

    // 3. Tracks 1..5: 按转子 Rotor 0..4 分离打包定时 Note On / Note Off 消息
    struct ScheduledMidiMsg {
        uint32_t tick;
        uint8_t status;
        uint8_t note;
        uint8_t velocity;
    };

    static constexpr const char* kTrackNames[5] = {
        "Rotor I Bass", "Rotor II Mid", "Rotor III Bell", "Rotor IV Satellite", "Rotor V High"
    };

    for (uint8_t rIdx = 0u; rIdx < 5u; ++rIdx) {
        std::vector<ScheduledMidiMsg> msgs;
        if (events != nullptr && eventCount > 0u) {
            for (size_t i = 0u; i < eventCount; ++i) {
                const auto& e = events[i];
                if ((e.rotorIndex % 5u) != rIdx) {
                    continue;
                }
                const uint32_t onTick = std::min<uint32_t>(
                    totalLoopTicks - 4u,
                    static_cast<uint32_t>(std::llround(static_cast<double>(e.monotonicSampleTimestamp) * ticksPerSample))
                );
                // 默认十六分音符门限长度（240 ticks），并钳位在循环尾点之前防止挂死音
                const uint32_t gateTicks = std::min<uint32_t>(240u, totalLoopTicks - 1u - onTick);
                const uint32_t offTick = onTick + std::max<uint32_t>(1u, gateTicks);
                const uint8_t ch = static_cast<uint8_t>(rIdx & 0x0Fu);
                const uint8_t safeNote = static_cast<uint8_t>(std::clamp<int>(e.midiNote, 12, 127));
                const uint8_t safeVel = static_cast<uint8_t>(std::clamp<int>(e.velocity127, 1, 127));

                msgs.push_back(ScheduledMidiMsg{onTick, static_cast<uint8_t>(0x90u | ch), safeNote, safeVel});
                msgs.push_back(ScheduledMidiMsg{offTick, static_cast<uint8_t>(0x80u | ch), safeNote, 0u});
            }
        }

        std::sort(msgs.begin(), msgs.end(), [](const ScheduledMidiMsg& a, const ScheduledMidiMsg& b) {
            if (a.tick != b.tick) {
                return a.tick < b.tick;
            }
            // 同刻先关旧音（0x80）再开新音（0x90），杜绝同音重触吞音
            return a.status < b.status;
        });

        std::vector<uint8_t> trkBytes;
        // Track Name Meta Event (FF 03 len text...)
        const char* nameStr = kTrackNames[rIdx];
        const size_t nameLen = std::strlen(nameStr);
        appendMidiVLQ(trkBytes, 0u);
        trkBytes.push_back(0xFFu);
        trkBytes.push_back(0x03u);
        appendMidiVLQ(trkBytes, static_cast<uint32_t>(nameLen));
        trkBytes.insert(trkBytes.end(), nameStr, nameStr + nameLen);

        uint32_t prevTick = 0u;
        for (const auto& m : msgs) {
            const uint32_t delta = (m.tick >= prevTick) ? (m.tick - prevTick) : 0u;
            prevTick = m.tick;
            appendMidiVLQ(trkBytes, delta);
            trkBytes.push_back(m.status);
            trkBytes.push_back(m.note);
            trkBytes.push_back(m.velocity);
        }

        const uint32_t tailDelta = (totalLoopTicks >= prevTick) ? (totalLoopTicks - prevTick) : 0u;
        appendMidiVLQ(trkBytes, tailDelta);
        trkBytes.insert(trkBytes.end(), {0xFFu, 0x2Fu, 0x00u});

        smf.insert(smf.end(), {'M', 'T', 'r', 'k'});
        appendBigEndianU32(smf, static_cast<uint32_t>(trkBytes.size()));
        smf.insert(smf.end(), trkBytes.begin(), trkBytes.end());
    }

    return smf;
}

MidiFileParseSummary SeamlessLoopTapeRecorder::parseAndVerifyStandardMidiBytes(
    const uint8_t* midiBytes,
    size_t byteLength
) noexcept {
    MidiFileParseSummary summary{};
    if (midiBytes == nullptr || byteLength < 14u) {
        return summary;
    }
    if (std::memcmp(midiBytes, "MThd", 4u) != 0) {
        return summary;
    }

    const uint32_t hdrLen = (static_cast<uint32_t>(midiBytes[4]) << 24u) |
                            (static_cast<uint32_t>(midiBytes[5]) << 16u) |
                            (static_cast<uint32_t>(midiBytes[6]) << 8u)  |
                             static_cast<uint32_t>(midiBytes[7]);
    if (hdrLen < 6u || byteLength < 8u + hdrLen) {
        return summary;
    }

    summary.midiFormat = static_cast<uint16_t>((midiBytes[8] << 8u) | midiBytes[9]);
    summary.trackCount = static_cast<uint16_t>((midiBytes[10] << 8u) | midiBytes[11]);
    summary.ticksPerQuarterNote = static_cast<uint16_t>((midiBytes[12] << 8u) | midiBytes[13]);

    size_t cursor = 8u + hdrLen;
    uint16_t parsedTracks = 0u;

    while (cursor + 8u <= byteLength && parsedTracks < summary.trackCount) {
        if (std::memcmp(midiBytes + cursor, "MTrk", 4u) != 0) {
            return summary;
        }
        const uint32_t trkLen = (static_cast<uint32_t>(midiBytes[cursor + 4u]) << 24u) |
                                (static_cast<uint32_t>(midiBytes[cursor + 5u]) << 16u) |
                                (static_cast<uint32_t>(midiBytes[cursor + 6u]) << 8u)  |
                                 static_cast<uint32_t>(midiBytes[cursor + 7u]);
        cursor += 8u;
        if (cursor + trkLen > byteLength) {
            return summary;
        }

        size_t trkCursor = cursor;
        const size_t trkEnd = cursor + trkLen;
        uint8_t runningStatus = 0u;

        while (trkCursor < trkEnd) {
            uint32_t delta = 0u;
            if (!readMidiVLQ(midiBytes, trkEnd, trkCursor, delta)) {
                return summary;
            }
            if (trkCursor >= trkEnd) {
                return summary;
            }

            uint8_t status = midiBytes[trkCursor];
            if ((status & 0x80u) != 0u) {
                ++trkCursor;
                if (status < 0xF0u) {
                    runningStatus = status;
                }
            } else {
                status = runningStatus;
            }

            if (status == 0xFFu) {
                if (trkCursor >= trkEnd) { return summary; }
                const uint8_t metaType = midiBytes[trkCursor++];
                uint32_t metaLen = 0u;
                if (!readMidiVLQ(midiBytes, trkEnd, trkCursor, metaLen) || trkCursor + metaLen > trkEnd) {
                    return summary;
                }
                if (metaType == 0x51u && metaLen == 3u) {
                    const uint32_t usec = (static_cast<uint32_t>(midiBytes[trkCursor]) << 16u) |
                                          (static_cast<uint32_t>(midiBytes[trkCursor + 1u]) << 8u) |
                                           static_cast<uint32_t>(midiBytes[trkCursor + 2u]);
                    if (usec > 0u) {
                        summary.detectedTempoBpm = static_cast<float>(60000000.0 / static_cast<double>(usec));
                    }
                }
                trkCursor += metaLen;
            } else if ((status & 0xF0u) == 0x90u) {
                if (trkCursor + 2u > trkEnd) { return summary; }
                const uint8_t vel = midiBytes[trkCursor + 1u];
                if (vel > 0u) {
                    ++summary.totalNoteOnEvents;
                } else {
                    ++summary.totalNoteOffEvents;
                }
                trkCursor += 2u;
            } else if ((status & 0xF0u) == 0x80u) {
                if (trkCursor + 2u > trkEnd) { return summary; }
                ++summary.totalNoteOffEvents;
                trkCursor += 2u;
            } else if ((status & 0xF0u) == 0xC0u || (status & 0xF0u) == 0xD0u) {
                if (trkCursor + 1u > trkEnd) { return summary; }
                trkCursor += 1u;
            } else if ((status & 0x80u) != 0u && status < 0xF0u) {
                if (trkCursor + 2u > trkEnd) { return summary; }
                trkCursor += 2u;
            } else {
                return summary;
            }
        }

        cursor = trkEnd;
        ++parsedTracks;
    }

    summary.isValidHeader = (parsedTracks == summary.trackCount);
    return summary;
}

} // namespace polybox::engine
