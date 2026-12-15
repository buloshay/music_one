#pragma once

#include <cstddef>
#include <cstdint>

namespace polybox::chamber_dsp {

/// 【职责说明】封装零延迟反馈（ZDF/TPT）四极点晶体管梯形滤波器脉冲仿真结果摘要。
/// 【设计模式】值对象结构体（POD Value Object）。
/// 【设计原则】实时音频零堆分配原则：所有数值均以栈上标量返回，兼容 C++17 音频线程。
struct ZdfLadderEvaluationSummary {
    /// 标称截止频率（赫兹）。
    double cutoffHz;
    /// 共振反馈系数（0.0 至 4.2）。
    double resonanceK;
    /// 输出绝对峰值振幅。
    double peakAmplitude;
    /// 输出均方根能量（RMS）。
    double rmsEnergy;
    /// 末尾采样残余能量（用于检测自激振荡维持度）。
    double tailEnergy;
    /// 是否达到线性自激阈值。
    bool selfOscillating;
};

/// 【职责说明】封装施罗德二次剩余扩散体（QRD）在指定评估频率处的镜面抑制与扩散均匀度指标。
/// 【设计模式】值对象结构体（POD Value Object）。
/// 【设计原则】单一职责原则（SRP）：聚焦远场散射主瓣与旁瓣统计。
struct SchroederQrdEvaluationSummary {
    /// 质数阶数 $N$。
    int32_t primeOrder;
    /// 设计基准频率（赫兹）。
    double designFrequencyHz;
    /// 最大井槽物理深度（毫米）。
    double maxWellDepthMm;
    /// 0 度镜面反射衰减比（分贝）。
    double specularRejectionDb;
    /// 远场散射均匀度系数（0.0 至 1.0）。
    double diffusionIndex;
};

/// 【职责说明】C++17 实时零延迟反馈梯形滤波器与施罗德扩散体远场散射求解器。
/// 【设计模式】静态无状态数值求解器（Stateless Numeric Solver）。
/// 【设计原则】确定性与低延迟原则：避免虚函数开销与动态内存分配。
class ZdfLadderAndSchroederQrdSolver {
public:
    /// 对给定脉冲激励执行四极点 ZDF Moog 梯形滤波器仿真，返回峰值、RMS 与自激判定。
    static ZdfLadderEvaluationSummary evaluateZdfLadderImpulse(
        double cutoffHz,
        double resonanceK,
        double driveGain,
        double sampleRateHz,
        int32_t frameCount
    ) noexcept;

    /// 评估一维施罗德二次剩余扩散体（QRD）在指定频率处的镜面抑制与远场扩散系数。
    static SchroederQrdEvaluationSummary evaluateSchroederQrdScattering(
        int32_t primeOrder,
        double designFrequencyHz,
        double wellWidthMm,
        double evaluationFrequencyHz
    ) noexcept;
};

} // namespace polybox::chamber_dsp
