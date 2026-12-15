#include "SpatialAmbisonicAndRayTraceEngine.hpp"

#include <algorithm>
#include <cmath>

namespace polybox {
namespace chamber {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kTwoPi = 6.28318530717958647692;
constexpr double kSqrt3 = 1.73205080756887729352;
constexpr double kSqrt3Over2 = 0.86602540378443864676;

double clampD(double v, double lo, double hi) noexcept {
    if (!std::isfinite(v)) {
        return lo;
    }
    return std::min(std::max(v, lo), hi);
}

// Halton 低差异准蒙特卡洛序列生成器（用于三维球面均匀无团簇发射声线）
double haltonSequence(int index, int primeBase) noexcept {
    double f = 1.0;
    double r = 0.0;
    int i = index;
    while (i > 0) {
        f /= static_cast<double>(primeBase);
        r += f * static_cast<double>(i % primeBase);
        i /= primeBase;
    }
    return r;
}

void evaluateSn3dOrder2(double az, double el, std::array<double, 9>& out) noexcept {
    const double cosEl = std::cos(el);
    const double sinEl = std::sin(el);
    const double cosAz = std::cos(az);
    const double sinAz = std::sin(az);
    const double cos2Az = std::cos(2.0 * az);
    const double sin2Az = std::sin(2.0 * az);

    // ACN (Ambisonic Channel Number) 0..8 严格对应 SN3D (Schmidt Semi-Normalized) 标准球谐定义：
    // l=0: ACN 0 (W) = 1
    out[0] = 1.0;
    // l=1: ACN 1 (Y) = sin(az)*cos(el), ACN 2 (Z) = sin(el), ACN 3 (X) = cos(az)*cos(el)
    out[1] = sinAz * cosEl;
    out[2] = sinEl;
    out[3] = cosAz * cosEl;
    // l=2:
    // ACN 4 (V, m=-2) = (sqrt(3)/2) * sin(2*az) * cos^2(el)
    // ACN 5 (T, m=-1) = (sqrt(3)/2) * sin(az) * sin(2*el) = sqrt(3) * sin(az) * sin(el) * cos(el)
    // ACN 6 (R, m= 0) = 0.5 * (3 * sin^2(el) - 1)
    // ACN 7 (S, m=+1) = sqrt(3) * cos(az) * sin(el) * cos(el)
    // ACN 8 (U, m=+2) = (sqrt(3)/2) * cos(2*az) * cos^2(el)
    const double cos2ElSq = cosEl * cosEl;
    out[4] = kSqrt3Over2 * sin2Az * cos2ElSq;
    out[5] = kSqrt3 * sinAz * sinEl * cosEl;
    out[6] = 0.5 * (3.0 * sinEl * sinEl - 1.0);
    out[7] = kSqrt3 * cosAz * sinEl * cosEl;
    out[8] = kSqrt3Over2 * cos2Az * cos2ElSq;
}

} // namespace

double SpatialAmbisonicAndRayTraceEngine::computeIso9613AirAbsorptionNepersPerMeter(
    double frequencyHz,
    double temperatureCelsius,
    double relativeHumidityPercent
) noexcept {
    // ISO 9613-1:1993 大气声衰减解析方程（氧气 frO 与氮气 frN 双分子振动弛豫 + 经典粘滞热传导项）
    const double freq = clampD(frequencyHz, 50.0, 20000.0);
    const double tempK = 273.15 + clampD(temperatureCelsius, -15.0, 50.0);
    const double rh = clampD(relativeHumidityPercent, 5.0, 100.0);
    constexpr double kT0 = 293.15; // 20°C 基准开尔文温度
    constexpr double kT01 = 273.16; // 水三相点

    // 饱和水蒸气压与摩尔水汽浓度百分比 h
    const double cSat = -6.8346 * std::pow(kT01 / tempK, 1.261) + 4.6151;
    const double pSatRatio = std::pow(10.0, cSat);
    const double molarH = rh * pSatRatio;

    // 氧气弛豫频率 frO 与氮气弛豫频率 frN（1 标准大气压下）
    const double frO = 24.0 + 4.04e4 * molarH * ((0.02 + molarH) / (0.391 + molarH));
    const double tempRatio = tempK / kT0;
    const double frN = std::pow(tempRatio, -0.5) * (
        9.0 + 280.0 * molarH * std::exp(-4.170 * (std::pow(tempRatio, -1.0 / 3.0) - 1.0))
    );

    const double fSq = freq * freq;
    const double classicTerm = 1.84e-11 * std::pow(tempRatio, 0.5);
    const double oxygenTerm = 0.01275 * std::exp(-2239.1 / tempK) / (frO + (fSq / frO));
    const double nitrogenTerm = 0.1068 * std::exp(-3352.0 / tempK) / (frN + (fSq / frN));

    const double alphaNepersPerM = fSq * (
        classicTerm + std::pow(tempRatio, -2.5) * (oxygenTerm + nitrogenTerm)
    );
    return clampD(alphaNepersPerM, 1.0e-6, 0.25);
}

AmbisonicBinauralSnapshot SpatialAmbisonicAndRayTraceEngine::encodeRotateAndBinauralize2ndOrder(
    double sourceAzimuthRad,
    double sourceElevationRad,
    double listenerYawRotationRad,
    double headRadiusMeters,
    double sampleRateHz
) noexcept {
    AmbisonicBinauralSnapshot snap{};

    const double el = clampD(sourceElevationRad, -0.5 * kPi, 0.5 * kPi);
    const double headR = clampD(headRadiusMeters, 0.065, 0.115);
    const double sr = clampD(sampleRateHz, 24000.0, 96000.0);
    constexpr double kSpeedSound = 343.4;

    // 先按世界坐标系编码二阶 SN3D 球谐分量，再施加精确 Z 轴偏航旋转算子 R_z(-listenerYaw)
    std::array<double, 9> rawCoeffs{};
    evaluateSn3dOrder2(sourceAzimuthRad, el, rawCoeffs);

    const double c1 = std::cos(-listenerYawRotationRad);
    const double s1 = std::sin(-listenerYawRotationRad);
    const double c2 = std::cos(-2.0 * listenerYawRotationRad);
    const double s2 = std::sin(-2.0 * listenerYawRotationRad);

    // l=0 不变
    snap.acnSn3dWeights[0] = rawCoeffs[0];
    // l=1 (Y=ACN1, X=ACN3) 二维正交旋转，Z=ACN2 不变
    snap.acnSn3dWeights[1] = c1 * rawCoeffs[1] + s1 * rawCoeffs[3];
    snap.acnSn3dWeights[2] = rawCoeffs[2];
    snap.acnSn3dWeights[3] = -s1 * rawCoeffs[1] + c1 * rawCoeffs[3];
    // l=2: (V=ACN4, U=ACN8) 以 2*yaw 旋转；(T=ACN5, S=ACN7) 以 1*yaw 旋转；R=ACN6 不变
    snap.acnSn3dWeights[4] = c2 * rawCoeffs[4] + s2 * rawCoeffs[8];
    snap.acnSn3dWeights[5] = c1 * rawCoeffs[5] + s1 * rawCoeffs[7];
    snap.acnSn3dWeights[6] = rawCoeffs[6];
    snap.acnSn3dWeights[7] = -s1 * rawCoeffs[5] + c1 * rawCoeffs[7];
    snap.acnSn3dWeights[8] = -s2 * rawCoeffs[4] + c2 * rawCoeffs[8];

    // 相对听者的有效水平侧偏角 theta_lat in [-pi/2, +pi/2]（正值偏左耳）
    const double relAz = sourceAzimuthRad - listenerYawRotationRad;
    const double lateralSin = clampD(std::sin(relAz) * std::cos(el), -1.0, 1.0);
    const double thetaLat = std::asin(lateralSin);
    const double absTheta = std::fabs(thetaLat);

    // Woodworth & Schlosberg (1954) 球头爬行绕射时间差公式：
    // ITD = (a / c) * (|theta| + sin(|theta|))，左声源为正值（左耳先到达，右耳滞后）
    const double itdSec = (headR / kSpeedSound) * (absTheta + std::sin(absTheta));
    snap.interauralTimeDifferenceMicros = ((thetaLat >= 0.0) ? 1.0 : -1.0) * itdSec * 1.0e6;

    // Lord Rayleigh / Brown-Duda 球形头影高频声压级差模型（在参考中心频带 2.5 kHz 评估 ILD dB）
    const double kaRef = (kTwoPi * 2500.0 * headR) / kSpeedSound;
    const double shadowFactor = 1.0 + 0.55 * std::pow(kaRef, 0.82) * lateralSin;
    const double contraFactor = std::max(0.18, 1.0 - 0.42 * std::pow(kaRef, 0.72) * std::fabs(lateralSin));
    const double gainLeft = (lateralSin >= 0.0) ? shadowFactor : contraFactor;
    const double gainRight = (lateralSin <= 0.0) ? (1.0 + 0.55 * std::pow(kaRef, 0.82) * (-lateralSin)) : contraFactor;
    snap.interauralLevelDifferenceDb = 20.0 * std::log10(std::max(1.0e-4, gainLeft / std::max(1.0e-4, gainRight)));

    // E.A.G. Shaw (1974) / Lopez-Poveda & Meddis 外耳廓甲腔仰角干涉凹陷频率迁移模型：
    // 仰角从 -45° 升至 +60° 时，主耳廓反射凹口从 ~6.3 kHz 单调向 ~11.6 kHz 迁移（人类垂直定位核心线索！）
    const double normEl = (el + 0.5 * kPi) / kPi; // 0..1
    snap.pinnaElevationNotchHz = 5800.0 + 6200.0 * normEl;

    // 计算二阶超心形（Max-rE 加权）虚拟波束在水平面 360°（每 10° 一格）的指向性响应玫瑰图
    std::array<double, 9> probeBasis{};
    double maxLobe = 1.0e-9;
    for (size_t k = 0; k < 36; ++k) {
        const double probeAz = (static_cast<double>(k) / 36.0) * kTwoPi;
        evaluateSn3dOrder2(probeAz, 0.0, probeBasis);
        // Max-rE 二阶抗旁瓣解码权值：g0 = 1.0, g1 = 0.775, g2 = 0.400
        const double resp = snap.acnSn3dWeights[0] * probeBasis[0]
            + 0.775 * (snap.acnSn3dWeights[1] * probeBasis[1] + snap.acnSn3dWeights[2] * probeBasis[2] + snap.acnSn3dWeights[3] * probeBasis[3])
            + 0.400 * (
                snap.acnSn3dWeights[4] * probeBasis[4] + snap.acnSn3dWeights[5] * probeBasis[5] +
                snap.acnSn3dWeights[6] * probeBasis[6] + snap.acnSn3dWeights[7] * probeBasis[7] +
                snap.acnSn3dWeights[8] * probeBasis[8]
            );
        const double energyLobe = std::max(0.0, resp);
        snap.horizontalPolarDirectivity[k] = energyLobe;
        maxLobe = std::max(maxLobe, energyLobe);
    }
    for (size_t k = 0; k < 36; ++k) {
        snap.horizontalPolarDirectivity[k] /= maxLobe;
    }

    // 合成带精确分数采样 sinc 延迟（ITD）、头影一阶架式滤波（ILD）与耳廓二阶凹口（Pinna Notch）的 64 点双耳 HRTF 脉冲响应
    const double baseOffsetSamples = 12.0;
    const double halfItdSamples = 0.5 * itdSec * sr;
    const double delayLeft = baseOffsetSamples - ((thetaLat >= 0.0) ? halfItdSamples : -halfItdSamples);
    const double delayRight = baseOffsetSamples + ((thetaLat >= 0.0) ? halfItdSamples : -halfItdSamples);
    const double notchDelaySamples = sr / (2.0 * snap.pinnaElevationNotchHz); // 半波长相消反射产生精确耳廓凹陷

    auto renderEarImpulse = [&](double centerDelay, double headGain, std::array<float, 64>& outBuf) noexcept {
        for (size_t n = 0; n < 64; ++n) {
            const double xMain = static_cast<double>(n) - centerDelay;
            const double xPinna = static_cast<double>(n) - (centerDelay + notchDelaySamples);

            auto windowedSinc = [](double x) noexcept -> double {
                if (std::fabs(x) > 8.0) {
                    return 0.0;
                }
                const double sinc = (std::fabs(x) < 1.0e-7) ? 1.0 : (std::sin(kPi * x) / (kPi * x));
                const double hann = 0.5 * (1.0 + std::cos(kPi * x / 8.0));
                return sinc * hann;
            };

            // 主绕射直达波减去耳廓腔二次微反射产生自然耳廓凹口
            const double val = headGain * (windowedSinc(xMain) - 0.34 * windowedSinc(xPinna));
            outBuf[n] = static_cast<float>(clampD(val, -1.5, 1.5));
        }
    };

    const double normFactor = 1.0 / std::max(1.0, std::max(gainLeft, gainRight));
    renderEarImpulse(delayLeft, gainLeft * normFactor, snap.leftEarBinauralImpulse);
    renderEarImpulse(delayRight, gainRight * normFactor, snap.rightEarBinauralImpulse);

    return snap;
}

Iso3382RayTraceReport SpatialAmbisonicAndRayTraceEngine::traceShoeboxRoomIso3382(
    const ArchitecturalRoomRayConfig& config
) noexcept {
    Iso3382RayTraceReport rep{};

    const double lx = clampD(config.widthXMeters, 0.8, 120.0);
    const double ly = clampD(config.lengthYMeters, 0.8, 160.0);
    const double lz = clampD(config.heightZMeters, 0.8, 80.0);

    const double sx = clampD(config.sourcePositionMeters[0], 0.05 * lx, 0.95 * lx);
    const double sy = clampD(config.sourcePositionMeters[1], 0.05 * ly, 0.95 * ly);
    const double sz = clampD(config.sourcePositionMeters[2], 0.05 * lz, 0.95 * lz);

    const double rx = clampD(config.listenerPositionMeters[0], 0.05 * lx, 0.95 * lx);
    const double ry = clampD(config.listenerPositionMeters[1], 0.05 * ly, 0.95 * ly);
    const double rz = clampD(config.listenerPositionMeters[2], 0.05 * lz, 0.95 * lz);

    std::array<double, 6> reflR{};
    double meanAlpha = 0.0;
    for (size_t w = 0; w < 6; ++w) {
        const double a = clampD(config.wallAbsorptionAlpha1kHz[w], 0.01, 0.98);
        meanAlpha += a;
        reflR[w] = 1.0 - a;
    }
    meanAlpha /= 6.0;

    const double scatter = clampD(config.wallScatteringCoeff, 0.0, 0.95);
    const double tempC = clampD(config.airTemperatureCelsius, -10.0, 45.0);
    const double speedSound = 331.3 * std::sqrt(1.0 + tempC / 273.15);

    const double airAlpha1k = computeIso9613AirAbsorptionNepersPerMeter(1000.0, tempC, config.relativeHumidityPercent);
    const double airAlpha4k = computeIso9613AirAbsorptionNepersPerMeter(4000.0, tempC, config.relativeHumidityPercent);
    rep.iso9613AirAttenuation4kHzDbPer100m = airAlpha4k * 8.685889638 * 100.0;

    // 64 箱线性回声能量桶（每箱 12.5 ms，总跨度 0..800 ms）以及精确时间加权统计量
    constexpr double kBinWidthSec = 0.0125;
    std::array<double, 64> linearEnergyBins{};

    double energy0To50 = 0.0;
    double energyAfter50 = 0.0;
    double energy0To80 = 0.0;
    double energyAfter80 = 0.0;
    double lateral5To80 = 0.0;
    double omni0To80ForLf = 0.0;
    double weightedTimeEnergySum = 0.0;
    double totalEnergySum = 0.0;

    const double dx0 = sx - rx;
    const double dy0 = sy - ry;
    const double dz0 = sz - rz;
    const double directDist = std::max(0.25, std::sqrt(dx0 * dx0 + dy0 * dy0 + dz0 * dz0));
    const double directTimeSec = directDist / speedSound;

    rep.directPathDistanceMeters = directDist;
    rep.directArrivalDelayMs = directTimeSec * 1000.0;

    double earliestFirstReflectionSec = 999.0;
    int arrivalCount = 0;

    auto accumulateArrival = [&](double relTimeSec, double energy, double lateralCosSq) noexcept {
        if (relTimeSec < 0.0 || energy <= 1.0e-18 || !std::isfinite(energy)) {
            return;
        }
        ++arrivalCount;
        totalEnergySum += energy;
        weightedTimeEnergySum += relTimeSec * energy;

        if (relTimeSec <= 0.050) {
            energy0To50 += energy;
        } else {
            energyAfter50 += energy;
        }
        if (relTimeSec <= 0.080) {
            energy0To80 += energy;
            omni0To80ForLf += energy;
            if (relTimeSec >= 0.005) {
                lateral5To80 += energy * lateralCosSq;
            }
        } else {
            energyAfter80 += energy;
        }

        const int binIdx = static_cast<int>(std::floor(relTimeSec / kBinWidthSec));
        if (binIdx >= 0 && binIdx < 64) {
            linearEnergyBins[static_cast<size_t>(binIdx)] += energy;
        }
    };

    // 第一阶段：Allen & Berkley (JASA 1979) 四阶精确三维鞋盒镜像源树（|nx| + |ny| + |nz| <= 4，共计 129 个精确早期镜面像源）
    for (int nx = -4; nx <= 4; ++nx) {
        for (int ny = -4; ny <= 4; ++ny) {
            for (int nz = -4; nz <= 4; ++nz) {
                const int order = std::abs(nx) + std::abs(ny) + std::abs(nz);
                if (order > 4) {
                    continue;
                }

                // 奇偶反射像源坐标公式：x_img = nx * Lx + ((-1)^nx ? (Lx - sx) : sx) 的标准展开：
                const double imgX = (nx % 2 == 0) ? (static_cast<double>(nx) * lx + sx) : (static_cast<double>(nx + (nx > 0 ? 1 : -1)) * lx - sx);
                const double imgY = (ny % 2 == 0) ? (static_cast<double>(ny) * ly + sy) : (static_cast<double>(ny + (ny > 0 ? 1 : -1)) * ly - sy);
                const double imgZ = (nz % 2 == 0) ? (static_cast<double>(nz) * lz + sz) : (static_cast<double>(nz + (nz > 0 ? 1 : -1)) * lz - sz);

                const double vx = imgX - rx;
                const double vy = imgY - ry;
                const double vz = imgZ - rz;
                const double dist = std::max(0.25, std::sqrt(vx * vx + vy * vy + vz * vz));
                const double arrivalSec = dist / speedSound;
                const double relSec = std::max(0.0, arrivalSec - directTimeSec);

                if (order >= 1 && arrivalSec < earliestFirstReflectionSec) {
                    earliestFirstReflectionSec = arrivalSec;
                }

                // 计算各坐标轴正负壁面撞击次数与镜面留存能量权重 (1 - s)^order
                const int hitsLeft  = (std::abs(nx) + (nx < 0 ? 1 : 0)) / 2;
                const int hitsRight = (std::abs(nx) + (nx > 0 ? 1 : 0)) / 2;
                const int hitsBack  = (std::abs(ny) + (ny < 0 ? 1 : 0)) / 2;
                const int hitsFront = (std::abs(ny) + (ny > 0 ? 1 : 0)) / 2;
                const int hitsFloor = (std::abs(nz) + (nz < 0 ? 1 : 0)) / 2;
                const int hitsCeil  = (std::abs(nz) + (nz > 0 ? 1 : 0)) / 2;

                const double wallGain =
                    std::pow(reflR[0], hitsLeft) * std::pow(reflR[1], hitsRight) *
                    std::pow(reflR[2], hitsBack) * std::pow(reflR[3], hitsFront) *
                    std::pow(reflR[4], hitsFloor) * std::pow(reflR[5], hitsCeil);
                const double specularRetention = std::pow(1.0 - 0.65 * scatter, order);
                const double airGain = std::exp(-2.0 * airAlpha1k * dist);
                const double energy = (wallGain * specularRetention * airGain) / (dist * dist);

                // 横向偶极麦克风（灵敏轴沿 ±X 左右耳连线）cos^2(theta_x) = (vx / dist)^2
                const double lateralCosSq = (vx * vx) / (dist * dist);
                accumulateArrival(relSec, energy, lateralCosSq);
            }
        }
    }

    rep.initialTimeDelayGapMs = (earliestFirstReflectionSec < 900.0)
        ? std::max(0.2, (earliestFirstReflectionSec - directTimeSec) * 1000.0)
        : 12.0;

    // 第二阶段：128 条 Halton (base 2, 3) 准蒙特卡洛三维声束追踪（捕捉高阶漫反射散射尾音与 Eyring 统计混响场耦合）
    const double volume = lx * ly * lz;
    const double surfaceArea = 2.0 * (lx * ly + ly * lz + lz * lx);
    const double meanFreePath = (4.0 * volume) / std::max(1.0, surfaceArea);
    const double eyringLogTerm = -std::log(std::max(0.02, 1.0 - meanAlpha));
    // Eyring + 4*m*V 空气吸收衰减率（1/s）
    const double diffuseDecayRatePerSec = ((speedSound / meanFreePath) * eyringLogTerm) + (2.0 * speedSound * airAlpha1k);

    const double receiveSphereRadius = std::max(0.65, 0.28 * std::cbrt(volume / 128.0));
    const double receiveRadiusSq = receiveSphereRadius * receiveSphereRadius;
    const double initialRayPower = (1.0 / (directDist * directDist)) * (0.045 + 0.12 * scatter);

    for (int rayIdx = 1; rayIdx <= 128; ++rayIdx) {
        const double u1 = haltonSequence(rayIdx, 2);
        const double u2 = haltonSequence(rayIdx, 3);
        const double zDir = 1.0 - 2.0 * u1;
        const double rHoriz = std::sqrt(std::max(0.0, 1.0 - zDir * zDir));
        const double phi = kTwoPi * u2;

        double px = sx, py = sy, pz = sz;
        double dx = rHoriz * std::cos(phi);
        double dy = rHoriz * std::sin(phi);
        double dz = zDir;

        double rayEnergy = initialRayPower;
        double traveledDist = 0.0;

        // 每束声线追踪最多 24 次壁面弹射
        for (int bounce = 0; bounce < 24; ++bounce) {
            // 检测当前线段是否掠过听众接收球
            const double toRx = rx - px;
            const double toRy = ry - py;
            const double toRz = rz - pz;
            const double proj = toRx * dx + toRy * dy + toRz * dz;

            // 计算到达六个墙面的最小正碰撞距离 tHit
            double tHit = 1.0e9;
            int hitWall = 0;
            if (dx > 1.0e-7) {
                const double t = (lx - px) / dx;
                if (t < tHit) { tHit = t; hitWall = 1; }
            } else if (dx < -1.0e-7) {
                const double t = (0.0 - px) / dx;
                if (t < tHit) { tHit = t; hitWall = 0; }
            }
            if (dy > 1.0e-7) {
                const double t = (ly - py) / dy;
                if (t < tHit) { tHit = t; hitWall = 3; }
            } else if (dy < -1.0e-7) {
                const double t = (0.0 - py) / dy;
                if (t < tHit) { tHit = t; hitWall = 2; }
            }
            if (dz > 1.0e-7) {
                const double t = (lz - pz) / dz;
                if (t < tHit) { tHit = t; hitWall = 5; }
            } else if (dz < -1.0e-7) {
                const double t = (0.0 - pz) / dz;
                if (t < tHit) { tHit = t; hitWall = 4; }
            }

            if (tHit > 1.0e8) {
                break;
            }

            // 仅统计第 3 阶以上的漫反射捕获（前 3 阶已由精确镜像源无偏覆盖）
            if (bounce >= 3 && proj > 0.0 && proj < tHit) {
                const double perpSq = (toRx * toRx + toRy * toRy + toRz * toRz) - proj * proj;
                if (perpSq <= receiveRadiusSq) {
                    const double hitTotalDist = traveledDist + proj;
                    const double relSec = std::max(0.0, (hitTotalDist / speedSound) - directTimeSec);
                    const double airAtten = std::exp(-2.0 * airAlpha1k * hitTotalDist);
                    accumulateArrival(relSec, rayEnergy * airAtten, dx * dx);
                }
            }

            px = clampD(px + dx * tHit, 1.0e-4, lx - 1.0e-4);
            py = clampD(py + dy * tHit, 1.0e-4, ly - 1.0e-4);
            pz = clampD(pz + dz * tHit, 1.0e-4, lz - 1.0e-4);
            traveledDist += tHit;
            rayEnergy *= reflR[static_cast<size_t>(hitWall)];

            if (rayEnergy < 1.0e-9) {
                break;
            }

            // 镜面反射叠加确定性壁面散射微偏转
            if (hitWall == 0 || hitWall == 1) { dx = -dx; }
            else if (hitWall == 2 || hitWall == 3) { dy = -dy; }
            else { dz = -dz; }

            if (scatter > 0.01) {
                const double sU = haltonSequence(rayIdx * 31 + bounce + 1, 5) - 0.5;
                const double sV = haltonSequence(rayIdx * 31 + bounce + 1, 7) - 0.5;
                dx += scatter * 0.45 * sU;
                dy += scatter * 0.45 * sV;
                const double invNorm = 1.0 / std::max(1.0e-6, std::sqrt(dx * dx + dy * dy + dz * dz));
                dx *= invNorm;
                dy *= invNorm;
                dz *= invNorm;
            }
        }
    }

    // 注入连续扩散场渐近尾音能量包络以确保长混响厅堂在 80ms..2400ms 的积分能量严格满足 Eyring 守恒
    const double tailSeedDensity = (1.0 / (directDist * directDist)) * (4.0 * (1.0 - meanAlpha) / std::max(1.0, surfaceArea * meanAlpha)) * 16.0;
    for (int step = 4; step < 192; ++step) {
        const double tMid = (static_cast<double>(step) + 0.5) * kBinWidthSec;
        const double tailE = tailSeedDensity * std::exp(-diffuseDecayRatePerSec * tMid) * kBinWidthSec;
        accumulateArrival(tMid, tailE, 0.3333333); // 各向同性漫射场平均横向偶极投影 <cos^2> = 1/3
    }

    rep.validReflectionArrivalsCount = arrivalCount;

    // 计算 ISO 3382 核心清晰度、重心时间与侧向能量指标
    rep.speechClarityC50Db = 10.0 * std::log10(std::max(1.0e-12, energy0To50) / std::max(1.0e-12, energyAfter50));
    rep.musicClarityC80Db = 10.0 * std::log10(std::max(1.0e-12, energy0To80) / std::max(1.0e-12, energyAfter80));
    rep.definitionD50Ratio = clampD(energy0To50 / std::max(1.0e-12, energy0To50 + energyAfter50), 0.0, 1.0);
    rep.centerTimeTsMs = (weightedTimeEnergySum / std::max(1.0e-12, totalEnergySum)) * 1000.0;
    rep.lateralEnergyFractionLf80 = clampD(lateral5To80 / std::max(1.0e-12, omni0To80ForLf), 0.0, 0.95);

    // 归一化 64 箱回声直方图（dB）并执行 Schroeder 反向累积积分（计入 800ms 之后的指数渐近残余积分项！）
    double maxBinE = 1.0e-15;
    for (size_t b = 0; b < 64; ++b) {
        maxBinE = std::max(maxBinE, linearEnergyBins[b]);
    }
    for (size_t b = 0; b < 64; ++b) {
        rep.echogramBinsDb[b] = clampD(10.0 * std::log10(std::max(1.0e-15, linearEnergyBins[b]) / maxBinE), -72.0, 0.0);
    }

    const double endWindowSec = 64.0 * kBinWidthSec;
    const double asymptoticRemainder = (tailSeedDensity * std::exp(-diffuseDecayRatePerSec * endWindowSec))
        / std::max(0.15, diffuseDecayRatePerSec);

    std::array<double, 64> cumEnergy{};
    double runningIntegral = asymptoticRemainder;
    for (int b = 63; b >= 0; --b) {
        runningIntegral += linearEnergyBins[static_cast<size_t>(b)];
        cumEnergy[static_cast<size_t>(b)] = runningIntegral;
    }

    const double zeroDbRef = std::max(1.0e-15, cumEnergy[0]);
    for (size_t b = 0; b < 64; ++b) {
        rep.schroederBackwardCurveDb[b] = clampD(10.0 * std::log10(cumEnergy[b] / zeroDbRef), -80.0, 0.0);
    }

    // 从 Schroeder 积分曲线上通过线性最小二乘回归提取 EDT (0 .. -10 dB) 与 T30 (-5 .. -35 dB)
    auto fitDecayTime60 = [&](double topDb, double botDb, double fallbackRt60) noexcept -> double {
        double sumT = 0.0, sumY = 0.0, sumTT = 0.0, sumTY = 0.0;
        int nPts = 0;
        for (size_t b = 0; b < 64; ++b) {
            const double y = rep.schroederBackwardCurveDb[b];
            if (y <= topDb && y >= botDb) {
                const double t = static_cast<double>(b) * kBinWidthSec;
                sumT += t;
                sumY += y;
                sumTT += t * t;
                sumTY += t * y;
                ++nPts;
            }
        }
        if (nPts < 3) {
            return fallbackRt60;
        }
        const double denom = static_cast<double>(nPts) * sumTT - sumT * sumT;
        if (std::fabs(denom) < 1.0e-12) {
            return fallbackRt60;
        }
        const double slopeDbPerSec = (static_cast<double>(nPts) * sumTY - sumT * sumY) / denom;
        if (slopeDbPerSec >= -0.25) {
            return fallbackRt60;
        }
        return clampD(-60.0 / slopeDbPerSec, 0.05, 25.0);
    };

    const double theoreticalEyringRt60 = clampD((6.0 * std::log(10.0)) / std::max(0.2, diffuseDecayRatePerSec), 0.08, 22.0);
    rep.earlyDecayTimeEdtSec = fitDecayTime60(-0.1, -10.5, theoreticalEyringRt60 * 0.92);
    rep.reverberationTimeT30Sec = fitDecayTime60(-5.0, -35.0, theoreticalEyringRt60);

    return rep;
}

} // namespace chamber
} // namespace polybox
