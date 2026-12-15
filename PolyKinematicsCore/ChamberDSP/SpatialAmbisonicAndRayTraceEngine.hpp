#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace polybox {
namespace chamber {

/// 【职责说明】：承载二阶 9 通道（ACN 通道排序 + SN3D Schmidt 半归一化球谐函数）Ambisonic 声场编码、旋转与双耳 Woodworth HRTF 解码指标的快照。
/// 【设计模式】：三维空间声场遥测值对象（2nd-Order Ambisonic & Binaural Snapshot DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式输出 ACN 0..8 九阶球谐权重、Woodworth 双耳时间差 ITD、头影声级差 ILD 及耳廓凹陷频率。
struct AmbisonicBinauralSnapshot {
    /// ACN 0..8 九个二阶 SN3D 球谐通道系数（W, Y, Z, X, V, T, R, S, U）
    std::array<double, 9> acnSn3dWeights{};
    /// Woodworth-Schlosberg 球形头部绕射双耳到达时间差 ITD（微秒 us，正值表示右耳滞后、声源偏左）
    double interauralTimeDifferenceMicros = 0.0;
    /// 高频球头阴影双耳声压级差 ILD（dB）
    double interauralLevelDifferenceDb = 0.0;
    /// Shaw 外耳廓腔随仰角迁移的主特征干涉凹口频率（Pinna Notch Hz，典型 6.2 .. 11.8 kHz）
    double pinnaElevationNotchHz = 8000.0;
    /// 虚拟心形/超心形麦克风阵列在水平面 360° 上的 36 点极坐标指向性增益（0..1）
    std::array<double, 36> horizontalPolarDirectivity{};
    /// 双耳 HRTF 滤波后的 64 帧左耳预览脉冲
    std::array<float, 64> leftEarBinauralImpulse{};
    /// 双耳 HRTF 滤波后的 64 帧右耳预览脉冲
    std::array<float, 64> rightEarBinauralImpulse{};
};

/// 【职责说明】：封装三维鞋盒形建筑/洞窟声学空间（尺寸、6 壁吸声与散射系数、温湿度、声源与双耳接收点坐标）的物理配置结构。
/// 【设计模式】：建筑声学几何与边界参数值对象（3D Room Ray-Trace Configuration）。
/// 【设计原则】：遵循单一职责原则（SRP），支持音乐厅、石窟教堂与地下陶瓮水琴窟的统一三维声线追踪建模。
struct ArchitecturalRoomRayConfig {
    /// 房间宽度 X（米 m）
    double widthXMeters = 14.5;
    /// 房间进深 Y（米 m）
    double lengthYMeters = 26.0;
    /// 房间净高 Z（米 m）
    double heightZMeters = 11.2;
    /// 六个壁面（-X左墙, +X右墙, -Y后墙, +Y前舞台墙, -Z地板/水面, +Z穹顶）在 1kHz 处的能量吸声系数 alpha（0.01 .. 0.98）
    std::array<double, 6> wallAbsorptionAlpha1kHz = { 0.14, 0.14, 0.22, 0.11, 0.28, 0.12 };
    /// 壁面粗糙散射系数 s（0 = 纯镜面反射，1 = 纯朗伯漫反射）
    double wallScatteringCoeff = 0.24;
    /// 声源三维坐标（米 m）
    std::array<double, 3> sourcePositionMeters = { 7.25, 5.50, 1.50 };
    /// 听众双耳接收点三维坐标（米 m）
    std::array<double, 3> listenerPositionMeters = { 7.25, 16.80, 1.35 };
    /// 室内空气摄氏温度（°C，用于 ISO 9613-1 大气分子弛豫吸收）
    double airTemperatureCelsius = 20.0;
    /// 室内相对湿度百分比（RH %，10..98%）
    double relativeHumidityPercent = 52.0;
};

/// 【职责说明】：汇总三维四阶 Allen-Berkley 镜像源（Image-Source Method）加 Halton 准蒙特卡洛漫反射声线追踪导出的 ISO 3382 建筑声学全套客观指标。
/// 【设计模式】：ISO 3382 厅堂声学评估报告对象（ISO 3382 Room Acoustics Report）。
/// 【设计原则】：遵循开闭原则（OCP），完整输出 EDT, T30, C50, C80, D50, Ts, LF80、ISO 9613-1 空气吸收与 64 箱能量回声图（Echogram）。
struct Iso3382RayTraceReport {
    /// 直达声传播距离（米 m）
    double directPathDistanceMeters = 0.0;
    /// 直达声到达延迟（毫秒 ms）
    double directArrivalDelayMs = 0.0;
    /// 初次强侧向反射与直达声之间的初始时间延迟间隙 ITDG（毫秒 ms，顶级音乐厅如维也纳金色大厅约 15..24 ms）
    double initialTimeDelayGapMs = 0.0;
    /// 早期衰减时间 EDT（由 0..-10 dB 斜率外推至 60 dB，秒 s）
    double earlyDecayTimeEdtSec = 0.0;
    /// 混响时间 T30（由 -5..-35 dB Schroeder 积分曲线线性回归外推，秒 s）
    double reverberationTimeT30Sec = 0.0;
    /// 语言清晰度指数 C50（前 50ms 与 50ms 后能量比，dB）
    double speechClarityC50Db = 0.0;
    /// 音乐明晰度指数 C80（前 80ms 与 80ms 后能量比，dB，交响乐理想区间 -2 .. +3 dB）
    double musicClarityC80Db = 0.0;
    /// 德式清晰度百分比 Deutlichkeit D50（0.0 .. 1.0）
    double definitionD50Ratio = 0.0;
    /// 重心时间 Schwerpunktzeit Ts（毫秒 ms）
    double centerTimeTsMs = 0.0;
    /// 早期侧向能量分数 LF80（5..80ms 内 cos^2(azimuth) 横向偶极麦克风能量占比，0.0 .. 1.0，空间包围感核心指标）
    double lateralEnergyFractionLf80 = 0.0;
    /// ISO 9613-1 在 4kHz 处的空气分子弛豫衰减率（dB / 100m）
    double iso9613AirAttenuation4kHzDbPer100m = 0.0;
    /// 追踪捕获的有效镜像源加漫反射声线总计数
    int validReflectionArrivalsCount = 0;
    /// 64 时间窗（每窗 12.5 ms，覆盖 0..800 ms）的对数能量回声直方图（dB，峰值归零至 0 dB）
    std::array<double, 64> echogramBinsDb{};
    /// 64 点 Schroeder 反向积分衰减曲线（dB，从 0 dB 单调下降）
    std::array<double, 64> schroederBackwardCurveDb{};
};

/// 【职责说明】：执行二阶 ACN/SN3D 球谐 Ambisonic 编码/三维旋转/Woodworth 双耳 HRTF 合成以及三维四阶镜像源与准蒙特卡洛 ISO 3382 声线追踪的 C++17 空间声学引擎。
/// 【设计模式】：无堆分配空间声场与几何声学物理引擎（Stateless Spatial & Geometric Acoustics Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），所有几何反射树与 Halton 序列均在固定栈内存上确定性执行。
class SpatialAmbisonicAndRayTraceEngine {
public:
    /// 计算 ISO 9613-1:1993 氧气与氮气分子振动弛豫在指定频率、温度与相对湿度下的空气吸收系数（Np/m）
    static double computeIso9613AirAbsorptionNepersPerMeter(
        double frequencyHz,
        double temperatureCelsius,
        double relativeHumidityPercent
    ) noexcept;

    /// 将球坐标方位角（azimuthRad，逆时针偏左为正）与仰角（elevationRad）编码为二阶 ACN/SN3D 9 通道向量，并经偏航角 yawRad 旋转后合成双耳脉冲
    static AmbisonicBinauralSnapshot encodeRotateAndBinauralize2ndOrder(
        double sourceAzimuthRad,
        double sourceElevationRad,
        double listenerYawRotationRad = 0.0,
        double headRadiusMeters = 0.0875,
        double sampleRateHz = 48000.0
    ) noexcept;

    /// 运行三维四阶 Allen-Berkley 精确镜像源树（|nx|+|ny|+|nz| <= 4）与 128 条 Halton 低差异准蒙特卡洛漫反射束追踪，输出完整 ISO 3382 报告
    static Iso3382RayTraceReport traceShoeboxRoomIso3382(
        const ArchitecturalRoomRayConfig& config
    ) noexcept;
};

} // namespace chamber
} // namespace polybox
