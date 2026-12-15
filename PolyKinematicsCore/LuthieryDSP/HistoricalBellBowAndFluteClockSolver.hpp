#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace luthiery {

/// 【职责说明】：标识历史世界钟磬与曾侯乙双音编钟（正鼓音 Sui vs 侧鼓音 Gu）的声学拓扑枚举。
/// 【设计模式】：器乐形制策略枚举（Historical Bell Archetype Selector）。
/// 【设计原则】：遵循开闭原则（OCP），统一覆盖欧洲小三度/大三度教堂组钟、俄罗斯东正教钟与先秦合瓦形双音青铜编钟。
enum class BellArchetypeKind : uint8_t {
    ZengHouYiBianzhongSui0Deg   = 0, // 先秦合瓦编钟正鼓音（0° 中心对称轴敲击）
    ZengHouYiBianzhongGu45Deg   = 1, // 先秦合瓦编钟侧鼓音（45° 侧翼敲击，高小三度或大三度）
    FlemishHemonyMinorThird     = 2, // 17 世纪佛兰芒 Hemony 小三度卡里钟（Hum-Prime-Tierce-Quint-Nominal）
    EindhovenMajorThirdCarillon = 3, // 现代优化大三度礼拜钟（壳壁鼓腹外凸变厚）
    RussianZvonOrthodoxBell     = 4, // 俄罗斯重锤摇舌青铜大钟（厚唇强非谐高频簇）
    TangDynastyBoTempleBell     = 5, // 唐宋圆形梵钟（轻微椭圆偏心产生慢速呼吸余音拍频 Warble）
    HimalayanSpunSingingBowl    = 6, // 喜马拉雅七金属颂钵（环形摩擦与敲击双模态）
    JavanesePenconBonangKettle  = 7  // 爪哇甘美兰中央凸脐铜釜锣（Bonang / Kenong）
};

/// 【职责说明】：承载单口历史钟磬前 10 阶分音频率、简并分裂拍频（Doublet Warble Hz）与双音节点抑制比的模态剖面。
/// 【设计模式】：多阶模态声学剖面值对象（Bell Modal Spectrum Profile DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），忠实再现合瓦形截面对简并圆环模态 (2,0)/(2,1) 的正交分裂与节点消音原理。
struct HistoricalBellModalProfile {
    /// 基准敲击主音名义基频（Prime / Sui Fundamental Hz）
    double nominalPrimeHz = 220.0;
    /// 若为合瓦形双音编钟，正鼓与侧鼓两音之间的精确音程（音分 cents，典型小三度 ~302c 或大三度 ~386c）
    double dualToneIntervalCents = 0.0;
    /// 对正交伴生音的节点能量抑制深度（dB，在正鼓节线上敲击对侧鼓音的抑制典型 >= 26 dB）
    double orthogonalToneSuppressionDb = 0.0;
    /// 前 10 阶分音频率（Hz）
    std::array<double, 10> partialFrequenciesHz{};
    /// 前 10 阶分音由铸造壁厚椭圆微扰引起的双峰分裂拍频（Warble Hz，合瓦钟已完全破除简并故接近 0，圆梵钟约 0.8..3.4 Hz）
    std::array<double, 10> doubletWarbleBeatHz{};
    /// 前 10 阶分音归一化激励振幅（0..1）
    std::array<double, 10> partialAmplitudes{};
    /// 前 10 阶分音各自 RT60 衰减秒数（s，低频 Hum 嗡音可持续 12..28 秒）
    std::array<double, 10> partialRt60Seconds{};
};

/// 【职责说明】：描述牛顿-拉夫逊 Stribeck 弓弦/玻璃琴（Glass Armonica）粘滑摩擦波导结的赫姆霍兹锯齿波与 Schelleng 可奏区诊断报告。
/// 【设计模式】：摩擦粘滑动力学诊断值对象（Stick-Slip Friction Telemetry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量区分过轻滑移（Surface Whistling）、理想赫姆霍兹单周期锁相（Helmholtz Regime）与过重碾压多周期混沌（Raucous Crunch）。
struct BowStickSlipAnalysisReport {
    /// Schelleng 最小起振弓压下界 F_min（牛顿 N）
    double schellengMinBowForceN = 0.0;
    /// Schelleng 最大不破裂弓压上界 F_max（牛顿 N）
    double schellengMaxBowForceN = 0.0;
    /// 当前弓压是否落在理想赫姆霍兹锯齿锁相区（F_min <= F_bow <= F_max）
    bool isInHelmholtzPlayableWindow = false;
    /// 一个完整振动周期内粘滞跟随相（Stick Phase）所占时间占空比（理想约 1 - beta，beta 为触弦点距琴马比例）
    double stickPhaseDutyCycle = 0.0;
    /// 牛顿-拉夫逊迭代每样本平均收敛步数（验证实时确定性，典型 2.1 .. 4.3 步）
    double meanNewtonIterations = 0.0;
    /// 64 点摩擦相对滑移速度-摩擦力 Stribeck 滞回曲线采样（相对速度 v_rel 与摩擦力 F_f）
    std::array<double, 64> hysteresisRelativeVelocity{};
    std::array<double, 64> hysteresisFrictionForceN{};
    /// 128 点合成弓弦/玻璃琴稳态赫姆霍兹音频样本
    std::array<float, 128> synthesizedWaveguideSamples{};
};

/// 【职责说明】：汇总 18 世纪维也纳机械笛钟管风琴（Flötenuhr）风道射流波导与瑞士 Sainte-Croix 铅锤音梳悬臂梁求解结果。
/// 【设计模式】：机械自动乐器声学综合报告（Flute-Clock & Music-Box Acoustic Report）。
/// 【设计原则】：遵循接口隔离原则（ISP），同时输出木制闭管/开管过吹泛音比、风箱失压音高下垂以及铅配重悬臂音齿超低频本征根。
struct FluteClockAndMusicBoxReport {
    /// 维也纳笛钟木管计入管口辐射末端修正（End Correction 0.6133*a）后的精确共振基频（Hz）
    double organPipeResonantHz = 0.0;
    /// 楔形皮革风箱余量不足时的射流速度风压跌落导致的音高微降（音分 cents）
    double windchestSagPitchDropCents = 0.0;
    /// 空气射流边缘音（Edge-Tone）三次非线性偶次/奇次谐波平衡比（闭管 Gedackt 以奇次谐波为主）
    double oddToEvenHarmonicEnergyRatio = 1.0;
    /// Sainte-Croix 八音盒音梳齿在自由端焊接铅配重块（Tip Lead Mass）后的首阶弯曲基频（Hz）
    double musicBoxLoadedTineFundamentalHz = 0.0;
    /// 相比同长度无铅块均匀钢齿的降频八度数（解释 3cm 短钢齿如何发出 110 Hz 浑厚低音）
    double tipMassPitchLoweringOctaves = 0.0;
    /// 鸟羽/合成阻尼片（Feather Damper）对二次拨齿前残余振动的碰撞杂音抑制衰减量（dB）
    double antiChatterDamperAttenuationDb = 0.0;
    /// 128 点笛钟加八音盒双声部耦合预览波形
    std::array<float, 128> previewMixedAudio{};
};

/// 【职责说明】：提供历史世界钟磬/曾侯乙双音编钟模态剖面、Newton-Raphson Stribeck 粘滑摩擦波导以及维也纳机械笛钟与瑞士八音盒悬臂音梳物理求解的 C++17 核心引擎。
/// 【设计模式】：多物理场器乐声学求解器（Multi-Physics Organology DSP Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与零动态内存分配铁律，所有超越方程求根与波导循环均具有严格迭代上限。
class HistoricalBellBowAndFluteClockSolver {
public:
    /// 求解 8 类历史钟磬与曾侯乙合瓦双音编钟的前 10 阶分音频率、简并拍频与正交敲击节点消音比
    static HistoricalBellModalProfile computeBellModalProfile(
        BellArchetypeKind archetype,
        double nominalPrimeHz,
        double castingAsymmetryEpsilon = 0.006,
        double strikeAngleDegrees = 0.0
    ) noexcept;

    /// 采用一维双向数字波导 + Newton-Raphson 隐式求解 Stribeck 指数摩擦曲线，输出 Schelleng 窗口与滞回环
    static BowStickSlipAnalysisReport simulateStribeckBowWaveguide(
        double stringFundamentalHz,
        double bowVelocityMetersPerSec,
        double bowNormalForceNewtons,
        double normalizedBridgeDistanceBeta, // 典型 0.08 .. 0.16
        double stringCharacteristicImpedance = 0.65,
        double sampleRateHz = 48000.0
    ) noexcept;

    /// 联合求解 18 世纪海顿/尼梅茨机械笛钟（闭管木笛 Gedackt / 开管 Flöte）波导与 Sainte-Croix 端部铅块悬臂音梳超越特征根
    static FluteClockAndMusicBoxReport solveFluteClockPipeAndMusicBoxComb(
        double pipePhysicalLengthMeters,
        double pipeBoreRadiusMeters,
        bool isStoppedGedacktPipe,
        double bellowsPressurePascals,
        double tineLengthMeters,
        double tineThicknessMeters,
        double tipLeadToBeamMassRatio,
        double sampleRateHz = 48000.0
    ) noexcept;
};

} // namespace luthiery
} // namespace polybox
