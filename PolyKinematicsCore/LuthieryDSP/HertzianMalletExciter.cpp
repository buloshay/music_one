#include "HertzianMalletExciter.hpp"
#include <algorithm>
#include <cmath>

namespace polybox::engine {

namespace {
    /// 按弹珠材质映射等效琴槌质量（千克）：重钨钢珠惯性更大、低频动量更饱满；轻硼硅玻璃珠接触极短极清脆
    constexpr float effectiveMalletMassKg(MarbleMassProfile profile) noexcept {
        switch (profile) {
            case MarbleMassProfile::TungstenCore:      return 0.0195f;
            case MarbleMassProfile::TripletFission:    return 0.0110f;
            case MarbleMassProfile::DipoleMagnet:      return 0.0125f;
            case MarbleMassProfile::FeltDamper:        return 0.0160f;
            case MarbleMassProfile::BorosilicateGlass:
            case MarbleMassProfile::GhostDivider:
            default:                                   return 0.0085f;
        }
    }
} // namespace

uint32_t HertzianMalletExciter::synthesizeContactPulse(
    float sampleRate,
    float normalizedVelocity,
    float malletHardnessNormalized,
    MarbleMassProfile marbleProfile,
    std::array<float, kMaxPulseSamples>& outPulseBuffer
) noexcept {
    outPulseBuffer.fill(0.0f);

    const float safeFs = HarmonicScaleTable::clampFinite(
        sampleRate,
        PolyEngineConstants::kMinSampleRate,
        PolyEngineConstants::kMaxSampleRate
    );
    const float safeVel = HarmonicScaleTable::clampFinite(normalizedVelocity, 0.05f, 1.0f);
    float safeHardness = HarmonicScaleTable::clampFinite(malletHardnessNormalized, 0.0f, 1.0f);
    if (marbleProfile == MarbleMassProfile::FeltDamper) {
        safeHardness *= 0.25f;
    }

    // 映射真实物理初速度 v0 in [0.22, 6.20] m/s（幂次映射拉开轻敲与重击动态比）
    const float impactSpeedMetersPerSec = 0.22f + 5.98f * std::pow(safeVel, 1.35f);
    const float malletMass = effectiveMalletMassKg(marbleProfile);

    // 赫兹接触刚度系数 k_H in [2.4e6, 2.2e8] N / m^(3/2)：从厚毛毡槌平滑跨度至硼硅玻璃/淬火黄铜接触刚度
    const float stiffnessKh = 2.4e6f * std::pow(92.0f, safeHardness);
    // Hunt-Crossley 粘弹性滞回阻尼因子 alpha（毛毡槌滞回损耗更高，硬质玻璃槌接近纯弹性）
    const float hysteresisAlpha = (0.14f - 0.10f * safeHardness) / std::max(0.20f, impactSpeedMetersPerSec);

    // 4 倍过采样积分步长保证高刚度窄脉冲数值平滑稳定
    constexpr uint32_t kOversample = 4u;
    const float subDt = 1.0f / (safeFs * static_cast<float>(kOversample));

    float delta = 0.0f;
    float vel = impactSpeedMetersPerSec;
    float peakForce = 0.0f;
    uint32_t activeSamples = 0u;
    bool separated = false;

    for (size_t n = 0; n < kMaxPulseSamples && !separated; ++n) {
        float forceAccum = 0.0f;
        for (uint32_t sub = 0; sub < kOversample; ++sub) {
            delta += vel * subDt;
            if (delta <= 0.0f && n > 0u) {
                delta = 0.0f;
                separated = true;
                break;
            }
            const float posDelta = std::max(0.0f, delta);
            const float hertzBase = stiffnessKh * posDelta * std::sqrt(posDelta);
            const float dampingTerm = std::max(0.0f, 1.0f + hysteresisAlpha * vel);
            const float contactForce = hertzBase * dampingTerm;

            vel -= (contactForce / malletMass) * subDt;
            forceAccum += contactForce;
        }

        const float avgForce = forceAccum / static_cast<float>(kOversample);
        if (avgForce > 0.0f) {
            outPulseBuffer[n] = avgForce;
            peakForce = std::max(peakForce, avgForce);
            activeSamples = static_cast<uint32_t>(n + 1u);
        }
    }

    // 至少保留 1 个有效冲激样本并按力度包络归一化峰值至 safeVel，使模态滤波器组增益稳定可控而不丢失脉冲宽度物理特性
    if (activeSamples == 0u || peakForce <= 1.0e-9f) {
        outPulseBuffer[0] = safeVel;
        return 1u;
    }

    const float targetPeakAmplitude = 0.15f + 0.85f * std::pow(safeVel, 0.85f);
    const float normScale = targetPeakAmplitude / peakForce;
    for (uint32_t i = 0; i < activeSamples; ++i) {
        outPulseBuffer[i] *= normScale;
    }
    return activeSamples;
}

HertzianPulseTelemetry HertzianMalletExciter::analyzePulseCharacteristics(
    float sampleRate,
    float normalizedVelocity,
    float malletHardnessNormalized,
    MarbleMassProfile marbleProfile
) noexcept {
    const float safeFs = HarmonicScaleTable::clampFinite(
        sampleRate,
        PolyEngineConstants::kMinSampleRate,
        PolyEngineConstants::kMaxSampleRate
    );
    const float safeVel = HarmonicScaleTable::clampFinite(normalizedVelocity, 0.05f, 1.0f);
    float safeHardness = HarmonicScaleTable::clampFinite(malletHardnessNormalized, 0.0f, 1.0f);
    if (marbleProfile == MarbleMassProfile::FeltDamper) {
        safeHardness *= 0.25f;
    }

    // 先跑一遍未归一化物理量提取真实牛顿峰值力与最大压陷微米深度
    const float impactSpeed = 0.22f + 5.98f * std::pow(safeVel, 1.35f);
    const float malletMass = effectiveMalletMassKg(marbleProfile);
    const float stiffnessKh = 2.4e6f * std::pow(92.0f, safeHardness);
    const float hysteresisAlpha = (0.14f - 0.10f * safeHardness) / std::max(0.20f, impactSpeed);

    constexpr uint32_t kOversample = 8u;
    const float subDt = 1.0f / (safeFs * static_cast<float>(kOversample));
    float delta = 0.0f;
    float vel = impactSpeed;
    float maxForceN = 0.0f;
    float maxDeltaM = 0.0f;
    uint32_t totalOversampledSteps = 0u;

    for (uint32_t step = 0; step < kMaxPulseSamples * kOversample; ++step) {
        delta += vel * subDt;
        if (delta <= 0.0f && step > 1u) {
            break;
        }
        const float posDelta = std::max(0.0f, delta);
        maxDeltaM = std::max(maxDeltaM, posDelta);
        const float force = stiffnessKh * posDelta * std::sqrt(posDelta) * std::max(0.0f, 1.0f + hysteresisAlpha * vel);
        maxForceN = std::max(maxForceN, force);
        vel -= (force / malletMass) * subDt;
        ++totalOversampledSteps;
    }

    std::array<float, kMaxPulseSamples> pulse{};
    const uint32_t durationSamples = synthesizeContactPulse(
        safeFs,
        safeVel,
        malletHardnessNormalized,
        marbleProfile,
        pulse
    );

    // 在 64 个均匀分布频率点 [100Hz .. 0.45*Fs] 上计算脉冲离散傅里叶幅度谱并提取频谱能量质心
    constexpr size_t kNumBins = 64u;
    const float maxFreq = 0.45f * safeFs;
    float weightedFreqSum = 0.0f;
    float magnitudeSum = 0.0f;

    for (size_t b = 1u; b <= kNumBins; ++b) {
        const float freqHz = (static_cast<float>(b) / static_cast<float>(kNumBins)) * maxFreq;
        const float omega = PolyEngineConstants::kTwoPi * freqHz / safeFs;
        float re = 0.0f;
        float im = 0.0f;
        for (uint32_t n = 0; n < durationSamples; ++n) {
            const float phase = omega * static_cast<float>(n);
            re += pulse[n] * std::cos(phase);
            im -= pulse[n] * std::sin(phase);
        }
        const float mag = std::sqrt(re * re + im * im);
        weightedFreqSum += freqHz * mag;
        magnitudeSum += mag;
    }

    HertzianPulseTelemetry report{};
    report.contactDurationSamples = durationSamples;
    report.contactDurationMicroseconds = (static_cast<float>(totalOversampledSteps) * subDt) * 1.0e6f;
    report.peakContactForceNewtons = maxForceN;
    report.peakIndentationMeters = maxDeltaM;
    report.spectralCentroidHz = (magnitudeSum > 1.0e-9f) ? (weightedFreqSum / magnitudeSum) : 0.0f;
    return report;
}

} // namespace polybox::engine
