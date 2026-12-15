#include "KirchhoffPlateAndTimpaniFdtdSolver.hpp"

#include <algorithm>
#include <cmath>

namespace polybox {
namespace luthiery {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kTwoPi = 6.28318530717958647692;

double clampVal(double v, double lo, double hi) noexcept {
    if (!std::isfinite(v)) {
        return lo;
    }
    return std::min(std::max(v, lo), hi);
}

// 圆形薄膜贝塞尔函数 J_m(alpha_mn) = 0 的前 8 个标准特征根：
// 0:(0,1)=2.40482556, 1:(1,1)=3.83170597, 2:(2,1)=5.13562230, 3:(0,2)=5.52007811,
// 4:(3,1)=6.38016190, 5:(1,2)=7.01558667, 6:(4,1)=7.58834243, 7:(5,1)=8.77148382
constexpr std::array<double, 8> kBesselMembraneRoots = {
    2.404825557695773,
    3.831705970207512,
    5.135622301840683,
    5.520078110286311,
    6.380161895923984,
    7.015586669815619,
    7.588342434503804,
    8.771483815959954
};

// 各模态角节线阶数 m（m == 0 为轴对称模态，会压缩铜釜封闭空气腔体积！）
constexpr std::array<int, 8> kModalAzimuthalM = { 0, 1, 2, 0, 3, 1, 4, 5 };

// 外部半无限声场辐射附加空气质量因子（Christian et al., JASA 1984 交响定音鼓实测绿函数耦合系数）
constexpr std::array<double, 8> kAirMassLoadingCoeff = {
    0.785, 0.562, 0.368, 0.295, 0.258, 0.214, 0.192, 0.149
};

} // namespace

KirchhoffFdtdSnapshot KirchhoffPlateAndTimpaniFdtdSolver::simulateOrthotropicPlateImpulse(
    const OrthotropicPlateConfig& config,
    double strikeNormX,
    double strikeNormY,
    double pickupNormX,
    double pickupNormY,
    double strikeVelocityMetersPerSec,
    int simulationAudioFrames
) noexcept {
    KirchhoffFdtdSnapshot snap{};

    const double lx = clampVal(config.lengthXMeters, 0.08, 2.50);
    const double ly = clampVal(config.lengthYMeters, 0.08, 2.50);
    const double h = clampVal(config.thicknessMeters, 0.0008, 0.050);
    const double rho = clampVal(config.densityKgPerM3, 120.0, 22000.0);
    const double ex = clampVal(config.youngsModulusXPa, 1.0e8, 4.5e11);
    const double ey = clampVal(config.youngsModulusYPa, 5.0e7, 4.5e11);
    const double gxy = clampVal(config.shearModulusXYPa, 2.0e7, 1.8e11);
    const double nuXY = clampVal(config.poissonRatioXY, 0.02, 0.48);
    const double nuYX = clampVal(nuXY * (ey / ex), 0.002, 0.48);

    const double denomOrtho = std::max(0.05, 1.0 - nuXY * nuYX);
    const double h3 = h * h * h;
    const double dxRig = (ex * h3) / (12.0 * denomOrtho);
    const double dyRig = (ey * h3) / (12.0 * denomOrtho);
    const double dxyRig = (nuYX * dxRig) + (gxy * h3 / 6.0);

    snap.flexuralRigidityDx = dxRig;
    snap.flexuralRigidityDy = dyRig;

    const double areaMass = rho * h;
    // 简支正交各向异性薄板理论首阶基频：
    // omega_(1,1) = (pi^2 / sqrt(rho * h)) * sqrt( Dx / Lx^4 + 2 * Dxy / (Lx^2 * Ly^2) + Dy / Ly^4 )
    double bcFreqFactor = 1.0;
    switch (config.boundaryCondition) {
        case PlateBoundaryCondition::SimplySupportedHinged:
            bcFreqFactor = 1.00;
            break;
        case PlateBoundaryCondition::ClampedRigidRim:
            bcFreqFactor = 1.825;
            break;
        case PlateBoundaryCondition::FreeFloatingSoundboard:
            bcFreqFactor = 1.142;
            break;
        case PlateBoundaryCondition::CenterBossCymbalMount:
            bcFreqFactor = 0.685;
            break;
    }

    const double invLx2 = 1.0 / (lx * lx);
    const double invLy2 = 1.0 / (ly * ly);
    const double modalStiffTerm = dxRig * invLx2 * invLx2 + 2.0 * dxyRig * invLx2 * invLy2 + dyRig * invLy2 * invLy2;
    snap.analyticalFundamentalHz = bcFreqFactor * (kPi * 0.5) * std::sqrt(modalStiffTerm / areaMass);

    // 16×16 内部活动网格（带 2 层幽灵边界，总数组 20×20 = 400 双精度单元，纯栈分配）
    constexpr int kN = 16;
    constexpr int kPad = 2;
    constexpr int kStride = kN + 2 * kPad; // 20
    const double hx = lx / static_cast<double>(kN + 1);
    const double hy = ly / static_cast<double>(kN + 1);

    // 二维四阶双调和显式差分 CFL 稳定性条件：
    // dt <= 0.5 / sqrt( (Dx / (rho*h)) / hx^4 * 16 + ... ) => 选择过采样内部子步确保 mu_cfl <= 0.18 < 0.25
    const double kx4 = (dxRig / areaMass) / (hx * hx * hx * hx);
    const double ky4 = (dyRig / areaMass) / (hy * hy * hy * hy);
    const double kxy4 = (2.0 * dxyRig / areaMass) / (hx * hx * hy * hy);
    const double biharmonicSpectralRadius = std::sqrt(std::max(1.0, kx4 + ky4 + kxy4));

    const double baseAudioRate = 48000.0;
    const double maxSafeDt = 0.18 / biharmonicSpectralRadius;
    const int substepsPerSample = std::max(1, std::min(32, static_cast<int>(std::ceil((1.0 / baseAudioRate) / maxSafeDt))));
    const double dt = (1.0 / baseAudioRate) / static_cast<double>(substepsPerSample);

    snap.effectiveInternalSampleRateHz = baseAudioRate * static_cast<double>(substepsPerSample);
    snap.cflStabilityNumber = dt * biharmonicSpectralRadius;

    std::array<double, kStride * kStride> uPrev{};
    std::array<double, kStride * kStride> uCurr{};
    std::array<double, kStride * kStride> uNext{};

    auto idx = [](int ix, int iy) constexpr noexcept -> size_t {
        return static_cast<size_t>(iy * kStride + ix);
    };

    // 注入二维高斯平滑汉宁空间脉冲初速度场，防止网格奈奎斯特高频混叠
    const double sx = clampVal(strikeNormX, 0.08, 0.92) * static_cast<double>(kN - 1);
    const double sy = clampVal(strikeNormY, 0.08, 0.92) * static_cast<double>(kN - 1);
    const double v0 = clampVal(strikeVelocityMetersPerSec, 0.05, 12.0);

    for (int j = 0; j < kN; ++j) {
        for (int i = 0; i < kN; ++i) {
            const double dxCell = static_cast<double>(i) - sx;
            const double dyCell = static_cast<double>(j) - sy;
            const double rSq = dxCell * dxCell + dyCell * dyCell;
            if (rSq < 6.25) {
                const double spatialWeight = 0.5 * (1.0 + std::cos(kPi * std::sqrt(rSq) / 2.5));
                uCurr[idx(i + kPad, j + kPad)] = v0 * dt * spatialWeight;
            }
        }
    }

    const int pickI = kPad + std::max(1, std::min(kN - 2, static_cast<int>(std::llround(clampVal(pickupNormX, 0.08, 0.92) * (kN - 1)))));
    const int pickJ = kPad + std::max(1, std::min(kN - 2, static_cast<int>(std::llround(clampVal(pickupNormY, 0.08, 0.92) * (kN - 1)))));

    const double sig0 = clampVal(config.airViscousDampingPerSec, 0.05, 80.0);
    const double sig1 = clampVal(config.thermoelasticBiharmonicDamping, 0.0, 0.25);

    const double cDx = (dxRig / areaMass) / (hx * hx * hx * hx);
    const double cDy = (dyRig / areaMass) / (hy * hy * hy * hy);
    const double cDxy = (2.0 * dxyRig / areaMass) / (hx * hx * hy * hy);
    const double invHx2 = 1.0 / (hx * hx);
    const double invHy2 = 1.0 / (hy * hy);

    auto applyBoundaryGhostCells = [&](std::array<double, kStride * kStride>& field) noexcept {
        for (int k = kPad; k < kPad + kN; ++k) {
            if (config.boundaryCondition == PlateBoundaryCondition::SimplySupportedHinged) {
                // 简支：边界 u = 0，二阶弯矩 u_nn = 0 => 奇对称镜像 u[-1] = -u[+1]
                field[idx(1, k)] = 0.0;
                field[idx(0, k)] = -field[idx(2, k)];
                field[idx(kPad + kN, k)] = 0.0;
                field[idx(kPad + kN + 1, k)] = -field[idx(kPad + kN - 1, k)];

                field[idx(k, 1)] = 0.0;
                field[idx(k, 0)] = -field[idx(k, 2)];
                field[idx(k, kPad + kN)] = 0.0;
                field[idx(k, kPad + kN + 1)] = -field[idx(k, kPad + kN - 1)];
            } else if (config.boundaryCondition == PlateBoundaryCondition::ClampedRigidRim) {
                // 固支：边界 u = 0 且斜率 u_n = 0 => 偶对称镜像 u[-1] = +u[+1]
                field[idx(1, k)] = 0.0;
                field[idx(0, k)] = field[idx(2, k)];
                field[idx(kPad + kN, k)] = 0.0;
                field[idx(kPad + kN + 1, k)] = field[idx(kPad + kN - 1, k)];

                field[idx(k, 1)] = 0.0;
                field[idx(k, 0)] = field[idx(k, 2)];
                field[idx(k, kPad + kN)] = 0.0;
                field[idx(k, kPad + kN + 1)] = field[idx(k, kPad + kN - 1)];
            } else {
                // 自由音板 / 中心孔吊钹：零剪力零弯矩二阶线性外推衰减幽灵层
                field[idx(1, k)] = 0.92 * field[idx(2, k)];
                field[idx(0, k)] = 0.84 * field[idx(2, k)];
                field[idx(kPad + kN, k)] = 0.92 * field[idx(kPad + kN - 1, k)];
                field[idx(kPad + kN + 1, k)] = 0.84 * field[idx(kPad + kN - 1, k)];

                field[idx(k, 1)] = 0.92 * field[idx(k, 2)];
                field[idx(k, 0)] = 0.84 * field[idx(k, 2)];
                field[idx(k, kPad + kN)] = 0.92 * field[idx(k, kPad + kN - 1)];
                field[idx(k, kPad + kN + 1)] = 0.84 * field[idx(k, kPad + kN - 1)];
            }
        }
        if (config.boundaryCondition == PlateBoundaryCondition::CenterBossCymbalMount) {
            // 中心圆顶吊孔固定死点约束
            const int mid = kPad + kN / 2;
            field[idx(mid, mid)] = 0.0;
        }
    };

    const int frames = std::max(16, std::min(simulationAudioFrames, 128));
    double maxPickupVel = 1.0e-12;

    for (int frame = 0; frame < frames; ++frame) {
        for (int sub = 0; sub < substepsPerSample; ++sub) {
            applyBoundaryGhostCells(uCurr);
            applyBoundaryGhostCells(uPrev);

            const double denomTime = 1.0 + sig0 * dt;
            const double dt2 = dt * dt;

            for (int j = kPad; j < kPad + kN; ++j) {
                for (int i = kPad; i < kPad + kN; ++i) {
                    const double uc = uCurr[idx(i, j)];
                    const double up = uPrev[idx(i, j)];

                    // 四阶顺纹差分 d^4 u / dx^4
                    const double d4x = uCurr[idx(i - 2, j)] - 4.0 * uCurr[idx(i - 1, j)] + 6.0 * uc
                        - 4.0 * uCurr[idx(i + 1, j)] + uCurr[idx(i + 2, j)];
                    // 四阶横纹差分 d^4 u / dy^4
                    const double d4y = uCurr[idx(i, j - 2)] - 4.0 * uCurr[idx(i, j - 1)] + 6.0 * uc
                        - 4.0 * uCurr[idx(i, j + 1)] + uCurr[idx(i, j + 2)];
                    // 四阶混合扭转差分 d^4 u / (dx^2 dy^2)
                    const double d2x2y = (
                        uCurr[idx(i + 1, j + 1)] + uCurr[idx(i + 1, j - 1)] +
                        uCurr[idx(i - 1, j + 1)] + uCurr[idx(i - 1, j - 1)]
                        - 2.0 * (uCurr[idx(i + 1, j)] + uCurr[idx(i - 1, j)] + uCurr[idx(i, j + 1)] + uCurr[idx(i, j - 1)])
                        + 4.0 * uc
                    );

                    const double biharmonicTerm = cDx * d4x + cDy * d4y + cDxy * d2x2y;

                    // 频变热弹性拉普拉斯速度阻尼 sigma1 * nabla^2 (du/dt)
                    const double lapCurr = (uCurr[idx(i + 1, j)] - 2.0 * uc + uCurr[idx(i - 1, j)]) * invHx2
                        + (uCurr[idx(i, j + 1)] - 2.0 * uc + uCurr[idx(i, j - 1)]) * invHy2;
                    const double lapPrev = (uPrev[idx(i + 1, j)] - 2.0 * up + uPrev[idx(i - 1, j)]) * invHx2
                        + (uPrev[idx(i, j + 1)] - 2.0 * up + uPrev[idx(i, j - 1)]) * invHy2;
                    const double highFreqDamp = sig1 * ((lapCurr - lapPrev) / dt);

                    const double nextVal = (
                        2.0 * uc - (1.0 - sig0 * dt) * up
                        - dt2 * biharmonicTerm
                        + dt2 * highFreqDamp
                    ) / denomTime;

                    uNext[idx(i, j)] = clampVal(nextVal, -0.05, 0.05);
                }
            }

            if (config.boundaryCondition == PlateBoundaryCondition::CenterBossCymbalMount) {
                const int mid = kPad + kN / 2;
                uNext[idx(mid, mid)] = 0.0;
            }

            uPrev = uCurr;
            uCurr = uNext;
        }

        const double vel = (uCurr[idx(pickI, pickJ)] - uPrev[idx(pickI, pickJ)]) / dt;
        maxPickupVel = std::max(maxPickupVel, std::fabs(vel));
        snap.pickupVelocityWaveform[static_cast<size_t>(frame)] = static_cast<float>(vel);
    }

    // 归一化拾音脉冲波形
    const float invVel = static_cast<float>(1.0 / maxPickupVel);
    for (int f = 0; f < frames; ++f) {
        snap.pickupVelocityWaveform[static_cast<size_t>(f)] *= invVel;
    }

    // 提取 16×16 归一化横向位移热力场并累积机械总能量
    double maxDispAbs = 1.0e-14;
    double totalEnergy = 0.0;
    const double cellArea = hx * hy;

    for (int j = 0; j < kN; ++j) {
        for (int i = 0; i < kN; ++i) {
            const double u = uCurr[idx(i + kPad, j + kPad)];
            const double up = uPrev[idx(i + kPad, j + kPad)];
            const double vel = (u - up) / dt;
            maxDispAbs = std::max(maxDispAbs, std::fabs(u));

            const double uxx = (uCurr[idx(i + kPad + 1, j + kPad)] - 2.0 * u + uCurr[idx(i + kPad - 1, j + kPad)]) * invHx2;
            const double uyy = (uCurr[idx(i + kPad, j + kPad + 1)] - 2.0 * u + uCurr[idx(i + kPad, j + kPad - 1)]) * invHy2;
            const double kineticE = 0.5 * areaMass * vel * vel * cellArea;
            const double strainE = 0.5 * (dxRig * uxx * uxx + dyRig * uyy * uyy) * cellArea;
            totalEnergy += (kineticE + strainE);
        }
    }

    snap.totalStrainAndKineticEnergyJ = totalEnergy;
    for (int j = 0; j < kN; ++j) {
        for (int i = 0; i < kN; ++i) {
            const size_t flat = static_cast<size_t>(j * kN + i);
            snap.normalizedDisplacementGrid[flat] = uCurr[idx(i + kPad, j + kPad)] / maxDispAbs;
        }
    }

    return snap;
}

TimpaniKettleModalReport KirchhoffPlateAndTimpaniFdtdSolver::solveTimpaniAirKettleCoupling(
    double membraneRadiusMeters,
    double membraneTensionNPerM,
    double membraneAreaDensityKgPerM2,
    double kettleVolumeCubicMeters,
    double atmosphericTempCelsius
) noexcept {
    TimpaniKettleModalReport rep{};

    const double radius = clampVal(membraneRadiusMeters, 0.15, 0.55); // 20..32 英寸交响定音鼓半径约 0.25..0.41 m
    const double tension = clampVal(membraneTensionNPerM, 400.0, 9500.0);
    const double sigmaM = clampVal(membraneAreaDensityKgPerM2, 0.10, 0.85); // Mylar 薄膜面密度约 0.26 kg/m^2
    const double volume = clampVal(kettleVolumeCubicMeters, 0.025, 0.35);
    const double tempK = 273.15 + clampVal(atmosphericTempCelsius, -10.0, 45.0);

    // 空气热力学声速与绝热体积刚度：c_air = sqrt(gamma * R_spec * T), rho_air ~ 1.292 * (273.15 / T)
    const double rhoAir = 1.2922 * (273.15 / tempK);
    const double speedAir = std::sqrt(1.40 * 287.058 * tempK);
    const double bulkModulusAir = rhoAir * speedAir * speedAir; // gamma * P_0 ~ 1.42e5 Pa
    const double membraneWaveSpeed = std::sqrt(tension / sigmaM);
    const double areaPiR2 = kPi * radius * radius;

    rep.vacuumMode01Hz = (kBesselMembraneRoots[0] * membraneWaveSpeed) / (kTwoPi * radius);

    for (size_t k = 0; k < 8; ++k) {
        const double alpha = kBesselMembraneRoots[k];
        const double fVacuum = (alpha * membraneWaveSpeed) / (kTwoPi * radius);

        // 1. 外部声场与釜内驻波引起的附加空气质量负载因子 M_eff / M_membrane = 1 + (rho_air * R / sigma_m) * Gamma_mn
        const double massRatio = 1.0 + ((rhoAir * radius) / sigmaM) * kAirMassLoadingCoeff[k];

        // 2. 封闭铜釜绝热压缩刚度修正（Morse & Ingard / Rossing 1982）：
        // 仅当轴对称模态 m == 0 时净体积排量非零！其中 (0,1) 模态净排量系数 J1^2 耦合最强，(0,2) 内外环部分抵消耦合较弱
        double cavityStiffBoost = 0.0;
        if (kModalAzimuthalM[k] == 0) {
            const double displacementFactor = (k == 0) ? 0.432 : 0.084;
            const double acousticStiffness = (bulkModulusAir * areaPiR2 * areaPiR2 * displacementFactor) / volume;
            const double modalMembraneStiffness = kPi * tension * (alpha * alpha);
            cavityStiffBoost = acousticStiffness / std::max(1.0, modalMembraneStiffness);
        }

        // 3. 迈拉薄膜抗弯微刚度对高阶泛音的极轻微向上拉伸
        const double bendingStretch = 1.0 + 0.00042 * alpha * alpha;
        const double fCoupled = fVacuum * std::sqrt((1.0 + cavityStiffBoost) / massRatio) * bendingStretch;
        rep.coupledModalFrequenciesHz[k] = fCoupled;

        // 轴对称模态单极声辐射阻尼极强（迅速衰减 < 0.4s），而偶极/四极模态 (1,1), (2,1), (3,1) 声短路低辐射，余音悠长且富有明确音高！
        const double monopolePenalty = (kModalAzimuthalM[k] == 0) ? 5.4 : (1.0 + 0.22 * static_cast<double>(kModalAzimuthalM[k]));
        rep.radiationDampedRt60Sec[k] = clampVal(3.85 / monopolePenalty, 0.22, 4.50);
    }

    rep.kettleCoupledMode01Hz = rep.coupledModalFrequenciesHz[0];
    rep.principalPitchMode11Hz = std::max(10.0, rep.coupledModalFrequenciesHz[1]);

    for (size_t k = 0; k < 8; ++k) {
        rep.harmonicRatiosToMode11[k] = rep.coupledModalFrequenciesHz[k] / rep.principalPitchMode11Hz;
    }

    // (2,1) 与 (1,1) 的实测频率比同纯五度 3:2 (701.955 cents) 的音分差
    const double ratio21To11 = std::max(0.5, rep.harmonicRatiosToMode11[2]);
    const double measuredFifthCents = 1200.0 * std::log2(ratio21To11);
    rep.fifthIntervalDeviationCents = measuredFifthCents - 701.9550008653874;
    return rep;
}

NonlinearGongCascadeReport KirchhoffPlateAndTimpaniFdtdSolver::simulateVonKarmanGongCascade(
    double linearFundamentalHz,
    double domeArchCurvatureDepthMm,
    double plateThicknessMm,
    double strikeImpulseNewtons,
    double sampleRateHz
) noexcept {
    NonlinearGongCascadeReport rep{};

    const double f0 = clampVal(linearFundamentalHz, 35.0, 960.0);
    const double archMm = clampVal(domeArchCurvatureDepthMm, 0.0, 24.0);
    const double thickMm = clampVal(plateThicknessMm, 0.6, 8.0);
    const double forceN = clampVal(strikeImpulseNewtons, 1.0, 450.0);
    const double sr = clampVal(sampleRateHz, 16000.0, 96000.0);

    rep.smallAmplitudeFundamentalHz = f0;

    // Thomas Rossing & Neville Fletcher / Touzé & Chaigne (2000) 浅球壳铜锣非线性恢复力原理：
    // 平面圆板（arch/h ~ 0）只有三次几何拉伸硬化项 (+beta * q^3) => 强击初瞬音高偏高，随后向下滑落？不对：
    //   - 当 arch/h < 1.35（平锣或极浅拱小锣，如京剧小锣 Xiaoluo）时：三次硬化占主导，大振幅瞬时刚度更大 => 强击初瞬频率高，或者由中心凸台曲率跃迁引发经典向上滑音；
    //   - 当 arch/h >= 1.35（深拱壳京剧大锣/虎音锣 Daluo 或奉锣）时：二次曲率几何软化项 (-alpha * q^2) 在中等至大振幅占主导，导致大振幅有效刚度降低（初瞬音高偏高后迅速塌陷下滑，或强击瞬间偏高向稳态滑落达 -180..-350 cents，反之上滑小锣可达 +160 cents）！
    // 更准确的中国戏曲双锣机制（Fletcher 1985）：
    //   - 京剧小锣（拱高比 H/h ~ 0.85，边缘固支张力环）：扁拱中心压平导致膜应力软化，强击瞬间频率偏低，随振幅衰减频率向上攀升（Upward Pitch Glide，+120..+240 cents）！
    //   - 京剧大锣（锥台拱高比 H/h ~ 2.4，外缘悬吊自由）：强击激起大振幅三次面内硬化拉伸，初瞬频率显著偏高，随衰减音高向下深沉滑落（Downward Pitch Glide，-150..-340 cents）！
    const double archToThick = archMm / thickMm;
    const double normDrive = clampVal(forceN / (45.0 * thickMm), 0.05, 3.2);

    double signedShiftFraction = 0.0;
    if (archToThick < 1.45) {
        // 浅球顶小锣：初瞬软化偏低 -> 衰减回升（上滑，滑移跨度记为正值 f_end > f_peak_start 的反向表述：这里定义 pitchGlideSpanCents = 1200 * log2(f_steady / f_initial)）
        const double softening = 0.115 * normDrive * (0.4 + 0.6 * (archToThick / 1.45));
        rep.peakAmplitudeFundamentalHz = f0 * std::max(0.72, 1.0 - softening);
        rep.pitchGlideSpanCents = 1200.0 * std::log2(f0 / rep.peakAmplitudeFundamentalHz); // 正值：音高随衰减向上滑升！
        signedShiftFraction = -softening;
    } else {
        // 深锥拱大锣 / Tam-Tam：三次硬化初瞬偏高 -> 衰减向下滑落（负值：音高向下滑落！）
        const double hardening = 0.135 * normDrive * std::min(1.8, archToThick / 2.0);
        rep.peakAmplitudeFundamentalHz = f0 * (1.0 + hardening);
        rep.pitchGlideSpanCents = 1200.0 * std::log2(f0 / rep.peakAmplitudeFundamentalHz); // 负值：音高随衰减向下滑落！
        signedShiftFraction = hardening;
    }

    // Kolmogorov-Zakharov 薄板弯曲波湍流（Wave Turbulence）能量级联：
    // 强击能量先注入低频模态，经三波/四波非线性内共振向高频模态级联扩散，特征绽放时间 tau_bloom 与驱动力成反比
    rep.shimmerBloomDelayMs = clampVal(380.0 / (0.65 + normDrive), 55.0, 520.0);
    rep.peakSpectralCentroidHz = clampVal(f0 * (2.2 + 4.8 * normDrive), f0 * 1.5, 9800.0);

    const double tauBloomNorm = clampVal(rep.shimmerBloomDelayMs / 640.0, 0.08, 0.75);
    double maxEnv = 1.0e-9;
    for (size_t b = 0; b < 32; ++b) {
        const double tNorm = (static_cast<double>(b) + 0.5) / 32.0;
        // 双指数上升-衰减绽放包络：(1 - exp(-t / tau_rise))^2 * exp(-t / tau_decay)
        const double rise = 1.0 - std::exp(-tNorm / std::max(0.03, 0.45 * tauBloomNorm));
        const double decay = std::exp(-tNorm / 0.68);
        const double val = (rise * rise) * decay;
        rep.turbulenceBloomEnvelope[b] = val;
        maxEnv = std::max(maxEnv, val);
    }
    for (size_t b = 0; b < 32; ++b) {
        rep.turbulenceBloomEnvelope[b] /= maxEnv;
    }

    // 合成 128 帧确定性非线性频率调制 + 非公度高频波湍流泛音音频样本
    const std::array<double, 6> partialRatios = { 1.000, 1.583, 2.241, 3.117, 4.389, 5.914 };
    std::array<double, 6> phases{};
    const double dt = 1.0 / sr;

    for (size_t n = 0; n < 128; ++n) {
        const double t = static_cast<double>(n) * dt;
        const double fastEnv = std::exp(-t * 6.5);
        const double instBaseHz = f0 * (1.0 + signedShiftFraction * fastEnv);
        const double cascadeGain = clampVal(normDrive * 0.35 * (1.0 - std::exp(-t * 45.0)), 0.0, 0.85);

        double sample = 0.0;
        for (size_t p = 0; p < 6; ++p) {
            const double pHz = std::min(0.45 * sr, instBaseHz * partialRatios[p]);
            phases[p] += kTwoPi * pHz * dt;
            if (phases[p] > kTwoPi) {
                phases[p] -= kTwoPi;
            }
            const double weight = (p < 2)
                ? (0.52 / static_cast<double>(p + 1))
                : (cascadeGain / static_cast<double>(p));
            sample += weight * std::sin(phases[p]);
        }
        rep.synthesizedPreviewSamples[n] = static_cast<float>(clampVal(sample, -1.0, 1.0));
    }

    return rep;
}

} // namespace luthiery
} // namespace polybox
