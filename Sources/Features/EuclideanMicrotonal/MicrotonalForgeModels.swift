import CoreGraphics
import Foundation

/// 【职责说明】：定义 Piece 3（`EuclideanMicrotonal` 欧几里得锻造与世界微音律实验台）在紧凑单栏视口下的四档二级仪器分页枚举。
/// 【设计模式】：局部导航枚举（Compact Microtonal Sub-Instrument Tab）。
/// 【设计原则】：遵循单一职责原则（SRP），避免在 393pt 宽度小屏上同时垂直堆叠过多复杂画布，确保零文字挤压与 `>= 44×44pt` 热区。
public enum MicrotonalInspectorTab: String, CaseIterable, Sendable, Identifiable, HorologyCompactTabDescriptor {
    /// 二维欧拉/七限纯律和声晶格点按画布
    case tonnetzLattice = "TONNETZ"
    /// Sethares 连续拍频粗糙度曲线与协和凹槽寻优台
    case dissonanceCurve = "ROUGHNESS"
    /// 11 种 OCP 世界与历史微音律多态策略检视盘
    case worldTemperaments = "11 TUNINGS"
    /// 微音律狼音与欧几里得擒纵故障修复抽屉
    case faultDrills = "DRILLS"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 面向紧凑分页栏胶囊的英文短标题
    public var tabTitle: String { rawValue }

    /// 无障碍标识符后缀
    public var accessibilitySlug: String {
        rawValue.lowercased().replacingOccurrences(of: " ", with: "_")
    }

    /// 对应的 SF Symbols 图标名
    public var symbolName: String {
        switch self {
        case .tonnetzLattice:
            return "point.3.connected.trianglepath.dotted"
        case .dissonanceCurve:
            return "waveform.path.ecg"
        case .worldTemperaments:
            return "tuningfork"
        case .faultDrills:
            return "wrench.and.screwdriver.fill"
        }
    }
}

/// 【职责说明】：标识馈入 `SensoryDissonanceAnalyzer` 求解粗糙度曲线的分音谱来源模式（实时制琴模态谱 vs 理想整数谐波列 vs 拉伸甘美兰青铜板）。
/// 【设计模式】：输入源选择描述符（Timbre Spectrum Source Discriminator）。
/// 【设计原则】：遵循开闭原则（OCP），允许用户在当前制琴谐振体与理想谐波/非谐拉伸对照基准之间一键对比极小值凹槽漂移。
public enum DissonanceSpectrumSource: String, CaseIterable, Sendable, Identifiable {
    /// 直接耦合 Piece 2 当前制琴谐振体（梁/板/膜 + 敲击位置）的实时 8 阶模态谱
    case liveLuthieryResonator = "Luthiery Live"
    /// 理想整数倍谐波列（`1:2:3:4:5:6:7:8`，精确锁定 `5/4, 4/3, 3/2, 2/1` 纯律极小值）
    case idealHarmonicSeries = "Harmonic 1..8"
    /// 拉伸非谐 B20 青铜甘美兰键板模态谱（展示伪八度 `> 2.03x` 极小值右移）
    case stretchedBronzePlate = "Stretched Bronze"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：描述欧几里得异形谐振腔可一键注入的主舞台五大转子槽位（`Rotor 0..4`）。
/// 【设计模式】：目标槽位描述符（Rotor Injection Target Slot DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将转子编号、罗马数字短标与对应边数引擎参数地址类型化绑定。
public enum RotorInjectionSlot: Int, CaseIterable, Sendable, Identifiable {
    case rotor0 = 0
    case rotor1 = 1
    case rotor2 = 2
    case rotor3 = 3
    case rotor4 = 4

    /// Identifiable 协议唯一键
    public var id: Int { rawValue }

    /// 紧凑罗马数字转子短名（如 `"R1"`, `"R2"`）
    public var shortLabel: String {
        "R\(rawValue + 1)"
    }

    /// 完整英文转子铭牌
    public var fullTitle: String {
        switch self {
        case .rotor0: return "Rotor I (Inner)"
        case .rotor1: return "Rotor II"
        case .rotor2: return "Rotor III"
        case .rotor3: return "Rotor IV"
        case .rotor4: return "Rotor V (Outer)"
        }
    }

    /// 对应的 `PolyParameterAddress` 多边形边数地址
    public var sidesParameterAddress: PolyParameterAddress {
        switch self {
        case .rotor0: return .rotor0Sides
        case .rotor1: return .rotor1Sides
        case .rotor2: return .rotor2Sides
        case .rotor3: return .rotor3Sides
        case .rotor4: return .rotor4Sides
        }
    }
}

/// 【职责说明】：描述 `TonnetzLatticeCanvas` 当前被点按激活的节点或纯律和弦三角形高亮状态快照。
/// 【设计模式】：不可变交互选区快照（Tonnetz Active Selection Snapshot DTO）。
/// 【设计原则】：遵循 `Canvas` 零逻辑搜索铁律，预先汇总需要发光的节点 ID 集合、关联的 `3:2` / `5:4` / `7:4` 边 ID 集合与顶部和声读数。
public struct TonnetzSelectionSnapshot: Sendable, Equatable {
    /// 顶部状态条英文标题（如 `"C4 Just Major Triad (4:5:6)"` 或 `"Node 5/4 · E4 (-13.7c)"`）
    public let headlineReadout: String
    /// 高亮关联边所覆盖的纯律音程类别摘要（如 `"Fifth 3:2 · MajorThird 5:4 · HarmonicSeventh 7:4"`）
    public let highlightedIntervalsReadout: String
    /// 当前选中的和弦三角形 ID（单节点点选时为 `nil`）
    public let activeTriangleID: String?
    /// 当前处于点亮态的晶格节点 ID 集合
    public let highlightedNodeIDs: Set<String>
    /// 当前处于荧光点亮态的谐波连边 ID 集合
    public let highlightedEdgeIDs: Set<String>
    /// 本次点选并发试听的精确赫兹频率数组
    public let auditionFrequenciesHz: [Double]
}

/// 【职责说明】：描述预计算完毕、可直接供 `SensoryDissonanceCurveCanvas` 绘制的单个协和极小值凹槽坐标标记。
/// 【设计模式】：预计算图表标注值对象（Precomputed Valley Marker DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），携带归一化画布横纵坐标 `[0, 1]` 与零重叠短标签。
public struct PrecomputedValleyMarker: Sendable, Equatable, Identifiable {
    /// 唯一稳定键
    public let id: String
    /// 归一化横轴坐标 `[0.0, 1.0]`
    public let normalizedX: CGFloat
    /// 归一化曲线谷底纵坐标 `[0.0, 1.0]`（`0` 为顶部高粗糙度，`1` 为底部零粗糙度）
    public let normalizedY: CGFloat
    /// 精确频率比（如 `1.250`, `1.500`, `2.000`）
    public let frequencyRatio: Double
    /// 紧凑比例短标（如 `"5/4"`, `"4/3"`, `"3/2"`, `"2/1"` 或 `"2.07x"`）
    public let shortTag: String
    /// 交错排布层级（`0` 或 `1`），彻底杜绝相邻凹槽标签水平碰撞
    public let staggerRow: Int
}

/// 【职责说明】：描述微音律各音级在粗糙度曲线横轴上的归一化刻度针位置（对比原生音阶与凹槽吸附后音阶）。
/// 【设计模式】：预计算音阶刻度针值对象（Precomputed Scale Pin DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），避免在 `Canvas` 内部重复执行对数音分投影。
public struct PrecomputedScaleDegreePin: Sendable, Equatable, Identifiable {
    /// 音级序号
    public let id: Int
    /// 原生音级归一化横坐标 `[0.0, 1.0]`
    public let nominalX: CGFloat
    /// 原生音级落点处的归一化曲线纵坐标 `[0.0, 1.0]`
    public let nominalY: CGFloat
    /// 吸附至极小值凹槽后的归一化横坐标 `[0.0, 1.0]`
    public let snappedX: CGFloat
    /// 吸附至极小值凹槽后的归一化曲线纵坐标 `[0.0, 1.0]`
    public let snappedY: CGFloat
    /// 该音级是否发生了显著凹槽偏移吸附
    public let didShiftToValley: Bool
}

/// 【职责说明】：封装整幅 `SensoryDissonanceCurveCanvas` 的全部预计算归一化折线点、协和凹槽垂线与音阶刻度针几何快照。
/// 【设计模式】：只读绘图几何快照（Precomputed Dissonance Plot Geometry DTO）。
/// 【设计原则】：遵循 `Canvas` 零对数/指数求值原则，在参数或频谱源改变瞬间一次性构建完毕。
public struct PrecomputedDissonancePlotGeometry: Sendable, Equatable {
    /// 横轴最大频率倍率（常规律为 `2.25`，Bohlen-Pierce `3:1` 律自动扩展至 `3.12`）
    public let maxDisplayedRatio: Double
    /// 粗糙度地形折线归一化坐标序列（`x in [0,1]`, `y in [0,1]` 向下为低粗糙度）
    public let terrainPolyline: [CGPoint]
    /// 显著局部极小值协和凹槽标记数组
    public let valleyMarkers: [PrecomputedValleyMarker]
    /// 当前音阶各音级刻度针数组
    public let scalePins: [PrecomputedScaleDegreePin]
}
