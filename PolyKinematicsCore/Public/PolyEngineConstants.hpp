#pragma once
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：集中定义 PolyBox 实时物理声学引擎的静态容量上限与采样率边界常量。
/// 【设计模式】：常量契约表模式（Immutable Configuration Table），消除魔法数字并确保零动态堆分配。
/// 【设计原则】：遵循单一职责原则（SRP）与里氏替换原则（LSP），保障主宿主与 AUv3 扩展在任意采样率下容量一致。
struct PolyEngineConstants {
    static constexpr float kDefaultSampleRate      = 48000.0f;
    static constexpr float kMinSampleRate          = 22050.0f;
    static constexpr float kMaxSampleRate          = 96000.0f;
    static constexpr uint32_t kMaxFramesPerSlice   = 4096u;
    static constexpr uint32_t kPhysicsSubstepFrame = 32u;

    static constexpr size_t kMaxRotors             = 5u;
    static constexpr size_t kMaxEdgesPerRotor      = 16u;
    static constexpr size_t kMaxMarblesPerRotor    = 4u;
    static constexpr size_t kMaxMarblesTotal       = 16u;
    static constexpr size_t kMarbleTrailPoints     = 4u;

    static constexpr size_t kModalVoicePoolSize    = 24u;
    static constexpr size_t kModesPerVoice         = 8u;
    static constexpr size_t kFdnDelayLines         = 8u;
    static constexpr size_t kCommandRingCapacity   = 1024u;
    static constexpr size_t kStrikeRingCapacity    = 512u;

    static constexpr float kPi                     = 3.14159265358979323846f;
    static constexpr float kTwoPi                  = 6.28318530717958647692f;
};

/// 【职责说明】：定义与主工作站操控面板及 AUv3 AUParameterTree 严格 1:1 映射的 24 项实时控制参数地址。
/// 【设计模式】：类型化参数寻址模式（Typed Address Enumeration）。
/// 【设计原则】：遵循开闭原则（OCP）与接口隔离原则（ISP），为跨语言无锁指令传递提供定长整数键。
enum class PolyParameterID : uint16_t {
    MasterTempoBpm          = 0,
    RootNoteMidi            = 1,
    TemperamentIndex        = 2,
    ArenaTopologyMode       = 3,
    Rotor0Sides             = 4,
    Rotor1Sides             = 5,
    Rotor2Sides             = 6,
    Rotor3Sides             = 7,
    Rotor4Sides             = 8,
    MotionRateMultiplier    = 9,
    GravityTiltX            = 10,
    GravityTiltY            = 11,
    MagneticWellBlend       = 12,
    ResonatorBodyKind       = 13,
    YoungsModulusNormalized = 14,
    PlateAspectOrTension    = 15,
    MalletHardness          = 16,
    StrikePositionX         = 17,
    StrikePositionY         = 18,
    ModalDecaySeconds       = 19,
    SuikinkutsuBubbleMix    = 20,
    SoundboxFDNSize         = 21,
    SoundboxFDNWetMix       = 22,
    MasterOutputGain        = 23,
    Count                   = 24
};

/// 【职责说明】：描述主舞台多边形旋转腔体的三种几何耦合传动拓扑。
/// 【设计模式】：策略选择器枚举（Strategy Discriminator）。
/// 【设计原则】：遵循开闭原则（OCP），使运动学引擎能按枚举切换同心陀飞轮、行星齿轮系与双摆引力场。
enum class ArenaTopologyKind : uint8_t {
    ConcentricTourbillon = 0,
    PlanetaryGearTrain   = 1,
    CoupledPendulumField = 2
};

/// 【职责说明】：定义六类声学刚体弹珠的物理质量、磁偶极与分频/分裂声学行为类别。
/// 【设计模式】：数据驱动行为分类（Behavioral Archetype Tag）。
/// 【设计原则】：遵循单一职责原则（SRP），将粒子力学属性与渲染材质标识显式枚举化。
enum class MarbleMassProfile : uint8_t {
    BorosilicateGlass = 0,
    TungstenCore      = 1,
    GhostDivider      = 2,
    TripletFission    = 3,
    DipoleMagnet      = 4,
    FeltDamper        = 5
};

/// 【职责说明】：定义多边形每条腔壁边的五态声学响应与休止/移调属性。
/// 【设计模式】：状态判别枚举（Edge State Tag）。
/// 【设计原则】：遵循接口隔离原则（ISP），供碰撞核、MIDI 发射器与 120Hz SDF 着色器共享同一语义。
enum class EdgeAcousticMode : uint8_t {
    ResonantBase         = 0,
    HarmonicOctave       = 1,
    HarmonicFifth        = 2,
    MutedRubber          = 3,
    RootTransposeTrigger = 4
};

/// 【职责说明】：定义制琴工坊中连续介质谐振体的三类本征边值几何结构。
/// 【设计模式】：策略选择器枚举（Eigen-Solver Selector）。
/// 【设计原则】：遵循开闭原则（OCP），对应自由梁、正交各向异性薄板与贝塞尔圆膜三种模态频谱求解器。
enum class ResonatorBodyKind : uint8_t {
    EulerBernoulliFreeBar     = 0,
    KirchhoffOrthotropicPlate = 1,
    BesselCircularMembrane    = 2
};

/// 【职责说明】：定义微音律与历史律制引擎支持的 11 种音高频率量化体系。
/// 【设计模式】：策略标识枚举（Tuning Strategy Identifier）。
/// 【设计原则】：遵循开闭原则（OCP），支持纯律、古典良律、日本传统调式、印尼甘美兰拉伸律与奇异三倍频律。
enum class TemperamentKind : uint8_t {
    FiveLimitJust           = 0,
    SevenLimitJust          = 1,
    Pythagorean             = 2,
    WerckmeisterIII         = 3,
    JapaneseInSen           = 4,
    JapaneseIwato           = 5,
    GamelanSlendroStretched = 6,
    GamelanPelog            = 7,
    ArabicMaqamRast         = 8,
    BohlenPierceTritave     = 9,
    Equal12TET              = 10,
    Count                   = 11
};

/// 【职责说明】：提供 24 项引擎参数的合法数值区间、默认值与边界钳位规则元数据。
/// 【设计模式】：元数据规格描述符（Parameter Descriptor Spec）。
/// 【设计原则】：遵循里氏替换原则（LSP），确保 UI 控件、无锁指令入口与 AUv3 参数树遵循统一边界约束。
struct PolyParameterSpec {
    PolyParameterID id;
    float minValue;
    float maxValue;
    float defaultValue;

    /// 【业务意图】：将任意外部输入浮点值安全钳位至当前参数合法闭区间并剔除 NaN/Inf。
    /// 【边界条件】：若输入为非有限浮点数（NaN 或 Inf），安全回退至 defaultValue。
    /// 【副作用说明】：纯函数无状态副作用。
    constexpr float clampSafe(float candidate) const noexcept {
        if (!(candidate >= minValue) && !(candidate <= maxValue)) {
            return defaultValue;
        }
        if (candidate < minValue) {
            return minValue;
        }
        if (candidate > maxValue) {
            return maxValue;
        }
        return candidate;
    }
};

/// 【职责说明】：集中维护全部 24 项 PolyParameterID 的静态编译期规格表。
/// 【设计模式】：静态查表模式（Compile-Time Lookup Table）。
/// 【设计原则】：遵循单一职责原则（SRP），消除多模块间分散硬编码的量程常量。
struct PolyParameterCatalog {
    /// 【业务意图】：按参数地址 O(1) 查询对应的量程与默认值元数据。
    /// 【边界条件】：若 rawAddress 超出 Count，安全返回 MasterOutputGain 默认规格。
    /// 【副作用说明】：纯编译期只读查表，实时音频线程安全。
    static constexpr PolyParameterSpec specFor(uint16_t rawAddress) noexcept {
        constexpr std::array<PolyParameterSpec, static_cast<size_t>(PolyParameterID::Count)> kSpecs = {{
            {PolyParameterID::MasterTempoBpm,          30.0f, 220.0f, 96.0f},
            {PolyParameterID::RootNoteMidi,            36.0f,  84.0f, 60.0f},
            {PolyParameterID::TemperamentIndex,         0.0f,  10.0f,  0.0f},
            {PolyParameterID::ArenaTopologyMode,        0.0f,   2.0f,  0.0f},
            {PolyParameterID::Rotor0Sides,              0.0f,  12.0f,  3.0f},
            {PolyParameterID::Rotor1Sides,              0.0f,  12.0f,  4.0f},
            {PolyParameterID::Rotor2Sides,              0.0f,  12.0f,  5.0f},
            {PolyParameterID::Rotor3Sides,              0.0f,  12.0f,  0.0f},
            {PolyParameterID::Rotor4Sides,              0.0f,  12.0f,  0.0f},
            {PolyParameterID::MotionRateMultiplier,     0.0f,   2.5f,  1.0f},
            {PolyParameterID::GravityTiltX,            -1.0f,   1.0f,  0.04f},
            {PolyParameterID::GravityTiltY,            -1.0f,   1.0f,  0.34f},
            {PolyParameterID::MagneticWellBlend,        0.0f,   1.0f,  0.75f},
            {PolyParameterID::ResonatorBodyKind,        0.0f,   2.0f,  1.0f},
            {PolyParameterID::YoungsModulusNormalized,  0.0f,   1.0f,  0.68f},
            {PolyParameterID::PlateAspectOrTension,     0.5f,   2.5f,  1.38f},
            {PolyParameterID::MalletHardness,           0.0f,   1.0f,  0.62f},
            {PolyParameterID::StrikePositionX,         0.05f,  0.95f,  0.31f},
            {PolyParameterID::StrikePositionY,         0.05f,  0.95f,  0.43f},
            {PolyParameterID::ModalDecaySeconds,       0.05f,   8.0f,  2.40f},
            {PolyParameterID::SuikinkutsuBubbleMix,     0.0f,   1.0f,  0.18f},
            {PolyParameterID::SoundboxFDNSize,         0.05f,   1.0f,  0.52f},
            {PolyParameterID::SoundboxFDNWetMix,        0.0f,   1.0f,  0.32f},
            {PolyParameterID::MasterOutputGain,         0.0f,   1.2f,  0.85f}
        }};
        if (rawAddress >= kSpecs.size()) {
            return kSpecs[static_cast<size_t>(PolyParameterID::MasterOutputGain)];
        }
        return kSpecs[rawAddress];
    }
};

} // namespace polybox::engine
