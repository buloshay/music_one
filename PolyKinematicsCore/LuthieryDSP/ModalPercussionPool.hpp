#pragma once
#include "../Kinematics/MarbleCollisionSolver.hpp"
#include "../Public/IAcousticModule.hpp"
#include "../Public/PolyEngineConstants.hpp"
#include "ContinuumEigenModeSolver.hpp"
#include "HertzianMalletExciter.hpp"
#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：维护单阶二阶冲击响应极点谐振器的差分系数与历史输出状态寄存器。
/// 【设计模式】：实时滤波器状态原语（2nd-Order Modal Resonator State）。
/// 【设计原则】：遵循单一职责原则（SRP），极点半径严格 < 1.0 且高于 0.46 * sampleRate 时强制归零增益防混叠。
struct ModalBiquadSlot {
    float a1{0.0f};
    float a2{0.0f};
    float gain{0.0f};
    float y1{0.0f};
    float y2{0.0f};

    /// 【业务意图】：瞬时清零谐振器历史状态防止爆音。
    /// 【边界条件】：保留系数或同时供复位调用。
    /// 【副作用说明】：清零 y1 与 y2。
    inline void clearHistory() noexcept {
        y1 = 0.0f;
        y2 = 0.0f;
    }
};

/// 【职责说明】：封装单个由赫兹非线性琴槌脉冲驱动 8 阶并联连续介质模态滤波器的打击乐复音声部。
/// 【设计模式】：预分配复音对象槽（Preallocated Polyphonic Modal Voice）。
/// 【设计原则】：遵循单一职责原则（SRP）与零动态分配铁律，内置静态 256 采样赫兹接触脉冲缓冲与等功率立体声声像。
struct ModalVoiceSlot {
    bool isActive{false};
    uint32_t ageSamples{0u};
    uint32_t malletPlayhead{0u};
    uint32_t malletPulseLength{0u};
    float residualEnergy{0.0f};
    float panGainL{0.70710678f};
    float panGainR{0.70710678f};

    std::array<float, HertzianMalletExciter::kMaxPulseSamples> malletPulse{};
    std::array<ModalBiquadSlot, PolyEngineConstants::kModesPerVoice> modes{};

    /// 【业务意图】：按给定基频（Hz）、赫兹接触参数与本征模态解重新激发当前声部。
    /// 【边界条件】：所有高于 0.46 * sampleRate 或低于 18Hz 的泛音模态强制 gain = 0.0f，彻底杜绝奈奎斯特混叠。
    /// 【副作用说明】：重算 8 阶二阶滤波器系数并生成新的赫兹琴槌脉冲序列。
    void triggerVoice(
        float sampleRate,
        float fundamentalHz,
        float normalizedVelocity,
        float malletHardness,
        float baseDecaySeconds,
        float stereoPan,
        MarbleMassProfile marbleProfile,
        const ContinuumModalSolution& eigenSolution
    ) noexcept;

    /// 【业务意图】：对活跃声部施加毛毡吸音珠（FeltDamper）阻尼衰减，加速高阶泛音消散并柔化包络。
    /// 【边界条件】：仅当 isActive 为 true 时生效。
    /// 【副作用说明】：压缩各阶极点半径与残余能量。
    void applyFeltDamperAbsorption() noexcept;

    /// 【业务意图】：逐样本推进赫兹琴槌馈入与 8 阶并联谐振器求值，并将立体声采样累加至总线。
    /// 【边界条件】：当声部存活超过 2048 采样且残余能量 < 1e-6f 时自动休眠回收。
    /// 【副作用说明】：更新 modes 历史寄存器、累加 outLeft/outRight 与 perModeEnergyAccum。
    inline void renderOneSample(
        float& outLeft,
        float& outRight,
        std::array<float, PolyEngineConstants::kModesPerVoice>& perModeEnergyAccum
    ) noexcept {
        if (!isActive) {
            return;
        }
        const float excitation = (malletPlayhead < malletPulseLength)
            ? malletPulse[malletPlayhead++]
            : 0.0f;

        float voiceMono = 0.0f;
        for (size_t m = 0; m < PolyEngineConstants::kModesPerVoice; ++m) {
            auto& slot = modes[m];
            if (slot.gain <= 0.0f) {
                continue;
            }
            const float y0 = slot.gain * excitation - slot.a1 * slot.y1 - slot.a2 * slot.y2;
            slot.y2 = slot.y1;
            slot.y1 = y0;
            voiceMono += y0;
            perModeEnergyAccum[m] += std::abs(y0);
        }

        ++ageSamples;
        residualEnergy = residualEnergy * 0.9985f + std::abs(voiceMono) * 0.0015f;
        if (ageSamples > 2048u && malletPlayhead >= malletPulseLength && residualEnergy < 1.0e-6f) {
            isActive = false;
            return;
        }

        outLeft  += voiceMono * panGainL;
        outRight += voiceMono * panGainR;
    }

    /// 【业务意图】：彻底重置该复音槽位至静默空闲态。
    /// 【边界条件】：O(1) 清零。
    /// 【副作用说明】：释放活跃标志并清空各阶滤波器历史。
    void reset() noexcept {
        isActive = false;
        ageSamples = 0u;
        malletPlayhead = 0u;
        malletPulseLength = 0u;
        residualEnergy = 0.0f;
        for (auto& m : modes) {
            m.clearHistory();
        }
    }
};

/// 【职责说明】：管理 24 复音 × 8 阶连续介质制琴模态声部池（共 192 路二阶谐振器）、最小能量声部抢占与直流阻断净化。
/// 【设计模式】：对象池模式与外观合成引擎（24-Voice Modal Percussion Object Pool）。
/// 【设计原则】：遵循开闭原则（OCP）与里氏替换原则（LSP），通过 `ContinuumEigenModeSolver` 解耦谐振体几何与声部调度。
class ModalPercussionPool final : public IAcousticModule {
public:
    /// 【业务意图】：构造 24 复音模态打击池并预计算初始正交各向异性板本征模态。
    /// 【边界条件】：零堆分配。
    /// 【副作用说明】：初始化声部池与阻直滤波器。
    ModalPercussionPool() noexcept;
    ~ModalPercussionPool() override = default;

    void prepare(float sampleRate, uint32_t maxFramesPerSlice) noexcept override;
    void reset() noexcept override;
    void renderFrames(float* inOutLeft, float* inOutRight, uint32_t numFrames) noexcept override;

    /// 【业务意图】：在制琴参数（谐振体类别、杨氏模量、几何比或敲击坐标）变更时刷新缓存的 8 阶本征模态解。
    /// 【边界条件】：无锁 O(1) 计算，可在指令排空阶段安全调用。
    /// 【副作用说明】：更新 cachedEigenSolution_。
    void updateLuthieryParameters(
        ResonatorBodyKind bodyKind,
        float youngsModulusNormalized,
        float aspectOrTensionRatio,
        float strikePosX,
        float strikePosY,
        float malletHardness,
        float modalDecaySeconds
    ) noexcept;

    /// 【业务意图】：按指定精确基频（Hz）、力度、立体声位置与弹珠类别分配最佳复音槽并触发物理打击声。
    /// 【边界条件】：当 24 复音全满时自动抢占当前 residualEnergy 最低的接近消亡声部，绝不产生断音咔嗒声。
    /// 【副作用说明】：激活一个 ModalVoiceSlot；若为 FeltDamper 则同步对池内现有发声声部施加柔和吸音阻尼。
    void triggerModalStrike(
        float fundamentalHz,
        float normalizedVelocity,
        float stereoPan,
        MarbleMassProfile marbleProfile
    ) noexcept;

    /// 【业务意图】：统计当前处于活跃发声态的复音声部数量 [0..24]。
    /// 【边界条件】：只读遍历固定 24 槽。
    /// 【副作用说明】：无。
    uint8_t activeVoiceCount() const noexcept;

    /// 【业务意图】：读取最近一帧渲染统计的 8 阶泛音归一化活跃能量分布（供制琴瀑布谱与 120Hz 仪表读取）。
    /// 【边界条件】：各分量钳位在 [0.0, 1.0]。
    /// 【副作用说明】：只读常量引用。
    const std::array<float, PolyEngineConstants::kModesPerVoice>& latestModalEnergies() const noexcept {
        return latestModalEnergies_;
    }

    /// 【业务意图】：只读获取当前缓存的 8 阶连续介质本征解（供单测直接检查奈奎斯特消隐与节点耦合）。
    /// 【边界条件】：无副作用。
    /// 【副作用说明】：无。
    const ContinuumModalSolution& currentEigenSolution() const noexcept { return cachedEigenSolution_; }

private:
    float sampleRate_{PolyEngineConstants::kDefaultSampleRate};
    ResonatorBodyKind bodyKind_{ResonatorBodyKind::KirchhoffOrthotropicPlate};
    float youngsModulus_{0.68f};
    float aspectOrTension_{1.38f};
    float strikeX_{0.31f};
    float strikeY_{0.43f};
    float malletHardness_{0.62f};
    float baseDecaySec_{2.40f};

    ContinuumModalSolution cachedEigenSolution_{};
    StereoDcBlocker dcBlocker_{};
    std::array<ModalVoiceSlot, PolyEngineConstants::kModalVoicePoolSize> voices_{};
    std::array<float, PolyEngineConstants::kModesPerVoice> latestModalEnergies_{};
};

} // namespace polybox::engine
