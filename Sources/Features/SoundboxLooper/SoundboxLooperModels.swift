import CoreGraphics
import Foundation

/// 【职责说明】：定义 Piece 4（`SoundboxLooper` 水琴窟/8x8 FDN 空间声学舱、XY 矢量变形与无缝磁带台）在紧凑视口下的四档子仪器分页枚举。
/// 【设计模式】：局部导航分页枚举（HorologyCompactTabDescriptor Conformance）。
/// 【设计原则】：遵循单一职责原则（SRP），将主磁带导出台固定于首屏无遮挡区域，下部通过四档标签零挤压切换水琴窟剖面、Schroeder 谱、XY 变形垫与故障修复抽屉。
public enum SoundboxInspectorTab: String, CaseIterable, Sendable, Identifiable, HorologyCompactTabDescriptor {
    /// 信乐烧水琴窟陶瓮水位与向上啁啾气泡动态剖面画布
    case suikinkutsuCistern = "CISTERN"
    /// Schroeder 反向积分衰减曲线与六倍频程 Eyring RT60 谱仪
    case schroederSpectrum = "RT60 SPEC"
    /// 四象限机芯参数双线性平滑插值触控变形垫
    case vectorMorphPad = "XY MORPH"
    /// 第 IV 章水琴窟与 8x8 FDN 清晰度故障修复抽屉
    case faultDrills = "DRILLS"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 面向紧凑分页栏胶囊的英文短标题
    public var tabTitle: String { rawValue }

    /// 无障碍与 UI 测试标识符后缀
    public var accessibilitySlug: String {
        rawValue.lowercased().replacingOccurrences(of: " ", with: "_")
    }

    /// 对应的精密声学 SF Symbols 图标名
    public var symbolName: String {
        switch self {
        case .suikinkutsuCistern:
            return "drop.circle.fill"
        case .schroederSpectrum:
            return "chart.xyaxis.line"
        case .vectorMorphPad:
            return "viewfinder.rectangular"
        case .faultDrills:
            return "stethoscope"
        }
    }
}

/// 【职责说明】：标识 XY 四象限矢量变形垫（`VectorMorphPadCanvas`）的四个可绑定角落槽位（`NW / NE / SW / SE`）。
/// 【设计模式】：强类型象限角落枚举（Vector Morph Corner Slot Descriptor）。
/// 【设计原则】：遵循单一职责原则（SRP），统一管理角落索引、方位徽章与归一化锚点坐标。
public enum VectorMorphCornerSlot: Int, CaseIterable, Sendable, Identifiable {
    case topLeftNW = 0
    case topRightNE = 1
    case bottomLeftSW = 2
    case bottomRightSE = 3

    /// Identifiable 协议唯一键
    public var id: Int { rawValue }

    /// 紧凑象限前缀徽章（如 `"A·NW"`, `"B·NE"`）
    public var quadrantCode: String {
        switch self {
        case .topLeftNW: return "A·NW"
        case .topRightNE: return "B·NE"
        case .bottomLeftSW: return "C·SW"
        case .bottomRightSE: return "D·SE"
        }
    }

    /// 对应的 `VectorMorphCornerScene` 字符串键
    public var sceneKey: String {
        switch self {
        case .topLeftNW: return "NW"
        case .topRightNE: return "NE"
        case .bottomLeftSW: return "SW"
        case .bottomRightSE: return "SE"
        }
    }

    /// 归一化平面四角极点坐标
    public var anchorPoint: CGPoint {
        switch self {
        case .topLeftNW: return CGPoint(x: 0.0, y: 0.0)
        case .topRightNE: return CGPoint(x: 1.0, y: 0.0)
        case .bottomLeftSW: return CGPoint(x: 0.0, y: 1.0)
        case .bottomRightSE: return CGPoint(x: 1.0, y: 1.0)
        }
    }
}

/// 【职责说明】：描述水琴窟信乐烧陶瓮剖面画布（`SuikinkutsuCavityCanvas`）中预计算的单颗上浮啁啾气泡几何快照。
/// 【设计模式】：预计算粒子视觉值对象（Precomputed Cistern Bubble Particle DTO）。
/// 【设计原则】：遵循 `Canvas` 零微分积分铁律，所有气泡上浮位置、膨胀半径与瞬时啁啾赫兹读数均在门面层预计算。
public struct CisternBubbleVisualParticle: Sendable, Equatable, Identifiable {
    /// 气泡槽唯一稳定标识
    public let id: Int
    /// 瓮腔蓄水池内部水平归一化偏移 `[-0.38, +0.38]`
    public let horizontalOffsetNormalized: CGFloat
    /// 自池底向水面浮升的进度 `[0.0, 1.0]`（越接近 `1.0` 瞬时啁啾频率越高）
    public let buoyancyRiseProgress: CGFloat
    /// 视觉半径（pt）
    public let visualRadiusPt: CGFloat
    /// 瞬时 Minnaert 向上啁啾频率（Hz）
    public let instantaneousChirpHz: Double
}

/// 【职责说明】：描述六倍频程（`125 Hz .. 4 kHz`）Eyring 腔壁吸声 RT60 柱状谱单根频带柱的预计算几何。
/// 【设计模式】：预计算频段柱值对象（Precomputed Octave RT60 Band Bar DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），避免在 `Canvas` 内部重复执行对数与归一化缩放。
public struct PrecomputedOctaveRt60Bar: Sendable, Equatable, Identifiable {
    /// 频带唯一标签（如 `"125"`, `"250"`, `"500"`, `"1k"`, `"2k"`, `"4k"`）
    public let id: String
    /// 该倍频程的理论混响秒数
    public let rt60Seconds: Double
    /// 归一化视觉柱高 `[0.06, 1.0]`
    public let normalizedHeight: CGFloat
}

/// 【职责说明】：封装 `SchroederDecayCurveCanvas` 所需的全部归一化衰减曲线折线、EDT/T20 回归切线、听感尾音误差率与六倍频程柱快照。
/// 【设计模式】：只读科学图表几何包（Precomputed Schroeder Plot Geometry DTO）。
/// 【设计原则】：遵循 `Canvas` 零对数回归铁律，在腔体参数变更瞬间一次性构建完成。
public struct PrecomputedSchroederPlotGeometry: Sendable, Equatable {
    /// 横轴满量程时间（秒）
    public let maxTimeAxisSeconds: Double
    /// Schroeder 反向累积积分单调递减归一化折线（`x in [0,1]`, `y in [0,1]` 对应 `0 dB .. -60 dB`）
    public let schroederPolyline: [CGPoint]
    /// 指示 `-60 dB` RT60 线性外推斜率的归一化参考线段
    public let rt60SlopeSegment: (start: CGPoint, end: CGPoint)
    /// 实测时域听感尾音 `-60 dB` 秒数
    public let directAudibleTailRt60Seconds: Double
    /// Schroeder RT60 与实测听感尾音时长的相对误差百分比（验收门禁 `< 8.0%`）
    public let relativeErrorAgainstAudiblePercent: Double
    /// 六个标准倍频程的 Eyring RT60 柱序列
    public let octaveBandBars: [PrecomputedOctaveRt60Bar]

    /// 自定义判等（支持元组端点坐标比较）
    public static func == (lhs: PrecomputedSchroederPlotGeometry, rhs: PrecomputedSchroederPlotGeometry) -> Bool {
        lhs.maxTimeAxisSeconds == rhs.maxTimeAxisSeconds &&
        lhs.schroederPolyline == rhs.schroederPolyline &&
        lhs.rt60SlopeSegment.start == rhs.rt60SlopeSegment.start &&
        lhs.rt60SlopeSegment.end == rhs.rt60SlopeSegment.end &&
        lhs.directAudibleTailRt60Seconds == rhs.directAudibleTailRt60Seconds &&
        lhs.relativeErrorAgainstAudiblePercent == rhs.relativeErrorAgainstAudiblePercent &&
        lhs.octaveBandBars == rhs.octaveBandBars
    }
}

/// 【职责说明】：封装一次已完成并落盘的无缝循环 WAV + Format-1 多轨 MIDI 母带产物、双声道波形包络、音符时间轴及耗时遥测包。
/// 【设计模式】：导出完成态聚合快照（Completed Tape Master Package DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），直接向双声道波形画布与系统 `ShareLink` 分享抽屉提供不可变文件 URL 与母带读数。
public struct CompletedTapeMasterPackage: Sendable, Equatable {
    /// 原始离线导出二进制产物与 SMF 校验报告
    public let bounceArtifact: SeamlessLoopBounceArtifact
    /// 纯 Swift 无损解码得到的左右双声道包络与首尾过零跳变审计
    public let wavMasteringAudit: DecodedWavMasteringAudit
    /// 反汇编提取的分转子 MIDI 音符时间轴块（最多截取前 96 颗供卷帘缩略预览）
    public let previewMidiSpans: [DisassembledMidiNoteSpan]
    /// 原子写入沙盒导出目录的 `.wav` 文件 URL
    public let exportedWavFileURL: URL
    /// 原子写入沙盒导出目录的 `.mid` 文件 URL
    public let exportedMidiFileURL: URL
    /// 本次并轨与编码总耗时（毫秒，验收门禁 `< 1000.0 ms`）
    public let elapsedBounceMilliseconds: Double
}
