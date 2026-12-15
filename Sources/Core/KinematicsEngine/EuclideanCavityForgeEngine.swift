import CoreGraphics
import Foundation

/// 【职责说明】：封装一次 Bjorklund 欧几里得异形/星形多边形锻造产出的闭合几何顶点、极角序列、外法线、包络面积与声学平均自由程蓝图。
/// 【设计模式】：不可变计算几何蓝图值对象（Euclidean Polygon Cavity Blueprint DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），保证所有法线均为单位长度（误差低于 `1e-6`）且多边形严格闭合无自交。
public struct EuclideanCavityBlueprint: Sendable, Equatable, Codable {
    /// 欧几里得脉冲顶点数 k（合法范围 `2...12`）
    public let pulses: Int
    /// 欧几里得相位步进总数 n（合法范围 `3...16`）
    public let steps: Int
    /// 相位旋转偏移步数
    public let phaseRotationSteps: Int
    /// 星形鞍点凹陷系数 `[0.0, 0.42]`
    public let starIndentation: Double
    /// 经典的 `E(k, n)` 二进制节奏项链记号（如 `"x . . x . . x ."`）
    public let binaryNecklaceNotation: String
    /// 布尔脉冲槽序列（长度等于 `steps`，供外环圆周步进刻度直接零计算绘制）
    public let stepPulseMask: [Bool]
    /// 顶点极角序列（弧度 `[0, 2*pi)`，按逆时针顺序排列）
    public let vertexAnglesRadians: [Double]
    /// 归一化局部顶点笛卡尔坐标序列（逆时针 CCW 排列）
    public let vertices: [CGPoint]
    /// 对应每条有向边的单位外法线序列（模长严格等于 `1.0`）
    public let outwardUnitNormals: [CGVector]
    /// 相邻脉冲之间的步进间隔整数向量（如 `E(3, 8)` 为 `[3, 3, 2]`）
    public let interOnsetStepIntervals: [Int]
    /// 鞋带公式计算的归一化腔体内包络面积
    public let enclosedArea: Double
    /// 比林斯利（Billingsley）声学台球平均自由程估算值 `lambda = pi * Area / Perimeter`
    public let billiardMeanFreePath: Double
}

/// 【职责说明】：定量检验欧几里得异形谐振腔是否满足闭合性、逆时针定向、零非相邻边自交与单位外法线精度的计算几何审计报告。
/// 【设计模式】：几何不变量校验报告值对象（Computational Geometry Invariant Audit DTO）。
/// 【设计原则】：遵循可证伪验证原则，供实时锻造台与自动化测试直接断言 `< 1e-6` 法线精度与零自交约束。
public struct EuclideanGeometryAuditReport: Sendable, Equatable {
    /// 首尾闭合向量残差（严格为 `0.0`）
    public let closureResidual: Double
    /// 所有有向边外法线模长偏离 `1.0` 的最大绝对误差（门禁 `< 1.0e-6`）
    public let maxUnitNormalNormError: Double
    /// 是否不存在任何非相邻边线段自交或退化重叠
    public let isSimpleNonSelfIntersecting: Bool
    /// 鞋带公式有向面积是否为严格正值（逆时针 CCW 定向）
    public let isCounterClockwisePositiveArea: Bool
    /// 最长腔壁与最短腔壁的长度摇摆比（`1.0` 为正多边形，`> 1.0` 形成天然非对称切分摇摆）
    public let edgeLengthAsymmetryRatio: Double
}

/// 【职责说明】：收录世界传统打击乐与精密钟表擒纵机构中经典的欧几里得节奏项链预设条目。
/// 【设计模式】：领域图鉴元数据值对象（World Euclidean Necklace Archetype DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），全部采用 100% 纯英文音乐学命名与物理律动说明。
public struct EuclideanNecklaceArchetype: Sendable, Equatable, Identifiable {
    /// 唯一稳定标识符
    public let id: String
    /// 英文短铭牌标题
    public let englishTitle: String
    /// 节奏文化或钟表机械溯源短注
    public let provenanceSubtitle: String
    /// 欧几里得脉冲数 `k`（`2...12`）
    public let pulses: Int
    /// 欧几里得总步数 `n`（`3...16`）
    public let steps: Int
    /// 默认相位旋转偏移
    public let defaultRotation: Int
    /// 推荐星形凹陷度 `[0.0, 0.42]`
    public let recommendedStarIndentation: Double
}

/// 【职责说明】：实现 Bjorklund / Bresenham 欧几里得最大均匀度节奏序列生成、支持 `k in [2, 12]` 与 `n in [3, 16]` 的非自交异形/星形腔体顶点锻造、线段零自交拓扑审计与声学台球平均自由程求解引擎。
/// 【设计模式】：纯函数计算几何锻造器（Stateless Computational Geometry Forge）。
/// 【设计原则】：遵循单一职责原则（SRP）与可证伪几何不变量原则，当脉冲数不足 2 或步数不足 3 时显式抛出 `PolyBoxError.degeneratePolygonGeometry`。
public enum EuclideanCavityForgeEngine {
    /// 10 套经典世界欧几里得项链与钟表异形擒纵腔原型图鉴
    public static let curatedArchetypes: [EuclideanNecklaceArchetype] = [
        EuclideanNecklaceArchetype(
            id: "euc-2-5-bipolar-aksak",
            englishTitle: "E(2,5) Bipolar Lens",
            provenanceSubtitle: "Asymmetric 2+3 quintuple pendulum escapement",
            pulses: 2,
            steps: 5,
            defaultRotation: 0,
            recommendedStarIndentation: 0.30
        ),
        EuclideanNecklaceArchetype(
            id: "euc-3-8-cuban-tresillo",
            englishTitle: "E(3,8) Tresillo",
            provenanceSubtitle: "Habanera 3+3+2 maximal-evenness tri-cavity",
            pulses: 3,
            steps: 8,
            defaultRotation: 0,
            recommendedStarIndentation: 0.00
        ),
        EuclideanNecklaceArchetype(
            id: "euc-4-9-balkan-aksak",
            englishTitle: "E(4,9) Aksak Quad",
            provenanceSubtitle: "Anatolian 2+2+2+3 limping quadrilateral wheel",
            pulses: 4,
            steps: 9,
            defaultRotation: 1,
            recommendedStarIndentation: 0.16
        ),
        EuclideanNecklaceArchetype(
            id: "euc-5-8-cinquillo-star",
            englishTitle: "E(5,8) Cinquillo",
            provenanceSubtitle: "Five-pulse 2+1+2+1+2 star resonator shell",
            pulses: 5,
            steps: 8,
            defaultRotation: 0,
            recommendedStarIndentation: 0.24
        ),
        EuclideanNecklaceArchetype(
            id: "euc-5-12-arabian-aghar",
            englishTitle: "E(5,12) York-Samai",
            provenanceSubtitle: "12-step 3+2+3+2+2 classical horological chime",
            pulses: 5,
            steps: 12,
            defaultRotation: 0,
            recommendedStarIndentation: 0.18
        ),
        EuclideanNecklaceArchetype(
            id: "euc-5-16-bossa-clave",
            englishTitle: "E(5,16) Bossa Clave",
            provenanceSubtitle: "16-slot 3+3+4+3+3 syncopated billiard polygon",
            pulses: 5,
            steps: 16,
            defaultRotation: 2,
            recommendedStarIndentation: 0.12
        ),
        EuclideanNecklaceArchetype(
            id: "euc-7-12-west-african-bell",
            englishTitle: "E(7,12) Ashanti Bell",
            provenanceSubtitle: "Standard 12/8 seven-stroke diatonic iron bell",
            pulses: 7,
            steps: 12,
            defaultRotation: 0,
            recommendedStarIndentation: 0.20
        ),
        EuclideanNecklaceArchetype(
            id: "euc-7-16-samba-heptagon",
            englishTitle: "E(7,16) Tamborim",
            provenanceSubtitle: "High-density 7-against-16 heptagonal star ring",
            pulses: 7,
            steps: 16,
            defaultRotation: 1,
            recommendedStarIndentation: 0.22
        ),
        EuclideanNecklaceArchetype(
            id: "euc-9-16-central-african",
            englishTitle: "E(9,16) Ngbaka Nine",
            provenanceSubtitle: "Nine-pulse interlocking polyrhythmic gear rim",
            pulses: 9,
            steps: 16,
            defaultRotation: 0,
            recommendedStarIndentation: 0.00
        ),
        EuclideanNecklaceArchetype(
            id: "euc-11-16-chronometer-crown",
            englishTitle: "E(11,16) Crown Wheel",
            provenanceSubtitle: "Eleven-tooth prime horological escapement crown",
            pulses: 11,
            steps: 16,
            defaultRotation: 0,
            recommendedStarIndentation: 0.00
        )
    ]

    /// 【业务意图】：生成脉冲数为 `pulses`（`2...12`）、总步数为 `steps`（`3...16`）、带相位旋转 `rotationSteps` 的欧几里得最大均匀布尔脉冲项链。
    /// 【边界条件】：`pulses < 2` 或 `steps < 3` 时显式抛出 `PolyBoxError.degeneratePolygonGeometry`；`pulses >= steps` 时全槽填 `true`。
    /// 【副作用说明】：纯函数无状态计算。
    public static func generateBjorklundNecklace(
        pulses: Int,
        steps: Int,
        rotationSteps: Int = 0
    ) throws -> [Bool] {
        guard steps >= 3, pulses >= 2 else {
            throw PolyBoxError.degeneratePolygonGeometry(vertexCount: pulses, minimumRequired: 2)
        }
        let clampedSteps = min(steps, 32)
        let clampedPulses = min(pulses, clampedSteps)

        var rawPattern = [Bool](repeating: false, count: clampedSteps)
        var bucket = 0
        for s in 0..<clampedSteps {
            bucket += clampedPulses
            if bucket >= clampedSteps {
                bucket -= clampedSteps
                rawPattern[s] = true
            }
        }

        let shift = ((rotationSteps % clampedSteps) + clampedSteps) % clampedSteps
        guard shift != 0 else {
            return rawPattern
        }
        return (0..<clampedSteps).map { idx in
            rawPattern[(idx - shift + clampedSteps) % clampedSteps]
        }
    }

    /// 【业务意图】：根据欧几里得脉冲参数 `k in [2, 12]`、步数 `n in [3, 16]` 与星形凹陷系数锻造完整闭合无自交异形谐振腔几何蓝图。
    /// 【边界条件】：`pulses < 2` 或 `steps < 3` 时抛出 `PolyBoxError.degeneratePolygonGeometry`；当 `k == 2` 时自动插入横向收腰鞍点晋升为闭合四边双极菱形/星腔（与底层 C++17 `PolygonCavityGeometry` 严格 1:1 对齐）。
    /// 【副作用说明】：纯函数计算几何生成。
    public static func forgeCavityBlueprint(
        pulses: Int,
        steps: Int,
        phaseRotationSteps: Int = 0,
        starIndentation: Double = 0.0,
        circumradius: Double = 0.82
    ) throws -> EuclideanCavityBlueprint {
        guard steps >= 3, pulses >= 2 else {
            throw PolyBoxError.degeneratePolygonGeometry(vertexCount: pulses, minimumRequired: 2)
        }
        let safeSteps = min(max(steps, 3), 16)
        let safePulses = min(max(pulses, 2), min(12, safeSteps))
        let safeIndent = starIndentation.isFinite ? min(max(starIndentation, 0.0), 0.42) : 0.0
        let safeRadius = circumradius.isFinite ? min(max(circumradius, 0.15), 1.0) : 0.82

        let necklace = try generateBjorklundNecklace(
            pulses: safePulses,
            steps: safeSteps,
            rotationSteps: phaseRotationSteps
        )

        var activeIndices: [Int] = []
        for (idx, bit) in necklace.enumerated() where bit {
            activeIndices.append(idx)
        }
        guard activeIndices.count >= 2 else {
            throw PolyBoxError.degeneratePolygonGeometry(vertexCount: activeIndices.count, minimumRequired: 2)
        }

        // 计算相邻脉冲之间的步进间隔整数序列
        var ioiIntervals: [Int] = []
        ioiIntervals.reserveCapacity(activeIndices.count)
        for i in 0..<activeIndices.count {
            let curr = activeIndices[i]
            let next = activeIndices[(i + 1) % activeIndices.count]
            let gap = next > curr ? (next - curr) : (safeSteps - curr + next)
            ioiIntervals.append(gap)
        }

        let notation = necklace.map { $0 ? "x" : "." }.joined(separator: " ")

        var polarVertices: [(angle: Double, radius: Double)] = []
        if activeIndices.count == 2 {
            // 双脉冲 E(2, n)：在两个主脉冲顶点之间插入一对横向收腰鞍点构成非退化四边双极菱形/星形腔
            let waistIndent = max(0.28, safeIndent)
            let a0 = (Double(activeIndices[0]) / Double(safeSteps)) * 2.0 * Double.pi
            var a1 = (Double(activeIndices[1]) / Double(safeSteps)) * 2.0 * Double.pi
            if a1 <= a0 {
                a1 += 2.0 * Double.pi
            }
            let mid01 = Self.wrapTwoPi(0.5 * (a0 + a1))
            let mid10 = Self.wrapTwoPi(0.5 * (a1 + a0 + 2.0 * Double.pi))
            polarVertices.append((Self.wrapTwoPi(a0), safeRadius))
            polarVertices.append((mid01, safeRadius * (1.0 - waistIndent)))
            polarVertices.append((Self.wrapTwoPi(a1), safeRadius))
            polarVertices.append((mid10, safeRadius * (1.0 - waistIndent)))
        } else if safeIndent <= 0.005 {
            for slot in activeIndices {
                let theta = (Double(slot) / Double(safeSteps)) * 2.0 * Double.pi
                polarVertices.append((theta, safeRadius))
            }
        } else {
            let maxPairs = min(activeIndices.count, 8)
            for i in 0..<maxPairs {
                let a0 = (Double(activeIndices[i]) / Double(safeSteps)) * 2.0 * Double.pi
                var a1 = (Double(activeIndices[(i + 1) % maxPairs]) / Double(safeSteps)) * 2.0 * Double.pi
                if a1 <= a0 {
                    a1 += 2.0 * Double.pi
                }
                let midAngle = Self.wrapTwoPi(0.5 * (a0 + a1))
                polarVertices.append((Self.wrapTwoPi(a0), safeRadius))
                polarVertices.append((midAngle, safeRadius * (1.0 - safeIndent)))
            }
        }

        let angles: [Double] = polarVertices.map(\.angle)
        let cartesian: [CGPoint] = polarVertices.map { item in
            CGPoint(
                x: item.radius * Foundation.cos(item.angle),
                y: item.radius * Foundation.sin(item.angle)
            )
        }

        var normals: [CGVector] = []
        normals.reserveCapacity(cartesian.count)
        var perimeter = 0.0
        var shoelaceTwiceArea = 0.0

        for i in 0..<cartesian.count {
            let p0 = cartesian[i]
            let p1 = cartesian[(i + 1) % cartesian.count]
            let dx = Double(p1.x - p0.x)
            let dy = Double(p1.y - p0.y)
            let edgeLen = max(1.0e-12, (dx * dx + dy * dy).squareRoot())
            perimeter += edgeLen
            shoelaceTwiceArea += Double(p0.x * p1.y - p1.x * p0.y)

            // 逆时针（CCW）有向边右侧单位外法线 (dy / L, -dx / L)
            normals.append(CGVector(dx: dy / edgeLen, dy: -dx / edgeLen))
        }

        let area = 0.5 * abs(shoelaceTwiceArea)
        let meanFreePath = perimeter > 1.0e-6 ? (Double.pi * area / perimeter) : 0.0

        return EuclideanCavityBlueprint(
            pulses: safePulses,
            steps: safeSteps,
            phaseRotationSteps: phaseRotationSteps,
            starIndentation: safeIndent,
            binaryNecklaceNotation: notation,
            stepPulseMask: necklace,
            vertexAnglesRadians: angles,
            vertices: cartesian,
            outwardUnitNormals: normals,
            interOnsetStepIntervals: ioiIntervals,
            enclosedArea: area,
            billiardMeanFreePath: meanFreePath
        )
    }

    /// 【业务意图】：对已锻造的欧几里得腔体蓝图执行完整计算几何拓扑审计（检验闭合性、逆时针面积、非相邻边零自交与单位外法线 `< 1e-6` 精度）。
    /// 【边界条件】：顶点数少于 3 时直接判定为非简单多边形。
    /// 【副作用说明】：纯只读几何审计计算。
    public static func auditBlueprintGeometry(_ blueprint: EuclideanCavityBlueprint) -> EuclideanGeometryAuditReport {
        let verts = blueprint.vertices
        let n = verts.count
        guard n >= 3 && blueprint.outwardUnitNormals.count == n else {
            return EuclideanGeometryAuditReport(
                closureResidual: 1.0,
                maxUnitNormalNormError: 1.0,
                isSimpleNonSelfIntersecting: false,
                isCounterClockwisePositiveArea: false,
                edgeLengthAsymmetryRatio: 1.0
            )
        }

        var edgeVecSumX = 0.0
        var edgeVecSumY = 0.0
        var maxNormalErr = 0.0
        var signedTwiceArea = 0.0
        var minLen = Double.greatestFiniteMagnitude
        var maxLen = 0.0

        for i in 0..<n {
            let p0 = verts[i]
            let p1 = verts[(i + 1) % n]
            let dx = Double(p1.x - p0.x)
            let dy = Double(p1.y - p0.y)
            edgeVecSumX += dx
            edgeVecSumY += dy
            let len = (dx * dx + dy * dy).squareRoot()
            minLen = min(minLen, len)
            maxLen = max(maxLen, len)
            signedTwiceArea += Double(p0.x * p1.y - p1.x * p0.y)

            let normal = blueprint.outwardUnitNormals[i]
            let normLen = hypot(Double(normal.dx), Double(normal.dy))
            maxNormalErr = max(maxNormalErr, abs(normLen - 1.0))
        }

        // O(E^2) 全对非相邻有向边线段相交检测
        var hasSelfIntersection = (minLen < 1.0e-7)
        if !hasSelfIntersection && n >= 4 {
            for i in 0..<(n - 2) {
                let a0 = verts[i]
                let a1 = verts[(i + 1) % n]
                for j in (i + 2)..<n {
                    // 首边 (0) 与末边 (n-1) 共享顶点 0，属于相邻边跳过
                    if i == 0 && j == (n - 1) {
                        continue
                    }
                    let b0 = verts[j]
                    let b1 = verts[(j + 1) % n]
                    if segmentsIntersect(a0, a1, b0, b1) {
                        hasSelfIntersection = true
                        break
                    }
                }
                if hasSelfIntersection { break }
            }
        }

        let closureResidual = hypot(edgeVecSumX, edgeVecSumY)
        let asymmetry = minLen > 1.0e-9 ? (maxLen / minLen) : 1.0

        return EuclideanGeometryAuditReport(
            closureResidual: closureResidual,
            maxUnitNormalNormError: maxNormalErr,
            isSimpleNonSelfIntersecting: !hasSelfIntersection,
            isCounterClockwisePositiveArea: signedTwiceArea > 1.0e-6,
            edgeLengthAsymmetryRatio: asymmetry
        )
    }

    private static func wrapTwoPi(_ angle: Double) -> Double {
        let twoPi = 2.0 * Double.pi
        var r = angle.truncatingRemainder(dividingBy: twoPi)
        if r < 0.0 {
            r += twoPi
        }
        return r
    }

    private static func cross2D(_ o: CGPoint, _ a: CGPoint, _ b: CGPoint) -> Double {
        Double(a.x - o.x) * Double(b.y - o.y) - Double(a.y - o.y) * Double(b.x - o.x)
    }

    private static func pointOnSegment(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint) -> Bool {
        let eps = 1.0e-9
        return Double(p.x) >= min(Double(a.x), Double(b.x)) - eps &&
               Double(p.x) <= max(Double(a.x), Double(b.x)) + eps &&
               Double(p.y) >= min(Double(a.y), Double(b.y)) - eps &&
               Double(p.y) <= max(Double(a.y), Double(b.y)) + eps
    }

    private static func segmentsIntersect(_ a0: CGPoint, _ a1: CGPoint, _ b0: CGPoint, _ b1: CGPoint) -> Bool {
        let eps = 1.0e-9
        let d1 = cross2D(b0, b1, a0)
        let d2 = cross2D(b0, b1, a1)
        let d3 = cross2D(a0, a1, b0)
        let d4 = cross2D(a0, a1, b1)

        if ((d1 > eps && d2 < -eps) || (d1 < -eps && d2 > eps)) &&
           ((d3 > eps && d4 < -eps) || (d3 < -eps && d4 > eps)) {
            return true
        }
        if abs(d1) <= eps && pointOnSegment(a0, b0, b1) { return true }
        if abs(d2) <= eps && pointOnSegment(a1, b0, b1) { return true }
        if abs(d3) <= eps && pointOnSegment(b0, a0, a1) { return true }
        if abs(d4) <= eps && pointOnSegment(b1, a0, a1) { return true }
        return false
    }
}
