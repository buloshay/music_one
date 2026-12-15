#pragma once
#include "PolyEngineConstants.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：封装单次音高量化计算输出的精确赫兹频率、最近邻 MIDI 音符及相对 12-TET 音分偏移。
/// 【设计模式】：不可变计算结果值对象（Quantized Pitch Result DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），同时满足模态合成器（精确 Hz）与 CoreMIDI（MIDI 编号 + 弯音音分）需求。
struct QuantizedPitchResult {
    float frequencyHz{261.6256f};
    uint8_t nearestMidiNote{60u};
    float centsOffsetFrom12Tet{0.0f};
};

/// 【职责说明】：实现 11 种历史与世界微音律制量化、纯律整数频率比求解及 Plomp-Levelt 拍频粗糙度核函数。
/// 【设计模式】：无状态纯数学策略表（Stateless Mathematical Strategy Table）。
/// 【设计原则】：遵循开闭原则（OCP）与实时线程零分配原则，全部音程比与音分表在编译期静态构建。
class HarmonicScaleTable {
public:
    /// 【业务意图】：将浮点数值钳位至 [low, high] 闭区间并防御 NaN。
    /// 【边界条件】：当 val 为 NaN 时安全返回 low。
    /// 【副作用说明】：纯函数无状态副作用。
    static constexpr float clampFinite(float val, float low, float high) noexcept {
        if (!(val >= low)) {
            return low;
        }
        return (val > high) ? high : val;
    }

    /// 【业务意图】：执行无硬拐点伪影的双曲正切母带软限幅，保护扬声器与耳机免受满复音削波爆音。
    /// 【边界条件】：当输入为非有限数时返回 0.0f；输出严格处于 (-1.0f, +1.0f)。
    /// 【副作用说明】：纯函数无状态副作用。
    static inline float softClipMaster(float sample) noexcept {
        if (!std::isfinite(sample)) {
            return 0.0f;
        }
        return std::tanh(sample);
    }

    /// 【业务意图】：按给定 A4 基准频率将连续 MIDI 音高转换为十二平均律基准频率（Hz）。
    /// 【边界条件】：referenceA4Hz 钳位在 [415.0, 466.0] Hz，midiNote 钳位在 [12.0, 120.0]。
    /// 【副作用说明】：纯函数无状态副作用。
    static inline float midiToEqualTempHz(float midiNote, float referenceA4Hz = 440.0f) noexcept {
        const float safeRef = clampFinite(referenceA4Hz, 415.0f, 466.0f);
        const float safeMidi = clampFinite(midiNote, 12.0f, 120.0f);
        return safeRef * std::pow(2.0f, (safeMidi - 69.0f) / 12.0f);
    }

    /// 【业务意图】：根据当前微音律体系、根音 MIDI、转子声部八度偏移与边音级索引计算精确谐振基频。
    /// 【边界条件】：支持负音级与跨多八度折算；Bohlen-Pierce 律采用 3:1 奇异倍频程（Tritave）而非 2:1 八度。
    /// 【副作用说明】：纯函数计算，零动态内存分配。
    static inline QuantizedPitchResult quantizeScaleDegree(
        TemperamentKind temperament,
        int degreeIndex,
        int octaveShift,
        float rootNoteMidi = 60.0f,
        float referenceA4Hz = 440.0f
    ) noexcept {
        const int clampedRoot = static_cast<int>(std::round(clampFinite(rootNoteMidi, 36.0f, 84.0f)));
        const float rootHz = midiToEqualTempHz(static_cast<float>(clampedRoot), referenceA4Hz);

        float periodRatio = 2.0f;
        float degreeRatio = 1.0f;
        int degreeCount = 5;

        switch (temperament) {
            case TemperamentKind::FiveLimitJust: {
                // 5-Limit 纯律大调六声谐和晶格比：1/1, 9/8, 5/4, 4/3, 3/2, 5/3
                static constexpr std::array<float, 6> kRatios = {
                    1.0f, 9.0f / 8.0f, 5.0f / 4.0f, 4.0f / 3.0f, 3.0f / 2.0f, 5.0f / 3.0f
                };
                degreeCount = 6;
                degreeRatio = lookupPeriodicRatio(kRatios, degreeIndex, octaveShift);
                break;
            }
            case TemperamentKind::SevenLimitJust: {
                // 7-Limit 自然七阶泛音纯律比：含 7/6 蓝调小三度与 7/4 自然小七度
                static constexpr std::array<float, 7> kRatios = {
                    1.0f, 9.0f / 8.0f, 7.0f / 6.0f, 4.0f / 3.0f, 3.0f / 2.0f, 5.0f / 3.0f, 7.0f / 4.0f
                };
                degreeCount = 7;
                degreeRatio = lookupPeriodicRatio(kRatios, degreeIndex, octaveShift);
                break;
            }
            case TemperamentKind::Pythagorean: {
                // 毕达哥拉斯纯五度链五声音阶：1/1, 9/8, 81/64, 3/2, 27/16
                static constexpr std::array<float, 5> kRatios = {
                    1.0f, 9.0f / 8.0f, 81.0f / 64.0f, 3.0f / 2.0f, 27.0f / 16.0f
                };
                degreeCount = 5;
                degreeRatio = lookupPeriodicRatio(kRatios, degreeIndex, octaveShift);
                break;
            }
            case TemperamentKind::WerckmeisterIII: {
                // 巴赫 1691 Werckmeister III 良律大调音阶音分表
                static constexpr std::array<float, 7> kCents = {
                    0.0f, 192.18f, 390.22f, 498.04f, 696.09f, 888.27f, 1092.18f
                };
                degreeCount = 7;
                degreeRatio = lookupPeriodicCents(kCents, degreeIndex, octaveShift, 2.0f);
                break;
            }
            case TemperamentKind::JapaneseInSen: {
                // 日本都节/阴旋（In-Sen）风铃五声音阶：1, b2 (16/15), 4 (4/3), 5 (3/2), b7 (9/5)
                static constexpr std::array<float, 5> kRatios = {
                    1.0f, 16.0f / 15.0f, 4.0f / 3.0f, 3.0f / 2.0f, 9.0f / 5.0f
                };
                degreeCount = 5;
                degreeRatio = lookupPeriodicRatio(kRatios, degreeIndex, octaveShift);
                break;
            }
            case TemperamentKind::JapaneseIwato: {
                // 日本岩户（Iwato）古筝暗调五声音阶：1, b2 (16/15), 4 (4/3), b5 (64/45), b7 (16/9)
                static constexpr std::array<float, 5> kRatios = {
                    1.0f, 16.0f / 15.0f, 4.0f / 3.0f, 64.0f / 45.0f, 16.0f / 9.0f
                };
                degreeCount = 5;
                degreeRatio = lookupPeriodicRatio(kRatios, degreeIndex, octaveShift);
                break;
            }
            case TemperamentKind::GamelanSlendroStretched: {
                // 印尼甘美兰 Slendro 非谐青铜拉伸八度（伪八度比 2.035，完美契合厚钟板拉伸泛音）
                periodRatio = 2.035f;
                static constexpr std::array<float, 5> kCents = {
                    0.0f, 244.0f, 490.0f, 738.0f, 984.0f
                };
                degreeCount = 5;
                degreeRatio = lookupPeriodicCents(kCents, degreeIndex, octaveShift, periodRatio);
                break;
            }
            case TemperamentKind::GamelanPelog: {
                // 印尼甘美兰 Pelog 七音精选五声子集（Selisir 模态拉伸音分）
                periodRatio = 2.028f;
                static constexpr std::array<float, 5> kCents = {
                    0.0f, 128.0f, 392.0f, 678.0f, 812.0f
                };
                degreeCount = 5;
                degreeRatio = lookupPeriodicCents(kCents, degreeIndex, octaveShift, periodRatio);
                break;
            }
            case TemperamentKind::ArabicMaqamRast: {
                // 阿拉伯 Maqam Rast 四分之一音（含 355 音分中立三度与 1045 音分中立七度）
                static constexpr std::array<float, 7> kCents = {
                    0.0f, 203.9f, 355.0f, 498.0f, 702.0f, 884.4f, 1045.0f
                };
                degreeCount = 7;
                degreeRatio = lookupPeriodicCents(kCents, degreeIndex, octaveShift, 2.0f);
                break;
            }
            case TemperamentKind::BohlenPierceTritave: {
                // Bohlen-Pierce 奇异泛音律：以 3:1（1901.96 音分）为周期的纯奇次整数比阶梯
                periodRatio = 3.0f;
                static constexpr std::array<float, 7> kOddRatios = {
                    1.0f, 27.0f / 25.0f, 9.0f / 7.0f, 7.0f / 5.0f, 5.0f / 3.0f, 9.0f / 5.0f, 7.0f / 3.0f
                };
                degreeCount = 7;
                degreeRatio = lookupPeriodicCustomBase(kOddRatios, degreeIndex, octaveShift, periodRatio);
                break;
            }
            case TemperamentKind::Equal12TET:
            default: {
                // 标准十二平均律吕底亚五声/六声和谐序列（0, 2, 4, 6, 7, 9 半音）
                static constexpr std::array<float, 6> kCents = {
                    0.0f, 200.0f, 400.0f, 600.0f, 700.0f, 900.0f
                };
                degreeCount = 6;
                degreeRatio = lookupPeriodicCents(kCents, degreeIndex, octaveShift, 2.0f);
                break;
            }
        }

        (void)degreeCount;
        const float targetHz = clampFinite(rootHz * degreeRatio, 24.0f, 12500.0f);
        const float safeRef = clampFinite(referenceA4Hz, 415.0f, 466.0f);
        const float exactMidi = 69.0f + 12.0f * std::log2(targetHz / safeRef);
        const int roundedMidi = std::clamp(static_cast<int>(std::round(exactMidi)), 12, 127);
        const float centsDelta = (exactMidi - static_cast<float>(roundedMidi)) * 100.0f;

        QuantizedPitchResult out{};
        out.frequencyHz = targetHz;
        out.nearestMidiNote = static_cast<uint8_t>(roundedMidi);
        out.centsOffsetFrom12Tet = centsDelta;
        return out;
    }

    /// 【业务意图】：基于 Plomp-Levelt & Sethares 临界频带模型计算一对正弦分音 (f1, a1) 与 (f2, a2) 的感觉拍频粗糙度。
    /// 【边界条件】：频率低于 16Hz 或幅值 <= 0 时返回 0.0f；同频零频差时粗糙度严格等于 0.0f。
    /// 【副作用说明】：纯函数无状态计算，供微音律协和度画布与单测共用。
    static inline float computePairRoughness(float freq1Hz, float amp1, float freq2Hz, float amp2) noexcept {
        if (freq1Hz < 16.0f || freq2Hz < 16.0f || amp1 <= 0.0f || amp2 <= 0.0f) {
            return 0.0f;
        }
        const float fMin = std::min(freq1Hz, freq2Hz);
        const float fDiff = std::abs(freq2Hz - freq1Hz);
        if (fDiff < 1.0e-4f) {
            return 0.0f;
        }
        const float s = 0.24f / (0.0207f * fMin + 18.96f);
        const float x = s * fDiff;
        const float kernel = std::exp(-3.5f * x) - std::exp(-5.75f * x);
        return std::max(0.0f, amp1 * amp2 * kernel);
    }

private:
    template <size_t N>
    static inline float lookupPeriodicRatio(
        const std::array<float, N>& ratios,
        int degreeIndex,
        int extraOctaves
    ) noexcept {
        return lookupPeriodicCustomBase(ratios, degreeIndex, extraOctaves, 2.0f);
    }

    template <size_t N>
    static inline float lookupPeriodicCustomBase(
        const std::array<float, N>& ratios,
        int degreeIndex,
        int extraPeriods,
        float periodBase
    ) noexcept {
        const int count = static_cast<int>(N);
        const int periodOffset = floorDiv(degreeIndex, count) + extraPeriods;
        const int wrapped = ((degreeIndex % count) + count) % count;
        return ratios[static_cast<size_t>(wrapped)] * std::pow(periodBase, static_cast<float>(periodOffset));
    }

    template <size_t N>
    static inline float lookupPeriodicCents(
        const std::array<float, N>& centsTable,
        int degreeIndex,
        int extraPeriods,
        float periodBase
    ) noexcept {
        const int count = static_cast<int>(N);
        const int periodOffset = floorDiv(degreeIndex, count) + extraPeriods;
        const int wrapped = ((degreeIndex % count) + count) % count;
        const float inPeriodRatio = std::pow(2.0f, centsTable[static_cast<size_t>(wrapped)] / 1200.0f);
        return inPeriodRatio * std::pow(periodBase, static_cast<float>(periodOffset));
    }

    static constexpr int floorDiv(int a, int b) noexcept {
        int q = a / b;
        int r = a % b;
        if ((r != 0) && ((r < 0) != (b < 0))) {
            --q;
        }
        return q;
    }
};

} // namespace polybox::engine
