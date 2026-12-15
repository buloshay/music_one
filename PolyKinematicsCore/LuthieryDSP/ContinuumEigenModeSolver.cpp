#include "ContinuumEigenModeSolver.hpp"
#include <algorithm>
#include <cmath>

namespace polybox::engine {

namespace {
    /// 两端自由欧拉-伯努利均匀梁超越特征方程 cos(beta_m * L) * cosh(beta_m * L) = 1 的前 8 阶精确特征根
    constexpr std::array<float, 8> kFreeBeamBetaRoots = {
        4.73004074f, 7.85320462f, 10.99560784f, 14.13716549f,
        17.27875966f, 20.42035225f, 23.56194490f, 26.70353756f
    };

    /// 自由梁特征振型正交幅值系数 alpha_m = (cosh(beta_m) - cos(beta_m)) / (sinh(beta_m) - sin(beta_m))
    inline float evaluateFreeBeamModeShape(size_t modeIdx, float xNorm) noexcept {
        const float u = HarmonicScaleTable::clampFinite(xNorm, 0.02f, 0.98f);
        // 利用关于梁中心 u = 0.50 的严格奇偶对称分解公式避免高阶双曲函数 exp(26) 浮点上溢：
        // 偶数阶索引 (m = 0, 2, 4, 6) 关于中心对称，奇数阶索引 (m = 1, 3, 5, 7) 关于中心严格反对称（u = 0.50 处恒等于 0.0f！）
        const float beta = kFreeBeamBetaRoots[modeIdx % 8u];
        const float xi = u - 0.5f; // [-0.48, +0.48]
        const float halfBeta = 0.5f * beta;

        if ((modeIdx % 2u) == 0u) {
            // 归一化至峰值约 1.0
            return 0.88f * (std::cos(beta * xi) - (std::cos(halfBeta) / std::cosh(halfBeta)) * std::cosh(beta * xi));
        } else {
            return 0.5f * (std::sin(beta * xi) + (std::sin(halfBeta) / std::sinh(halfBeta)) * std::sinh(beta * xi));
        }
    }

    /// 圆形薄膜固定边界第一类贝塞尔函数 J_m(j_mn) = 0 的前 8 个本征零点及对应角向阶数 m
    struct MembraneEigenRoot {
        uint8_t azimuthalM;
        uint8_t radialN;
        float besselRoot;
    };

    constexpr std::array<MembraneEigenRoot, 8> kCircularMembraneRoots = {{
        {0u, 1u, 2.40482556f}, // (0,1) 基频呼吸模 1.0000
        {1u, 1u, 3.83170597f}, // (1,1) 单节径模   1.5933
        {2u, 1u, 5.13562230f}, // (2,1) 双节径模   2.1356
        {0u, 2u, 5.52007811f}, // (0,2) 单节圆模   2.2954
        {3u, 1u, 6.38016190f}, // (3,1) 三节径模   2.6531
        {1u, 2u, 7.01558667f}, // (1,2) 复合模     2.9173
        {4u, 1u, 7.58834243f}, // (4,1) 四节径模   3.1555
        {2u, 2u, 8.41724414f}  // (2,2) 双径双圆模 3.5002
    }};

    /// 紧凑多项式/级数逼近第一类贝塞尔函数 J_m(z)（z in [0, 9], m in [0, 4]），零堆分配且在 z=0 处精确满足 J_m(0) == 0 (m>=1)
    inline float evaluateBesselJm(uint8_t m, float z) noexcept {
        const float halfZ = 0.5f * z;
        float term = 1.0f;
        for (uint8_t p = 1u; p <= m; ++p) {
            term *= (halfZ / static_cast<float>(p));
        }
        float sum = term;
        const float negQuarterZ2 = -0.25f * z * z;
        for (uint32_t k = 1u; k <= 14u; ++k) {
            term *= negQuarterZ2 / static_cast<float>(k * (k + static_cast<uint32_t>(m)));
            sum += term;
            if (std::abs(term) < 1.0e-7f) {
                break;
            }
        }
        return sum;
    }
} // namespace

ContinuumModalSolution ContinuumEigenModeSolver::solveEightModes(
    ResonatorBodyKind bodyKind,
    float youngsModulusNormalized,
    float aspectOrTensionRatio,
    float strikePosX,
    float strikePosY,
    float pickupPosX,
    float pickupPosY
) noexcept {
    const float safeE = HarmonicScaleTable::clampFinite(youngsModulusNormalized, 0.0f, 1.0f);
    const float safeAspect = HarmonicScaleTable::clampFinite(aspectOrTensionRatio, 0.5f, 2.5f);
    const float sx = HarmonicScaleTable::clampFinite(strikePosX, 0.05f, 0.95f);
    const float sy = HarmonicScaleTable::clampFinite(strikePosY, 0.05f, 0.95f);
    const float px = HarmonicScaleTable::clampFinite(pickupPosX, 0.05f, 0.95f);
    const float py = HarmonicScaleTable::clampFinite(pickupPosY, 0.05f, 0.95f);

    switch (bodyKind) {
        case ResonatorBodyKind::EulerBernoulliFreeBar:
            return solveEulerBernoulliFreeBar(safeE, safeAspect, sx, px);
        case ResonatorBodyKind::BesselCircularMembrane:
            return solveBesselCircularMembrane(safeE, safeAspect, sx, sy);
        case ResonatorBodyKind::KirchhoffOrthotropicPlate:
        default:
            return solveKirchhoffOrthotropicPlate(safeE, safeAspect, sx, sy, px, py);
    }
}

ContinuumModalSolution ContinuumEigenModeSolver::solveEulerBernoulliFreeBar(
    float youngsModulusNormalized,
    float undercutTuningRatio,
    float strikePosX,
    float pickupPosX
) noexcept {
    ContinuumModalSolution sol{};
    const float beta0Sq = kFreeBeamBetaRoots[0] * kFreeBeamBetaRoots[0];

    // 当 undercutTuningRatio == 1.0 时严格为均匀欧拉-伯努利自由梁 (1 : 2.7565 : 5.4039 : 8.9330 ...)；
    // 当 < 1.0 时模拟马林巴琴键底部拱形切削调音（向 1 : 4.0 : 10.0 谐波整数比靠拢）
    const float archCarveBlend = HarmonicScaleTable::clampFinite(1.0f - undercutTuningRatio, 0.0f, 0.5f) * 2.0f;
    static constexpr std::array<float, 8> kConcertMarimbaArchRatios = {
        1.0f, 4.00f, 10.00f, 15.80f, 22.40f, 29.80f, 38.10f, 47.20f
    };

    // 杨氏模量越高（红木 0.1 -> 玻璃 0.65 -> 青铜/淬火钢 1.0），内摩擦损耗 Q^-1 越低，高阶泛音阻尼滚降越平缓
    const float highModeDampingSlope = 0.58f - 0.42f * youngsModulusNormalized;

    for (size_t m = 0; m < PolyEngineConstants::kModesPerVoice; ++m) {
        const float rawBeamRatio = (kFreeBeamBetaRoots[m] * kFreeBeamBetaRoots[m]) / beta0Sq;
        sol.frequencyRatios[m] = rawBeamRatio * (1.0f - archCarveBlend) + kConcertMarimbaArchRatios[m] * archCarveBlend;

        const float strikeShape = std::abs(evaluateFreeBeamModeShape(m, strikePosX));
        const float pickupShape = std::max(0.22f, std::abs(evaluateFreeBeamModeShape(m, pickupPosX)));
        const float naturalRollOff = std::pow(0.80f + 0.12f * youngsModulusNormalized, static_cast<float>(m));

        sol.spatialGains[m] = HarmonicScaleTable::clampFinite(
            strikeShape * pickupShape * naturalRollOff * 2.1f,
            0.0f,
            1.25f
        );
        sol.decayMultipliers[m] = 1.0f / (1.0f + highModeDampingSlope * static_cast<float>(m));
    }
    sol.frequencyRatios[0] = 1.0f;
    return sol;
}

ContinuumModalSolution ContinuumEigenModeSolver::solveKirchhoffOrthotropicPlate(
    float youngsModulusNormalized,
    float aspectRatioLxOverLy,
    float strikePosX,
    float strikePosY,
    float pickupPosX,
    float pickupPosY
) noexcept {
    ContinuumModalSolution sol{};

    // 二维薄板前 8 个代表性振型模态波数对 (mx, ny)
    struct PlateModePair {
        uint8_t mx;
        uint8_t ny;
    };
    static constexpr std::array<PlateModePair, 8> kModePairs = {{
        {1u, 1u}, {2u, 1u}, {1u, 2u}, {2u, 2u},
        {3u, 1u}, {1u, 3u}, {3u, 2u}, {2u, 3u}
    }};

    // 木材（低 E_norm）具有显著顺纹/横纹各向异性比 Dx/Dy ≈ 12:1；硼硅玻璃与金属板（高 E_norm）趋近各向同性 Dx/Dy = 1:1
    const float orthotropyDxOverDy = 12.0f * (1.0f - youngsModulusNormalized) + 1.0f * youngsModulusNormalized;
    const float torsionalDxyRatio = std::sqrt(orthotropyDxOverDy) * (0.45f + 0.55f * youngsModulusNormalized);
    const float gamma2 = aspectRatioLxOverLy * aspectRatioLxOverLy;
    const float gamma4 = gamma2 * gamma2;

    auto computeRawStiffnessFreq = [&](uint8_t mx, uint8_t ny) noexcept -> float {
        const float mx2 = static_cast<float>(mx * mx);
        const float ny2 = static_cast<float>(ny * ny);
        return std::sqrt(
            orthotropyDxOverDy * mx2 * mx2
            + 2.0f * torsionalDxyRatio * gamma2 * mx2 * ny2
            + 1.0f * gamma4 * ny2 * ny2
        );
    };

    const float baseFreq11 = std::max(1.0e-5f, computeRawStiffnessFreq(1u, 1u));
    const float highModeDampingSlope = 0.50f - 0.36f * youngsModulusNormalized;

    for (size_t idx = 0; idx < PolyEngineConstants::kModesPerVoice; ++idx) {
        const auto pair = kModePairs[idx];
        sol.frequencyRatios[idx] = computeRawStiffnessFreq(pair.mx, pair.ny) / baseFreq11;

        // 二维基尔霍夫简支/弹性边界驻波本征函数：sin(mx * pi * x) * sin(ny * pi * y)
        // 当 strikePosX == 0.50 时，所有 mx 为偶数 (2,1), (2,2), (2,3) 的模态 sin(2*pi*0.5) == 0，天然实现节点消音！
        const float phiStrike = std::abs(
            std::sin(static_cast<float>(pair.mx) * PolyEngineConstants::kPi * strikePosX) *
            std::sin(static_cast<float>(pair.ny) * PolyEngineConstants::kPi * strikePosY)
        );
        const float phiPickup = std::max(
            0.25f,
            std::abs(
                std::sin(static_cast<float>(pair.mx) * PolyEngineConstants::kPi * pickupPosX) *
                std::sin(static_cast<float>(pair.ny) * PolyEngineConstants::kPi * pickupPosY)
            )
        );
        const float rollOff = std::pow(0.83f + 0.10f * youngsModulusNormalized, static_cast<float>(idx));
        sol.spatialGains[idx] = HarmonicScaleTable::clampFinite(phiStrike * phiPickup * rollOff * 1.45f, 0.0f, 1.25f);
        sol.decayMultipliers[idx] = 1.0f / (1.0f + highModeDampingSlope * static_cast<float>(idx));
    }
    sol.frequencyRatios[0] = 1.0f;
    return sol;
}

ContinuumModalSolution ContinuumEigenModeSolver::solveBesselCircularMembrane(
    float youngsModulusNormalized,
    float tensionStiffnessStretch,
    float strikePosX,
    float strikePosY
) noexcept {
    ContinuumModalSolution sol{};
    const float j01 = kCircularMembraneRoots[0].besselRoot;

    // 将板域 [0, 1]^2 敲击点转换为圆膜极坐标 (r_norm in [0, 0.95], theta in [-pi, pi])
    const float dx = (strikePosX - 0.5f) * 2.0f;
    const float dy = (strikePosY - 0.5f) * 2.0f;
    const float radialNorm = std::min(0.95f, std::sqrt(dx * dx + dy * dy));
    const float strikeTheta = std::atan2(dy, dx);

    // 当 tensionStiffnessStretch == 1.0 时严格输出理想贝塞尔圆膜频率比 (1 : 1.5933 : 2.1356 : 2.2954 ...)；
    // > 1.0 时引入薄壳抗弯刚度色散拉伸（模拟手碟 Handpan 锤锻音舌泛音拉伸）
    const float dispersionCoeff = std::max(0.0f, tensionStiffnessStretch - 1.0f) * 0.035f;
    const float highModeDampingSlope = 0.62f - 0.38f * youngsModulusNormalized;

    for (size_t idx = 0; idx < PolyEngineConstants::kModesPerVoice; ++idx) {
        const auto root = kCircularMembraneRoots[idx];
        const float idealRatio = root.besselRoot / j01;
        const float stiffnessStretch = std::sqrt(1.0f + dispersionCoeff * idealRatio * idealRatio);
        const float baseStretch = std::sqrt(1.0f + dispersionCoeff);
        sol.frequencyRatios[idx] = (idealRatio * stiffnessStretch) / baseStretch;

        // 径向贝塞尔包络 |J_m(j_mn * r)| * 角向偶对称激发包络（中心 r == 0 敲击时所有 m >= 1 的节径模态严格等于 0！）
        const float radialAmp = std::abs(evaluateBesselJm(root.azimuthalM, root.besselRoot * radialNorm));
        const float angularWeight = (root.azimuthalM == 0u)
            ? 1.0f
            : std::max(0.35f, std::abs(std::cos(static_cast<float>(root.azimuthalM) * strikeTheta)));
        const float rollOff = std::pow(0.82f + 0.10f * youngsModulusNormalized, static_cast<float>(idx));

        sol.spatialGains[idx] = HarmonicScaleTable::clampFinite(radialAmp * angularWeight * rollOff * 1.35f, 0.0f, 1.25f);
        sol.decayMultipliers[idx] = 1.0f / (1.0f + highModeDampingSlope * static_cast<float>(idx));
    }
    sol.frequencyRatios[0] = 1.0f;
    return sol;
}

} // namespace polybox::engine
