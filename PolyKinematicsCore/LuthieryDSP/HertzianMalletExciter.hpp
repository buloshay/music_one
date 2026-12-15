#pragma once
#include "../Public/HarmonicScaleTable.hpp"
#include "../Public/PolyEngineConstants.hpp"
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：描述单次赫兹非线性琴槌撞击脉冲的接触采样时长、峰值接触力与频谱能量质心定量测量结果。
/// 【设计模式】：声学物理遥测值对象（Mallet Contact Pulse Telemetry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），供制琴滞回环画布与非线性物理单元测试直接断言单调性定律。
struct HertzianPulseTelemetry {
    uint32_t contactDurationSamples{0u};
    float contactDurationMicroseconds{0.0f};
    float peakContactForceNewtons{0.0f};
    float peakIndentationMeters{0.0f};
    float spectralCentroidHz{0.0f};
};

/// 【职责说明】：基于 Hunt-Crossley / Hertzian 非线性接触力学 F(delta) = k_H * delta^(3/2) * (1 + alpha * d_delta/dt) 实时积分微秒级琴槌激励波形。
/// 【设计模式】：物理建模信号激励器（Physical Contact Mechanics Exciter）。
/// 【设计原则】：遵循单一职责原则（SRP）与零动态分配铁律，自然重现“重击接触时间缩短（t_c ~ v0^-1/5）且高频泛音显著变亮”的真实打击乐声学定律。
class HertzianMalletExciter {
public:
    /// 单次琴槌接触脉冲预分配静态采样槽容量（覆盖 96kHz 下最长 2.6ms 软毛毡槌接触过程）
    static constexpr size_t kMaxPulseSamples = 256u;

    /// 【业务意图】：构造处于静默排空态的赫兹琴槌接触激励器。
    /// 【边界条件】：零堆内存分配。
    /// 【副作用说明】：清零内部脉冲数组。
    HertzianMalletExciter() noexcept = default;

    /// 【业务意图】：根据归一化撞击力度 [0.05, 1.0]、琴槌毛毡刚度 [0.0, 1.0] 与弹珠质量属性积分生成完整接触力脉冲曲线。
    /// 【边界条件】：内部采用 4 倍过采样半隐式 Euler 积分确保高刚度黄铜/钨钢撞击在 44.1kHz 下依然数值绝对稳定、无振荡发散。
    /// 【副作用说明】：覆写 outPulseBuffer[0..kMaxPulseSamples-1] 并返回有效非零脉冲总样本数。
    static uint32_t synthesizeContactPulse(
        float sampleRate,
        float normalizedVelocity,
        float malletHardnessNormalized,
        MarbleMassProfile marbleProfile,
        std::array<float, kMaxPulseSamples>& outPulseBuffer
    ) noexcept;

    /// 【业务意图】：合成一次赫兹接触脉冲并同步用离散傅里叶幅度谱计算其频谱能量质心（Spectral Centroid, Hz）与峰值接触物理量。
    /// 【边界条件】：供离线单测与制琴工坊面板定量验证高/低力度撞击的光谱明亮度差异。
    /// 【副作用说明】：纯栈上静态缓冲区计算，无全局状态突变。
    static HertzianPulseTelemetry analyzePulseCharacteristics(
        float sampleRate,
        float normalizedVelocity,
        float malletHardnessNormalized,
        MarbleMassProfile marbleProfile
    ) noexcept;
};

} // namespace polybox::engine
