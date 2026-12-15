#include "ChaosGravityAndPendulumField.hpp"
#include <algorithm>
#include <cmath>

namespace polybox::engine {

ChaosGravityAndPendulumField::ChaosGravityAndPendulumField() noexcept {
    reset();
}

void ChaosGravityAndPendulumField::reset() noexcept {
    theta1_ = 1.18f;
    theta2_ = -1.64f;
    omega1_ = 0.42f;
    omega2_ = -0.75f;

    lorenzX_ = 1.2f;
    lorenzY_ = 1.8f;
    lorenzZ_ = 18.5f;
}

ChaosGravityAndPendulumField::PendulumState ChaosGravityAndPendulumField::computeDerivatives(
    const PendulumState& s
) noexcept {
    // 等质量 (m1=m2=1)、等臂长 (L1=L2=1)、等效重力常数 g=9.81 的经典拉格朗日双摆精确角加速度方程
    constexpr float kG = 9.81f;
    const float delta = s.th1 - s.th2;
    const float sinDelta = std::sin(delta);
    const float cosDelta = std::cos(delta);
    const float denom = std::max(0.25f, 2.0f - cosDelta * cosDelta);

    const float num1 = -kG * (2.0f * std::sin(s.th1) + std::sin(s.th1 - 2.0f * s.th2)) * 0.5f
                     - sinDelta * (s.w2 * s.w2 + s.w1 * s.w1 * cosDelta);
    // 使用等价紧凑对称形式避免大角度三角恒等式舍入误差：
    const float alpha1 = (-kG * (2.0f * std::sin(s.th1) - std::sin(s.th2) * cosDelta)
                         - sinDelta * (s.w2 * s.w2 + s.w1 * s.w1 * cosDelta)
                         - 0.035f * s.w1) / denom;

    const float alpha2 = (sinDelta * (2.0f * s.w1 * s.w1 + 2.0f * kG * std::cos(s.th1) + s.w2 * s.w2 * cosDelta)
                         - 0.035f * s.w2) / denom;
    (void)num1;

    return PendulumState{s.w1, s.w2, alpha1, alpha2};
}

void ChaosGravityAndPendulumField::stepSubframe(float dtSec, float motionRateMultiplier) noexcept {
    const float safeRate = HarmonicScaleTable::clampFinite(motionRateMultiplier, 0.0f, 2.5f);
    const float h = HarmonicScaleTable::clampFinite(dtSec * std::max(0.15f, safeRate), 1.0e-5f, 0.015f);

    // 1. 四阶龙格-库塔（RK4）推进双摆相空间轨迹
    const PendulumState s0{theta1_, theta2_, omega1_, omega2_};
    const PendulumState k1 = computeDerivatives(s0);

    const PendulumState s1{
        s0.th1 + 0.5f * h * k1.th1,
        s0.th2 + 0.5f * h * k1.th2,
        s0.w1  + 0.5f * h * k1.w1,
        s0.w2  + 0.5f * h * k1.w2
    };
    const PendulumState k2 = computeDerivatives(s1);

    const PendulumState s2{
        s0.th1 + 0.5f * h * k2.th1,
        s0.th2 + 0.5f * h * k2.th2,
        s0.w1  + 0.5f * h * k2.w1,
        s0.w2  + 0.5f * h * k2.w2
    };
    const PendulumState k3 = computeDerivatives(s2);

    const PendulumState s3{
        s0.th1 + h * k3.th1,
        s0.th2 + h * k3.th2,
        s0.w1  + h * k3.w1,
        s0.w2  + h * k3.w2
    };
    const PendulumState k4 = computeDerivatives(s3);

    theta1_ = s0.th1 + (h / 6.0f) * (k1.th1 + 2.0f * k2.th1 + 2.0f * k3.th1 + k4.th1);
    theta2_ = s0.th2 + (h / 6.0f) * (k1.th2 + 2.0f * k2.th2 + 2.0f * k3.th2 + k4.th2);
    omega1_ = s0.w1  + (h / 6.0f) * (k1.w1  + 2.0f * k2.w1  + 2.0f * k3.w1  + k4.w1);
    omega2_ = s0.w2  + (h / 6.0f) * (k1.w2  + 2.0f * k2.w2  + 2.0f * k3.w2  + k4.w2);

    // 角度周期折返与角速度恒温器（维持永不停歇的混沌有机摆动且绝不数值爆炸）
    theta1_ = std::remainder(theta1_, PolyEngineConstants::kTwoPi);
    theta2_ = std::remainder(theta2_, PolyEngineConstants::kTwoPi);
    omega1_ = HarmonicScaleTable::clampFinite(omega1_, -12.0f, 12.0f);
    omega2_ = HarmonicScaleTable::clampFinite(omega2_, -14.0f, 14.0f);

    const float kineticProxy = omega1_ * omega1_ + omega2_ * omega2_;
    if (kineticProxy < 0.35f && std::abs(theta1_) < 0.25f) {
        omega2_ += (omega2_ >= 0.0f ? 1.0f : -1.0f) * 1.4f * h;
    }

    // 2. 推进洛伦兹奇异吸引子微扰（sigma=10, rho=28, beta=8/3，时间缩放 0.25x 产生柔和呼吸起伏）
    const float dtL = h * 0.25f;
    const float dx = 10.0f * (lorenzY_ - lorenzX_);
    const float dy = lorenzX_ * (28.0f - lorenzZ_) - lorenzY_;
    const float dz = lorenzX_ * lorenzY_ - (8.0f / 3.0f) * lorenzZ_;

    lorenzX_ = HarmonicScaleTable::clampFinite(lorenzX_ + dx * dtL, -28.0f, 28.0f);
    lorenzY_ = HarmonicScaleTable::clampFinite(lorenzY_ + dy * dtL, -32.0f, 32.0f);
    lorenzZ_ = HarmonicScaleTable::clampFinite(lorenzZ_ + dz * dtL, 0.0f, 54.0f);
}

ForceFieldSample ChaosGravityAndPendulumField::evaluateAtLocalOffset(
    float relX,
    float relY,
    float gravityTiltX,
    float gravityTiltY,
    float magneticWellBlend,
    ArenaTopologyKind topology
) const noexcept {
    const float safeBlend = HarmonicScaleTable::clampFinite(magneticWellBlend, 0.0f, 1.0f);
    const float handheldX = HarmonicScaleTable::clampFinite(gravityTiltX, -1.0f, 1.0f) * 2.15f;
    const float handheldY = HarmonicScaleTable::clampFinite(gravityTiltY, -1.0f, 1.0f) * 2.15f;

    // 平放桌面涡旋磁井：温和切向科里奥利旋流 + 微弱径向恢复软势阱，驱动弹珠沿多边形内壁优雅巡游撞击
    const float swirlX = -relY * 0.62f - relX * 0.14f;
    const float swirlY =  relX * 0.62f - relY * 0.14f + 0.28f;

    float outX = handheldX * (1.0f - safeBlend) + swirlX * safeBlend;
    float outY = handheldY * (1.0f - safeBlend) + swirlY * safeBlend;

    float modFactor = 1.0f;
    if (topology == ArenaTopologyKind::CoupledPendulumField) {
        // 双摆末端瞬时重力矢量调制 + 洛伦兹 Z 轴呼吸增益
        const float pendX = 0.95f * std::sin(theta1_) + 0.75f * std::sin(theta2_);
        const float pendY = -0.95f * std::cos(theta1_) - 0.75f * std::cos(theta2_);
        outX = 0.45f * outX + 0.85f * pendX + 0.015f * lorenzX_;
        outY = 0.45f * outY + 0.85f * pendY + 0.015f * lorenzY_;
        modFactor = 1.0f + 0.22f * std::tanh(omega2_ * 0.25f);
    }

    ForceFieldSample sample{};
    sample.accelX = outX;
    sample.accelY = outY;
    sample.pendulumAngle1Rad = theta1_;
    sample.pendulumAngle2Rad = theta2_;
    sample.chaoticVelocityModulation = modFactor;
    return sample;
}

} // namespace polybox::engine
