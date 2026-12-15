#pragma once
#include "../Public/HarmonicScaleTable.hpp"
#include "../Public/PolyEngineConstants.hpp"
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：承载连续介质谐振体（自由梁、正交各向异性薄板、贝塞尔圆膜）求解出的 8 阶归一化频率比、二维节点空间耦合增益与阻尼衰减因子。
/// 【设计模式】：定长本征解值对象（Real-Time POD Modal Eigen-Solution）。
/// 【设计原则】：遵循单一职责原则（SRP），实时音频线程与离线测试套件共享同一零堆分配结构。
struct ContinuumModalSolution {
    std::array<float, PolyEngineConstants::kModesPerVoice> frequencyRatios{};
    std::array<float, PolyEngineConstants::kModesPerVoice> spatialGains{};
    std::array<float, PolyEngineConstants::kModesPerVoice> decayMultipliers{};
};

/// 【职责说明】：求解两端自由欧拉-伯努利梁（`EulerBernoulliFreeBar`）、基尔霍夫正交各向异性板（`KirchhoffOrthotropicPlate`）与贝塞尔圆形张力膜（`BesselCircularMembrane`）的 8 阶固有模态。
/// 【设计模式】：策略计算核（Continuum Mechanics Eigen-Solver Kernel）。
/// 【设计原则】：遵循开闭原则（OCP）与经典连续介质声学精确性，严格还原对称中心敲击（x = 0.50）对反对称偶次模态 > 35 dB 的节点抑制现象。
class ContinuumEigenModeSolver {
public:
    /// 【业务意图】：根据谐振体类型、归一化杨氏模量 [0, 1]、几何长宽/张力比 [0.5, 2.5] 及二维敲击/拾音归一化坐标求解 8 阶模态参数。
    /// 【边界条件】：所有频率倍率第 0 阶严格归一化为 1.0f；所有增益与阻尼因子均为非负有限数。
    /// 【副作用说明】：纯函数无状态计算，实时音频线程安全。
    static ContinuumModalSolution solveEightModes(
        ResonatorBodyKind bodyKind,
        float youngsModulusNormalized,
        float aspectOrTensionRatio,
        float strikePosX,
        float strikePosY,
        float pickupPosX = 0.21f,
        float pickupPosY = 0.29f
    ) noexcept;

private:
    static ContinuumModalSolution solveEulerBernoulliFreeBar(
        float youngsModulusNormalized,
        float undercutTuningRatio,
        float strikePosX,
        float pickupPosX
    ) noexcept;

    static ContinuumModalSolution solveKirchhoffOrthotropicPlate(
        float youngsModulusNormalized,
        float aspectRatioLxOverLy,
        float strikePosX,
        float strikePosY,
        float pickupPosX,
        float pickupPosY
    ) noexcept;

    static ContinuumModalSolution solveBesselCircularMembrane(
        float youngsModulusNormalized,
        float tensionStiffnessStretch,
        float strikePosX,
        float strikePosY
    ) noexcept;
};

} // namespace polybox::engine
