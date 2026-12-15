#include "BowedCelloAndPianoHammerCouplingEngine.hpp"

#include <algorithm>
#include <cmath>
#include <complex>

namespace polybox {
namespace luthiery {

namespace {
constexpr double kPiLuthiery = 3.14159265358979323846;
constexpr double kTwoPiLuthiery = 6.28318530717958647692;
} // namespace

PianoHammerContactReport BowedCelloAndPianoHammerCouplingEngine::simulateHuntCrossleyPianoHammer(
    double fundamentalHz,
    double hammerVelocityMps,
    double hammerMassGrams,
    double feltStiffnessK,
    double feltExponentP,
    double strikePositionRatio,
    double stringInharmonicityB,
    double sampleRateHz
) noexcept {
    PianoHammerContactReport report{};

    const double f0 = std::clamp(fundamentalHz, 27.5, 4186.0);
    const double v0 = std::clamp(hammerVelocityMps, 0.2, 8.5);
    const double mHammer = std::clamp(hammerMassGrams, 3.0, 18.0) * 1.0e-3;
    const double kFelt = std::clamp(feltStiffnessK, 1.0e7, 5.0e11);
    const double pExp = std::clamp(feltExponentP, 2.0, 3.8);
    const double alphaStrike = std::clamp(strikePositionRatio, 0.05, 0.45);
    const double bInharm = std::clamp(stringInharmonicityB, 0.0, 0.015);
    const double sr = std::clamp(sampleRateHz, 44100.0, 192000.0);
    const double dt = 1.0 / sr;

    // 12 阶刚性色散钢琴弦模态展开（每阶包含归一化振型权重 sin(n * pi * alphaStrike)）
    constexpr size_t kModes = 12;
    std::array<double, kModes> omegaN{};
    std::array<double, kModes> dampN{};
    std::array<double, kModes> phiStrike{};
    std::array<double, kModes> modalMass{};
    std::array<double, kModes> qPos{};
    std::array<double, kModes> qVel{};

    const double baseStringMass = 0.012 * (261.63 / std::max(60.0, f0));
    for (size_t n = 0; n < kModes; ++n) {
        const double nf = static_cast<double>(n + 1);
        const double fn = f0 * nf * std::sqrt(1.0 + bInharm * nf * nf);
        omegaN[n] = kTwoPiLuthiery * fn;
        dampN[n] = 0.65 + 0.18 * nf + 0.014 * nf * nf;
        phiStrike[n] = std::sin(nf * kPiLuthiery * alphaStrike);
        modalMass[n] = std::max(0.0015, 0.5 * baseStringMass);
        qPos[n] = 0.0;
        qVel[n] = 0.0;
    }

    // 毡槌滞回阻尼系数 mu（典型滞回耗散约 12%..28%）
    const double muHysteresis = 0.16;
    double yHammer = 0.0;
    double vHammer = v0;
    const double initialKineticEnergy = 0.5 * mHammer * v0 * v0;

    constexpr size_t kTotalSteps = 768; // 8 ms @ 96 kHz，覆盖全部高/中/低音锤弦接触期
    std::array<double, kTotalSteps> forceHistory{};

    double peakForce = 0.0;
    size_t contactSteps = 0;
    bool inContact = false;
    int32_t contactEpisodes = 0;
    double hysteresisWork = 0.0;

    for (size_t step = 0; step < kTotalSteps; ++step) {
        double yStringAtStrike = 0.0;
        double vStringAtStrike = 0.0;
        for (size_t n = 0; n < kModes; ++n) {
            yStringAtStrike += qPos[n] * phiStrike[n];
            vStringAtStrike += qVel[n] * phiStrike[n];
        }

        const double compression = yHammer - yStringAtStrike;
        const double compressionRate = vHammer - vStringAtStrike;
        double force = 0.0;

        if (compression > 0.0) {
            const double elastic = kFelt * std::pow(compression, pExp);
            const double dampTerm = std::max(0.15, 1.0 + muHysteresis * compressionRate);
            force = std::min(1200.0, std::max(0.0, elastic * dampTerm));
            const double pureElastic = std::min(1200.0, elastic);
            hysteresisWork += std::max(0.0, (force - pureElastic) * compressionRate * dt);

            if (!inContact) {
                inContact = true;
                contactEpisodes += 1;
            }
            contactSteps += 1;
        } else {
            inContact = false;
        }

        forceHistory[step] = force;
        peakForce = std::max(peakForce, force);

        // 辛半隐式欧拉推进毡槌与 12 阶模态坐标
        const double aHammer = -force / mHammer;
        vHammer += aHammer * dt;
        yHammer += vHammer * dt;

        for (size_t n = 0; n < kModes; ++n) {
            const double modalForce = force * phiStrike[n];
            const double acc = (modalForce / modalMass[n])
                - 2.0 * dampN[n] * qVel[n]
                - (omegaN[n] * omegaN[n]) * qPos[n];
            qVel[n] += acc * dt;
            qPos[n] += qVel[n] * dt;
        }
    }

    report.peakContactForceNewtons = peakForce;
    report.contactDurationMs = (static_cast<double>(contactSteps) / sr) * 1000.0;
    report.multipleReboundCount = std::max<int32_t>(0, contactEpisodes - 1);
    report.feltHysteresisLossPercent = std::clamp(
        (hysteresisWork / std::max(1.0e-9, initialKineticEnergy)) * 100.0,
        0.0,
        65.0
    );

    // 第 8 泛音拉伸音分：1200 * log2(sqrt(1 + 64 * B))
    report.eighthPartialStretchCents = 1200.0 * std::log2(std::sqrt(1.0 + 64.0 * bInharm));

    // 双工共鸣段（Duplex Scale Aliquot）在高频 2.5..6 kHz 贡献的明亮度增益
    const double velocityBrillianceFactor = std::log2(1.0 + v0);
    report.duplexAliquotBrillianceDb = std::clamp(1.8 + 2.4 * velocityBrillianceFactor * (1.0 - alphaStrike), 0.5, 9.5);

    const double invPeak = (peakForce > 1.0e-6) ? (1.0 / peakForce) : 0.0;
    for (size_t i = 0; i < 64; ++i) {
        const size_t srcIdx = (i * (kTotalSteps - 1)) / 63;
        report.contactForceCurve64[i] = static_cast<float>(forceHistory[srcIdx] * invPeak);
    }

    return report;
}

CelloBridgeAndWolfReport BowedCelloAndPianoHammerCouplingEngine::analyzeCelloBridgeAdmittanceAndWolf(
    double playedFundamentalHz,
    double topPlateMassGrams,
    double helmholtzA0Hz,
    double bodyB1PlusHz,
    double bridgeHillHz,
    double wolfSuppressorDamping
) noexcept {
    CelloBridgeAndWolfReport report{};

    const double fPlay = std::clamp(playedFundamentalHz, 65.4, 880.0);
    const double mPlate = std::clamp(topPlateMassGrams, 180.0, 520.0) * 1.0e-3;
    const double fA0 = std::clamp(helmholtzA0Hz, 52.0, 92.0);
    const double fB1Plus = std::clamp(bodyB1PlusHz, 145.0, 225.0);
    const double fB1Minus = fB1Plus * 0.725;
    const double fBridge = std::clamp(bridgeHillHz, 1800.0, 3400.0);
    const double zetaWolf = std::clamp(wolfSuppressorDamping, 0.008, 0.14);

    report.helmholtzAirModeA0Hz = fA0;
    report.bodyModeB1MinusHz = fB1Minus;
    report.bodyModeB1PlusHz = fB1Plus;
    report.bridgeHillFrequencyHz = fBridge;

    // 狼音（Wolf Note）发生在拉奏音高与强辐射箱体主模态 B1+ 近共振耦合处
    const double detuneRatio = std::abs(fPlay - fB1Plus) / std::max(20.0, fB1Plus);
    const double couplingStrength = 0.055 * std::exp(-(detuneRatio * detuneRatio) / 0.012);
    const double eigenSplitHz = fB1Plus * couplingStrength * std::max(0.25, 1.0 - zetaWolf * 4.2);
    report.wolfNoteBeatFrequencyHz = std::clamp(eigenSplitHz, 0.0, 14.5);

    // 抑制狼音的最小弓压下限（与箱体导纳峰值成正比）
    const double peakAdmittanceProxy = 1.0 / std::max(0.01, 2.0 * zetaWolf * mPlate * kTwoPiLuthiery * fB1Plus);
    report.wolfSuppressionMinBowForceN = std::clamp(
        0.35 + 1.85 * std::exp(-(detuneRatio * detuneRatio) / 0.018) * std::min(2.5, peakAdmittanceProxy * 4.5),
        0.35,
        4.8
    );

    // 50 Hz .. 4500 Hz 对数扫频 3-DOF 耦合声导纳幅频曲线 Y(omega) = sum_k (j*omega / m_k) / (omega_k^2 - omega^2 + j*2*zeta_k*omega_k*omega)
    const double logMin = std::log(50.0);
    const double logMax = std::log(4500.0);

    struct BodyResonator {
        double freqHz;
        double effMassKg;
        double zeta;
    };

    const std::array<BodyResonator, 4> modes = {{
        { fA0, mPlate * 1.45, 0.042 },
        { fB1Minus, mPlate * 1.15, 0.028 },
        { fB1Plus, mPlate * 0.82, zetaWolf },
        { fBridge, mPlate * 0.095, 0.065 }
    }};

    for (size_t i = 0; i < 64; ++i) {
        const double frac = static_cast<double>(i) / 63.0;
        const double freq = std::exp(logMin + frac * (logMax - logMin));
        const double w = kTwoPiLuthiery * freq;
        std::complex<double> yTotal(0.0, 0.0);

        for (const auto& m : modes) {
            const double wk = kTwoPiLuthiery * m.freqHz;
            const std::complex<double> num(0.0, w / m.effMassKg);
            const std::complex<double> den(wk * wk - w * w, 2.0 * m.zeta * wk * w);
            yTotal += num / den;
        }
        const double mag = std::max(1.0e-7, std::abs(yTotal));
        report.bridgeAdmittanceCurve64Db[i] = 20.0 * std::log10(mag);
    }

    return report;
}

} // namespace luthiery
} // namespace polybox
