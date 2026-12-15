import CoreGraphics
import Foundation

/// 【职责说明】：标识紧凑视口下 Piece 5（`PolyrhythmDojo`）折叠线下方可切换的四档二级元认知与间隔记忆分析仪分页。
/// 【设计模式】：多态二级分页描述符枚举（`HorologyCompactTabDescriptor` Conformance）。
/// 【设计原则】：遵循 DRY 原则，直接驱动共享 `HorologyCompactSubTabBar` 而零重复分页按钮布局。
public enum DojoInspectorTab: String, HorologyCompactTabDescriptor {
    /// Murphy-Brier 可靠性对角线校准图与三项分解（`BS = REL - RES + UNC`）
    case brierCalibration
    /// FSRS v4.5 七套必修课题间隔记忆队列与可提取率面板
    case fsrsMasteryQueue
    /// 16 套跨文化复合律动最小公倍数与香农切分熵百科图谱
    case polyrhythmAtlas
    /// 第 V 章同心复合拍与互质周期故障修复训练抽屉（`Lessons 25..30`）
    case faultDrills

    /// 唯一稳定枚举标识符
    public var id: String { rawValue }

    /// 面向纯英文分页胶囊的紧凑标题
    public var tabTitle: String {
        switch self {
        case .brierCalibration: return "Brier"
        case .fsrsMasteryQueue: return "FSRS"
        case .polyrhythmAtlas: return "Atlas"
        case .faultDrills: return "Drills"
        }
    }

    /// 对应的 SF Symbols 图标名称
    public var symbolName: String {
        switch self {
        case .brierCalibration: return "chart.xyaxis.line"
        case .fsrsMasteryQueue: return "calendar.badge.clock"
        case .polyrhythmAtlas: return "circle.grid.cross"
        case .faultDrills: return "wrench.and.screwdriver"
        }
    }

    /// 无障碍与 UI 测试标识符后缀
    public var accessibilitySlug: String { rawValue }
}

/// 【职责说明】：承载 `CircularPhaseRoseCanvas` 零三角函数直接渲染的极坐标平均合成矢量指针与外周刻度锚点几何快照。
/// 【设计模式】：预计算极坐标绘图几何值对象（Precomputed Polar Rose Overlay Geometry DTO）。
/// 【设计原则】：遵循 `Canvas` 零数学运算铁律，所有 `cos/sin` 均在门面预计算阶段一次性求解完毕。
public struct PrecomputedPolarRoseGeometry: Sendable, Equatable {
    /// 平均合成矢量末端相对圆心的单位圆归一化偏移 `[-1.0, 1.0]^2`（模长等于矢量集中度 $R \in [0, 1]$）
    public let meanVectorTipOffset: CGVector
    /// 预计算完毕的 12 条每 $30^\circ$ 放射状晶格参考线单位方向向量
    public let radialSpokeUnitVectors: [CGVector]
    /// 四个互不碰撞的象限边缘相位标签文本与归一化画布锚点 `[0, 1]^2`
    public let cardinalLabels: [(text: String, anchor: CGPoint)]

    /// 自定义判等（比较平均矢量偏移与辐射线数量）
    public static func == (lhs: PrecomputedPolarRoseGeometry, rhs: PrecomputedPolarRoseGeometry) -> Bool {
        abs(lhs.meanVectorTipOffset.dx - rhs.meanVectorTipOffset.dx) < 1.0e-6 &&
        abs(lhs.meanVectorTipOffset.dy - rhs.meanVectorTipOffset.dy) < 1.0e-6 &&
        lhs.radialSpokeUnitVectors.count == rhs.radialSpokeUnitVectors.count
    }

    /// 【业务意图】：根据平均相位偏移角度与矢量集中度 $R$ 预构建零三角函数玫瑰画布叠加几何。
    /// 【边界条件】：$R$ 严格钳位至 `[0.0, 1.0]`，外周标签向内留出安全边距以彻底杜绝越界或文字重叠。
    /// 【副作用说明】：纯函数无状态构建。
    public static func build(meanAngleDegrees: Double, vectorStrengthR: Double) -> PrecomputedPolarRoseGeometry {
        let clampedR = min(max(vectorStrengthR, 0.0), 1.0)
        // 0 度对应屏幕正上方 (-pi/2)
        let screenRad = (-Double.pi * 0.5) + (meanAngleDegrees * Double.pi / 180.0)
        let tip = CGVector(
            dx: CGFloat(clampedR * Foundation.cos(screenRad)),
            dy: CGFloat(clampedR * Foundation.sin(screenRad))
        )

        let spokes: [CGVector] = (0..<12).map { step in
            let rad = (-Double.pi * 0.5) + (Double(step) * 30.0 * Double.pi / 180.0)
            return CGVector(dx: CGFloat(Foundation.cos(rad)), dy: CGFloat(Foundation.sin(rad)))
        }

        let labels: [(String, CGPoint)] = [
            ("0° LOCK", CGPoint(x: 0.50, y: 0.06)),
            ("+90° LATE", CGPoint(x: 0.78, y: 0.50)),
            ("±180°", CGPoint(x: 0.50, y: 0.94)),
            ("-90° EARLY", CGPoint(x: 0.22, y: 0.50))
        ]

        return PrecomputedPolarRoseGeometry(
            meanVectorTipOffset: tip,
            radialSpokeUnitVectors: spokes,
            cardinalLabels: labels
        )
    }
}

/// 【职责说明】：描述 `BrierReliabilityCurveCanvas` 中单个把握度投注分箱在归一化绘图框 `[0, 1]^2` 上的预计算坐标节点与 Wilson 95% 置信误差棒端点。
/// 【设计模式】：预计算二维统计绘图节点值对象（Precomputed Reliability Plot Node DTO）。
/// 【设计原则】：遵循 `Canvas` 零数学计算铁律，预先完成概率到屏幕纵轴翻转映射。
public struct PrecomputedBrierCurveNode: Sendable, Equatable, Identifiable {
    /// 分箱百分比 ID（`25 / 50 / 75 / 95`）
    public let id: Int
    /// 分箱短标签（如 `"75%"`）
    public let betLabel: String
    /// 该分箱已累计的试验样本数
    public let sampleCount: Int
    /// 归一化横坐标 $x \in [0.08, 0.94]$（对应预测概率 $f_k$）
    public let xNormalized: CGFloat
    /// 经验实际命中率对应的归一化纵坐标 $y \in [0.08, 0.92]$（屏幕上方为 `100%` 命中）
    public let observedYNormalized: CGFloat
    /// 理想完美校准对角线 $y = x$ 在该横坐标处的归一化纵坐标
    public let idealDiagonalYNormalized: CGFloat
    /// Wilson 95% 置信上界归一化纵坐标
    public let wilsonUpperYNormalized: CGFloat
    /// Wilson 95% 置信下界归一化纵坐标
    public let wilsonLowerYNormalized: CGFloat
}

/// 【职责说明】：封装 `BrierReliabilityCurveCanvas` 所需的全部预计算对角线端点、网格刻度线与四档经验分箱节点集。
/// 【设计模式】：预计算校准曲线绘图包（Precomputed Brier Reliability Plot Geometry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），使 `Canvas` 仅执行纯折线与圆点绘制指令。
public struct PrecomputedBrierPlotGeometry: Sendable, Equatable {
    /// 理想完美校准对角线起点（左下 `0%`）
    public let diagonalStart: CGPoint
    /// 理想完美校准对角线终点（右上 `100%`）
    public let diagonalEnd: CGPoint
    /// 四个投注档位（`25% / 50% / 75% / 95%`）的预计算节点与误差棒列表
    public let nodes: [PrecomputedBrierCurveNode]

    /// 【业务意图】：从 `MurphyBrierDecompositionReport` 预计算归一化画布绘图坐标。
    /// 【边界条件】：所有坐标严格钳位在内边距框 `[0.08, 0.92]` 内，防止圆点与误差棒被边框裁切。
    /// 【副作用说明】：纯函数无状态转换。
    public static func build(from report: MurphyBrierDecompositionReport) -> PrecomputedBrierPlotGeometry {
        let padLeft: Double = 0.10
        let padRight: Double = 0.94
        let padTop: Double = 0.08
        let padBottom: Double = 0.90

        func mapX(_ prob: Double) -> CGFloat {
            CGFloat(padLeft + min(max(prob, 0.0), 1.0) * (padRight - padLeft))
        }
        func mapY(_ rate: Double) -> CGFloat {
            CGFloat(padBottom - min(max(rate, 0.0), 1.0) * (padBottom - padTop))
        }

        let builtNodes = report.bins.map { bin in
            let f = bin.forecastProbability
            return PrecomputedBrierCurveNode(
                id: bin.id,
                betLabel: bin.bet.capsuleTitle,
                sampleCount: bin.sampleCount,
                xNormalized: mapX(f),
                observedYNormalized: mapY(bin.observedHitRate),
                idealDiagonalYNormalized: mapY(f),
                wilsonUpperYNormalized: mapY(bin.wilson95UpperBound),
                wilsonLowerYNormalized: mapY(bin.wilson95LowerBound)
            )
        }

        return PrecomputedBrierPlotGeometry(
            diagonalStart: CGPoint(x: mapX(0.0), y: mapY(0.0)),
            diagonalEnd: CGPoint(x: mapX(1.0), y: mapY(1.0)),
            nodes: builtNodes
        )
    }
}
