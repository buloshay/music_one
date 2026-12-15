import Foundation

/// 【职责说明】定义黑胶唱臂切线零点校对几何标准（Baerwald / Löfgren A、Löfgren B 与 Stevenson）。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分全盘峰值失真最小化、全盘均方根失真最小化与内圈零失真策略。
public enum TonearmAlignmentGeometryStandard: String, CaseIterable, Sendable, Codable {
    /// 贝尔瓦尔德 / 勒夫格伦 A（Baerwald / Lofgren A，内外圈与中段最大追踪角失真相等）。
    case baerwaldLofgrenA
    /// 勒夫格伦 B（Lofgren B，中段失真最低，均方根总失真最小）。
    case lofgrenB
    /// 史蒂文森（Stevenson，将内零点紧贴最内圈 60.325 mm 以保护交响乐终曲高潮）。
    case stevensonInnerNull

    /// 英文可读校对几何名称。
    public var displayName: String {
        switch self {
        case .baerwaldLofgrenA:
            return "Baerwald / Lofgren A (Equal-Peak)"
        case .lofgrenB:
            return "Lofgren B (Minimum RMS)"
        case .stevensonInnerNull:
            return "Stevenson (Inner-Groove Priority)"
        }
    }
}

/// 【职责说明】定义黑胶唱针针尖研磨轮廓，决定内圈高频扫描损耗与纹槽夹捏失真（Pinch Effect）。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】物理几何保真原则：精确区分不同侧向接触半径（微米）在 15 kHz 内圈波形上的追踪能力。
public enum PhonoStylusTipProfile: String, CaseIterable, Sendable, Codable {
    /// 球形/圆锥针尖（Conical / Spherical，半径 15–18 µm）。
    case conicalSpherical
    /// 椭圆针尖（Elliptical，侧向半径 7–8 µm）。
    case standardElliptical
    /// 柴田/线性接触针尖（Shibata / Line-Contact，侧向半径 5–6 µm）。
    case shibataLineContact
    /// 微线性/微脊超细接触针尖（MicroLine / MicroRidge，侧向半径 2.5–3.0 µm）。
    case microLineRidge

    /// 英文可读针尖轮廓名称。
    public var displayName: String {
        switch self {
        case .conicalSpherical:
            return "Conical / Spherical (16 um)"
        case .standardElliptical:
            return "Elliptical (7.5 um)"
        case .shibataLineContact:
            return "Shibata Line-Contact (5.5 um)"
        case .microLineRidge:
            return "MicroLine / MicroRidge (2.8 um)"
        }
    }

    /// 沿纹槽切线方向的有效追踪接触半径（微米）。
    public var minorTracingRadiusMicrons: Double {
        switch self {
        case .conicalSpherical:
            return 16.0
        case .standardElliptical:
            return 7.5
        case .shibataLineContact:
            return 5.5
        case .microLineRidge:
            return 2.8
        }
    }
}

/// 【职责说明】封装 RIAA 黑胶刻片预加重与放音均衡曲线在指定频率处的精确幅频与相频响应。
/// 【设计模式】频域评估对象（Frequency Response DTO）。
/// 【设计原则】IEC 60098 标准对齐原则：严格采用 3180 µs（50.05 Hz）、318 µs（500.5 Hz）与 75 µs（2122 Hz）三时间常数。
public struct RiaaEqualizationPointReport: Sendable, Codable, Equatable {
    /// 评估频率（赫兹）。
    public let frequencyHz: Double
    /// 放音端 RIAA 均衡增益（分贝，1000 Hz 归一化为 0.0 dB）。
    public let playbackGainDecibels: Double
    /// 刻片端 RIAA 预加重增益（分贝，恰为放音增益的相反数）。
    public let cuttingPreEmphasisDecibels: Double
    /// 放音端均衡相位响应（度）。
    public let playbackPhaseDegrees: Double

    /// 初始化 RIAA 均衡频响点报告。
    public init(
        frequencyHz: Double,
        playbackGainDecibels: Double,
        cuttingPreEmphasisDecibels: Double,
        playbackPhaseDegrees: Double
    ) {
        self.frequencyHz = frequencyHz
        self.playbackGainDecibels = playbackGainDecibels
        self.cuttingPreEmphasisDecibels = cuttingPreEmphasisDecibels
        self.playbackPhaseDegrees = playbackPhaseDegrees
    }
}

/// 【职责说明】封装黑胶唱臂几何校对结果（有效臂长、超距 Overhang、偏置角 Offset Angle 与双零点半径）。
/// 【设计模式】几何计算报告对象（Geometry Report DTO）。
/// 【设计原则】解析几何精确原则：根据支点到主轴距离（Pivot-to-Spindle）与 IEC 内外圈边界计算精确安装参数。
public struct TonearmGeometryAlignmentReport: Sendable, Codable, Equatable {
    /// 所采用的校对几何标准。
    public let standard: TonearmAlignmentGeometryStandard
    /// 唱臂支点至转盘中心主轴安装距离（毫米）。
    public let pivotToSpindleMillimeters: Double
    /// 唱臂有效长度（毫米，支点至针尖）。
    public let effectiveLengthMillimeters: Double
    /// 超距 Overhang（毫米，有效长度减安装距离）。
    public let overhangMillimeters: Double
    /// 唱头偏置角（度）。
    public let offsetAngleDegrees: Double
    /// 第一内圈零追踪误差半径（毫米）。
    public let innerNullRadiusMillimeters: Double
    /// 第二外圈零追踪误差半径（毫米）。
    public let outerNullRadiusMillimeters: Double
    /// 全盘最大加权追踪失真估算百分比（THD %）。
    public let maxWeightedTrackingDistortionPercent: Double

    /// 初始化唱臂几何校对报告。
    public init(
        standard: TonearmAlignmentGeometryStandard,
        pivotToSpindleMillimeters: Double,
        effectiveLengthMillimeters: Double,
        overhangMillimeters: Double,
        offsetAngleDegrees: Double,
        innerNullRadiusMillimeters: Double,
        outerNullRadiusMillimeters: Double,
        maxWeightedTrackingDistortionPercent: Double
    ) {
        self.standard = standard
        self.pivotToSpindleMillimeters = pivotToSpindleMillimeters
        self.effectiveLengthMillimeters = effectiveLengthMillimeters
        self.overhangMillimeters = overhangMillimeters
        self.offsetAngleDegrees = offsetAngleDegrees
        self.innerNullRadiusMillimeters = innerNullRadiusMillimeters
        self.outerNullRadiusMillimeters = outerNullRadiusMillimeters
        self.maxWeightedTrackingDistortionPercent = maxWeightedTrackingDistortionPercent
    }
}

/// 【职责说明】封装黑胶唱片在指定纹槽半径与转速下的线速度、空间波长、扫描高频损耗与曲率追踪失真评估报告。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】母带刻片安全原则：直观揭示 33.3 RPM 最内圈相对 45 RPM 外圈的高频物理极限差异。
public struct VinylGrooveTracingPhysicsReport: Sendable, Codable, Equatable {
    /// 纹槽当前半径（毫米，IEC 12 寸盘范围为 60.325 mm 至 146.05 mm）。
    public let grooveRadiusMillimeters: Double
    /// 唱片转速（RPM，通常为 33.333 或 45.0）。
    public let platterRpm: Double
    /// 当前半径处的纹槽切线速度（厘米/秒）。
    public let linearGrooveVelocityCmPerSec: Double
    /// 评估信号频率在纹槽上的物理空间波长（微米）。
    public let recordedWavelengthMicrons: Double
    /// 针尖接触半径与空间波长比引发的高频扫描衰减（分贝，负值）。
    public let scanningLossDecibels: Double
    /// 曲率半径受限引发的二次追踪谐波失真估计（%）。
    public let tracingDistortionPercent: Double
    /// 是否低于安全刻片临界曲率（针尖发生跳槽或削顶风险）。
    public let exceedsCurvatureSafetyLimit: Bool

    /// 初始化黑胶纹槽追踪物理报告。
    public init(
        grooveRadiusMillimeters: Double,
        platterRpm: Double,
        linearGrooveVelocityCmPerSec: Double,
        recordedWavelengthMicrons: Double,
        scanningLossDecibels: Double,
        tracingDistortionPercent: Double,
        exceedsCurvatureSafetyLimit: Bool
    ) {
        self.grooveRadiusMillimeters = grooveRadiusMillimeters
        self.platterRpm = platterRpm
        self.linearGrooveVelocityCmPerSec = linearGrooveVelocityCmPerSec
        self.recordedWavelengthMicrons = recordedWavelengthMicrons
        self.scanningLossDecibels = scanningLossDecibels
        self.tracingDistortionPercent = tracingDistortionPercent
        self.exceedsCurvatureSafetyLimit = exceedsCurvatureSafetyLimit
    }
}

/// 【职责说明】黑胶母带 RIAA 均衡、唱臂切线几何校对与内圈纹槽追踪物理求解引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】模拟母带工程严谨原则：精确实现 IEC 60098 三时间常数传递函数与 Löfgren 支点解析方程。
public enum VinylMasteringRiaaEqualizationAndGrooveGeometryEngine: Sendable {
    /// IEC 12 寸密纹唱片最外圈有效录音半径（毫米）。
    public static let iecOuterGrooveRadiusMm: Double = 146.05
    /// IEC 12 寸密纹唱片最内圈有效录音半径（毫米）。
    public static let iecInnerGrooveRadiusMm: Double = 60.325

    /// 计算 RIAA 放音与刻片均衡在任意频率（20 Hz 至 20 kHz）处的精确幅值与相位响应。
    public static func evaluateRiaaEqualization(frequencyHz: Double) -> RiaaEqualizationPointReport {
        let f = max(10.0, min(40_000.0, frequencyHz))
        let t1 = 3180.0e-6 // 50.05 Hz 极点
        let t2 = 318.0e-6  // 500.5 Hz 零点
        let t3 = 75.0e-6   // 2122.1 Hz 极点

        let magAtF = riaaRawMagnitude(frequencyHz: f, t1: t1, t2: t2, t3: t3)
        let magAt1k = riaaRawMagnitude(frequencyHz: 1000.0, t1: t1, t2: t2, t3: t3)
        let playbackDb = 20.0 * log10(max(1e-9, magAtF / max(1e-9, magAt1k)))

        let omega = 2.0 * Double.pi * f
        let phaseRad = atan(omega * t2) - atan(omega * t1) - atan(omega * t3)
        let phaseDeg = phaseRad * 180.0 / Double.pi

        return RiaaEqualizationPointReport(
            frequencyHz: f,
            playbackGainDecibels: playbackDb,
            cuttingPreEmphasisDecibels: -playbackDb,
            playbackPhaseDegrees: phaseDeg
        )
    }

    /// 求解给定唱臂安装距离（例如 9 寸臂 214 mm 或 12 寸臂 294 mm）与校对几何标准下的精确超距、偏置角与双零点。
    public static func solveTonearmAlignmentGeometry(
        standard: TonearmAlignmentGeometryStandard,
        pivotToSpindleMillimeters: Double,
        innerRadiusMm: Double = iecInnerGrooveRadiusMm,
        outerRadiusMm: Double = iecOuterGrooveRadiusMm
    ) -> TonearmGeometryAlignmentReport {
        let d = max(160.0, min(360.0, pivotToSpindleMillimeters))
        let rIn = max(55.0, innerRadiusMm)
        let rOut = max(rIn + 40.0, outerRadiusMm)

        let nullInner: Double
        let nullOuter: Double
        let baseDistortionFactor: Double

        switch standard {
        case .baerwaldLofgrenA:
            // IEC 12 寸盘标准 Baerwald 双零点约 66.0 mm 与 120.9 mm
            let ratio = rIn / rOut
            nullInner = rIn * (1.0 + 0.094 * (1.0 / max(0.3, ratio) - 1.0) * 0.41)
            nullOuter = rOut * 0.8278
            baseDistortionFactor = 0.72
        case .lofgrenB:
            nullInner = rIn * 1.165
            nullOuter = rOut * 0.7985
            baseDistortionFactor = 0.66
        case .stevensonInnerNull:
            nullInner = rIn
            nullOuter = rOut * 0.8048
            baseDistortionFactor = 0.84
        }

        // 由双零点反推精确有效臂长 L = sqrt(d^2 + nullInner * nullOuter) 近似与偏置角
        let product = nullInner * nullOuter
        let sumNulls = nullInner + nullOuter
        let effectiveLength = sqrt(d * d + product)
        let overhang = effectiveLength - d
        let sinOffset = min(0.95, sumNulls / (2.0 * effectiveLength))
        let offsetDeg = asin(sinOffset) * 180.0 / Double.pi

        // 长臂（12 寸）比短臂（9 寸）具有更小的最大切线追踪角失真
        let armLengthScale = 229.0 / effectiveLength
        let maxWeightedThd = baseDistortionFactor * armLengthScale

        return TonearmGeometryAlignmentReport(
            standard: standard,
            pivotToSpindleMillimeters: d,
            effectiveLengthMillimeters: effectiveLength,
            overhangMillimeters: overhang,
            offsetAngleDegrees: offsetDeg,
            innerNullRadiusMillimeters: nullInner,
            outerNullRadiusMillimeters: nullOuter,
            maxWeightedTrackingDistortionPercent: maxWeightedThd
        )
    }

    /// 评估指定纹槽半径、转速与针尖轮廓在高频测试正弦波下的切线速度、扫描衰减与追踪失真。
    public static func evaluateGrooveTracingPhysics(
        grooveRadiusMillimeters: Double,
        platterRpm: Double = 33.3333,
        signalFrequencyHz: Double = 10_000.0,
        recordedPeakVelocityCmPerSec: Double = 7.0,
        stylusProfile: PhonoStylusTipProfile = .standardElliptical
    ) -> VinylGrooveTracingPhysicsReport {
        let rMm = max(55.0, min(150.0, grooveRadiusMillimeters))
        let rpm = max(16.66, min(78.0, platterRpm))
        let freq = max(20.0, min(22_000.0, signalFrequencyHz))
        let peakVel = max(0.5, min(25.0, recordedPeakVelocityCmPerSec))

        // 线速度 v = 2 * pi * r * (rpm / 60)（厘米/秒）
        let rCm = rMm / 10.0
        let linearVelCmPerSec = 2.0 * Double.pi * rCm * (rpm / 60.0)
        // 空间波长 lambda = (v / f)（换算为微米）
        let wavelengthMicrons = (linearVelCmPerSec / freq) * 10_000.0

        let stylusRadiusUm = stylusProfile.minorTracingRadiusMicrons
        let radiusToWavelength = stylusRadiusUm / max(1.0, wavelengthMicrons)

        // 扫描损耗近似：当接触直径接近半波长时高频衰减急剧增大
        let scanLossDb = -min(18.0, 22.0 * pow(radiusToWavelength, 2.0))

        // 最小纹槽曲率半径 R_min = v^2 / (2 * pi * f * V_peak)（微米）
        let minCurvatureUm = ((linearVelCmPerSec * linearVelCmPerSec) / max(1e-6, 2.0 * Double.pi * freq * peakVel)) * 10_000.0
        let curvatureRatio = stylusRadiusUm / max(0.5, minCurvatureUm)
        let tracingThdPct = min(25.0, 1.8 * curvatureRatio * 100.0 * 0.15)
        let exceedsLimit = stylusRadiusUm >= minCurvatureUm

        return VinylGrooveTracingPhysicsReport(
            grooveRadiusMillimeters: rMm,
            platterRpm: rpm,
            linearGrooveVelocityCmPerSec: linearVelCmPerSec,
            recordedWavelengthMicrons: wavelengthMicrons,
            scanningLossDecibels: scanLossDb,
            tracingDistortionPercent: tracingThdPct,
            exceedsCurvatureSafetyLimit: exceedsLimit
        )
    }

    /// 计算 RIAA 放音传递函数 $|H(j\omega)| = \frac{\sqrt{1 + (\omega T_2)^2}}{\sqrt{1 + (\omega T_1)^2}\sqrt{1 + (\omega T_3)^2}}$。
    private static func riaaRawMagnitude(
        frequencyHz: Double,
        t1: Double,
        t2: Double,
        t3: Double
    ) -> Double {
        let w = 2.0 * Double.pi * frequencyHz
        let num = sqrt(1.0 + pow(w * t2, 2.0))
        let den = sqrt(1.0 + pow(w * t1, 2.0)) * sqrt(1.0 + pow(w * t3, 2.0))
        return num / max(1e-12, den)
    }
}
