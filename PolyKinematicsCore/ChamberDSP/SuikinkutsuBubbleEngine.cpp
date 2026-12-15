#include "SuikinkutsuBubbleEngine.hpp"
#include <algorithm>
#include <cmath>

namespace polybox::engine {

SuikinkutsuBubbleEngine::SuikinkutsuBubbleEngine() noexcept {
    mixSmoother_.configure(sampleRate_, 15.0f);
    mixSmoother_.snapTo(bubbleMix_);
    rebuildJarHelmholtzFilters();
}

void SuikinkutsuBubbleEngine::prepare(float sampleRate, uint32_t /*maxFramesPerSlice*/) noexcept {
    sampleRate_ = HarmonicScaleTable::clampFinite(
        sampleRate,
        PolyEngineConstants::kMinSampleRate,
        PolyEngineConstants::kMaxSampleRate
    );
    mixSmoother_.configure(sampleRate_, 15.0f);
    rebuildJarHelmholtzFilters();
}

void SuikinkutsuBubbleEngine::reset() noexcept {
    for (auto& b : bubbles_) {
        b.isActive = false;
    }
    for (auto& m : jarModes_) {
        m.clear();
    }
    rngState_ = 0x51A7C0DEu;
    samplesUntilNextAutoDrop_ = sampleRate_ * 0.35f;
    latestBubbleEnergy_ = 0.0f;
}

uint32_t SuikinkutsuBubbleEngine::nextDeterministicRandom() noexcept {
    // 无锁 Xorshift32 确定性伪随机步进
    uint32_t x = rngState_;
    x ^= x << 13u;
    x ^= x >> 17u;
    x ^= x << 5u;
    rngState_ = (x == 0u) ? 0x9E3779B9u : x;
    return rngState_;
}

float SuikinkutsuBubbleEngine::nextUnitFloat() noexcept {
    return static_cast<float>(nextDeterministicRandom() & 0x00FFFFFFu) / static_cast<float>(0x01000000u);
}

void SuikinkutsuBubbleEngine::setAutoDropsEnabled(bool enabled) noexcept {
    autoDropsEnabled_ = enabled;
}

void SuikinkutsuBubbleEngine::setBubbleMixAndJarSize(float bubbleMix, float jarCavitySize) noexcept {
    bubbleMix_ = HarmonicScaleTable::clampFinite(bubbleMix, 0.0f, 1.0f);
    const float newSize = HarmonicScaleTable::clampFinite(jarCavitySize, 0.05f, 1.0f);
    mixSmoother_.setTarget(bubbleMix_);
    if (std::abs(newSize - jarSize_) > 1.0e-3f) {
        jarSize_ = newSize;
        rebuildJarHelmholtzFilters();
    }
}

void SuikinkutsuBubbleEngine::rebuildJarHelmholtzFilters() noexcept {
    // 信乐烧倒置陶瓮水面上方空气柱三阶共振峰：
    // Mode 0: 瓮口亥姆霍兹主空腔共振 (180Hz ~ 340Hz)
    // Mode 1: 陶瓮轴向第一驻波 (510Hz ~ 890Hz)
    // Mode 2: 陶胎环向清亮泛音 (1180Hz ~ 1960Hz)
    const float sizeInv = 1.0f - 0.55f * jarSize_;
    const std::array<float, 3> freqs = {
        290.0f * sizeInv,
        740.0f * sizeInv,
        1620.0f * sizeInv
    };
    const std::array<float, 3> decays = {0.28f + 0.35f * jarSize_, 0.19f + 0.24f * jarSize_, 0.12f + 0.15f * jarSize_};
    const std::array<float, 3> weights = {0.55f, 0.35f, 0.22f};

    for (size_t i = 0; i < 3u; ++i) {
        auto& mode = jarModes_[i];
        if (freqs[i] >= 0.45f * sampleRate_) {
            mode.gain = 0.0f;
            continue;
        }
        const float r = std::min(0.9997f, std::exp(-6.907755f / (decays[i] * sampleRate_)));
        const float omega = PolyEngineConstants::kTwoPi * freqs[i] / sampleRate_;
        mode.a1 = -2.0f * r * std::cos(omega);
        mode.a2 = r * r;
        mode.gain = (1.0f - r) * weights[i];
    }
}

void SuikinkutsuBubbleEngine::triggerDropletBubble(
    float bubbleRadiusMm,
    float normalizedAmplitude,
    float stereoPan
) noexcept {
    const float safeRadiusMm = HarmonicScaleTable::clampFinite(bubbleRadiusMm, 1.35f, 5.40f);
    const float safeAmp = HarmonicScaleTable::clampFinite(normalizedAmplitude, 0.05f, 1.0f);

    // Minnaert 单极气泡共振公式（常压 101.3kPa、水温 15C 下 f0 * R_b ≈ 3.26 m/s => f0_Hz = 3260.0 / R_mm）
    const float f0Hz = HarmonicScaleTable::clampFinite(3260.0f / safeRadiusMm, 420.0f, 0.42f * sampleRate_);

    // 气泡自然耗散寿命（半径越大阻尼越慢：18ms ~ 42ms）
    const float lifetimeSec = HarmonicScaleTable::clampFinite(0.011f + 0.0056f * safeRadiusMm, 0.016f, 0.044f);

    size_t slotIdx = 0u;
    float oldestRatio = -1.0f;
    for (size_t i = 0; i < bubbles_.size(); ++i) {
        if (!bubbles_[i].isActive) {
            slotIdx = i;
            break;
        }
        const float progress = bubbles_[i].elapsedSec / std::max(0.001f, bubbles_[i].durationSec);
        if (progress > oldestRatio) {
            oldestRatio = progress;
            slotIdx = i;
        }
    }

    auto& b = bubbles_[slotIdx];
    b.isActive = true;
    b.elapsedSec = 0.0f;
    b.durationSec = lifetimeSec;
    b.baseMinnaertHz = f0Hz;
    // 表面张力驱动空腔收缩导致频率单调上扬 24% ~ 34%（经典水滴“叮咚/啾”清冽听感的物理根源）
    b.chirpSpanRatio = 0.24f + 0.10f * (5.40f - safeRadiusMm) / 4.05f;
    b.phaseRadians = 0.0f;
    b.amplitude = safeAmp * 0.42f;
    ConstantPowerPanner::computeGains(stereoPan, b.panL, b.panR);
}

void SuikinkutsuBubbleEngine::renderFrames(float* inOutLeft, float* inOutRight, uint32_t numFrames) noexcept {
    if (numFrames == 0u) {
        return;
    }
    if (bubbleMix_ <= 1.0e-4f && mixSmoother_.currentValue() <= 1.0e-4f) {
        latestBubbleEnergy_ = 0.0f;
        return;
    }

    const float dt = 1.0f / sampleRate_;
    // 平均每秒自动滴落 0.8 ~ 5.2 滴洞窟凝结水珠（泊松指数间隔）
    const float meanDropRateHz = 0.65f + 4.6f * bubbleMix_;
    float energyAccum = 0.0f;

    for (uint32_t i = 0; i < numFrames; ++i) {
        const float mix = mixSmoother_.nextSample();

        if (bubbleMix_ > 0.02f && autoDropsEnabled_) {
            samplesUntilNextAutoDrop_ -= 1.0f;
            if (samplesUntilNextAutoDrop_ <= 0.0f) {
                const float u = std::max(1.0e-5f, 1.0f - nextUnitFloat());
                const float waitSec = std::min(2.5f, -std::log(u) / meanDropRateHz);
                samplesUntilNextAutoDrop_ = std::max(640.0f, waitSec * sampleRate_);

                const float randRadiusMm = 1.55f + 3.10f * nextUnitFloat();
                const float randAmp = 0.30f + 0.55f * nextUnitFloat();
                const float randPan = (nextUnitFloat() * 2.0f - 1.0f) * 0.65f;
                triggerDropletBubble(randRadiusMm, randAmp, randPan);
            }
        }

        float rawL = 0.0f;
        float rawR = 0.0f;

        for (auto& b : bubbles_) {
            if (!b.isActive) {
                continue;
            }
            const float normT = b.elapsedSec / b.durationSec;
            if (normT >= 1.0f) {
                b.isActive = false;
                continue;
            }

            // 单调向上啁啾瞬时频率：f(t) = f0 * (1 + chirpSpan * (t / tau)^1.35)
            const float instFreq = std::min(
                0.45f * sampleRate_,
                b.baseMinnaertHz * (1.0f + b.chirpSpanRatio * std::pow(normT, 1.35f))
            );
            // 快速起振（1.2ms 软起音消除方波咔嗒）+ 辐射热阻尼指数衰减包络
            const float attackEnv = std::min(1.0f, b.elapsedSec / 0.0012f);
            const float decayEnv = std::exp(-3.6f * normT);
            const float sampleVal = b.amplitude * attackEnv * decayEnv * std::sin(b.phaseRadians);

            b.phaseRadians += PolyEngineConstants::kTwoPi * instFreq * dt;
            if (b.phaseRadians >= PolyEngineConstants::kTwoPi) {
                b.phaseRadians -= PolyEngineConstants::kTwoPi;
            }
            b.elapsedSec += dt;

            rawL += sampleVal * b.panL;
            rawR += sampleVal * b.panR;
        }

        // 将气泡清脆直达声与陶瓮亥姆霍兹三阶腔体共鸣混合
        float jarL = 0.0f;
        float jarR = 0.0f;
        for (auto& m : jarModes_) {
            if (m.gain <= 0.0f) {
                continue;
            }
            const float yL = m.gain * rawL - m.a1 * m.y1L - m.a2 * m.y2L;
            m.y2L = m.y1L;
            m.y1L = yL;
            jarL += yL;

            const float yR = m.gain * rawR - m.a1 * m.y1R - m.a2 * m.y2R;
            m.y2R = m.y1R;
            m.y1R = yR;
            jarR += yR;
        }

        const float wetBubbleL = (rawL * 0.68f + jarL * 0.52f) * mix;
        const float wetBubbleR = (rawR * 0.68f + jarR * 0.52f) * mix;
        inOutLeft[i]  += wetBubbleL;
        inOutRight[i] += wetBubbleR;
        energyAccum += 0.5f * (std::abs(wetBubbleL) + std::abs(wetBubbleR));
    }

    latestBubbleEnergy_ = std::min(1.0f, (energyAccum / static_cast<float>(numFrames)) * 6.5f);
}

BubbleChirpVerificationReport SuikinkutsuBubbleEngine::verifySingleBubbleUpwardChirp(
    float sampleRate,
    float bubbleRadiusMm
) noexcept {
    const float safeFs = HarmonicScaleTable::clampFinite(sampleRate, 22050.0f, 96000.0f);
    const float clampedRadius = HarmonicScaleTable::clampFinite(bubbleRadiusMm, 1.35f, 5.40f);
    const float lifetimeSec = HarmonicScaleTable::clampFinite(0.011f + 0.0056f * clampedRadius, 0.016f, 0.044f);
    SuikinkutsuBubbleEngine isolated{};
    isolated.prepare(safeFs, 512u);
    // 将自动泊松水滴与陶瓮低频谐振关闭，仅纯净测量显式单颗气泡本体在有效寿命内的向上频率啁啾
    isolated.setAutoDropsEnabled(false);
    isolated.bubbleMix_ = 0.0f;
    isolated.mixSmoother_.snapTo(1.0f);
    isolated.samplesUntilNextAutoDrop_ = 1.0e9f;
    for (auto& m : isolated.jarModes_) {
        m.gain = 0.0f;
    }
    isolated.triggerDropletBubble(clampedRadius, 0.90f, 0.0f);

    // 精确采样气泡有效生命期的 92%，确保早/中/晚三段加窗 DFT 全部落在活跃啁啾区间
    constexpr size_t kMaxCapture = 4096u;
    std::array<float, kMaxCapture> leftBuf{};
    std::array<float, kMaxCapture> rightBuf{};
    const uint32_t totalFrames = std::min<uint32_t>(
        static_cast<uint32_t>(kMaxCapture),
        static_cast<uint32_t>(std::round(0.92f * lifetimeSec * safeFs))
    );
    isolated.renderFrames(leftBuf.data(), rightBuf.data(), totalFrames);

    float peak = 0.0f;
    for (uint32_t i = 0; i < totalFrames; ++i) {
        peak = std::max(peak, std::abs(leftBuf[i]));
    }

    // 计算指定样本区间 [startIdx, startIdx + winLen) 的加汉宁窗 DFT 幅度谱能量质心（聚焦气泡频带 500Hz ~ 4000Hz）
    auto computeWindowCentroid = [&](uint32_t startIdx, uint32_t winLen) noexcept -> float {
        if (startIdx + winLen > totalFrames || winLen < 32u) {
            return 0.0f;
        }
        float num = 0.0f;
        float den = 0.0f;
        for (uint32_t freqStep = 0u; freqStep < 80u; ++freqStep) {
            const float probeHz = 450.0f + static_cast<float>(freqStep) * 45.0f;
            if (probeHz >= 0.45f * safeFs) {
                break;
            }
            const float omega = PolyEngineConstants::kTwoPi * probeHz / safeFs;
            float re = 0.0f;
            float im = 0.0f;
            for (uint32_t n = 0u; n < winLen; ++n) {
                const float hann = 0.5f * (1.0f - std::cos(PolyEngineConstants::kTwoPi * static_cast<float>(n) / static_cast<float>(winLen - 1u)));
                const float s = leftBuf[startIdx + n] * hann;
                const float ph = omega * static_cast<float>(n);
                re += s * std::cos(ph);
                im -= s * std::sin(ph);
            }
            const float magSq = re * re + im * im;
            num += probeHz * magSq;
            den += magSq;
        }
        return (den > 1.0e-12f) ? (num / den) : 0.0f;
    };

    const uint32_t winLen = totalFrames / 3u;
    const float cEarly = computeWindowCentroid(0u, winLen);
    const float cMid   = computeWindowCentroid(winLen, winLen);
    const float cLate  = computeWindowCentroid(winLen * 2u, winLen);

    BubbleChirpVerificationReport report{};
    report.initialMinnaertFreqHz = 3260.0f / HarmonicScaleTable::clampFinite(bubbleRadiusMm, 1.35f, 5.40f);
    report.earlyWindowCentroidHz = cEarly;
    report.midWindowCentroidHz = cMid;
    report.lateWindowCentroidHz = cLate;
    report.peakAmplitude = peak;
    report.isStrictlyMonotonicUpward = (cEarly > 300.0f) && (cMid > cEarly + 8.0f) && (cLate > cMid + 8.0f);
    return report;
}

} // namespace polybox::engine
