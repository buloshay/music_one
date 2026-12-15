#include "KellyLochbaumVocalAndSpringReverbSolver.hpp"

#include <algorithm>
#include <cmath>

namespace polybox::luthiery {

namespace {

constexpr double kPi = 3.14159265358979323846;

/// 预置 4 组经典元音（[a], [i], [u], 呼麦 Sygyt）16 段声道截面积（cm^2）
std::array<double, 16> presetAreaFunction(int presetIndex) noexcept {
    switch (presetIndex % 4) {
        case 0:  // Cardinal [a]
            return {0.50, 0.70, 0.90, 1.10, 1.30, 1.50, 1.80, 2.20,
                    3.00, 4.20, 5.40, 6.20, 6.80, 6.50, 5.80, 5.20};
        case 1:  // Cardinal [i]
            return {0.60, 2.40, 3.80, 4.60, 4.80, 4.20, 3.20, 1.80,
                    0.70, 0.35, 0.30, 0.45, 0.80, 1.50, 2.10, 2.50};
        case 2:  // Cardinal [u]
            return {0.60, 1.80, 3.10, 3.60, 2.50, 1.10, 0.50, 0.45,
                    0.90, 2.40, 4.50, 5.20, 4.20, 2.20, 0.80, 0.45};
        default:  // Tuvan Sygyt narrow F2/F3 lock
            return {0.45, 1.20, 2.40, 3.50, 4.00, 3.20, 1.80, 0.55,
                    0.25, 0.22, 0.35, 1.10, 2.80, 2.20, 0.90, 0.55};
    }
}

}  // namespace

KellyLochbaumVocalAndSpringReverbSolver::KellyLochbaumVocalAndSpringReverbSolver() noexcept {
    reset();
    configureVocalTractAreas(presetAreaFunction(0));
}

void KellyLochbaumVocalAndSpringReverbSolver::reset() noexcept {
    forwardWave_.fill(0.0);
    backwardWave_.fill(0.0);
    springApState_.fill(0.0);
    springDelayRing_.fill(0.0);
    prevLipSample_ = 0.0;
    springWriteIdx_ = 0;
}

void KellyLochbaumVocalAndSpringReverbSolver::configureVocalTractAreas(
    const std::array<double, 16>& areaCm2
) noexcept {
    for (std::size_t i = 0; i < 15; ++i) {
        const double aCurr = std::max(0.05, areaCm2[i]);
        const double aNext = std::max(0.05, areaCm2[i + 1]);
        const double rawK = (aCurr - aNext) / (aCurr + aNext);
        reflectionK_[i] = std::clamp(rawK, -0.992, 0.992);
    }
}

double KellyLochbaumVocalAndSpringReverbSolver::processVocalTractSample(double glottalSample) noexcept {
    // 声门端注入（含 0.72 声门反射系数）
    constexpr double kGlottalReflection = 0.72;
    constexpr double kLipReflection = -0.84;
    constexpr double kWallLoss = 0.994;

    double nextForward[16]{};
    double nextBackward[16]{};

    nextForward[0] = glottalSample + kGlottalReflection * backwardWave_[0];
    nextBackward[15] = kLipReflection * forwardWave_[15];

    // 15 级 Kelly-Lochbaum 四端口无源散射节
    for (std::size_t i = 0; i < 15; ++i) {
        const double k = reflectionK_[i];
        const double fIn = forwardWave_[i];
        const double bIn = backwardWave_[i + 1];
        const double w = k * (fIn - bIn);
        nextForward[i + 1] = (fIn + w) * kWallLoss;
        nextBackward[i] = (bIn + w) * kWallLoss;
    }

    for (std::size_t i = 0; i < 16; ++i) {
        forwardWave_[i] = std::clamp(nextForward[i], -8.0, 8.0);
        backwardWave_[i] = std::clamp(nextBackward[i], -8.0, 8.0);
    }

    // 嘴唇辐射阻抗一阶微分高通（+6 dB/oct）
    const double lipPressure = (1.0 + kLipReflection) * forwardWave_[15];
    const double radiated = lipPressure - 0.92 * prevLipSample_;
    prevLipSample_ = lipPressure;
    return radiated;
}

double KellyLochbaumVocalAndSpringReverbSolver::processSpringDispersionSample(
    double inputSample,
    double allpassCoeff
) noexcept {
    const double g = std::clamp(allpassCoeff, -0.88, 0.88);
    double sig = inputSample;
    for (std::size_t stage = 0; stage < springApState_.size(); ++stage) {
        const double y = -g * sig + springApState_[stage];
        springApState_[stage] = sig + g * y;
        sig = y;
    }
    return sig;
}

double KellyLochbaumVocalAndSpringReverbSolver::shapeKorenTriodeSample(
    double inputSample,
    double driveGain
) noexcept {
    const double drive = std::clamp(driveGain, 0.2, 6.0);
    const double x = inputSample * drive;
    // 非对称软限幅近似 12AX7 共阴极栅压偏移（正半周更早进入栅流柔和压缩，产生温暖偶次二次谐波）
    const double shifted = x + 0.18;
    const double shaped = std::tanh(shifted) - std::tanh(0.18);
    return std::clamp(shaped * 0.92, -1.0, 1.0);
}

VocalSpringAndTriodeDspSnapshot KellyLochbaumVocalAndSpringReverbSolver::evaluateCascadeBenchmark(
    int vowelPresetIndex,
    double springFeedback,
    double triodeDriveGain,
    double sampleRateHz
) noexcept {
    reset();
    const auto areas = presetAreaFunction(vowelPresetIndex);
    configureVocalTractAreas(areas);

    VocalSpringAndTriodeDspSnapshot snap{};
    double maxK = 0.0;
    for (double k : reflectionK_) {
        maxK = std::max(maxK, std::abs(k));
    }
    snap.maxAbsReflectionCoeff = maxK;

    const double sr = std::clamp(sampleRateHz, 22050.0, 96000.0);
    const double fb = std::clamp(springFeedback, 0.10, 0.86);
    const double f0 = 146.832;
    const double phaseInc = f0 / sr;
    double phase = 0.0;

    constexpr int kTotalSamples = 1024;
    double vocalSqSum = 0.0;
    double vocalPeak = 0.0;
    double springPeak = 0.0;
    double earlySpringEnergy = 0.0;
    double lateSpringEnergy = 0.0;
    double rawLinearEnergy = 0.0;
    double saturatedDeltaEnergy = 0.0;

    for (int n = 0; n < kTotalSamples; ++n) {
        // 前 512 样本注入简化 LF 声门脉冲，后 512 样本静默以测量弹簧混响尾音衰减
        double glottal = 0.0;
        if (n < 512) {
            if (phase < 0.58) {
                glottal = std::sin(kPi * phase / 0.58) * std::exp(1.6 * (phase - 0.58));
            } else {
                glottal = -0.35 * std::exp(-18.0 * (phase - 0.58));
            }
            phase += phaseInc;
            if (phase >= 1.0) {
                phase -= 1.0;
            }
        }

        const double vocalOut = processVocalTractSample(glottal * 0.45);
        vocalSqSum += vocalOut * vocalOut;
        vocalPeak = std::max(vocalPeak, std::abs(vocalOut));

        // 环形延迟线 + 6 级色散全通反馈构成螺旋弹簧槽
        const std::uint32_t readIdx = (springWriteIdx_ + 64 - 47) & 63u;
        const double delayed = springDelayRing_[readIdx];
        const double dispersed = processSpringDispersionSample(vocalOut + fb * delayed, 0.64);
        springDelayRing_[springWriteIdx_] = std::clamp(dispersed, -4.0, 4.0);
        springWriteIdx_ = (springWriteIdx_ + 1u) & 63u;

        springPeak = std::max(springPeak, std::abs(dispersed));
        if (n >= 128 && n < 384) {
            earlySpringEnergy += dispersed * dispersed;
        } else if (n >= 768) {
            lateSpringEnergy += dispersed * dispersed;
        }

        const double tubeOut = shapeKorenTriodeSample(dispersed, triodeDriveGain);
        rawLinearEnergy += dispersed * dispersed;
        const double diff = tubeOut - std::clamp(dispersed, -1.0, 1.0);
        saturatedDeltaEnergy += diff * diff;

        const std::size_t bucket = static_cast<std::size_t>(n / 64);
        if (bucket < snap.cascadeEnvelope16.size()) {
            snap.cascadeEnvelope16[bucket] = std::max(snap.cascadeEnvelope16[bucket], std::abs(tubeOut));
        }
    }

    snap.vocalTractPeakAmplitude = vocalPeak;
    snap.vocalTractOutputRms = std::sqrt(vocalSqSum / static_cast<double>(kTotalSamples));
    snap.springDispersionPeak = springPeak;
    const double decayRatio = (lateSpringEnergy + 1e-12) / (earlySpringEnergy + 1e-12);
    snap.springTankTailDecayDb = std::clamp(10.0 * std::log10(decayRatio), -96.0, 0.0);
    snap.triodeSaturationIndex = std::clamp(
        std::sqrt(saturatedDeltaEnergy / (rawLinearEnergy + 1e-9)),
        0.0,
        1.0
    );
    return snap;
}

}  // namespace polybox::luthiery
