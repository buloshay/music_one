import CoreGraphics
import Foundation

/// 【职责说明】：描述物理模态制琴工坊（Piece 2）支持的三大连续介质谐振体几何边值结构。
/// 【设计模式】：强类型谐振体元数据枚举（Resonator Body Metadata Descriptor）。
/// 【设计原则】：遵循单一职责原则（SRP），与底层 C++17 `ResonatorBodyKind` (`0..2`) 严格 1:1 对齐。
public enum ResonatorBodyDescriptor: Int, CaseIterable, Codable, Sendable, Identifiable {
    /// 两端自由欧拉-伯努利弯曲梁（马林巴琴条、三问报时音簧、音叉）
    case eulerBernoulliFreeBar = 0
    /// 基尔霍夫正交各向异性矩形薄板（云杉音板、风铃玻璃片、钟琴青铜板）
    case kirchhoffOrthotropicPlate = 1
    /// 第一类贝塞尔函数圆形张力膜与薄壳（定音鼓膜、氮化钢手碟音舌）
    case besselCircularMembrane = 2

    /// Identifiable 协议唯一索引键
    public var id: Int { rawValue }

    /// 面向宽屏标题与命令历史撤销条目的完整英文学术名称
    public var fullTitle: String {
        switch self {
        case .eulerBernoulliFreeBar: return "Euler-Bernoulli Free Bar"
        case .kirchhoffOrthotropicPlate: return "Orthotropic Kirchhoff Plate"
        case .besselCircularMembrane: return "Bessel Circular Shell"
        }
    }

    /// 面向 iPhone 393pt 紧凑顶栏切换胶囊的零截断短铭牌
    public var compactBadge: String {
        switch self {
        case .eulerBernoulliFreeBar: return "Free Bar"
        case .kirchhoffOrthotropicPlate: return "Plate"
        case .besselCircularMembrane: return "Membrane"
        }
    }

    /// 对应的精密器乐 SF Symbols 图标名
    public var symbolName: String {
        switch self {
        case .eulerBernoulliFreeBar: return "rectangle.split.3x1"
        case .kirchhoffOrthotropicPlate: return "square.grid.3x3.topleft.filled"
        case .besselCircularMembrane: return "circle.dashed.inset.filled"
        }
    }

    /// 几何比例旋钮（`plateAspectOrTension`）在该谐振体下的物理含义说明
    public var geometryParameterTitle: String {
        switch self {
        case .eulerBernoulliFreeBar: return "Arch Undercut Carve"
        case .kirchhoffOrthotropicPlate: return "Plate Aspect (Lx / Ly)"
        case .besselCircularMembrane: return "Shell Stiffness Stretch"
        }
    }
}

/// 【职责说明】：标识 Piece 2 紧凑视口（`< 860pt`）下切换查看的二级精密声学分析仪面板，彻底避免单屏垂直堆叠挤压或坐标轴重叠。
/// 【设计模式】：仪器工作台子模式枚举（Luthiery Sub-Instrument Tab Tag）。
/// 【设计原则】：遵循单一职责原则（SRP），确保每个图表画布在 iPhone 上均拥有充足绘图宽高与清晰坐标轴间距。
public enum LuthieryInspectorTab: String, CaseIterable, Codable, Sendable, Identifiable, HorologyCompactTabDescriptor {
    /// 三维等轴测 8 阶模态衰减瀑布谱仪
    case modalWaterfall = "WATERFALL"
    /// 赫兹非线性琴槌接触力滞回环与脉冲带宽仪
    case malletHysteresis = "MALLET LOOP"
    /// 24 种国际单位制制琴材料与工程毫米反演蓝图卡
    case materialBlueprint = "MATERIALS"
    /// 第 01 ~ 12 节制琴节线与整音故障诊断交互抽屉
    case faultDiagnosis = "DIAGNOSIS"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 面向紧凑切换胶囊的短标题
    public var tabTitle: String { rawValue }

    /// 无障碍标识符后缀
    public var accessibilitySlug: String {
        rawValue.lowercased().replacingOccurrences(of: " ", with: "_")
    }

    /// 面向切换胶囊的图标
    public var symbolName: String {
        switch self {
        case .modalWaterfall: return "chart.bar.xaxis"
        case .malletHysteresis: return "waveform.path.ecg"
        case .materialBlueprint: return "ruler.fill"
        case .faultDiagnosis: return "stethoscope"
        }
    }
}

/// 【职责说明】：预计算三维等轴测 8 阶模态衰减瀑布谱（`ModalDecayWaterfallCanvas`）中单个泛音阶次的频率、分贝柱高、节点抑制量及 6 段等轴时间衰减带数据。
/// 【设计模式】：预计算等轴测图表切片值对象（Precomputed Isometric Waterfall Slice DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），所有对数分贝换算与指数衰减切片均在门面层预计算完毕，确保 `Canvas` 闭包零超越函数运算。
public struct WaterfallPartialSlice: Sendable, Equatable, Identifiable {
    /// 模态阶次索引（`0..7`）
    public let partialIndex: Int
    /// Identifiable 协议唯一键
    public var id: Int { partialIndex }
    /// 紧凑坐标轴刻度标签（`"M1" .. "M8"`）
    public let shortAxisLabel: String
    /// 该阶泛音精确赫兹频率
    public let frequencyHz: Double
    /// 相对基频的模态频率倍率（如 `2.756` 或 `1.593`）
    public let frequencyRatio: Double
    /// 空间耦合线性增益 `[0.0, 1.25]`
    public let spatialGainLinear: Double
    /// 映射至瀑布前柱的归一化视觉高度 `[0.02, 1.0]`（对应 `-60 dB .. 0 dB` 对数标尺）
    public let normalizedBarHeight: Double
    /// 相对参考偏心腹点敲击谱的节点抑制分贝数（正值 `> 35.0 dB` 代表已被克拉尼节线深度消隐！）
    public let nodalSuppressionDecibels: Double
    /// 该阶泛音的独立 T60 衰减秒数
    public let modeDecayT60Seconds: Double
    /// 是否超过 `0.46 * sampleRate` 被硬件防混叠自动静音
    public let isMutedAboveNyquist: Bool
    /// 沿等轴深度轴向后延展的 6 个时间切片（`t = 0.0, 0.2, 0.4, 0.6, 0.8, 1.0 * windowSec`）归一化高度序列
    public let timeRibbonHeights: [Double]

    /// 是否处于克拉尼节线强烈消隐状态（抑制超过 `35.0 dB`）
    public var isDeeplySuppressedByNode: Bool {
        nodalSuppressionDecibels >= 35.0
    }
}

/// 【职责说明】：预计算赫兹琴槌加载-卸载接触滞回曲线画布（`MalletHysteresisCurveCanvas`）的归一化折线坐标集与不重叠刻度读数。
/// 【设计模式】：预计算科学绘图模型（Precomputed Hysteresis Plot Geometry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），在领域层一次性归一化 `(delta_um / maxUm, force_N / maxN)`，使 `Canvas` 仅做纯线性像素映射。
public struct HysteresisPlotGeometry: Sendable, Equatable {
    /// 压缩加载上升沿归一化点集 `(u in [0, 1], v in [0, 1])`
    public let loadingCurveNormalized: [CGPoint]
    /// 弹性恢复卸载下降沿归一化点集 `(u in [0, 1], v in [0, 1])`
    public let unloadingCurveNormalized: [CGPoint]
    /// 闭合粘弹性滞回耗散面积多边形归一化顶点集
    public let enclosedLoopPolygon: [CGPoint]
    /// 横轴最大压陷微米满量程（µm）
    public let xAxisFullScaleMicrometers: Double
    /// 纵轴最大法向接触力满量程（N）
    public let yAxisFullScaleNewtons: Double

    /// 【业务意图】：从 `HertzianContactReport` 纯函数构建归一化滞回绘图几何结构。
    /// 【边界条件】：样本为空时安全返回退化原点，满量程加下界保护防止除零。
    /// 【副作用说明】：纯值转换。
    public static func build(from report: HertzianContactReport) -> HysteresisPlotGeometry {
        let maxUm = max(5.0, report.peakIndentationMicrometers * 1.08)
        let maxN = max(1.0, report.peakForceNewtons * 1.10)

        var loading: [CGPoint] = []
        var unloading: [CGPoint] = []

        for sample in report.hysteresisLoopSamples {
            let nx = min(max(sample.indentationMicrometers / maxUm, 0.0), 1.0)
            let ny = min(max(sample.contactForceNewtons / maxN, 0.0), 1.0)
            let pt = CGPoint(x: nx, y: ny)
            if sample.isLoadingPhase {
                loading.append(pt)
            } else {
                unloading.append(pt)
            }
        }

        if let peakLoading = loading.last, unloading.first != peakLoading {
            unloading.insert(peakLoading, at: 0)
        }

        let polygon = loading + unloading
        return HysteresisPlotGeometry(
            loadingCurveNormalized: loading,
            unloadingCurveNormalized: unloading,
            enclosedLoopPolygon: polygon,
            xAxisFullScaleMicrometers: maxUm,
            yAxisFullScaleNewtons: maxN
        )
    }
}
