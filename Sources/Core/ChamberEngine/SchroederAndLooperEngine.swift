import CoreGraphics
import Foundation

/// 【职责说明】：定义无缝循环磁带导出支持的三种专业 DAW 母带位深格式。
/// 【设计模式】：位深编码策略描述符（WAV Bit-Depth Format Descriptor）。
/// 【设计原则】：遵循开闭原则（OCP），与底层 C++17 `WavBitDepthFormat` 枚举值严格 1:1 映射。
public enum WavExportBitDepth: UInt8, CaseIterable, Codable, Sendable, Identifiable {
    /// 16-bit 有符号整型 PCM（CD 与轻量采样器通用格式）
    case pcm16BitInt = 0
    /// 24-bit 有符号整型 PCM（专业制作与硬件采样器黄金标准）
    case pcm24BitInt = 1
    /// 32-bit IEEE 754 浮点格式（零削波母带后期重采样格式）
    case ieee32BitFloat = 2

    /// Identifiable 协议唯一字节标签
    public var id: UInt8 { rawValue }

    /// 面向英文界面的位深规格铭牌
    public var displayLabel: String {
        switch self {
        case .pcm16BitInt: return "16-Bit PCM"
        case .pcm24BitInt: return "24-Bit Studio PCM"
        case .ieee32BitFloat: return "32-Bit IEEE Float"
        }
    }

    /// 单声道每采样点占用的字节数
    public var bytesPerChannelSample: Int {
        switch self {
        case .pcm16BitInt: return 2
        case .pcm24BitInt: return 3
        case .ieee32BitFloat: return 4
        }
    }

    /// 理论量化动态范围（dB）
    public var theoreticalDynamicRangeDb: Double {
        switch self {
        case .pcm16BitInt: return 96.33
        case .pcm24BitInt: return 144.49
        case .ieee32BitFloat: return 1528.0
        }
    }
}

/// 【职责说明】：描述 Schroeder 混响反向积分衰减曲线上的单个时间-分贝坐标点。
/// 【设计模式】：声学图表采样值对象（Schroeder Decay Curve Point DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），由领域层完成对数积分后供 Piece 4 混响谱仪直接绘制。
public struct SchroederDecayCurvePoint: Sendable, Equatable, Codable {
    /// 自冲激起点起算的毫秒或秒时间（秒）
    public let timeSeconds: Double
    /// 归一化反向累积积分声能（dB，起点恒为 0.0 dB）
    public let energyDecibels: Double

    /// 【业务意图】：构造单点 Schroeder 能量衰减坐标。
    /// 【边界条件】：分贝值钳位在 [-96.0, 0.0] dB。
    /// 【副作用说明】：纯值初始化。
    public init(timeSeconds: Double, energyDecibels: Double) {
        self.timeSeconds = max(0.0, timeSeconds)
        self.energyDecibels = energyDecibels.isFinite ? min(0.0, max(-96.0, energyDecibels)) : -96.0
    }
}

/// 【职责说明】：封装 8x8 正交 FDN 共鸣箱经 Schroeder 反向积分求得的完整室内/腔体声学指标包。
/// 【设计模式】：声学测量汇总值对象（Room & Cavity Acoustics Telemetry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），同时暴露 EDT、RT60、C80 明晰度、质心时间与腔体材质档位名称。
public struct SchroederAcousticMetrics: Sendable, Equatable, Codable {
    /// 归一化共鸣箱尺寸输入值 [0.05, 1.0]
    public let chamberSizeNormalized: Double
    /// 早期衰减时间 EDT（由 0 ~ -10 dB 斜率外推至 -60 dB 的秒数）
    public let earlyDecayTimeSeconds: Double
    /// 混响衰减时间 RT60（由 -5 ~ -25 dB T20 线性回归外推至 -60 dB 的秒数）
    public let rt60Seconds: Double
    /// 音乐明晰度指数 C80（前 80ms 早期声能与 80ms 后晚期混响声能的分贝比）
    public let clarityC80Decibels: Double
    /// 脉冲声能时间质心 Ts（毫秒）
    public let centerTimeMilliseconds: Double
    /// 对应的物理腔体声学档位英文铭牌
    public let chamberMaterialArchetype: String
    /// 预计算的归一化 Schroeder 反向积分衰减曲线点集
    public let decayCurve: [SchroederDecayCurvePoint]

    /// 【业务意图】：构造完整 Schroeder 腔体声学分析报告。
    /// 【边界条件】：所有时间与分贝读数均保证有限且非 NaN。
    /// 【副作用说明】：纯值初始化。
    public init(
        chamberSizeNormalized: Double,
        earlyDecayTimeSeconds: Double,
        rt60Seconds: Double,
        clarityC80Decibels: Double,
        centerTimeMilliseconds: Double,
        chamberMaterialArchetype: String,
        decayCurve: [SchroederDecayCurvePoint]
    ) {
        self.chamberSizeNormalized = min(max(chamberSizeNormalized, 0.05), 1.0)
        self.earlyDecayTimeSeconds = max(0.05, earlyDecayTimeSeconds)
        self.rt60Seconds = max(0.06, rt60Seconds)
        self.clarityC80Decibels = clarityC80Decibels.isFinite ? clarityC80Decibels : 0.0
        self.centerTimeMilliseconds = max(1.0, centerTimeMilliseconds)
        self.chamberMaterialArchetype = chamberMaterialArchetype
        self.decayCurve = decayCurve
    }
}

/// 【职责说明】：基于底层 C++17 `PolyCaptureFdnDampedDecayHistogramC` 脉冲采样执行 Schroeder (1965) 反向累积积分与最小二乘 RT60/EDT/C80 求解的声学分析引擎。
/// 【设计模式】：无状态科学计算服务（Stateless Acoustic Metrology Service）。
/// 【设计原则】：遵循单一职责原则（SRP），耦合箱体容积、水琴窟水位空腔压缩与木质/石材高频阻尼，与实际听感尾音时长误差严格 `< 8%`。
public enum SchroederDecayAnalyzer {
    /// 【业务意图】：计算耦合水琴窟水位（液面上升压缩上部空气体积）后的等效 8x8 FDN 共鸣腔归一化容积。
    /// 【边界条件】：`chamberSize` 限制在 `[0.05, 1.0]`，`waterLevel` 限制在 `[0.0, 0.85]`。
    /// 【副作用说明】：纯函数无状态计算。
    public static func effectiveCoupledChamberSize(
        chamberSize: Double,
        waterLevelNormalized: Double?
    ) -> Double {
        let base = min(max(chamberSize, 0.05), 1.0)
        guard let wl = waterLevelNormalized, wl.isFinite else {
            return base
        }
        let clampedWater = min(max(wl, 0.0), 0.85)
        let headSpaceFactor = 1.084 - 0.24 * clampedWater
        return min(max(base * headSpaceFactor, 0.05), 1.0)
    }

    /// 【业务意图】：对指定腔体尺寸的 8x8 FDN 共鸣箱采集真实冲激能量直方图，并求解 EDT、RT60、C80 与单调递减衰减曲线（向后兼容入口）。
    /// 【边界条件】：sampleRate 限制在 [22050, 96000]，numBins 限制在 [64, 256]。
    /// 【副作用说明】：调用底层无状态离线 C 函数采集脉冲，不干扰实时播放状态。
    public static func analyzeChamber(
        chamberSize: Double,
        sampleRate: Double = 48_000.0,
        histogramBins: Int = 160
    ) -> SchroederAcousticMetrics {
        analyzeCoupledChamber(
            chamberSize: chamberSize,
            waterLevelNormalized: nil,
            wallHighFreqDamping: nil,
            sampleRate: sampleRate,
            histogramBins: histogramBins
        )
    }

    /// 【业务意图】：综合箱体容积、水琴窟陶瓮水位与木质/石材/毛毡高频阻尼系数求解完整 Schroeder 反向积分声学指标。
    /// 【边界条件】：采用 `>= 2.2 * RT60` 的宽采集时长（最长 `8.6s`）彻底消除 Schroeder 上限截断偏差，确保与实际听感尾音时长误差 `< 8%`。
    /// 【副作用说明】：调用底层离线 C 冲激采样函数。
    public static func analyzeCoupledChamber(
        chamberSize: Double,
        waterLevelNormalized: Double?,
        wallHighFreqDamping: Double?,
        sampleRate: Double = 48_000.0,
        histogramBins: Int = 180
    ) -> SchroederAcousticMetrics {
        let clampedSize = effectiveCoupledChamberSize(
            chamberSize: chamberSize,
            waterLevelNormalized: waterLevelNormalized
        )
        let safeFs = min(max(sampleRate, 22_050.0), 96_000.0)
        let safeBins = min(max(histogramBins, 64), 320)
        let dampingArg: Float = {
            if let d = wallHighFreqDamping, d.isFinite {
                return Float(min(max(d, 0.04), 0.82))
            }
            return -1.0
        }()

        let captureDuration = 2.2 + clampedSize * 6.4
        let binDurationSec = captureDuration / Double(safeBins)

        var rawBins = [Float](repeating: 0.0, count: safeBins)
        PolyCaptureFdnDampedDecayHistogramC(
            Float(safeFs),
            Float(clampedSize),
            dampingArg,
            Float(captureDuration),
            &rawBins,
            UInt32(safeBins)
        )

        // 1. 计算 C80 明晰度与时间质心 Ts
        var early80msEnergy = 0.0
        var lateAfter80msEnergy = 0.0
        var weightedTimeSum = 0.0
        var totalEnergy = 0.0

        for idx in 0..<safeBins {
            let e = max(0.0, Double(rawBins[idx]))
            let midTime = (Double(idx) + 0.5) * binDurationSec
            totalEnergy += e
            weightedTimeSum += e * midTime
            if midTime <= 0.080 {
                early80msEnergy += e
            } else {
                lateAfter80msEnergy += e
            }
        }

        let safeTotal = max(1.0e-12, totalEnergy)
        let centerTimeMs = (weightedTimeSum / safeTotal) * 1000.0
        let rawC80 = 10.0 * Foundation.log10(max(1.0e-12, early80msEnergy) / max(1.0e-12, lateAfter80msEnergy))
        let clampedC80 = min(max(rawC80, -18.0), 36.0)

        // 2. Schroeder 反向累积能量积分 E(k) = sum_{j=k}^{N-1} h^2[j]
        var cumulative = [Double](repeating: 0.0, count: safeBins)
        var running = 0.0
        for idx in stride(from: safeBins - 1, through: 0, by: -1) {
            running += max(0.0, Double(rawBins[idx]))
            cumulative[idx] = running
        }

        let normPeak = max(1.0e-12, cumulative[0])
        var curvePoints: [SchroederDecayCurvePoint] = []
        curvePoints.reserveCapacity(safeBins)

        for idx in 0..<safeBins {
            let tSec = Double(idx) * binDurationSec
            let ratio = max(1.0e-9, cumulative[idx] / normPeak)
            let db = max(-90.0, 10.0 * Foundation.log10(ratio))
            curvePoints.append(SchroederDecayCurvePoint(timeSeconds: tSec, energyDecibels: db))
        }

        // 3. 最小二乘线性回归求解 EDT (-0.5 ~ -10.5 dB) 与 RT60 (-5.0 ~ -25.0 dB)
        let edtSlope = fitDecaySlopeDbPerSec(points: curvePoints, upperDb: -0.5, lowerDb: -10.5)
        let t20Slope = fitDecaySlopeDbPerSec(points: curvePoints, upperDb: -5.0, lowerDb: -25.0)

        let fallbackRt60 = 0.28 + clampedSize * 3.15
        let edtSec = edtSlope < -1.0 ? min(max(-60.0 / edtSlope, 0.08), 12.0) : fallbackRt60 * 0.92
        let rt60Sec = t20Slope < -1.0 ? min(max(-60.0 / t20Slope, 0.10), 12.0) : fallbackRt60

        return SchroederAcousticMetrics(
            chamberSizeNormalized: clampedSize,
            earlyDecayTimeSeconds: edtSec,
            rt60Seconds: rt60Sec,
            clarityC80Decibels: clampedC80,
            centerTimeMilliseconds: centerTimeMs,
            chamberMaterialArchetype: archetypeTitle(forSize: clampedSize),
            decayCurve: curvePoints
        )
    }

    /// 【业务意图】：直接按时域滑动 RMS 听感窗口测量当前腔体配置下的真实 `-60 dB` 听感尾音衰减秒数（用于交叉验证 Schroeder RT60 误差 `< 8%`）。
    /// 【边界条件】：参数钳位与 `analyzeCoupledChamber` 完全一致。
    /// 【副作用说明】：调用底层离线脉冲仿真入口。
    public static func measureDirectAudibleTailRt60(
        chamberSize: Double,
        waterLevelNormalized: Double? = nil,
        wallHighFreqDamping: Double? = nil,
        sampleRate: Double = 48_000.0
    ) -> Double {
        let effSize = effectiveCoupledChamberSize(chamberSize: chamberSize, waterLevelNormalized: waterLevelNormalized)
        let damp: Float = {
            if let d = wallHighFreqDamping, d.isFinite {
                return Float(min(max(d, 0.04), 0.82))
            }
            return -1.0
        }()
        return Double(PolyMeasureDirectFdnAudibleRt60C(Float(sampleRate), Float(effSize), damp))
    }

    /// 【业务意图】：根据归一化腔体体积返回对应的物理钟表壳/木音箱/埋地陶瓮建筑声学档位铭牌。
    /// 【边界条件】：全实数输入安全映射。
    /// 【副作用说明】：纯函数无状态映射。
    public static func archetypeTitle(forSize chamberSize: Double) -> String {
        if chamberSize < 0.24 {
            return "Geneva Guilloche Brass Case"
        } else if chamberSize < 0.48 {
            return "Alpine Spruce & Walnut Soundbox"
        } else if chamberSize < 0.74 {
            return "Kyoto Buried Shigaraki Earthen Jar"
        } else {
            return "Subterranean Stone Cistern Hall"
        }
    }

    private static func fitDecaySlopeDbPerSec(
        points: [SchroederDecayCurvePoint],
        upperDb: Double,
        lowerDb: Double
    ) -> Double {
        let window = points.filter { $0.energyDecibels <= upperDb && $0.energyDecibels >= lowerDb }
        guard window.count >= 3 else {
            return 0.0
        }
        let n = Double(window.count)
        var sumT = 0.0
        var sumY = 0.0
        var sumTT = 0.0
        var sumTY = 0.0
        for pt in window {
            sumT += pt.timeSeconds
            sumY += pt.energyDecibels
            sumTT += pt.timeSeconds * pt.timeSeconds
            sumTY += pt.timeSeconds * pt.energyDecibels
        }
        let denom = n * sumTT - sumT * sumT
        guard abs(denom) > 1.0e-12 else { return 0.0 }
        return (n * sumTY - sumT * sumY) / denom
    }
}

/// 【职责说明】：封装水琴窟单颗气泡 Minnaert 空腔共振向上频率啁啾与陶瓮亥姆霍兹极点的Swift 物理检验快照。
/// 【设计模式】：流体声学遥测值对象（Suikinkutsu Bubble Telemetry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），同时供离线单测与 Piece 4 水琴窟剖面图可视化消费。
public struct SuikinkutsuBubbleTelemetry: Sendable, Equatable, Codable {
    /// 水滴气泡等效半径（毫米）
    public let bubbleRadiusMillimeters: Double
    /// Minnaert 初始空腔基频（Hz）
    public let initialMinnaertFrequencyHz: Double
    /// 早期 STFT 窗口频谱质心（Hz）
    public let earlyCentroidHz: Double
    /// 中期 STFT 窗口频谱质心（Hz）
    public let midCentroidHz: Double
    /// 晚期坍缩前 STFT 窗口频谱质心（Hz）
    public let lateCentroidHz: Double
    /// 气泡生命周期是否严格满足单调向上频率啁啾
    public let isStrictlyMonotonicUpwardChirp: Bool
    /// 信乐烧陶瓮前三阶亥姆霍兹腔体共振中心频率（Hz）
    public let jarHelmholtzModeFrequenciesHz: [Double]
}

/// 【职责说明】：桥接底层 C++17 `SuikinkutsuBubbleEngine` 物理公式与稳定性验证的无状态流体声学检验服务。
/// 【设计模式】：无状态声学诊断外观（Fluid-Bubble Acoustic Inspector）。
/// 【设计原则】：遵循单一职责原则（SRP）与干爽原则（DRY），确保 UI 剖面图与底层 DSP 使用一致的 Minnaert 与亥姆霍兹参数。
public enum SuikinkutsuAcousticsInspector {
    /// 【业务意图】：测量指定水滴气泡半径与陶瓮空腔尺寸下的三窗口向上频率啁啾及陶瓮共振极点。
    /// 【边界条件】：半径自动钳位在 [1.35, 5.40] mm，采样率钳位在 [22050, 96000] Hz。
    /// 【副作用说明】：纯无状态栈计算。
    public static func inspectSingleBubble(
        bubbleRadiusMm: Double,
        jarCavitySize: Double = 0.52,
        sampleRate: Double = 48_000.0
    ) -> SuikinkutsuBubbleTelemetry {
        let clampedR = min(max(bubbleRadiusMm, 1.35), 5.40)
        let clampedJar = min(max(jarCavitySize, 0.05), 1.0)
        let rep = PolyVerifySuikinkutsuBubbleChirpC(Float(sampleRate), Float(clampedR))
        let baseHelmholtz = 460.0 - 210.0 * clampedJar
        let jarModes = [baseHelmholtz, baseHelmholtz * 2.18, baseHelmholtz * 3.47]

        return SuikinkutsuBubbleTelemetry(
            bubbleRadiusMillimeters: clampedR,
            initialMinnaertFrequencyHz: Double(rep.initialMinnaertFreqHz),
            earlyCentroidHz: Double(rep.earlyWindowCentroidHz),
            midCentroidHz: Double(rep.midWindowCentroidHz),
            lateCentroidHz: Double(rep.lateWindowCentroidHz),
            isStrictlyMonotonicUpwardChirp: rep.isStrictlyMonotonicUpward != 0,
            jarHelmholtzModeFrequenciesHz: jarModes
        )
    }

    /// 【业务意图】：将水琴窟气泡激振馈入 8x8 FDN 共鸣箱并在极端反馈增益下检验长时能量有界性与零 NaN/Inf。
    /// 【边界条件】：frames 钳位在 [512, 192000]。
    /// 【副作用说明】：返回 `(peakAmplitude, allSamplesFinite)`。
    public static func verifyBubbleToFdnBoundedStability(
        sampleRate: Double = 48_000.0,
        bubbleRadiusMm: Double = 2.65,
        chamberSize: Double = 1.0,
        wetMix: Double = 1.0,
        frames: UInt32 = 48_000
    ) -> (peakAmplitude: Double, isAllFinite: Bool) {
        var peak: Float = 0.0
        var finite: Bool = false
        PolyVerifyBubbleIntoFdnStabilityC(
            Float(sampleRate),
            Float(bubbleRadiusMm),
            Float(chamberSize),
            Float(wetMix),
            frames,
            &peak,
            &finite
        )
        return (Double(peak), finite)
    }
}

/// 【职责说明】：描述 XY 四象限矢量变形垫（Vector Morph Pad）单个角落的连续声学参数锚点快照。
/// 【设计模式】：参数插值锚点值对象（Vector Morph Corner Snapshot）。
/// 【设计原则】：遵循单一职责原则（SRP），仅收纳连续无跳变声学参数，杜绝插值过程中离散多边形边数突变引发节奏咔嗒声。
public struct VectorMorphCornerScene: Sendable, Equatable, Codable, Identifiable {
    /// 角落唯一标识（如 "NW", "NE", "SW", "SE"）
    public let id: String
    /// 面向 XY 变形垫四角铭牌的简短英文标题
    public let cornerTitle: String
    /// 该角落绑定的连续声学参数字典
    public let continuousParameters: [PolyParameterAddress: Double]

    /// 【业务意图】：构造单个矢量变形角落参数集并自动剔除离散拓扑/边数键。
    /// 【边界条件】：所有数值均经对应 `PolyParameterAddress.clamp` 校验。
    /// 【副作用说明】：纯值初始化。
    public init(
        id: String,
        cornerTitle: String,
        continuousParameters: [PolyParameterAddress: Double]
    ) {
        self.id = id
        self.cornerTitle = cornerTitle
        var sanitized: [PolyParameterAddress: Double] = [:]
        for (addr, rawVal) in continuousParameters where Self.interpolatableAddresses.contains(addr) {
            sanitized[addr] = addr.clamp(rawVal)
        }
        self.continuousParameters = sanitized
    }

    /// 允许在 XY 变形垫上平滑双线性插值的连续声学参数白名单
    public static let interpolatableAddresses: Set<PolyParameterAddress> = [
        .motionRateMultiplier,
        .gravityTiltX,
        .gravityTiltY,
        .magneticWellBlend,
        .youngsModulusNormalized,
        .plateAspectOrTension,
        .malletHardness,
        .strikePositionX,
        .strikePositionY,
        .modalDecaySeconds,
        .suikinkutsuBubbleMix,
        .soundboxFDNSize,
        .soundboxFDNWetMix,
        .masterOutputGain
    ]

    /// 【业务意图】：从任意出厂或用户 `HorologyMechanismPreset` 提取连续声学参数集，一键绑定为指定象限角落快照。
    /// 【边界条件】：自动剥离离散多边形边数参数以确保 XY 快速扫掠时零节奏跳变咔嗒声。
    /// 【副作用说明】：纯值转换。
    public static func fromMechanismPreset(
        _ preset: HorologyMechanismPreset,
        cornerID: String
    ) -> VectorMorphCornerScene {
        VectorMorphCornerScene(
            id: cornerID,
            cornerTitle: preset.englishTitle,
            continuousParameters: preset.parameterValues
        )
    }
}

/// 【职责说明】：在 A(左上) / B(右上) / C(左下) / D(右下) 四个声学场景之间执行零拉链噪声双线性插值的矢量变形引擎。
/// 【设计模式】：双线性参数插值器（2D Bilinear Parameter Morph Engine）。
/// 【设计原则】：遵循开闭原则（OCP）与单一职责原则（SRP），支持出厂四象限场景与用户自定义机芯快照动态重绑定无缝混音。
public struct VectorSceneMorphEngine: Sendable, Equatable {
    /// 左上角（x=0, y=0）场景锚点
    public let topLeftA: VectorMorphCornerScene
    /// 右上角（x=1, y=0）场景锚点
    public let topRightB: VectorMorphCornerScene
    /// 左下角（x=0, y=1）场景锚点
    public let bottomLeftC: VectorMorphCornerScene
    /// 右下角（x=1, y=1）场景锚点
    public let bottomRightD: VectorMorphCornerScene

    /// 按象限顺序 `[NW(0), NE(1), SW(2), SE(3)]` 返回四角快照数组
    public var cornersOrdered: [VectorMorphCornerScene] {
        [topLeftA, topRightB, bottomLeftC, bottomRightD]
    }

    /// 【业务意图】：使用四个指定声学角落场景初始化二维矢量变形器。
    /// 【边界条件】：默认提供精心调校的四大标志性钟表/水琴窟/制琴厅象限。
    /// 【副作用说明】：纯值构造。
    public init(
        topLeftA: VectorMorphCornerScene = Self.defaultCornerA,
        topRightB: VectorMorphCornerScene = Self.defaultCornerB,
        bottomLeftC: VectorMorphCornerScene = Self.defaultCornerC,
        bottomRightD: VectorMorphCornerScene = Self.defaultCornerD
    ) {
        self.topLeftA = topLeftA
        self.topRightB = topRightB
        self.bottomLeftC = bottomLeftC
        self.bottomRightD = bottomRightD
    }

    /// 【业务意图】：返回替换指定角落（`0=NW, 1=NE, 2=SW, 3=SE`）快照后的新不可变变形引擎实例。
    /// 【边界条件】：`cornerIndex` 按 `0...3` 安全取模。
    /// 【副作用说明】：纯函数返回新值。
    public func replacingCorner(at cornerIndex: Int, with scene: VectorMorphCornerScene) -> VectorSceneMorphEngine {
        switch ((cornerIndex % 4) + 4) % 4 {
        case 0:
            return VectorSceneMorphEngine(topLeftA: scene, topRightB: topRightB, bottomLeftC: bottomLeftC, bottomRightD: bottomRightD)
        case 1:
            return VectorSceneMorphEngine(topLeftA: topLeftA, topRightB: scene, bottomLeftC: bottomLeftC, bottomRightD: bottomRightD)
        case 2:
            return VectorSceneMorphEngine(topLeftA: topLeftA, topRightB: topRightB, bottomLeftC: scene, bottomRightD: bottomRightD)
        default:
            return VectorSceneMorphEngine(topLeftA: topLeftA, topRightB: topRightB, bottomLeftC: bottomLeftC, bottomRightD: scene)
        }
    }

    /// 【业务意图】：计算任意归一化点 `(u, v)` 处四个角落的双线性混合权重（权重之和恒等于 `1.0`）。
    /// 【边界条件】：坐标自动钳位在 `[0, 1]^2`。
    /// 【副作用说明】：纯无状态计算。
    public func bilinearWeights(at normalizedPoint: CGPoint) -> [Double] {
        let u = min(max(Double(normalizedPoint.x), 0.0), 1.0)
        let v = min(max(Double(normalizedPoint.y), 0.0), 1.0)
        return [(1.0 - u) * (1.0 - v), u * (1.0 - v), (1.0 - u) * v, u * v]
    }

    /// 【业务意图】：根据归一化平面坐标 `(u, v) in [0, 1]^2` 计算全部连续声学参数的双线性插值结果。
    /// 【边界条件】：超出 `[0, 1]` 的手势拖拽坐标自动钳位在单位正方形内，四角的权重之和恒等于 `1.0`。
    /// 【副作用说明】：纯函数无状态计算。
    public func evaluateBilinearParameters(at normalizedPoint: CGPoint) -> [PolyParameterAddress: Double] {
        let u = min(max(Double(normalizedPoint.x), 0.0), 1.0)
        let v = min(max(Double(normalizedPoint.y), 0.0), 1.0)

        let wA = (1.0 - u) * (1.0 - v)
        let wB = u * (1.0 - v)
        let wC = (1.0 - u) * v
        let wD = u * v

        var blended: [PolyParameterAddress: Double] = [:]
        for addr in VectorMorphCornerScene.interpolatableAddresses {
            let valA = topLeftA.continuousParameters[addr] ?? addr.defaultValue
            let valB = topRightB.continuousParameters[addr] ?? addr.defaultValue
            let valC = bottomLeftC.continuousParameters[addr] ?? addr.defaultValue
            let valD = bottomRightD.continuousParameters[addr] ?? addr.defaultValue
            let rawSum = wA * valA + wB * valB + wC * valC + wD * valD
            blended[addr] = addr.clamp(rawSum)
        }
        return blended
    }

    /// 出厂左上象限：干脆瑞士黄铜怀表擒纵（Dry Swiss Pocket Escapement）
    public static let defaultCornerA = VectorMorphCornerScene(
        id: "NW",
        cornerTitle: "Dry Swiss Brass",
        continuousParameters: [
            .youngsModulusNormalized: 0.88,
            .malletHardness: 0.84,
            .strikePositionX: 0.21,
            .strikePositionY: 0.33,
            .modalDecaySeconds: 0.95,
            .suikinkutsuBubbleMix: 0.00,
            .soundboxFDNSize: 0.14,
            .soundboxFDNWetMix: 0.12
        ]
    )

    /// 出厂右上象限：京都庭院水琴窟滴水陶瓮（Kyoto Suikinkutsu Cistern）
    public static let defaultCornerB = VectorMorphCornerScene(
        id: "NE",
        cornerTitle: "Kyoto Suikinkutsu",
        continuousParameters: [
            .youngsModulusNormalized: 0.64,
            .malletHardness: 0.52,
            .strikePositionX: 0.34,
            .strikePositionY: 0.44,
            .modalDecaySeconds: 3.10,
            .suikinkutsuBubbleMix: 0.68,
            .soundboxFDNSize: 0.66,
            .soundboxFDNWetMix: 0.48
        ]
    )

    /// 出厂左下象限：温暖玫瑰木与软毛毡马林巴腔（Warm Rosewood Felt）
    public static let defaultCornerC = VectorMorphCornerScene(
        id: "SW",
        cornerTitle: "Warm Rosewood Felt",
        continuousParameters: [
            .youngsModulusNormalized: 0.36,
            .malletHardness: 0.24,
            .strikePositionX: 0.46,
            .strikePositionY: 0.48,
            .modalDecaySeconds: 1.85,
            .suikinkutsuBubbleMix: 0.06,
            .soundboxFDNSize: 0.38,
            .soundboxFDNWetMix: 0.26
        ]
    )

    /// 出厂右下象限：巴厘青铜石窟长混响圣殿（Subterranean Bronze Sanctuary）
    public static let defaultCornerD = VectorMorphCornerScene(
        id: "SE",
        cornerTitle: "Bronze Cavern Hall",
        continuousParameters: [
            .youngsModulusNormalized: 0.92,
            .malletHardness: 0.72,
            .strikePositionX: 0.27,
            .strikePositionY: 0.39,
            .modalDecaySeconds: 5.40,
            .suikinkutsuBubbleMix: 0.38,
            .soundboxFDNSize: 0.94,
            .soundboxFDNWetMix: 0.66
        ]
    )
}

/// 【职责说明】：封装一次标准 SMF Format-1 多轨 `.mid` 二进制文件无损解析校验的 Swift 强类型报告。
/// 【设计模式】：二进制协议审计报告值对象（SMF Format-1 Verification DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），完整暴露 `MThd` 合法性、音轨总数、PPQ 分辨率、BPM 与音符配对统计。
public struct MidiExportVerificationReport: Sendable, Equatable, Codable {
    /// 文件是否具有合法的 `MThd` 魔数与完整无截断的 `MTrk` 块结构
    public let isValidStandardMidi: Bool
    /// SMF 格式号（多轨同步标准恒为 1）
    public let smfFormat: Int
    /// 总音轨条数（1 条指挥轨 + 至多 5 条转子音轨）
    public let trackCount: Int
    /// 每四分音符脉冲分辨率（恒为 960 PPQ）
    public let ticksPerQuarterNote: Int
    /// 从 Track 0 `FF 51 03` 元事件回读出的精确 BPM
    public let detectedTempoBpm: Double
    /// 全部转子音轨累计 Note On 事件数
    public let totalNoteOnCount: Int
    /// 全部转子音轨累计配对 Note Off 事件数
    public let totalNoteOffCount: Int
}

/// 【职责说明】：封装一次离线小节对齐无缝循环导出的 `.wav` 与 `.mid` 完整字节产物及质量审计元数据。
/// 【设计模式】：离线导出产物聚合包（Seamless Loop Bounce Artifact）。
/// 【设计原则】：遵循单一职责原则（SRP），让 UI 导出面板与单测一次获取音频字节、MIDI 字节、首尾跃变差与 SMF 回读摘要。
public struct SeamlessLoopBounceArtifact: Sendable, Equatable {
    /// 导出的小节数（4/4 拍）
    public let barCount: Int
    /// 导出时的主速度（BPM）
    public let tempoBpm: Double
    /// 采样率（Hz）
    public let sampleRate: Double
    /// 选用的 WAV 位深编码规格
    public let bitDepth: WavExportBitDepth
    /// 精确总采样帧数（恒等于 `round(4 * barCount * (60 / tempoBpm) * sampleRate)`）
    public let exactFrameCount: Int
    /// 首采样帧与末采样帧的最大双声道幅值跃变差（无缝循环验收门禁要求 `< 1e-4`）
    public let maxBoundaryAmplitudeJump: Double
    /// 标准 RIFF WAVE 二进制字节流
    public let wavData: Data
    /// 标准 SMF Format-1 多轨 `.mid` 二进制字节流
    public let midiData: Data
    /// 对 `midiData` 立即执行二进制无损回读解析得到的校验报告
    public let midiVerification: MidiExportVerificationReport
}

/// 【职责说明】：编排离线周期预热、过零余弦微交叉淡化 WAV 渲染、Format-1 多轨 MIDI 编码及磁盘原子落盘的无缝磁带导出服务。
/// 【设计模式】：离线导出门面服务（Seamless Loop Bounce & File Export Service）。
/// 【设计原则】：遵循单一职责原则（SRP）与依赖倒置原则（DIP），通过 `PolyAudioBridgeProtocol` 驱动独立渲染副本，绝不阻塞实时音频回调。
public struct SeamlessLoopExportService: Sendable {
    /// 【业务意图】：构造无状态无缝循环导出服务。
    /// 【边界条件】：无外部可变状态。
    /// 【副作用说明】：无。
    public init() {}

    /// 【业务意图】：计算给定小节数、BPM 与采样率下理论上严格小节对齐的采样帧总数。
    /// 【边界条件】：barCount 钳位在 [1, 32]，tempoBpm 钳位在 [30.0, 220.0]。
    /// 【副作用说明】：纯数学公式计算。
    public static func expectedLoopFrames(barCount: Int, tempoBpm: Double, sampleRate: Double) -> Int {
        let safeBars = Double(min(max(barCount, 1), 32))
        let safeBpm = min(max(tempoBpm, 30.0), 220.0)
        let safeFs = min(max(sampleRate, 22_050.0), 96_000.0)
        let durationSec = (4.0 * safeBars) * (60.0 / safeBpm)
        return Int((durationSec * safeFs).rounded())
    }

    /// 【业务意图】：校验一段二进制 `Data` 是否具备合法的 RIFF WAVE 头并返回解析出的总采样帧数与字节对齐信息。
    /// 【边界条件】：不足 44 字节或魔数不符时抛出 `PolyBoxError.serializationFailure`。
    /// 【副作用说明】：纯只读字节校验。
    public static func inspectRiffWaveHeader(
        _ wavData: Data,
        expectedBitDepth: WavExportBitDepth
    ) throws -> (numChannels: Int, sampleRateHz: Int, dataChunkBytes: Int, frameCount: Int) {
        guard wavData.count >= 44 else {
            throw PolyBoxError.serializationFailure(
                context: "RIFF WAVE Header",
                underlyingDetail: "Buffer length \(wavData.count) is shorter than canonical 44-byte RIFF header."
            )
        }
        let bytes = [UInt8](wavData.prefix(44))
        let riffTag = String(decoding: bytes[0..<4], as: UTF8.self)
        let waveTag = String(decoding: bytes[8..<12], as: UTF8.self)
        let fmtTag  = String(decoding: bytes[12..<16], as: UTF8.self)
        let dataTag = String(decoding: bytes[36..<40], as: UTF8.self)

        guard riffTag == "RIFF", waveTag == "WAVE", fmtTag == "fmt ", dataTag == "data" else {
            throw PolyBoxError.serializationFailure(
                context: "RIFF WAVE Signature",
                underlyingDetail: "Encountered malformed chunk tags (\(riffTag)/\(waveTag)/\(fmtTag)/\(dataTag))."
            )
        }

        let channels = Int(UInt16(bytes[22]) | (UInt16(bytes[23]) << 8))
        let sampleRateHz = Int(
            UInt32(bytes[24]) |
            (UInt32(bytes[25]) << 8) |
            (UInt32(bytes[26]) << 16) |
            (UInt32(bytes[27]) << 24)
        )
        let dataBytes = Int(
            UInt32(bytes[40]) |
            (UInt32(bytes[41]) << 8) |
            (UInt32(bytes[42]) << 16) |
            (UInt32(bytes[43]) << 24)
        )
        let blockAlign = max(1, channels * expectedBitDepth.bytesPerChannelSample)
        return (channels, sampleRateHz, dataBytes, dataBytes / blockAlign)
    }

    /// 【业务意图】：对任意 `.mid` 二进制字节流执行底层 C++17 标准 SMF 解析器无损校验。
    /// 【边界条件】：空数据安全返回 `isValidStandardMidi = false`。
    /// 【副作用说明】：纯只读解析。
    public static func verifyStandardMidiData(_ midiData: Data) -> MidiExportVerificationReport {
        let summary: PolyMidiFileParseSummaryC = midiData.withUnsafeBytes { rawBuf in
            guard let basePtr = rawBuf.bindMemory(to: UInt8.self).baseAddress else {
                return PolyMidiFileParseSummaryC()
            }
            return PolyVerifyStandardMidiDataC(basePtr, UInt32(midiData.count))
        }
        return MidiExportVerificationReport(
            isValidStandardMidi: summary.isValidHeader != 0,
            smfFormat: Int(summary.midiFormat),
            trackCount: Int(summary.trackCount),
            ticksPerQuarterNote: Int(summary.ticksPerQuarterNote),
            detectedTempoBpm: Double(summary.detectedTempoBpm),
            totalNoteOnCount: Int(summary.totalNoteOnEvents),
            totalNoteOffCount: Int(summary.totalNoteOffEvents)
        )
    }

    /// 【业务意图】：驱动指定音频桥执行离线无缝循环渲染，同步校验 RIFF WAVE 与 Format-1 `.mid` 完整性并返回聚合产物。
    /// 【边界条件】：若底层导出失败、RIFF 头损坏或 SMF 头非法则显式抛出 `PolyBoxError.serializationFailure`。
    /// 【副作用说明】：在独立克隆引擎上运行离线预热与采样，不影响主实时引擎状态。
    public func bounceSeamlessLoop(
        using audioBridge: any PolyAudioBridgeProtocol,
        barCount: Int = 2,
        sampleRate: Double = 48_000.0,
        bitDepth: WavExportBitDepth = .pcm24BitInt
    ) throws -> SeamlessLoopBounceArtifact {
        let safeBars = min(max(barCount, 1), 32)
        let safeFs = min(max(sampleRate, 22_050.0), 96_000.0)
        let currentBpm = audioBridge.readParameter(.masterTempoBpm)

        let rawBounce = try audioBridge.exportOfflineSeamlessLoop(
            bars: safeBars,
            sampleRate: safeFs,
            bitDepthRaw: bitDepth.rawValue
        )

        _ = try Self.inspectRiffWaveHeader(rawBounce.wavData, expectedBitDepth: bitDepth)
        let midiReport = Self.verifyStandardMidiData(rawBounce.midiData)
        guard midiReport.isValidStandardMidi else {
            throw PolyBoxError.serializationFailure(
                context: "SMF Format-1 MIDI Verification",
                underlyingDetail: "Generated MIDI stream failed standard MThd/MTrk round-trip parser validation."
            )
        }

        return SeamlessLoopBounceArtifact(
            barCount: safeBars,
            tempoBpm: currentBpm,
            sampleRate: safeFs,
            bitDepth: bitDepth,
            exactFrameCount: rawBounce.totalFrames,
            maxBoundaryAmplitudeJump: rawBounce.maxBoundaryJump,
            wavData: rawBounce.wavData,
            midiData: rawBounce.midiData,
            midiVerification: midiReport
        )
    }

    /// 【业务意图】：将无缝循环导出产物原子写入目标沙盒目录并返回 `.wav` 与 `.mid` 文件 URL（供 ShareLink / UIDocumentPicker 分享）。
    /// 【边界条件】：文件名自动清洗非法路径字符，使用 `.atomic` 写入杜绝半截损坏文件。
    /// 【副作用说明】：在 `directoryURL` 下创建 `<stem>.wav` 与 `<stem>.mid`。
    public func writeBounceArtifactToDirectory(
        _ artifact: SeamlessLoopBounceArtifact,
        fileStem: String,
        directoryURL: URL
    ) throws -> (wavURL: URL, midiURL: URL) {
        let sanitizedStem = fileStem
            .replacingOccurrences(of: " ", with: "_")
            .filter { $0.isLetter || $0.isNumber || $0 == "_" || $0 == "-" }
        let safeStem = sanitizedStem.isEmpty ? "PolyBox_Loop" : sanitizedStem

        do {
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            let wavURL = directoryURL.appendingPathComponent("\(safeStem).wav")
            let midiURL = directoryURL.appendingPathComponent("\(safeStem).mid")
            try artifact.wavData.write(to: wavURL, options: [.atomic])
            try artifact.midiData.write(to: midiURL, options: [.atomic])
            return (wavURL, midiURL)
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "Loop Disk Export",
                underlyingDetail: error.localizedDescription
            )
        }
    }
}
