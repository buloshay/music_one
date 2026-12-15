#pragma once
#include "HarmonicScaleTable.hpp"
#include "PolyEngineConstants.hpp"
#include <cmath>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：定义所有实时声学信号处理与运动学发声模块必须遵循的纯虚生命周期与帧块渲染接口。
/// 【设计模式】：策略模式与组件契约模式（Audio Processing Strategy Interface）。
/// 【设计原则】：遵循开闭原则（OCP）与依赖倒置原则（DIP），允许新增制琴谐振器或共鸣箱体而无需修改主渲染调度循环。
class IAcousticModule {
public:
    virtual ~IAcousticModule() = default;

    /// 【业务意图】：在非实时音频配置阶段预分配静态工作区并计算与硬件采样率绑定的滤波器系数。
    /// 【边界条件】：sampleRate 保证位于 [22050.0, 96000.0] Hz，maxFramesPerSlice <= 4096。
    /// 【副作用说明】：更新内部采样率依赖系数并清零历史状态。
    virtual void prepare(float sampleRate, uint32_t maxFramesPerSlice) noexcept = 0;

    /// 【业务意图】：瞬时静默清空所有谐振极点状态、延迟线残留能量与粒子瞬态。
    /// 【边界条件】：可在音频路由切换或预设硬重置时安全调用，零动态内存释放。
    /// 【副作用说明】：内部状态归零。
    virtual void reset() noexcept = 0;

    /// 【业务意图】：在 CoreAudio 实时高优先级回调内原地渲染或变换 numFrames 帧双声道浮点音频。
    /// 【边界条件】：调用链内严禁任何堆内存分配、互斥锁获取或系统 I/O 调用。
    /// 【副作用说明】：原地覆写或叠加 inOutLeft 与 inOutRight 采样缓冲。
    virtual void renderFrames(float* inOutLeft, float* inOutRight, uint32_t numFrames) noexcept = 0;
};

/// 【职责说明】：提供消除旋钮跳变拉链噪声（Zipper Noise）的一阶指数平滑插值器。
/// 【设计模式】：实时信号平滑原语（One-Pole Exponential Parameter Smoother）。
/// 【设计原则】：遵循单一职责原则（SRP），供制琴刚度、8x8 FDN 混响干湿比与 XY 矢量变形器逐样本平滑参数。
class OnePoleParameterSmoother {
public:
    /// 【业务意图】：以指定初始稳态值构造平滑器。
    /// 【边界条件】：默认平滑时间常数为 12.0 毫秒。
    /// 【副作用说明】：初始化 current_ 与 target_ 相等。
    explicit constexpr OnePoleParameterSmoother(float initialValue = 0.0f) noexcept
        : current_(initialValue), target_(initialValue), coeff_(0.995f) {}

    /// 【业务意图】：根据当前硬件采样率与过渡毫秒时长重算一阶极点衰减系数。
    /// 【边界条件】：smoothingTimeMs <= 0.05ms 时退化为瞬时跳变（coeff_ = 0.0f）。
    /// 【副作用说明】：更新内部极点系数 coeff_。
    inline void configure(float sampleRate, float smoothingTimeMs = 12.0f) noexcept {
        const float safeRate = HarmonicScaleTable::clampFinite(
            sampleRate,
            PolyEngineConstants::kMinSampleRate,
            PolyEngineConstants::kMaxSampleRate
        );
        if (smoothingTimeMs <= 0.05f) {
            coeff_ = 0.0f;
            return;
        }
        const float tauSamples = (smoothingTimeMs * 0.001f) * safeRate;
        coeff_ = std::exp(-1.0f / std::max(1.0f, tauSamples));
    }

    /// 【业务意图】：强制将当前值与目标值同时锚定为指定标量（用于冷启动或预设瞬切）。
    /// 【边界条件】：非有限数自动归零保护。
    /// 【副作用说明】：消除任何未完成的过渡斜坡。
    inline void snapTo(float exactValue) noexcept {
        const float clean = std::isfinite(exactValue) ? exactValue : 0.0f;
        current_ = clean;
        target_ = clean;
    }

    /// 【业务意图】：更新平滑追踪的新目标值。
    /// 【边界条件】：非有限数输入被安全忽略。
    /// 【副作用说明】：仅修改 target_，不引发样本瞬变。
    inline void setTarget(float nextTarget) noexcept {
        if (std::isfinite(nextTarget)) {
            target_ = nextTarget;
        }
    }

    /// 【业务意图】：推进一个音频采样并返回当前平滑值。
    /// 【边界条件】：当误差小于 1e-6f 时直接吸附至 target_，防止次正规浮点数（Denormals）拖慢 CPU。
    /// 【副作用说明】：推进一阶差分状态 current_。
    inline float nextSample() noexcept {
        const float diff = current_ - target_;
        if (std::abs(diff) < 1.0e-6f) {
            current_ = target_;
            return current_;
        }
        current_ = target_ + coeff_ * diff;
        return current_;
    }

    /// 【业务意图】：只读读取当前平滑瞬时值。
    /// 【边界条件】：无状态变更。
    /// 【副作用说明】：无。
    constexpr float currentValue() const noexcept { return current_; }

private:
    float current_;
    float target_;
    float coeff_;
};

/// 【职责说明】：滤除物理模态合成器与反馈延迟网络中极低频直流偏置（< 15Hz）的一阶高通阻直滤波器。
/// 【设计模式】：实时信号净化原语（Stereo DC-Blocking Filter）。
/// 【设计原则】：遵循单一职责原则（SRP），确保无缝 WAV 循环导出在过零点拼接时无基线漂移咔嗒声。
class StereoDcBlocker {
public:
    /// 【业务意图】：按给定采样率配置 12Hz 截止极点半径 R = 1 - (2*pi*12 / fs)。
    /// 【边界条件】：极点半径严格限制在 [0.980f, 0.9997f] 绝对稳定圆内。
    /// 【副作用说明】：重算 poleR_。
    inline void configure(float sampleRate) noexcept {
        const float safeRate = HarmonicScaleTable::clampFinite(
            sampleRate,
            PolyEngineConstants::kMinSampleRate,
            PolyEngineConstants::kMaxSampleRate
        );
        const float r = 1.0f - (PolyEngineConstants::kTwoPi * 12.0f / safeRate);
        poleR_ = HarmonicScaleTable::clampFinite(r, 0.980f, 0.9997f);
    }

    /// 【业务意图】：清零左右声道历史输入输出寄存器。
    /// 【边界条件】：零分配 O(1) 清零。
    /// 【副作用说明】：内部状态复位。
    inline void reset() noexcept {
        prevInL_ = 0.0f;
        prevOutL_ = 0.0f;
        prevInR_ = 0.0f;
        prevOutR_ = 0.0f;
    }

    /// 【业务意图】：逐帧滤除双声道样本直流分量：y[n] = x[n] - x[n-1] + R * y[n-1]。
    /// 【边界条件】：自动抑制极小次正规数下溢。
    /// 【副作用说明】：原地更新 sampleL / sampleR 及内部延迟单元。
    inline void processStereoSample(float& sampleL, float& sampleR) noexcept {
        float outL = sampleL - prevInL_ + poleR_ * prevOutL_;
        float outR = sampleR - prevInR_ + poleR_ * prevOutR_;
        if (std::abs(outL) < 1.0e-20f) { outL = 0.0f; }
        if (std::abs(outR) < 1.0e-20f) { outR = 0.0f; }
        prevInL_ = sampleL;
        prevOutL_ = outL;
        prevInR_ = sampleR;
        prevOutR_ = outR;
        sampleL = outL;
        sampleR = outR;
    }

private:
    float poleR_{0.9984f};
    float prevInL_{0.0f};
    float prevOutL_{0.0f};
    float prevInR_{0.0f};
    float prevOutR_{0.0f};
};

/// 【职责说明】：计算正弦/余弦等功率立体声声像权重（Constant-Power Stereo Panning Law, -3dB Center）。
/// 【设计模式】：无状态声学几何映射函数（Stateless Panning Utility）。
/// 【设计原则】：遵循单一职责原则（SRP），将舞台碰撞横坐标 [-1, +1] 无能量塌陷地映射至左右扬声器。
struct ConstantPowerPanner {
    /// 【业务意图】：将 [-1.0, +1.0] 归一化横坐标转换为满足 gainL^2 + gainR^2 == 1 的左右增益。
    /// 【边界条件】：pan == 0.0f 时左右增益均等于 sqrt(0.5) ≈ 0.70710678f。
    /// 【副作用说明】：写入 outGainLeft 与 outGainRight。
    static inline void computeGains(float panMinusOneToOne, float& outGainLeft, float& outGainRight) noexcept {
        const float clamped = HarmonicScaleTable::clampFinite(panMinusOneToOne, -1.0f, 1.0f);
        const float angle = (clamped + 1.0f) * (0.25f * PolyEngineConstants::kPi);
        outGainLeft = std::cos(angle);
        outGainRight = std::sin(angle);
    }
};

} // namespace polybox::engine
