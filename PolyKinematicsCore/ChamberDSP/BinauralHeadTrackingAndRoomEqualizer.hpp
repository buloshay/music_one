#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace chamber {

/// 【职责说明】：描述单位四元数头部追踪姿态旋转、Woodworth-Schlosberg 球头绕射双耳时差与 Brown-Duda 球头阴影滤波参数快照。
/// 【设计模式】：双耳头部追踪空间声学值对象（Binaural Head-Tracking Spatial DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式输出相对听者头部坐标系的方位角、仰角、微秒级 ITD、分贝级 ILD 与耳廓高程凹口中心频点。
struct BinauralHeadTrackedSpatialReport {
    /// 经四元数逆旋转变换至听者头颅局部坐标系后的声源方位角（度，-180..+180，正值偏左）
    double relativeAzimuthDeg = 0.0;
    /// 经四元数逆旋转变换至听者头颅局部坐标系后的声源仰角（度，-90..+90）
    double relativeElevationDeg = 0.0;
    /// Woodworth-Schlosberg 球头爬行波双耳时间差 ITD（微秒 us）
    double woodworthItdMicros = 0.0;
    /// Brown-Duda 球头阴影在 4 kHz 处的双耳声级差 ILD（dB）
    double headShadowIld4kHzDb = 0.0;
    /// 左耳/右耳 Brown-Duda 一阶球头阴影极点系数 alpha_min（0..2）
    double leftShadowAlpha = 1.0;
    /// 右耳 Brown-Duda 一阶球头阴影系数 alpha_min（0..2）
    double rightShadowAlpha = 1.0;
    /// Algazi 仰角耳廓主凹口频点 N1（Hz，随仰角抬升从 ~6.5 kHz 升至 ~10.5 kHz）
    double pinnaElevationNotch1Hz = 7200.0;
    /// Algazi 仰角耳廓次凹口频点 N2（Hz）
    double pinnaElevationNotch2Hz = 11400.0;
};

/// 【职责说明】：承载 6 段最小相位参量房间均衡器（Biquad Peaking/Shelving 级联）针对目标哈曼/监听曲线的幅频与群延迟审计报告。
/// 【设计模式】：最小相位房间均衡器计量报告（Minimum-Phase Room EQ Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），在抑制低频驻波峰值的同时确保滤波链无非因果振铃。
struct RoomEqualizerCalibrationReport {
    /// 均衡前 64 点对数频率网格与目标声学曲线的均方根误差（dB）
    double preEqRmsErrorDb = 0.0;
    /// 均衡后 64 点对数频率网格与目标声学曲线的均方根误差（dB）
    double postEqRmsErrorDb = 0.0;
    /// 6 段双二阶滤波器峰值总动态余量消耗（Headroom Required, dB）
    double peakHeadroomBoostDb = 0.0;
    /// 20 Hz .. 20 kHz 对数分布的 64 点均衡后频率响应曲线（dB）
    std::array<double, 64> equalizedResponse64Db{};
};

/// 【职责说明】：实现四元数 3D 头部追踪声场旋转、Woodworth/Brown-Duda 双耳渲染核与最小相位房间均衡器校准的 C++17 空间引擎。
/// 【设计模式】：无锁零分配双耳头部追踪与均衡引擎（Zero-Allocation Binaural & Room EQ Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与实数数值稳定性规范，避免万向节死锁（Gimbal Lock）。
class BinauralHeadTrackingAndRoomEqualizer {
public:
    /// 将世界坐标系声源单位方向向量经听者头部单位四元数 (qw, qx, qy, qz) 共轭旋转至头颅坐标系并解算双耳 ITD/ILD/耳廓凹口
    static BinauralHeadTrackedSpatialReport evaluateHeadTrackedBinauralCue(
        double worldSourceAzimuthDeg,
        double worldSourceElevationDeg,
        double headQuatW,
        double headQuatX,
        double headQuatY,
        double headQuatZ,
        double headRadiusMeters = 0.0875
    ) noexcept;

    /// 根据实测 64 点房间低中频响应与目标斜率（如 -0.8 dB/oct 音乐厅温暖曲线），自动拟合 6 段最小相位参量均衡滤波器并评估残差
    static RoomEqualizerCalibrationReport calibrateMinimumPhaseRoomEq(
        const std::array<double, 64>& measuredRoomResponseDb,
        double targetTiltDbPerOctave = -0.6,
        double maxCorrectionGainDb = 9.0,
        double sampleRateHz = 48000.0
    ) noexcept;
};

} // namespace chamber
} // namespace polybox
