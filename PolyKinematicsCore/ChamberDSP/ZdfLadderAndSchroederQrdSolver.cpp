#include "ZdfLadderAndSchroederQrdSolver.hpp"

#include <algorithm>
#include <cmath>
#include <vector>

namespace polybox::chamber_dsp {

namespace {
constexpr double kPi = 3.14159265358979323846;
constexpr double kSpeedOfSoundMetersPerSec = 343.2;
} // namespace

ZdfLadderEvaluationSummary ZdfLadderAndSchroederQrdSolver::evaluateZdfLadderImpulse(
    double cutoffHz,
    double resonanceK,
    double driveGain,
    double sampleRateHz,
    int32_t frameCount
) noexcept {
    const double fs = std::max(8000.0, sampleRateHz);
    const double fc = std::clamp(cutoffHz, 20.0, fs * 0.42);
    const double k = std::clamp(resonanceK, 0.0, 4.2);
    const double drive = std::clamp(driveGain, 0.2, 6.0);
    const int32_t frames = std::clamp(frameCount, 32, 4096);

    const double g = std::tan((kPi * fc) / fs);
    const double bigG = g / (1.0 + g);
    const double g2 = bigG * bigG;
    const double g3 = g2 * bigG;
    const double g4 = g3 * bigG;
    const double comp = 1.0 + 0.5 * k;

    double s1 = 0.0;
    double s2 = 0.0;
    double s3 = 0.0;
    double s4 = 0.0;

    double peak = 0.0;
    double energySum = 0.0;
    double tailSum = 0.0;
    const int32_t tailStart = std::max(0, frames - 64);

    for (int32_t i = 0; i < frames; ++i) {
        const double inputSample = (i == 0) ? 1.0 : ((i < 8) ? 0.15 * std::sin(static_cast<double>(i) * 0.9) : 0.0);
        const double sFeedback = g3 * s1 + g2 * s2 + bigG * s3 + s4;
        const double xDriven = std::tanh(inputSample * drive * comp);
        const double u = (xDriven - k * sFeedback) / (1.0 + k * g4);

        const double v1 = (std::tanh(u) - s1) * bigG;
        const double y1 = v1 + s1;
        s1 = y1 + v1;

        const double v2 = (y1 - s2) * bigG;
        const double y2 = v2 + s2;
        s2 = y2 + v2;

        const double v3 = (y2 - s3) * bigG;
        const double y3 = v3 + s3;
        s3 = y3 + v3;

        const double v4 = (y3 - s4) * bigG;
        const double y4 = v4 + s4;
        s4 = y4 + v4;

        const double absY = std::abs(y4);
        if (absY > peak) {
            peak = absY;
        }
        energySum += y4 * y4;
        if (i >= tailStart) {
            tailSum += y4 * y4;
        }
    }

    const double rms = std::sqrt(energySum / static_cast<double>(frames));
    const double tailRms = std::sqrt(tailSum / static_cast<double>(std::max(1, frames - tailStart)));

    return ZdfLadderEvaluationSummary{
        fc,
        k,
        peak,
        rms,
        tailRms,
        k >= 3.92
    };
}

SchroederQrdEvaluationSummary ZdfLadderAndSchroederQrdSolver::evaluateSchroederQrdScattering(
    int32_t primeOrder,
    double designFrequencyHz,
    double wellWidthMm,
    double evaluationFrequencyHz
) noexcept {
    const int32_t n = std::clamp(primeOrder, 5, 37);
    const double f0 = std::max(120.0, designFrequencyHz);
    const double fEval = std::max(80.0, evaluationFrequencyHz);
    const double widthMeters = std::max(0.012, wellWidthMm / 1000.0);
    const double wavelength0Mm = (kSpeedOfSoundMetersPerSec / f0) * 1000.0;
    const double kWave = (2.0 * kPi * fEval) / kSpeedOfSoundMetersPerSec;

    double depthsMeters[40] = {};
    double maxDepthMm = 0.0;
    for (int32_t i = 0; i < n; ++i) {
        const int32_t residue = (i * i) % n;
        const double dMm = (static_cast<double>(residue) * wavelength0Mm) / (2.0 * static_cast<double>(n));
        if (dMm > maxDepthMm) {
            maxDepthMm = dMm;
        }
        depthsMeters[i] = dMm / 1000.0;
    }

    // 扫描 -80° 到 +80° 步进 4° 的远场方向图
    double intensitySum = 0.0;
    double intensitySqSum = 0.0;
    double specularIntensity = 0.0;
    double maxIntensity = 1e-12;
    int32_t angleCount = 0;

    for (int32_t deg = -80; deg <= 80; deg += 4) {
        const double theta = static_cast<double>(deg) * kPi / 180.0;
        const double sinTheta = std::sin(theta);
        double re = 0.0;
        double im = 0.0;
        for (int32_t i = 0; i < n; ++i) {
            const double x = static_cast<double>(i) * widthMeters;
            const double phase = kWave * (x * sinTheta - 2.0 * depthsMeters[i]);
            re += std::cos(phase);
            im += std::sin(phase);
        }
        const double intensity = (re * re + im * im) / static_cast<double>(n * n);
        if (deg == 0) {
            specularIntensity = intensity;
        }
        if (intensity > maxIntensity) {
            maxIntensity = intensity;
        }
        intensitySum += intensity;
        intensitySqSum += intensity * intensity;
        ++angleCount;
    }

    // Cox & D'Antonio 自相关扩散系数 d = ((sum I)^2 - sum I^2) / ((M - 1) * sum I^2)
    double diffusion = 0.5;
    if (angleCount > 1 && intensitySqSum > 1e-12) {
        const double num = (intensitySum * intensitySum) - intensitySqSum;
        const double den = static_cast<double>(angleCount - 1) * intensitySqSum;
        diffusion = std::clamp(num / den, 0.0, 1.0);
    }

    const double specularRatio = std::max(1e-6, specularIntensity / maxIntensity);
    const double specularRejectionDb = -10.0 * std::log10(specularRatio);

    return SchroederQrdEvaluationSummary{
        n,
        f0,
        maxDepthMm,
        specularRejectionDb,
        diffusion
    };
}

} // namespace polybox::chamber_dsp
