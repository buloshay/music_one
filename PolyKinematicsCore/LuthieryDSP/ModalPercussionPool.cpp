#include "ModalPercussionPool.hpp"
#include <algorithm>
#include <cmath>

namespace polybox::engine {

void ModalVoiceSlot::triggerVoice(
    float sampleRate,
    float fundamentalHz,
    float normalizedVelocity,
    float malletHardness,
    float baseDecaySeconds,
    float stereoPan,
    MarbleMassProfile marbleProfile,
    const ContinuumModalSolution& eigenSolution
) noexcept {
    isActive = true;
    ageSamples = 0u;
    malletPlayhead = 0u;
    residualEnergy = normalizedVelocity;

    ConstantPowerPanner::computeGains(stereoPan, panGainL, panGainR);

    malletPulseLength = HertzianMalletExciter::synthesizeContactPulse(
        sampleRate,
        normalizedVelocity,
        malletHardness,
        marbleProfile,
        malletPulse
    );

    const float nyquistGuardHz = 0.46f * sampleRate;
    const float safeBaseDecay = HarmonicScaleTable::clampFinite(baseDecaySeconds, 0.05f, 8.0f);

    // 重核钨钢珠额外抬升第 0 阶基频厚重感；轻脆硼硅玻璃珠微提中高频泛音透亮度
    const float fundamentalWeight = (marbleProfile == MarbleMassProfile::TungstenCore) ? 1.38f : 1.0f;
    const float upperShimmerWeight = (marbleProfile == MarbleMassProfile::BorosilicateGlass) ? 1.18f : 1.0f;

    for (size_t m = 0; m < PolyEngineConstants::kModesPerVoice; ++m) {
        auto& slot = modes[m];
        const float modeFreq = fundamentalHz * eigenSolution.frequencyRatios[m];

        // 严格奈奎斯特防混叠保护：一旦泛音频率 >= 0.46 * sampleRate 或低于 18Hz，强制消隐该阶增益为 0
        if (!std::isfinite(modeFreq) || modeFreq >= nyquistGuardHz || modeFreq < 18.0f) {
            slot.gain = 0.0f;
            slot.a1 = 0.0f;
            slot.a2 = 0.0f;
            slot.clearHistory();
            continue;
        }

        const float modeDecaySec = std::max(0.025f, safeBaseDecay * eigenSolution.decayMultipliers[m]);
        // -60dB 衰减时间常数换算极点半径：r = exp(-6.907755 / (T60 * fs))，并严格限制在 <= 0.99992 绝对稳定圆内
        const float poleRadius = std::min(
            0.99992f,
            std::exp(-6.907755f / (modeDecaySec * sampleRate))
        );
        const float omega = PolyEngineConstants::kTwoPi * modeFreq / sampleRate;

        slot.a1 = -2.0f * poleRadius * std::cos(omega);
        slot.a2 = poleRadius * poleRadius;

        const float profileScale = (m == 0u) ? fundamentalWeight : upperShimmerWeight;
        // 采用 (1 - poleRadius) 谐振峰值能量归一化因子，防止长余韵下内部状态溢出削波
        slot.gain = (1.0f - poleRadius) * eigenSolution.spatialGains[m] * profileScale * 0.92f;
    }
}

void ModalVoiceSlot::applyFeltDamperAbsorption() noexcept {
    if (!isActive) {
        return;
    }
    // 毛毡阻尼珠撞击时温柔加速池内已发声泛音的高频衰减（模拟钢琴制音毡轻触音板）
    for (size_t m = 1u; m < PolyEngineConstants::kModesPerVoice; ++m) {
        modes[m].y1 *= 0.72f;
        modes[m].y2 *= 0.72f;
    }
    residualEnergy *= 0.80f;
}

ModalPercussionPool::ModalPercussionPool() noexcept {
    dcBlocker_.configure(sampleRate_);
    updateLuthieryParameters(
        bodyKind_,
        youngsModulus_,
        aspectOrTension_,
        strikeX_,
        strikeY_,
        malletHardness_,
        baseDecaySec_
    );
}

void ModalPercussionPool::prepare(float sampleRate, uint32_t /*maxFramesPerSlice*/) noexcept {
    sampleRate_ = HarmonicScaleTable::clampFinite(
        sampleRate,
        PolyEngineConstants::kMinSampleRate,
        PolyEngineConstants::kMaxSampleRate
    );
    dcBlocker_.configure(sampleRate_);
}

void ModalPercussionPool::reset() noexcept {
    for (auto& v : voices_) {
        v.reset();
    }
    dcBlocker_.reset();
    latestModalEnergies_.fill(0.0f);
}

void ModalPercussionPool::updateLuthieryParameters(
    ResonatorBodyKind bodyKind,
    float youngsModulusNormalized,
    float aspectOrTensionRatio,
    float strikePosX,
    float strikePosY,
    float malletHardness,
    float modalDecaySeconds
) noexcept {
    bodyKind_ = bodyKind;
    youngsModulus_ = HarmonicScaleTable::clampFinite(youngsModulusNormalized, 0.0f, 1.0f);
    aspectOrTension_ = HarmonicScaleTable::clampFinite(aspectOrTensionRatio, 0.5f, 2.5f);
    strikeX_ = HarmonicScaleTable::clampFinite(strikePosX, 0.05f, 0.95f);
    strikeY_ = HarmonicScaleTable::clampFinite(strikePosY, 0.05f, 0.95f);
    malletHardness_ = HarmonicScaleTable::clampFinite(malletHardness, 0.0f, 1.0f);
    baseDecaySec_ = HarmonicScaleTable::clampFinite(modalDecaySeconds, 0.05f, 8.0f);

    cachedEigenSolution_ = ContinuumEigenModeSolver::solveEightModes(
        bodyKind_,
        youngsModulus_,
        aspectOrTension_,
        strikeX_,
        strikeY_
    );
}

void ModalPercussionPool::triggerModalStrike(
    float fundamentalHz,
    float normalizedVelocity,
    float stereoPan,
    MarbleMassProfile marbleProfile
) noexcept {
    if (marbleProfile == MarbleMassProfile::FeltDamper) {
        for (auto& existing : voices_) {
            existing.applyFeltDamperAbsorption();
        }
    }

    // 优先分配空闲声部；若 24 复音全满，抢占残余能量最低（最接近自然消逝）的声部
    size_t targetIdx = 0u;
    float minEnergy = 1.0e9f;
    for (size_t i = 0; i < voices_.size(); ++i) {
        if (!voices_[i].isActive) {
            targetIdx = i;
            break;
        }
        if (voices_[i].residualEnergy < minEnergy) {
            minEnergy = voices_[i].residualEnergy;
            targetIdx = i;
        }
    }

    voices_[targetIdx].triggerVoice(
        sampleRate_,
        fundamentalHz,
        normalizedVelocity,
        malletHardness_,
        baseDecaySec_,
        stereoPan,
        marbleProfile,
        cachedEigenSolution_
    );
}

void ModalPercussionPool::renderFrames(float* inOutLeft, float* inOutRight, uint32_t numFrames) noexcept {
    if (numFrames == 0u) {
        return;
    }

    std::array<float, PolyEngineConstants::kModesPerVoice> frameModeAccum{};
    const float invFrames = 1.0f / static_cast<float>(numFrames);

    for (uint32_t i = 0; i < numFrames; ++i) {
        float sumL = 0.0f;
        float sumR = 0.0f;
        for (auto& v : voices_) {
            v.renderOneSample(sumL, sumR, frameModeAccum);
        }
        dcBlocker_.processStereoSample(sumL, sumR);
        inOutLeft[i] = sumL;
        inOutRight[i] = sumR;
    }

    for (size_t m = 0; m < PolyEngineConstants::kModesPerVoice; ++m) {
        const float avg = std::min(1.0f, frameModeAccum[m] * invFrames * 4.0f);
        latestModalEnergies_[m] = latestModalEnergies_[m] * 0.82f + avg * 0.18f;
    }
}

uint8_t ModalPercussionPool::activeVoiceCount() const noexcept {
    uint8_t count = 0u;
    for (const auto& v : voices_) {
        if (v.isActive) {
            ++count;
        }
    }
    return count;
}

} // namespace polybox::engine
