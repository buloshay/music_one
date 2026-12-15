import CoreGraphics
import Foundation

/// 【职责说明】：在 Swift 表现与门面层描述多腔齿轮主舞台的三种刚体传动拓扑（同心陀飞轮、周转行星齿轮系、利萨如耦合摆场）。
/// 【设计模式】：强类型拓扑元数据枚举（Arena Topology Metadata Descriptor）。
/// 【设计原则】：遵循单一职责原则（SRP），与底层 C++17 `ArenaTopologyKind` (`0..2`) 严格 1:1 映射。
public enum ArenaTopologyDescriptor: Int, CaseIterable, Codable, Sendable, Identifiable {
    /// 三至五层同心嵌套陀飞轮音腔
    case concentricTourbillon = 0
    /// 中心太阳轮 + 四个反向啮合行星多边形齿轮 + 外定子齿圈
    case planetaryGearTrain = 1
    /// 3:2 利萨如重力进动耦合摆场
    case coupledPendulumField = 2

    /// Identifiable 协议唯一拓扑索引键
    public var id: Int { rawValue }

    /// 面向 iPad 宽屏胶囊的完整英文传动名称
    public var fullTitle: String {
        switch self {
        case .concentricTourbillon: return "Concentric Tourbillon"
        case .planetaryGearTrain: return "Planetary Gear Train"
        case .coupledPendulumField: return "Coupled Pendulum"
        }
    }

    /// 面向 iPhone 393pt 紧凑顶栏的无截断短铭牌
    public var compactBadge: String {
        switch self {
        case .concentricTourbillon: return "Tourbillon"
        case .planetaryGearTrain: return "Planetary"
        case .coupledPendulumField: return "Pendulum"
        }
    }

    /// 对应的精密齿轮/陀螺 SF Symbols 图标名
    public var symbolName: String {
        switch self {
        case .concentricTourbillon: return "dial.high.fill"
        case .planetaryGearTrain: return "gearshape.2.fill"
        case .coupledPendulumField: return "gyroscope"
        }
    }

    /// 机械传动运动学定律简述
    public var kinematicEquationBadge: String {
        switch self {
        case .concentricTourbillon: return "ω_k = ω_0 · (N_0 / N_k)"
        case .planetaryGearTrain: return "Willis Mesh: -ω_0 · (N_sun / N_p)"
        case .coupledPendulumField: return "Lissajous 3:2 Precession"
        }
    }
}

/// 【职责说明】：描述主舞台六类声学刚体弹珠的光学材质着色索引、等效惯性质量与特殊分频/分裂物理行为。
/// 【设计模式】：粒子行为与光学材质元数据枚举（Marble Archetype Descriptor）。
/// 【设计原则】：遵循开闭原则（OCP），与底层 C++17 `MarbleMassProfile` (`0..5`) 及 `ArenaSDFShaders.metal` 严格 1:1 对齐。
public enum MarbleArchetypeDescriptor: Int, CaseIterable, Codable, Sendable, Identifiable {
    /// 空心折射硼硅玻璃珠（清脆 1:1 基准弹性激发）
    case borosilicateGlass = 0
    /// 重核拉丝钨钢珠（2.6x 质量惯性、强低频赫兹冲量）
    case tungstenCore = 1
    /// 双环脉冲幽灵分频珠（严格每逢第 2 次撞壁发声，2:1 分频器）
    case ghostDivider = 2
    /// 三叶分裂母珠（强冲量撞击时排入两枚三连音泛音回声）
    case tripletFission = 3
    /// 磁偶极排斥涡旋珠（对同腔邻近弹珠施加反立方软核磁斥偏转）
    case dipoleMagnet = 4
    /// 柔光毛毡阻尼珠（0.25x 柔化接触刚度与温和反弹恢复系数）
    case feltDamper = 5

    /// Identifiable 协议唯一材质索引键
    public var id: Int { rawValue }

    /// 面向工具提示与命令历史撤销标题的完整英文名称
    public var englishName: String {
        switch self {
        case .borosilicateGlass: return "Borosilicate Glass"
        case .tungstenCore: return "Tungsten Core"
        case .ghostDivider: return "Ghost Divider (2:1)"
        case .tripletFission: return "Triplet Fission"
        case .dipoleMagnet: return "Dipole Magnet"
        case .feltDamper: return "Felt Damper"
        }
    }

    /// 面向紧凑弹珠选择盘的零截断短标签（<= 8 字符）
    public var compactChipTitle: String {
        switch self {
        case .borosilicateGlass: return "Glass"
        case .tungstenCore: return "Tungsten"
        case .ghostDivider: return "Ghost /2"
        case .tripletFission: return "Triplet"
        case .dipoleMagnet: return "Dipole"
        case .feltDamper: return "Felt"
        }
    }

    /// 对应的 SF Symbols 光学特征图标
    public var symbolName: String {
        switch self {
        case .borosilicateGlass: return "circle.circle"
        case .tungstenCore: return "largecircle.fill.circle"
        case .ghostDivider: return "circle.dotted.circle"
        case .tripletFission: return "sparkles"
        case .dipoleMagnet: return "dot.radiowaves.left.and.right"
        case .feltDamper: return "circle.lefthalf.filled"
        }
    }

    /// 物理质量与声学特性微徽章
    public var acousticTraitSummary: String {
        switch self {
        case .borosilicateGlass: return "1.0x Mass · Crisp 1:1 Strike"
        case .tungstenCore: return "2.6x Mass · Heavy Bass Impulse"
        case .ghostDivider: return "0.8x Mass · Every 2nd Hit Sounds"
        case .tripletFission: return "1.1x Mass · Spawns Triplet Echoes"
        case .dipoleMagnet: return "1.4x Mass · Magnetic Repulsion"
        case .feltDamper: return "1.3x Mass · Warm Muted Mallet"
        }
    }
}

/// 【职责说明】：描述多边形旋转腔每条腔壁边的五态声学响应（含静音橡皮双虚线缓冲边与纯五度圈动态移调边）。
/// 【设计模式】：腔壁声学状态元数据枚举（Edge Acoustic State Descriptor）。
/// 【设计原则】：遵循单一职责原则（SRP），与底层 C++17 `EdgeAcousticMode` (`0..4`) 及 Metal 着色器完全一致。
public enum EdgeAcousticModeDescriptor: Int, CaseIterable, Codable, Sendable, Identifiable {
    /// 标准制琴基频谐振边
    case resonantBase = 0
    /// 高八度泛音谐振边（+1 Octave）
    case harmonicOctave = 1
    /// 纯五度音级叠加边（+3 Scale Degrees）
    case harmonicFifth = 2
    /// 静音橡皮休止缓冲边（物理弹性反弹但零模态发声、零 MIDI 输出）
    case mutedRubber = 3
    /// 全局动态根音五度圈移调触发边
    case rootTransposeTrigger = 4

    /// Identifiable 协议唯一模式键
    public var id: Int { rawValue }

    /// 面向 HUD 反馈横幅与撤销栈的完整英文名称
    public var englishTitle: String {
        switch self {
        case .resonantBase: return "Resonant Base Bar"
        case .harmonicOctave: return "Harmonic Octave (+8va)"
        case .harmonicFifth: return "Harmonic Fifth (+3 deg)"
        case .mutedRubber: return "Muted Rubber Rest Bumper"
        case .rootTransposeTrigger: return "Fifth-Circle Transpose Trigger"
        }
    }

    /// 面向紧凑状态胶囊的短铭牌
    public var shortBadge: String {
        switch self {
        case .resonantBase: return "BASE"
        case .harmonicOctave: return "+8VA"
        case .harmonicFifth: return "+5TH"
        case .mutedRubber: return "MUTE"
        case .rootTransposeTrigger: return "MOD 5TH"
        }
    }

    /// 循环步进至下一声学状态
    public var nextCycledMode: EdgeAcousticModeDescriptor {
        EdgeAcousticModeDescriptor(rawValue: (rawValue + 1) % Self.allCases.count) ?? .resonantBase
    }
}

/// 【职责说明】：定义外圈游标刻度环切向搓盘（Tangential Rim Scrubbing）松手后的锁相回归策略。
/// 【设计模式】：锁相行为枚举（Rim Scrub Phase-Lock Strategy Tag）。
/// 【设计原则】：遵循开闭原则（OCP），支持弹性回归当前 `BPM` 或按搓盘速度永久量化步进新 `BPM`。
public enum RimPhaseLockMode: String, CaseIterable, Codable, Sendable, Identifiable {
    /// 松手后阻尼衰减冲量，平滑锁相回归原定 `MasterTempoBpm`
    case elasticTempoReturn = "PHASE LOCK"
    /// 松手时将搓盘角速度增量量化折算为新的 `MasterTempoBpm` 并写入可撤销历史
    case tempoNudgeCommit = "TEMPO NUDGE"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：封装用户在舞台腔体内按住拖拽蓄力投射新弹珠时的实时瞄准矢量与马格努斯弧线预览状态。
/// 【设计模式】：手势瞬态预览值对象（Slingshot Launch Preview DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），预计算初速度与自旋弧线控制点后直接交给 Metal 着色器渲染，零 `View.body` 几何运算。
public struct SlingshotLaunchPreviewState: Sendable, Equatable {
    /// 投射起点归一化竞技场坐标 `[-1.1, +1.1]^2`
    public let anchorPoint: CGPoint
    /// 当前手指拖拽末端归一化坐标
    public let currentDragPoint: CGPoint
    /// 命中的目标旋转腔索引（`0..4`）
    public let targetRotorIndex: Int
    /// 预测初速度矢量
    public let launchVelocity: CGVector
    /// 由拖拽横向曲率激发的马格努斯初始自旋角速度（rad/s）
    public let inducedSpinRadPerSec: Float
}

/// 【职责说明】：提供从 C 桥接定长元组结构（`PolyArenaTelemetryFrameC`）安全解包转子数组、弹珠数组，并在领域层执行纯函数二维几何命中检测的数学工具集。
/// 【设计模式】：无状态空间几何拾取引擎（Stateless 2D Arena Hit-Test & Unpack Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `View.body` 零物理计算铁律，所有多边形边点到线段距离、弹珠拾取与外圈搓盘分区判定均在此纯函数中完成且 100% 可单测。
public enum ArenaHitTestGeometry {
    /// 外圈切向搓盘游标环的内径归一化阈值
    public static let outerScrubRingInnerRadius: Double = 0.84
    /// 外圈切向搓盘游标环的外径归一化阈值
    public static let outerScrubRingOuterRadius: Double = 1.16

    /// 【业务意图】：将视图屏幕像素坐标转换为正方形等比例归一化竞技场世界坐标（中心为 `(0, 0)`，半高/半宽内切圆对应 `±1.0`）。
    /// 【边界条件】：视图宽高非正时安全返回 `.zero`。
    /// 【副作用说明】：纯坐标仿射变换。
    public static func viewPointToNormalizedArena(
        location: CGPoint,
        viewportSize: CGSize
    ) -> CGPoint {
        let minDim = max(1.0, min(viewportSize.width, viewportSize.height))
        let scale = 2.16 / minDim
        let dx = (location.x - viewportSize.width * 0.5) * scale
        // Metal 与 C++ 竞技场坐标系以中心为原点、+Y 向下与 SwiftUI 触控屏幕一致以保证直觉命中零镜像误差
        let dy = (location.y - viewportSize.height * 0.5) * scale
        return CGPoint(x: dx, y: dy)
    }

    /// 【业务意图】：从 `PolyArenaTelemetryFrameC` 的 C 定长 5 元组无指针拷贝提取全部 5 个 `PolyRotorVisualC` 切片。
    /// 【边界条件】：固定长度 5，零堆越界风险。
    /// 【副作用说明】：纯值提取。
    public static func unpackRotors(from frame: PolyArenaTelemetryFrameC) -> [PolyRotorVisualC] {
        [frame.rotors.0, frame.rotors.1, frame.rotors.2, frame.rotors.3, frame.rotors.4]
    }

    /// 【业务意图】：从 `PolyArenaTelemetryFrameC` 的 C 定长 16 元组提取全部 16 槽 `PolyMarbleVisualC` 切片。
    /// 【边界条件】：固定长度 16。
    /// 【副作用说明】：纯值提取。
    public static func unpackMarbles(from frame: PolyArenaTelemetryFrameC) -> [PolyMarbleVisualC] {
        [
            frame.marbles.0, frame.marbles.1, frame.marbles.2, frame.marbles.3,
            frame.marbles.4, frame.marbles.5, frame.marbles.6, frame.marbles.7,
            frame.marbles.8, frame.marbles.9, frame.marbles.10, frame.marbles.11,
            frame.marbles.12, frame.marbles.13, frame.marbles.14, frame.marbles.15
        ]
    }

    /// 【业务意图】：读取指定 `PolyRotorVisualC` 在边索引 `edgeIndex` 处的声学模式枚举值。
    /// 【边界条件】：越界索引安全返回 `0`（`ResonantBase`）。
    /// 【副作用说明】：纯只读内存绑定访问。
    public static func readEdgeMode(of rotor: PolyRotorVisualC, edgeIndex: Int) -> Int {
        guard edgeIndex >= 0 && edgeIndex < 16 else { return 0 }
        return withUnsafeBytes(of: rotor.edgeModes) { rawBuf in
            Int(rawBuf.bindMemory(to: UInt8.self)[edgeIndex])
        }
    }

    /// 【业务意图】：读取指定 `PolyRotorVisualC` 在边索引 `edgeIndex` 处的撞壁一维驻波颤动能量包络 `[0.0, 1.0]`。
    /// 【边界条件】：越界索引安全返回 `0.0`。
    /// 【副作用说明】：纯只读内存访问。
    public static func readEdgeWaveEnergy(of rotor: PolyRotorVisualC, edgeIndex: Int) -> Float {
        guard edgeIndex >= 0 && edgeIndex < 16 else { return 0.0 }
        return withUnsafeBytes(of: rotor.edgeStandingWaveEnergy) { rawBuf in
            rawBuf.bindMemory(to: Float.self)[edgeIndex]
        }
    }

    /// 【业务意图】：计算单个激活旋转音腔在当前旋转角下的全部世界坐标闭合多边形顶点序列。
    /// 【边界条件】：`numSides < 3` 或 `isActive == 0` 时返回空数组；兼容正多边形与欧几里得异形星腔自定义顶点角。
    /// 【副作用说明】：纯几何三角计算。
    public static func computeWorldVertices(for rotor: PolyRotorVisualC) -> [CGPoint] {
        let count = Int(rotor.numSides)
        guard rotor.isActive != 0, count >= 3, count <= 16 else {
            return []
        }
        let customAngles: [Float] = withUnsafeBytes(of: rotor.customVertexAnglesRadians) { rawBuf in
            Array(rawBuf.bindMemory(to: Float.self))
        }

        let cx = Double(rotor.centerX)
        let cy = Double(rotor.centerY)
        let baseR = Double(rotor.circumradius)
        let rot = Double(rotor.rotationRadians)

        var pts: [CGPoint] = []
        pts.reserveCapacity(count)

        for idx in 0..<count {
            let localAngle: Double
            if rotor.isEuclideanCustom != 0 {
                localAngle = Double(customAngles[idx])
            } else {
                localAngle = (Double(idx) / Double(count)) * (2.0 * Double.pi) - 0.5 * Double.pi
            }
            let worldTheta = localAngle + rot
            pts.append(
                CGPoint(
                    x: cx + baseR * Foundation.cos(worldTheta),
                    y: cy + baseR * Foundation.sin(worldTheta)
                )
            )
        }
        return pts
    }

    /// 【业务意图】：判定归一化触控点是否落在舞台外围 72 齿游标切向搓盘环带内。
    /// 【边界条件】：`r in [0.84, 1.16]` 判定为外圈搓盘手势区。
    /// 【副作用说明】：纯标量范数判断。
    public static func isPointInOuterRimScrubZone(_ arenaPoint: CGPoint) -> Bool {
        let r = hypot(arenaPoint.x, arenaPoint.y)
        return r >= outerScrubRingInnerRadius && r <= outerScrubRingOuterRadius
    }

    /// 【业务意图】：在当前遥测帧中拾取距离双击坐标最近且在容差半径 `maxHitRadius` 内的活跃弹珠，同时返回其转子内相对序号 `slotWithinRotor` 供精确移除与撤销恢复。
    /// 【边界条件】：无弹珠落入拾取半径时返回 `nil`。
    /// 【副作用说明】：纯函数只读搜索。
    public static func hitTestActiveMarble(
        at arenaPoint: CGPoint,
        in frame: PolyArenaTelemetryFrameC,
        maxHitRadius: Double = 0.14
    ) -> (rotorIndex: Int, slotWithinRotor: Int, marble: PolyMarbleVisualC, distance: Double)? {
        let marbles = unpackMarbles(from: frame)
        var slotCounters = [Int](repeating: 0, count: 5)

        var bestMatch: (Int, Int, PolyMarbleVisualC, Double)?
        for m in marbles where m.isActive != 0 {
            let rIdx = min(max(Int(m.rotorIndex), 0), 4)
            let localSlot = slotCounters[rIdx]
            slotCounters[rIdx] += 1

            let dist = hypot(Double(m.posX) - arenaPoint.x, Double(m.posY) - arenaPoint.y)
            if dist <= maxHitRadius {
                if let currentBest = bestMatch {
                    if dist < currentBest.3 {
                        bestMatch = (rIdx, localSlot, m, dist)
                    }
                } else {
                    bestMatch = (rIdx, localSlot, m, dist)
                }
            }
        }
        return bestMatch
    }

    /// 【业务意图】：在当前遥测帧的全部活跃多边形腔壁中拾取距离单击坐标最近的边壁线段（用于五态声学响应循环切换）。
    /// 【边界条件】：点到线段垂距超出 `maxEdgeTolerance` 时返回 `nil`。
    /// 【副作用说明】：纯二维向量投影计算。
    public static func hitTestNearestPolygonEdge(
        at arenaPoint: CGPoint,
        in frame: PolyArenaTelemetryFrameC,
        maxEdgeTolerance: Double = 0.11
    ) -> (rotorIndex: Int, edgeIndex: Int, currentMode: EdgeAcousticModeDescriptor, distance: Double)? {
        let rotors = unpackRotors(from: frame)
        var best: (Int, Int, EdgeAcousticModeDescriptor, Double)?

        for (rIdx, rotor) in rotors.enumerated() where rotor.isActive != 0 {
            let verts = computeWorldVertices(for: rotor)
            guard verts.count >= 3 else { continue }

            for eIdx in 0..<verts.count {
                let pA = verts[eIdx]
                let pB = verts[(eIdx + 1) % verts.count]
                let dist = distanceFromPoint(arenaPoint, toSegmentA: pA, segmentB: pB)

                if dist <= maxEdgeTolerance {
                    if best == nil || dist < best!.3 {
                        let rawMode = readEdgeMode(of: rotor, edgeIndex: eIdx)
                        let desc = EdgeAcousticModeDescriptor(rawValue: rawMode % 5) ?? .resonantBase
                        best = (rIdx, eIdx, desc, dist)
                    }
                }
            }
        }
        return best
    }

    /// 【业务意图】：为弹弓划动投射起点匹配最合适的包裹旋转音腔（同心模式下优先命中包含该点的最内层活跃腔，行星模式下命中中心距最近且半径覆盖的齿轮腔）。
    /// 【边界条件】：若点落在所有腔外则安全吸附至距离最近的一个激活转子。
    /// 【副作用说明】：纯几何包含判定。
    public static func resolveContainingRotorForLaunch(
        at arenaPoint: CGPoint,
        in frame: PolyArenaTelemetryFrameC
    ) -> Int {
        let rotors = unpackRotors(from: frame)
        var bestContaining: (index: Int, radius: Double)?
        var nearestFallback: (index: Int, dist: Double) = (0, .greatestFiniteMagnitude)

        for (idx, rotor) in rotors.enumerated() where rotor.isActive != 0 && rotor.numSides >= 3 {
            let cx = Double(rotor.centerX)
            let cy = Double(rotor.centerY)
            let rad = max(0.08, Double(rotor.circumradius))
            let dist = hypot(arenaPoint.x - cx, arenaPoint.y - cy)

            if dist < nearestFallback.dist {
                nearestFallback = (idx, dist)
            }
            // 多边形内切半径保守系数 0.82 * circumradius
            if dist <= rad * 0.88 {
                if bestContaining == nil || rad < bestContaining!.radius {
                    bestContaining = (idx, rad)
                }
            }
        }
        return bestContaining?.index ?? nearestFallback.index
    }

    /// 【业务意图】：根据弹弓起止拖拽坐标与中途弧线侧偏角解算发射初速度矢量与马格努斯自旋角速度 `[-32, +32] rad/s`。
    /// 【边界条件】：极短微颤拖拽自动保底最小有效弹射速度，最大初速度钳位在 `2.45` 防止单步穿墙。
    /// 【副作用说明】：纯向量叉积与限幅运算。
    public static func computeSlingshotKinematics(
        anchor: CGPoint,
        release: CGPoint,
        midPointSample: CGPoint?
    ) -> (velocity: CGVector, spinRadPerSec: Float) {
        // 反向弹弓或正向划动均支持：顺着手指划动方向投射更符合触屏直觉
        let dx = release.x - anchor.x
        let dy = release.y - anchor.y
        let dragLen = hypot(dx, dy)

        guard dragLen > 1.0e-4 else {
            return (CGVector(dx: 0.55, dy: -0.38), 0.0)
        }

        let speed = min(max(dragLen * 3.10, 0.42), 2.45)
        let vx = (dx / dragLen) * speed
        let vy = (dy / dragLen) * speed

        // 利用轨迹中点相对起止连线的二维有向叉积曲率自然赋予弹珠左旋/右旋马格努斯自旋！
        var spin: Double = 0.0
        if let mid = midPointSample {
            let mx = mid.x - anchor.x
            let my = mid.y - anchor.y
            let signedCross = (dx * my - dy * mx) / max(0.05, dragLen)
            spin = min(max(signedCross * 115.0, -32.0), 32.0)
        }
        if abs(spin) < 1.5 {
            // 即使直线快速挥击也依据角动量切向偏置赋予微妙自旋生命力
            let tangential = (anchor.x * vy - anchor.y * vx) * 8.5
            spin = min(max(tangential, -24.0), 24.0)
        }

        return (CGVector(dx: vx, dy: vy), Float(spin))
    }

    private static func distanceFromPoint(_ p: CGPoint, toSegmentA a: CGPoint, segmentB b: CGPoint) -> Double {
        let abx = b.x - a.x
        let aby = b.y - a.y
        let lenSq = abx * abx + aby * aby
        guard lenSq > 1.0e-9 else {
            return hypot(p.x - a.x, p.y - a.y)
        }
        let apx = p.x - a.x
        let apy = p.y - a.y
        let t = min(max((apx * abx + apy * aby) / lenSq, 0.0), 1.0)
        let projX = a.x + t * abx
        let projY = a.y + t * aby
        return hypot(p.x - projX, p.y - projY)
    }
}
