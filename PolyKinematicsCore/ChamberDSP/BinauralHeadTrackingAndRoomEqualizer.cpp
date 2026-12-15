#include "BinauralHeadTrackingAndRoomEqualizer.hpp"

#include <algorithm>
#include <cmath>
#include <complex>

namespace polybox {
namespace chamber {

namespace {
constexpr double kPiChamberEq = 3.14159265358979323846;
constexpr double kTwoPiChamberEq = 6.28318530717958647692;
constexpr double kDegToRadEq = kPiChamberEq / 180.0;
constexpr double kRadToDegEq = 180.0 / kPiChamberEq;
constexpr double kSpeedOfSoundEq = 343.2;

/// 计算双二阶峰值滤波器（RBJ Audio EQ Cookbook Peaking EQ）在指定角频率 w 处的复传递函数幅值（dB）
double evaluatePeakingBiquadDb(
    double freqHz,
    double centerHz,
    double qFactor,
    double gainDb,
    double sampleRateHz
) noexcept {
    const double sr = std::max(8000.0, sampleRateHz);
    const double w0 = kTwoPiChamberEq * std::clamp(centerHz, 20.0, sr * 0.45) / sr;
    const double cosW0 = std::cos(w0);
    const double sinW0 = std::sin(w0);
    const double alpha = sinW0 / (2.0 * std::max(0.25, qFactor));
    const double aAmp = std::pow(10.0, gainDb / 40.0);

    const double b0 = 1.0 + alpha * aAmp;
    const double b1 = -2.0 * cosW0;
    const double b2 = 1.0 - alpha * aAmp;
    const double a0 = 1.0 + alpha / aAmp;
    const double a1 = -2.0 * cosW0;
    const double a2 = 1.0 - alpha / aAmp;

    const double w = kTwoPiChamberEq * std::clamp(freqHz, 15.0, sr * 0.48) / sr;
    const std::complex<double> zInv1(std::cos(w), -std::sin(w));
    const std::complex<double> zInv2 = zInv1 * zInv1;

    const std::complex<double> num = (b0 + b1 * zInv1 + b2 * zInv2);
    const std::complex<double> den = (a0 + a1 * zInv1 + a2 * zInv2);
    const double mag = std::max(1.0e-7, std::abs(num / den));
    return 20.0 * std::log10(mag);
}
} // namespace

BinauralHeadTrackedSpatialReport BinauralHeadTrackingAndRoomEqualizer::evaluateHeadTrackedBinauralCue(
    double worldSourceAzimuthDeg,
    double worldSourceElevationDeg,
    double headQuatW,
    double headQuatX,
    double headQuatY,
    double headQuatZ,
    double headRadiusMeters
) noexcept {
    BinauralHeadTrackedSpatialReport rep{};

    const double azRad = worldSourceAzimuthDeg * kDegToRadEq;
    const double elRad = std::clamp(worldSourceElevationDeg, -89.5, 89.5) * kDegToRadEq;

    // 右手系：+X 正前方，+Y 正左方，+Z 正上方
    const double vx = std::cos(elRad) * std::cos(azRad);
    const double vy = std::cos(elRad) * std::sin(azRad);
    const double vz = std::sin(elRad);

    // 归一化头部四元数并取共轭 q* = (w, -x, -y, -z) 将世界向量变换到头颅局部坐标系
    const double qNorm = std::sqrt(
        headQuatW * headQuatW + headQuatX * headQuatX + headQuatY * headQuatY + headQuatZ * headQuatZ
    );
    const double invN = (qNorm > 1.0e-9) ? (1.0 / qNorm) : 1.0;
    const double qw = (qNorm > 1.0e-9) ? (headQuatW * invN) : 1.0;
    const double qx = (qNorm > 1.0e-9) ? (-headQuatX * invN) : 0.0;
    const double qy = (qNorm > 1.0e-9) ? (-headQuatY * invN) : 0.0;
    const double qz = (qNorm > 1.0e-9) ? (-headQuatZ * invN) : 0.0;

    // v' = v + 2 * cross(q_vec, cross(q_vec, v) + qw * v)
    const double tx = 2.0 * (qy * vz - qz * vy);
    const double ty = 2.0 * (qz * vx - qx * vz);
    const double tz = 2.0 * (qx * vy - qy * vx);

    const double lx = vx + qw * tx + (qy * tz - qz * ty);
    const double ly = vy + qw * ty + (qz * tx - qx * tz);
    const double lz = vz + qw * tz + (qx * ty - qy * tx);

    const double localAzRad = std::atan2(ly, lx);
    const double localElRad = std::asin(std::clamp(lz, -1.0, 1.0));
    rep.relativeAzimuthDeg = localAzRad * kRadToDegEq;
    rep.relativeElevationDeg = localElRad * kRadToDegEq;

    // Woodworth-Schlosberg 球头爬行波双耳时间差模型
    const double headA = std::clamp(headRadiusMeters, 0.065, 0.115);
    const double absTheta = std::min(std::abs(localAzRad), kPiChamberEq);
    const double signedSign = (localAzRad >= 0.0) ? 1.0 : -1.0;
    const double pathDiffMeters = (absTheta <= 0.5 * kPiChamberEq)
        ? headA * (absTheta + std::sin(absTheta))
        : headA * ((kPiChamberEq - absTheta) + std::sin(kPiChamberEq - absTheta));
    rep.woodworthItdMicros = signedSign * (pathDiffMeters / kSpeedOfSoundEq) * 1.0e6 * std::cos(localElRad);

    // Brown-Duda (1998) 球头阴影滤波参数 alpha(theta) = (1 + alpha_min/2) + (1 - alpha_min/2) * cos(theta / theta_min * pi)
    const double thetaLeft = std::acos(std::clamp(ly, -1.0, 1.0));
    const double thetaRight = std::acos(std::clamp(-ly, -1.0, 1.0));
    const double alphaMin = 0.1;
    const double thetaMinRad = 150.0 * kDegToRadEq;

    rep.leftShadowAlpha = (1.0 + 0.5 * alphaMin)
        + (1.0 - 0.5 * alphaMin) * std::cos((std::min(thetaLeft, thetaMinRad) / thetaMinRad) * kPiChamberEq);
    rep.rightShadowAlpha = (1.0 + 0.5 * alphaMin)
        + (1.0 - 0.5 * alphaMin) * std::cos((std::min(thetaRight, thetaMinRad) / thetaMinRad) * kPiChamberEq);

    // 4 kHz 处球头绕射 ILD 估算（dB，正值代表左耳更响）
    const double ratioLR = std::max(0.05, rep.leftShadowAlpha) / std::max(0.05, rep.rightShadowAlpha);
    rep.headShadowIld4kHzDb = std::clamp(18.0 * std::log10(ratioLR) * std::cos(localElRad), -22.0, 22.0);

    // Algazi (2001) 耳廓仰角主/次凹口频点映射（仰角升高时直达波与耳甲腔反射路径差缩短，凹口频点上移）
    const double elNorm = std::clamp((rep.relativeElevationDeg + 45.0) / 135.0, 0.0, 1.0);
    rep.pinnaElevationNotch1Hz = 6200.0 + 4400.0 * elNorm;
    rep.pinnaElevationNotch2Hz = 10800.0 + 3800.0 * elNorm;

    return rep;
}

RoomEqualizerCalibrationReport BinauralHeadTrackingAndRoomEqualizer::calibrateMinimumPhaseRoomEq(
    const std::array<double, 64>& measuredRoomResponseDb,
    double targetTiltDbPerOctave,
    double maxCorrectionGainDb,
    double sampleRateHz
) noexcept {
    RoomEqualizerCalibrationReport rep{};
    const double logMin = std::log(20.0);
    const double logMax = std::log(20000.0);
    const double maxGain = std::clamp(maxCorrectionGainDb, 1.0, 15.0);

    std::array<double, 64> freqs{};
    std::array<double, 64> targetCurve{};
    double preSqErr = 0.0;

    for (size_t i = 0; i < 64; ++i) {
        const double frac = static_cast<double>(i) / 63.0;
        freqs[i] = std::exp(logMin + frac * (logMax - logMin));
        const double octFrom1k = std::log2(freqs[i] / 1000.0);
        targetCurve[i] = targetTiltDbPerOctave * octFrom1k;
        const double diff = measuredRoomResponseDb[i] - targetCurve[i];
        preSqErr += diff * diff;
    }
    rep.preEqRmsErrorDb = std::sqrt(preSqErr / 64.0);

    // 6 段对数间隔最小相位峰值均衡中心频点（重点治理 55 Hz .. 4.8 kHz 房间驻波与桌面早期反射梳状滤波）
    constexpr std::array<double, 6> kBandCenters = { 63.0, 145.0, 320.0, 780.0, 1950.0, 4800.0 };
    constexpr std::array<double, 6> kBandQ = { 2.4, 2.2, 1.8, 1.6, 1.4, 1.2 };
    std::array<double, 6> bandGains{};

    double peakBoost = 0.0;
    for (size_t b = 0; b < 6; ++b) {
        size_t nearest = 0;
        double bestDist = 1.0e9;
        for (size_t i = 0; i < 64; ++i) {
            const double d = std::abs(std::log2(freqs[i] / kBandCenters[b]));
            if (d < bestDist) {
                bestDist = d;
                nearest = i;
            }
        }
        const double rawCorrection = targetCurve[nearest] - measuredRoomResponseDb[nearest];
        bandGains[b] = std::clamp(rawCorrection * 0.85, -maxGain, maxGain);
        peakBoost = std::max(peakBoost, std::max(0.0, bandGains[b]));
    }
    rep.peakHeadroomBoostDb = peakBoost;

    double postSqErr = 0.0;
    for (size_t i = 0; i < 64; ++i) {
        double eqSumDb = 0.0;
        for (size_t b = 0; b < 6; ++b) {
            eqSumDb += evaluatePeakingBiquadDb(freqs[i], kBandCenters[b], kBandQ[b], bandGains[b], sampleRateHz);
        }
        const double corrected = measuredRoomResponseDb[i] + eqSumDb;
        rep.equalizedResponse64Db[i] = corrected;
        const double diff = corrected - targetCurve[i];
        postSqErr += diff * diff;
    }
    rep.postEqRmsErrorDb = std::sqrt(postSqErr / 64.0);
    return rep;
}

} // namespace chamber
} // namespace polybox
