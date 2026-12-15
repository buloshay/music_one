#pragma once
#include "../Public/PolyEngineConstants.hpp"
#include "../Public/SpscCommandQueue.hpp"
#include <cstddef>
#include <cstdint>
#include <vector>

namespace polybox::engine {

/// 【职责说明】：标识无缝循环 WAV 音频导出的位深编码格式。
/// 【设计模式】：导出格式判别枚举（Audio Bit-Depth Format Tag）。
/// 【设计原则】：遵循开闭原则（OCP），支持主流 DAW 通用的 16-bit、24-bit 整型 PCM 与 32-bit IEEE 浮点母带格式。
enum class WavBitDepthFormat : uint8_t {
    Pcm16BitInt   = 0,
    Pcm24BitInt   = 1,
    Ieee32BitFloat = 2
};

/// 【职责说明】：封装一次标准 MIDI Format-1 多轨二进制文件无损解析回读校验的统计报告。
/// 【设计模式】：文件结构审计值对象（SMF Format-1 Verification Summary）。
/// 【设计原则】：遵循单一职责原则（SRP），供离线测试直接验证 `MThd`、分转子多条 `MTrk` 与音符事件无损往返。
struct MidiFileParseSummary {
    bool isValidHeader{false};
    uint16_t midiFormat{0u};
    uint16_t trackCount{0u};
    uint16_t ticksPerQuarterNote{0u};
    float detectedTempoBpm{0.0f};
    uint32_t totalNoteOnEvents{0u};
    uint32_t totalNoteOffEvents{0u};
};

/// 【职责说明】：在非实时离线导出线程中执行周期预热、过零微交叉淡入淡出拼接、RIFF 16/24/32-bit WAV 编码及标准 Format-1 多轨 `.mid` 编码的磁带导出器。
/// 【设计模式】：构建器与编解码器模式（Offline Seamless Loop Renderer & RIFF/SMF Encoder）。
/// 【设计原则】：遵循单一职责原则（SRP），离线缓冲仅在非实时导出线程按需构建，不占用实时音频线程 512KB 静态内存红线。
class SeamlessLoopTapeRecorder {
public:
    /// 【业务意图】：根据小节数（4/4 拍，即 4 * barCount 拍）、BPM 与采样率精确计算无缝循环应包含的总音频帧数。
    /// 【边界条件】：barCount 钳位在 [1, 32]，tempoBpm 钳位在 [30.0, 220.0]。
    /// 【副作用说明】：纯数学整数帧计算。
    static uint32_t computeExactBarLoopFrames(
        uint32_t barCount,
        float tempoBpm,
        float sampleRate
    ) noexcept;

    /// 【业务意图】：对长度等于 exactLoopFrames + crossfadeFrames 的预热后连续立体声录音执行首尾周期折叠余弦微交叉淡化与首末采样零跳变对齐。
    /// 【边界条件】：处理完成后输出精确长度 exactLoopFrames，且保证 |left[0] - left[exactLoopFrames-1]| < 1e-4f。
    /// 【副作用说明】：原地裁剪并平滑 leftChannel 与 rightChannel 首尾衔接区。
    static void foldPeriodicCrossfadeInPlace(
        std::vector<float>& leftChannel,
        std::vector<float>& rightChannel,
        uint32_t exactLoopFrames,
        uint32_t crossfadeFrames
    ) noexcept;

    /// 【业务意图】：将双声道 [-1, +1] 浮点采样缓冲编码为符合标准 RIFF WAVE 规范的字节流（支持 16-bit、24-bit PCM 与 32-bit Float）。
    /// 【边界条件】：左右声道帧数取二者最小公共长度；对所有样本执行有限数钳位防溢出。
    /// 【副作用说明】：返回完整 `.wav` 文件二进制字节数组。
    static std::vector<uint8_t> encodeRiffWaveBytes(
        const float* leftSamples,
        const float* rightSamples,
        uint32_t numFrames,
        uint32_t sampleRateHz,
        WavBitDepthFormat bitDepth = WavBitDepthFormat::Pcm24BitInt
    );

    /// 【业务意图】：将一组带采样时间戳的刚体撞壁事件编码为标准 SMF Format-1 多轨 `.mid` 二进制文件（Track 0 为速度/拍号指挥轨，Tracks 1..5 为分转子独立音轨）。
    /// 【边界条件】：所有 Note Off 时间戳均严格钳位在循环总 Tick 终点之内，杜绝 DAW 循环播放时出现挂死长音（Hanging Notes）。
    /// 【副作用说明】：返回完整 `.mid` 文件二进制字节数组。
    static std::vector<uint8_t> encodeFormat1MultiTrackMidiBytes(
        const OutgoingStrikeEvent* events,
        size_t eventCount,
        uint32_t barCount,
        float tempoBpm,
        float sampleRate
    );

    /// 【业务意图】：按标准 SMF 大端序二进制协议无损解析 `.mid` 字节流并校验 `MThd`、全部 `MTrk` 块长度、速度元事件与音符配对完整性。
    /// 【边界条件】：遇到截断或损坏头立即安全返回 `isValidHeader = false`，绝不越界读取。
    /// 【副作用说明】：纯只读字节流解析。
    static MidiFileParseSummary parseAndVerifyStandardMidiBytes(
        const uint8_t* midiBytes,
        size_t byteLength
    ) noexcept;
};

} // namespace polybox::engine
