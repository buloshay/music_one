#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace luthiery {

/// 【职责说明】：标识韦伯斯特（Webster 1919）变截面号筒管腔与历史机械管风琴喇叭口的六大母线扩张几何。
/// 【设计模式】：管腔几何母线策略枚举（Webster Bore Flare Profile Selector）。
/// 【设计原则】：遵循开闭原则（OCP），统一覆盖圆柱单簧闭管、圆锥双簧管、贝塞尔铜管号口与黑森林吹号钟指数木号筒。
enum class BoreFlareProfileKind : uint8_t {
    CylindricalClarinetGedackt        = 0,
    ConicalOboeShawm                  = 1,
    BesselTrumpetTromboneBell         = 2,
    CatenoidalFrenchHornPavillon      = 3,
    HyperbolicBlackForestTrumpeter    = 4,
    ExponentialGramophoneAcousticHorn = 5
};

/// 【职责说明】：承载 24 段传递矩阵法（TMM）结合 Levine-Schwinger 辐射阻抗解出的变截面管腔输入阻抗谱与谐波对齐报告。
/// 【设计模式】：频域声阻抗计量值对象（Webster Bore Input Impedance Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量呈现贝塞尔扩口如何把圆柱奇次驻波重排为完整铜管自然泛音列。
struct WebsterHornImpedanceReport {
    /// 号口辐射截止频率 f_cutoff（Hz，高于此频率驻波逃逸为自由辐射行波）
    double benadeBellCutoffHz = 0.0;
    /// 第一共振峰物理频率（Hz；在贝塞尔小号中称为虚构低音 Pedal Regime）
    double firstImpedancePeakHz = 0.0;
    /// 第二与第一阻抗峰的实测倍频比（理想铜管趋近 2.00，纯圆柱闭管趋近 3.00）
    double secondToFirstPeakRatio = 0.0;
    /// 前 6 阶共振峰相对理想自然泛音列的均方根音分偏差（cents）
    double harmonicAlignmentRmsCents = 0.0;
    /// 前 8 阶输入声阻抗共振峰频率表（Hz）
    std::array<double, 8> peakFrequenciesHz{};
    /// 前 8 阶输入声阻抗峰值分贝（dB re Z_char）
    std::array<double, 8> peakMagnitudesDb{};
    /// 60 Hz .. 3900 Hz 均匀分布的 128 点归一化输入声阻抗曲线（dB）
    std::array<double, 128> impedanceCurve128Db{};
};

/// 【职责说明】：描述唇簧（向外推开型铜管）与单簧自由簧（向内闭合型木管/黑森林吹号钟）伯努利非线性波导及激波陡化铜管金属音诊断报告。
/// 【设计模式】：气动非线性自激振荡遥测对象（Lip/Reed Bernoulli Waveguide & Shock Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式输出 Hopf 分岔最小起振风压、簧片拍击闭合占空比与非线性激波形成距离。
struct NonlinearReedAndBrassShockReport {
    /// Hopf 自激分岔最小起振吹奏口腔风压 P_threshold（帕斯卡 Pa）
    double oscillationThresholdPressurePa = 0.0;
    /// 当前吹奏口腔压力下是否成功进入稳态周期极限环发声
    bool isSelfSustainingOscillation = false;
    /// 簧片或嘴唇在一个周期内完全贴合关闭气隙的拍击占空比（Beating Reed Closure Duty Cycle, 0..1）
    double reedClosureDutyCycle = 0.0;
    /// Hirschberg-Myers 管内非线性有限振幅声波陡化形成激波（Cuivre Brassy Edge）的特征距离（米 m）
    double shockFormationDistanceMeters = 0.0;
    /// 管长与激波形成距离之比（无量纲铜管金属咆哮指数 Brassiness Parameter sigma >= 0.4 时高频泛音暴涨）
    double brassinessSteepeningIndex = 0.0;
    /// 出口辐射声波高频（> 2.2 kHz）相对低频基音的能量比（dB）
    double highHarmonicBrillianceDb = 0.0;
    /// 128 点稳态辐射声压归一化时域波形采样
    std::array<float, 128> radiatedPressureWaveform128{};
};

/// 【职责说明】：实现韦伯斯特号筒方程 24 段声学传递矩阵阻抗求解、唇簧/自由簧伯努利阀门数字波导及铜管激波陡化物理合成的 C++17 核心引擎。
/// 【设计模式】：零分配管乐气动声学物理求解器（Zero-Allocation Aerophone & Brass Waveguide Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与实时音频线程无锁零堆分配准则，所有复数三角传递矩阵均在栈上展开求解。
class NonlinearBrassAndReedWebsterSolver {
public:
    /// 采用 24 段分段圆锥/圆柱声学四端网络传递矩阵与 Levine-Schwinger 管口辐射负载精确计算输入声阻抗谱
    static WebsterHornImpedanceReport analyzeBoreInputImpedance(
        BoreFlareProfileKind profile,
        double totalLengthMeters,
        double throatRadiusMeters,
        double bellExitRadiusMeters,
        double airTemperatureCelsius = 21.0
    ) noexcept;

    /// 运行双向分数延迟数字波导耦合二阶质量-弹簧唇簧/单簧伯努利体积流结与 Burgers 无损激波陡化算子
    static NonlinearReedAndBrassShockReport simulateLipOrReedWaveguide(
        bool isOutwardStrikingLipReed,
        double boreFundamentalHz,
        double lipOrReedResonanceHz,
        double mouthBlowingPressurePa,
        double boreLengthMeters = 1.38,
        double sampleRateHz = 48000.0
    ) noexcept;
};

} // namespace luthiery
} // namespace polybox
