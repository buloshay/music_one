#pragma once
#include "../Public/HarmonicScaleTable.hpp"
#include "../Public/PolyEngineConstants.hpp"
#include <cmath>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：封装单步引力场求解输出的有效二维平面加速度分量与双摆混沌角动量调制因子。
/// 【设计模式】：力场采样快照值对象（Force Field Sample DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将重力倾角、桌面涡旋磁井与混沌双摆解耦为纯二维矢量场接口。
struct ForceFieldSample {
    float accelX{0.0f};
    float accelY{0.0f};
    float pendulumAngle1Rad{0.0f};
    float pendulumAngle2Rad{0.0f};
    float chaoticVelocityModulation{1.0f};
};

/// 【职责说明】：实时积分拉格朗日双摆混沌系统（RK4）、洛伦兹微扰吸引子，并与手持重力及平放桌面涡旋磁井平滑融合的力场引擎。
/// 【设计模式】：策略与复合力场模式（Composite Force-Field Integrator）。
/// 【设计原则】：遵循单一职责原则（SRP）与数值有界不变量原则，对混沌微分方程内置能量耗散与补给恒温器（Thermostat），绝不发散至 NaN。
class ChaosGravityAndPendulumField {
public:
    /// 【业务意图】：初始化处于非对称高能摆角初值（theta1 = 1.18 rad, theta2 = -1.64 rad）的双摆与洛伦兹吸引子状态。
    /// 【边界条件】：所有状态变量均初始化为有限精确浮点常数。
    /// 【副作用说明】：填充内部状态寄存器。
    ChaosGravityAndPendulumField() noexcept;

    /// 【业务意图】：将混沌双摆与洛伦兹微扰复位至确定性黄金分割初始轨道（保证离线测试 100% 位级可复现）。
    /// 【边界条件】：零动态分配。
    /// 【副作用说明】：重置摆角、角速度与洛伦兹三轴坐标。
    void reset() noexcept;

    /// 【业务意图】：推进一个物理亚帧时间步 dtSec，更新双摆 RK4 与洛伦兹状态。
    /// 【边界条件】：dtSec 自动钳位在 [1e-5, 0.02] 秒安全积分区间；内置总机械能恒温器防止长期数值阻尼停摆。
    /// 【副作用说明】：演进 theta1_, theta2_, omega1_, omega2_ 与 lorenzX/Y/Z_。
    void stepSubframe(float dtSec, float motionRateMultiplier) noexcept;

    /// 【业务意图】：针对给定腔心相对位置 (relX, relY) 计算手持重力、桌面涡旋磁井（`MagneticVortexWell`）与混沌拓扑融合后的有效加速度。
    /// 【边界条件】：当 magneticWellBlend == 0.0 且重力倾角为 (0, 0) 时（如自由空间马格努斯测试），零涡旋干扰输出纯零重力。
    /// 【副作用说明】：纯只读力场评估，不推进积分时间。
    ForceFieldSample evaluateAtLocalOffset(
        float relX,
        float relY,
        float gravityTiltX,
        float gravityTiltY,
        float magneticWellBlend,
        ArenaTopologyKind topology
    ) const noexcept;

    /// 【业务意图】：读取双摆第一臂当前弧度角。
    /// 【边界条件】：归一化在 [-pi, +pi] 附近。
    /// 【副作用说明】：无。
    float primaryPendulumAngle() const noexcept { return theta1_; }

    /// 【业务意图】：读取双摆第二臂末端当前弧度角。
    /// 【边界条件】：有限弧度值。
    /// 【副作用说明】：无。
    float secondaryPendulumAngle() const noexcept { return theta2_; }

private:
    struct PendulumState {
        float th1;
        float th2;
        float w1;
        float w2;
    };

    static PendulumState computeDerivatives(const PendulumState& s) noexcept;

    float theta1_{1.18f};
    float theta2_{-1.64f};
    float omega1_{0.42f};
    float omega2_{-0.75f};

    float lorenzX_{1.2f};
    float lorenzY_{1.8f};
    float lorenzZ_{18.5f};
};

} // namespace polybox::engine
