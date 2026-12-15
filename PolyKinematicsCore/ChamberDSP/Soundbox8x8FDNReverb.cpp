#include "Soundbox8x8FDNReverb.hpp"
#include <algorithm>
#include <cmath>

namespace polybox::engine {

namespace {
    // 48kHz 下严格互质的 8 组基准延迟帧长（跨越 8.1ms ~ 39.9ms 黄金素数阶梯，消除金属颤动回声 Flutter Echo）
    constexpr std::array<uint32_t, 8> kCoprimeBaseDelays48k = {
        389u, 547u, 733u, 947u, 1187u, 1439u, 1697u, 1913u
    };
} // namespace

Soundbox8x8FDNReverb::Soundbox8x8FDNReverb() noexcept {
    wetMixSmoother_.configure(sampleRate_, 12.0f);
    wetMixSmoother_.snapTo(wetMix_);
    reset();
    updateDelayTargetsAndFeedback();
}

void Soundbox8x8FDNReverb::prepare(float sampleRate, uint32_t /*maxFramesPerSlice*/) noexcept {
    sampleRate_ = HarmonicScaleTable::clampFinite(
        sampleRate,
        PolyEngineConstants::kMinSampleRate,
        PolyEngineConstants::kMaxSampleRate
    );
    wetMixSmoother_.configure(sampleRate_, 12.0f);
    updateDelayTargetsAndFeedback();
}

void Soundbox8x8FDNReverb::reset() noexcept {
    writeCursor_ = 0u;
    customWallDampingOverride_ = -1.0f;
    lowpassStates_.fill(0.0f);
    for (auto& line : delayLines_) {
        line.fill(0.0f);
    }
}

void Soundbox8x8FDNReverb::setChamberSizeAndWetMix(float chamberSize, float wetMix) noexcept {
    chamberSize_ = HarmonicScaleTable::clampFinite(chamberSize, 0.05f, 1.0f);
    wetMix_ = HarmonicScaleTable::clampFinite(wetMix, 0.0f, 1.0f);
    wetMixSmoother_.setTarget(wetMix_);
    updateDelayTargetsAndFeedback();
}

void Soundbox8x8FDNReverb::setWallHighFreqDampingOverride(float customDampingCoeff) noexcept {
    if (customDampingCoeff < 0.0f || !std::isfinite(customDampingCoeff)) {
        customWallDampingOverride_ = -1.0f;
    } else {
        customWallDampingOverride_ = HarmonicScaleTable::clampFinite(customDampingCoeff, 0.04f, 0.82f);
    }
    updateDelayTargetsAndFeedback();
}

void Soundbox8x8FDNReverb::updateDelayTargetsAndFeedback() noexcept {
    const float rateRatio = sampleRate_ / 48000.0f;
    // 腔体几何缩放因子 [0.22, 1.05]：小尺寸对应近场怀表黄铜盒短反射，大尺寸对应深埋水琴窟与石堂长混响
    const float sizeScale = 0.22f + 0.83f * chamberSize_;

    for (size_t c = 0; c < PolyEngineConstants::kFdnDelayLines; ++c) {
        const float scaled = static_cast<float>(kCoprimeBaseDelays48k[c]) * rateRatio * sizeScale;
        targetDelaySamples_[c] = HarmonicScaleTable::clampFinite(
            scaled,
            24.0f,
            static_cast<float>(kDelayBufferCapacity - 8u)
        );
    }

    if (customWallDampingOverride_ >= 0.0f) {
        dampingLPFCoeff_ = customWallDampingOverride_;
    } else {
        dampingLPFCoeff_ = HarmonicScaleTable::clampFinite(0.42f - 0.18f * chamberSize_, 0.12f, 0.65f);
    }

    // 壁面高频吸收阻尼越高（如软木/毛毡内胆 vs 花岗岩石室），等效宽带有效混响时长相应收敛
    const float dampingScale = 1.12f - 0.52f * dampingLPFCoeff_;
    const float targetRt60Sec = (0.18f + 3.42f * std::pow(chamberSize_, 1.25f)) * std::max(0.38f, dampingScale);
    const float meanDelaySec = (targetDelaySamples_[3] + targetDelaySamples_[4]) * 0.5f / sampleRate_;
    feedbackGain_ = HarmonicScaleTable::clampFinite(
        std::pow(10.0f, (-3.0f * meanDelaySec) / std::max(0.08f, targetRt60Sec)),
        0.15f,
        0.988f
    );
}

void Soundbox8x8FDNReverb::applyNormalizedHadamard8(std::array<float, 8>& v) noexcept {
    // 3 级蝶形快速 Walsh-Hadamard 正交变换（仅加减法，零乘法分支），末尾乘以 1 / sqrt(8) 实现严格能量守恒酉变换
    const float a0 = v[0] + v[1]; const float a1 = v[0] - v[1];
    const float a2 = v[2] + v[3]; const float a3 = v[2] - v[3];
    const float a4 = v[4] + v[5]; const float a5 = v[4] - v[5];
    const float a6 = v[6] + v[7]; const float a7 = v[6] - v[7];

    const float b0 = a0 + a2; const float b1 = a1 + a3;
    const float b2 = a0 - a2; const float b3 = a1 - a3;
    const float b4 = a4 + a6; const float b5 = a5 + a7;
    const float b6 = a4 - a6; const float b7 = a5 - a7;

    constexpr float kNorm = 0.35355339059327376f; // 1.0 / sqrt(8.0)
    v[0] = (b0 + b4) * kNorm;
    v[1] = (b1 + b5) * kNorm;
    v[2] = (b2 + b6) * kNorm;
    v[3] = (b3 + b7) * kNorm;
    v[4] = (b0 - b4) * kNorm;
    v[5] = (b1 - b5) * kNorm;
    v[6] = (b2 - b6) * kNorm;
    v[7] = (b3 - b7) * kNorm;
}

void Soundbox8x8FDNReverb::renderFrames(float* inOutLeft, float* inOutRight, uint32_t numFrames) noexcept {
    if (numFrames == 0u) {
        return;
    }

    // 当干湿比目标与平滑当前值均为 0 时，严格保持纯干声零损直通
    if (wetMix_ <= 1.0e-6f && wetMixSmoother_.currentValue() <= 1.0e-6f) {
        return;
    }

    const float oneMinusDamp = 1.0f - dampingLPFCoeff_;

    for (uint32_t i = 0; i < numFrames; ++i) {
        const float dryL = inOutLeft[i];
        const float dryR = inOutRight[i];
        const float wet = wetMixSmoother_.nextSample();

        std::array<float, 8> delayedTaps{};
        for (size_t c = 0; c < 8u; ++c) {
            const float delayF = targetDelaySamples_[c];
            const uint32_t delayInt = static_cast<uint32_t>(delayF);
            const float frac = delayF - static_cast<float>(delayInt);

            const uint32_t idx0 = (writeCursor_ + kDelayBufferCapacity - (delayInt & kDelayBufferMask)) & kDelayBufferMask;
            const uint32_t idx1 = (idx0 + kDelayBufferCapacity - 1u) & kDelayBufferMask;
            const float sampleRead = delayLines_[c][idx0] * (1.0f - frac) + delayLines_[c][idx1] * frac;

            // 壁面一阶高频吸收阻尼滤波并消除次正规浮点数
            float filtered = oneMinusDamp * sampleRead + dampingLPFCoeff_ * lowpassStates_[c];
            if (std::abs(filtered) < 1.0e-20f) {
                filtered = 0.0f;
            }
            lowpassStates_[c] = filtered;
            delayedTaps[c] = filtered;
        }

        // 双耳去相关立体声拾音矩阵（奇偶正交交错汇流）
        const float reverbL = 0.36f * (delayedTaps[0] - delayedTaps[2] + delayedTaps[4] - delayedTaps[6]);
        const float reverbR = 0.36f * (delayedTaps[1] - delayedTaps[3] + delayedTaps[5] - delayedTaps[7]);

        // 8x8 正交酉矩阵混合散射 + 立体声奇偶交替馈入
        applyNormalizedHadamard8(delayedTaps);

        const float inScale = 0.35f;
        for (size_t c = 0; c < 8u; ++c) {
            const float feedIn = ((c & 1u) == 0u) ? (dryL * inScale) : (dryR * inScale);
            const float signFlip = ((c & 2u) == 0u) ? 1.0f : -1.0f;
            delayLines_[c][writeCursor_] = feedIn * signFlip + delayedTaps[c] * feedbackGain_;
        }

        writeCursor_ = (writeCursor_ + 1u) & kDelayBufferMask;

        // 等功率干湿交叉混合（wet == 0 时 cos(0)=1, sin(0)=0 严格干声直通）
        const float mixAngle = wet * (0.5f * PolyEngineConstants::kPi);
        const float dryGain = std::cos(mixAngle);
        const float wetGain = std::sin(mixAngle);

        inOutLeft[i]  = dryL * dryGain + reverbL * wetGain;
        inOutRight[i] = dryR * dryGain + reverbR * wetGain;
    }
}

void Soundbox8x8FDNReverb::captureEnergyDecayHistogram(
    float sampleRate,
    float chamberSize,
    float durationSeconds,
    float* outEnergyBins,
    uint32_t numBins
) noexcept {
    captureDampedEnergyDecayHistogram(
        sampleRate,
        chamberSize,
        -1.0f,
        durationSeconds,
        outEnergyBins,
        numBins
    );
}

void Soundbox8x8FDNReverb::captureDampedEnergyDecayHistogram(
    float sampleRate,
    float chamberSize,
    float customDampingCoeff,
    float durationSeconds,
    float* outEnergyBins,
    uint32_t numBins
) noexcept {
    if (outEnergyBins == nullptr || numBins == 0u) {
        return;
    }
    const float safeFs = HarmonicScaleTable::clampFinite(sampleRate, 22050.0f, 96000.0f);
    const float safeDur = HarmonicScaleTable::clampFinite(durationSeconds, 0.25f, 12.0f);
    const uint32_t safeBins = std::clamp(numBins, 16u, 512u);

    std::fill_n(outEnergyBins, safeBins, 0.0f);

    Soundbox8x8FDNReverb probe{};
    probe.prepare(safeFs, 256u);
    probe.setChamberSizeAndWetMix(chamberSize, 1.0f);
    probe.setWallHighFreqDampingOverride(customDampingCoeff);
    probe.wetMixSmoother_.snapTo(1.0f);

    const uint32_t totalFrames = std::max<uint32_t>(safeBins * 8u, static_cast<uint32_t>(std::round(safeDur * safeFs)));
    std::array<float, 256> bufL{};
    std::array<float, 256> bufR{};

    uint32_t processed = 0u;
    while (processed < totalFrames) {
        const uint32_t chunk = std::min<uint32_t>(256u, totalFrames - processed);
        bufL.fill(0.0f);
        bufR.fill(0.0f);
        if (processed == 0u) {
            bufL[0] = 1.0f;
            bufR[0] = 1.0f;
        }
        probe.renderFrames(bufL.data(), bufR.data(), chunk);

        for (uint32_t k = 0u; k < chunk; ++k) {
            const uint32_t globalIdx = processed + k;
            const uint32_t binIdx = std::min<uint32_t>(
                safeBins - 1u,
                static_cast<uint32_t>((static_cast<uint64_t>(globalIdx) * safeBins) / totalFrames)
            );
            const float sq = 0.5f * (bufL[k] * bufL[k] + bufR[k] * bufR[k]);
            outEnergyBins[binIdx] += sq;
        }
        processed += chunk;
    }
}

float Soundbox8x8FDNReverb::measureDirectAudibleImpulseTailRt60(
    float sampleRate,
    float chamberSize,
    float customDampingCoeff
) noexcept {
    const float safeFs = HarmonicScaleTable::clampFinite(sampleRate, 22050.0f, 96000.0f);
    Soundbox8x8FDNReverb probe{};
    probe.prepare(safeFs, 256u);
    probe.setChamberSizeAndWetMix(chamberSize, 1.0f);
    probe.setWallHighFreqDampingOverride(customDampingCoeff);
    probe.wetMixSmoother_.snapTo(1.0f);

    // 按 32ms 时域听感短时均方能量窗采样最多 256 窗（覆盖 8.19 秒真实混响尾音）
    constexpr size_t kMaxWindows = 256u;
    const uint32_t framesPerWin = std::max<uint32_t>(256u, static_cast<uint32_t>(std::round(safeFs * 0.032f)));
    const float winDurSec = static_cast<float>(framesPerWin) / safeFs;

    std::array<float, kMaxWindows> winEnergy{};
    std::array<float, 256> bufL{};
    std::array<float, 256> bufR{};
    float peakWinEnergy = 1.0e-15f;
    bool sentImpulse = false;

    for (size_t w = 0u; w < kMaxWindows; ++w) {
        uint32_t rem = framesPerWin;
        float energySum = 0.0f;
        while (rem > 0u) {
            const uint32_t chunk = std::min<uint32_t>(256u, rem);
            bufL.fill(0.0f);
            bufR.fill(0.0f);
            if (!sentImpulse) {
                bufL[0] = 1.0f;
                bufR[0] = 1.0f;
                sentImpulse = true;
            }
            probe.renderFrames(bufL.data(), bufR.data(), chunk);
            for (uint32_t i = 0u; i < chunk; ++i) {
                energySum += 0.5f * (bufL[i] * bufL[i] + bufR[i] * bufR[i]);
            }
            rem -= chunk;
        }
        if (w >= 1u && energySum > peakWinEnergy) {
            peakWinEnergy = energySum;
        }
        winEnergy[w] = energySum;
    }

    double sumT = 0.0;
    double sumY = 0.0;
    double sumTT = 0.0;
    double sumTY = 0.0;
    int count = 0;

    for (size_t w = 1u; w < kMaxWindows; ++w) {
        const double ratio = std::max(1.0e-12, static_cast<double>(winEnergy[w]) / static_cast<double>(peakWinEnergy));
        const double db = 10.0 * std::log10(ratio);
        if (db <= -4.0 && db >= -34.0) {
            const double tSec = (static_cast<double>(w) + 0.5) * static_cast<double>(winDurSec);
            sumT += tSec;
            sumY += db;
            sumTT += tSec * tSec;
            sumTY += tSec * db;
            ++count;
        }
    }

    if (count >= 3) {
        const double n = static_cast<double>(count);
        const double denom = n * sumTT - sumT * sumT;
        if (std::abs(denom) > 1.0e-12) {
            const double slope = (n * sumTY - sumT * sumY) / denom;
            if (slope < -1.0) {
                return static_cast<float>(std::clamp(-60.0 / slope, 0.08, 12.0));
            }
        }
    }
    return 0.25f + chamberSize * 3.1f;
}

} // namespace polybox::engine
