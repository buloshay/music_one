import CoreGraphics
import Foundation

/// 【职责说明】：描述二维克拉尼（Chladni）驻波沙纹图中的单条零振幅等值节线几何线段。
/// 【设计模式】：不可变二维矢量图元值对象（2D Iso-Contour Segment Primitive）。
/// 【设计原则】：遵循单一职责原则（SRP），所有端点均严格归一化于 `[0, 1] x [0, 1]` 板域内，供 SwiftUI Canvas 直接绘制。
public struct ChladniNodalSegment: Sendable, Equatable, Codable {
    /// 线段起点归一化横坐标 [0.0, 1.0]
    public let startX: Double
    /// 线段起点归一化纵坐标 [0.0, 1.0]
    public let startY: Double
    /// 线段终点归一化横坐标 [0.0, 1.0]
    public let endX: Double
    /// 线段终点归一化纵坐标 [0.0, 1.0]
    public let endY: Double

    /// 【业务意图】：构造一条经过边界钳位的归一化节线线段。
    /// 【边界条件】：所有坐标强制处于 [0.0, 1.0] 闭区间。
    /// 【副作用说明】：纯值初始化。
    public init(startX: Double, startY: Double, endX: Double, endY: Double) {
        self.startX = min(max(startX, 0.0), 1.0)
        self.startY = min(max(startY, 0.0), 1.0)
        self.endX = min(max(endX, 0.0), 1.0)
        self.endY = min(max(endY, 0.0), 1.0)
    }

    /// 线段中点坐标
    public var midpoint: CGPoint {
        CGPoint(x: 0.5 * (startX + endX), y: 0.5 * (startY + endY))
    }

    /// 【业务意图】：计算目标坐标投影到当前节线线段上的精确最近垂足点（使节线吸附精度达到 `< 1e-4`）。
    /// 【边界条件】：退化零长线段安全返回起点。
    /// 【副作用说明】：纯二维向量投影计算。
    public func closestPoint(to target: CGPoint) -> CGPoint {
        let abX = endX - startX
        let abY = endY - startY
        let lenSq = abX * abX + abY * abY
        guard lenSq > 1.0e-12 else {
            return CGPoint(x: startX, y: startY)
        }
        let apX = Double(target.x) - startX
        let apY = Double(target.y) - startY
        let t = min(max((apX * abX + apY * abY) / lenSq, 0.0), 1.0)
        return CGPoint(x: startX + t * abX, y: startY + t * abY)
    }
}

/// 【职责说明】：封装一次二维克拉尼驻波节线求解产出的完整等值线段集合、波节密度与敲击点局部振幅指标。
/// 【设计模式】：预计算图形快照值对象（Precomputed Chladni Pattern Snapshot）。
/// 【设计原则】：遵循单一职责原则（SRP），确保 `ChladniNodalPlateCanvas` 绘制期无需运行任何网格求值或等值线追踪。
public struct ChladniPatternSnapshot: Sendable, Equatable, Codable {
    /// 波数阶次标识（如 "(2, 1) Plate Eigenmode" 或 "Circular Bessel (1, 1)"）
    public let modeFormulaLabel: String
    /// 网格分辨率 N（采样点为 (N+1) x (N+1)）
    public let gridResolution: Int
    /// Marching Squares 提取出的全部零振幅等值节线线段
    public let nodalSegments: [ChladniNodalSegment]
    /// 当前敲击点处的归一化绝对振型位移 [0.0, 1.0]（越接近 0 表示敲在沙纹节线上，该模态被强烈消隐）
    public let amplitudeAtStrikePoint: Double
    /// 当前拾音点处的归一化绝对振型位移 [0.0, 1.0]
    public let amplitudeAtPickupPoint: Double
}

/// 【职责说明】：在二维网格上求解自由梁、正交各向异性薄板及贝塞尔圆膜的驻波本征位移场，并用带鞍点消歧的 Marching Squares 提取克拉尼节线。
/// 【设计模式】：纯函数科学计算几何求解器（Marching-Squares Iso-Contour Solver）。
/// 【设计原则】：遵循单一职责原则（SRP）与数值确定性原则，与底层 C++17 `ContinuumEigenModeSolver` 严格共享特征根与节点零位。
public enum ChladniNodalFieldSolver {
    /// 与底层 C++17 `kFreeBeamBetaRoots` 完全一致的两端自由欧拉-伯努利梁前 8 阶超越特征根
    private static let freeBeamBetaRoots: [Double] = [
        4.73004074, 7.85320462, 10.99560784, 14.13716549,
        17.27875966, 20.42035225, 23.56194490, 26.70353756
    ]

    /// 与底层 C++17 `kModePairs` 完全一致的正交各向异性薄板前 8 阶模态波数对 `(mx, ny)`
    private static let plateModePairs: [(mx: Int, ny: Int)] = [
        (1, 1), (2, 1), (1, 2), (2, 2),
        (3, 1), (1, 3), (3, 2), (2, 3)
    ]

    /// 与底层 C++17 `kCircularMembraneRoots` 完全一致的贝塞尔圆膜前 8 阶特征根 `(azimuthalM, radialN, jRoot)`
    private static let circularBesselRoots: [(m: Int, n: Int, root: Double)] = [
        (0, 1, 2.40482556),
        (1, 1, 3.83170597),
        (2, 1, 5.13562230),
        (0, 2, 5.52007811),
        (3, 1, 6.38016190),
        (1, 2, 7.01558667),
        (4, 1, 7.58834243),
        (2, 2, 8.41724414)
    ]

    /// 【业务意图】：按与底层 C++17 `ContinuumEigenModeSolver` 1:1 对应的 8 阶本征模态序号（`partialIndex` `0..7`）预计算内部零振幅克拉尼节线场（使画布沙纹节线与音频核/瀑布谱的 `> 35 dB` 节点抑制位置分毫不差）。
    /// 【边界条件】：在薄板边界 `[0.04, 0.96]` 内搜索内部节线，避免敲击准星被误吸附到简支固定外框上；`gridResolution` 钳位在 `[24, 96]`。
    /// 【副作用说明】：纯函数无状态计算。
    public static func solveEigenModePattern(
        bodyKindRaw: Int,
        partialIndex: Int,
        youngsModulusNormalized: Double = 0.68,
        aspectOrTension: Double = 1.38,
        strikePoint: CGPoint = CGPoint(x: 0.31, y: 0.43),
        pickupPoint: CGPoint = CGPoint(x: 0.27, y: 0.69),
        gridResolution: Int = 56
    ) -> ChladniPatternSnapshot {
        let res = min(max(gridResolution, 24), 96)
        let pIdx = min(max(partialIndex, 0), 7)
        let kind = min(max(bodyKindRaw, 0), 2)
        let sideCount = res + 1

        var field = [Double](repeating: 0.0, count: sideCount * sideCount)
        var peakAbs = 1.0e-6

        for row in 0..<sideCount {
            let y = Double(row) / Double(res)
            for col in 0..<sideCount {
                let x = Double(col) / Double(res)
                let val = evaluateEngineEigenDisplacement(
                    bodyKindRaw: kind,
                    partialIndex: pIdx,
                    modulus: youngsModulusNormalized,
                    aspect: aspectOrTension,
                    x: x,
                    y: y
                )
                field[row * sideCount + col] = val
                peakAbs = max(peakAbs, abs(val))
            }
        }

        let rawSegments = extractZeroContours(
            field: field,
            resolution: res,
            isCircularDomain: kind == 2
        )
        // 剔除紧贴 `[0, 1]` 简支外框边缘 1.5% 内的边界退化零线，只保留真实内部驻波节线
        let interiorSegments = rawSegments.filter { seg in
            let mid = seg.midpoint
            if kind == 1 {
                return mid.x > 0.03 && mid.x < 0.97 && mid.y > 0.03 && mid.y < 0.97
            }
            return true
        }

        let sx = min(max(Double(strikePoint.x), 0.05), 0.95)
        let sy = min(max(Double(strikePoint.y), 0.05), 0.95)
        let px = min(max(Double(pickupPoint.x), 0.05), 0.95)
        let py = min(max(Double(pickupPoint.y), 0.05), 0.95)

        let strikeAmp = abs(
            evaluateEngineEigenDisplacement(
                bodyKindRaw: kind,
                partialIndex: pIdx,
                modulus: youngsModulusNormalized,
                aspect: aspectOrTension,
                x: sx,
                y: sy
            )
        ) / peakAbs

        let pickupAmp = abs(
            evaluateEngineEigenDisplacement(
                bodyKindRaw: kind,
                partialIndex: pIdx,
                modulus: youngsModulusNormalized,
                aspect: aspectOrTension,
                x: px,
                y: py
            )
        ) / peakAbs

        return ChladniPatternSnapshot(
            modeFormulaLabel: eigenModeTitle(bodyKindRaw: kind, partialIndex: pIdx),
            gridResolution: res,
            nodalSegments: interiorSegments,
            amplitudeAtStrikePoint: min(max(strikeAmp, 0.0), 1.0),
            amplitudeAtPickupPoint: min(max(pickupAmp, 0.0), 1.0)
        )
    }

    /// 【业务意图】：针对给定谐振体类别、广义模态波数对 `(m, n)` 与耦合对称权重提取二维克拉尼零振幅节线图。
    /// 【边界条件】：gridResolution 自动钳位在 `[16, 96]`。
    /// 【副作用说明】：纯函数无状态计算。
    public static func solvePattern(
        bodyKindRaw: Int,
        modeM: Int,
        modeN: Int,
        chladniCouplingSign: Double = -1.0,
        anisotropyDetune: Double = 0.0,
        strikePoint: CGPoint = CGPoint(x: 0.31, y: 0.43),
        pickupPoint: CGPoint = CGPoint(x: 0.21, y: 0.29),
        gridResolution: Int = 48
    ) -> ChladniPatternSnapshot {
        let res = min(max(gridResolution, 16), 96)
        let safeM = min(max(modeM, 1), 8)
        let safeN = min(max(modeN, 1), 8)
        let signFactor = chladniCouplingSign >= 0.0 ? 1.0 : -1.0
        let blend = min(max(1.0 - abs(anisotropyDetune) * 0.55, 0.0), 1.0)

        let sideCount = res + 1
        var field = [Double](repeating: 0.0, count: sideCount * sideCount)
        var peakAbs = 1.0e-6

        for row in 0..<sideCount {
            let y = Double(row) / Double(res)
            for col in 0..<sideCount {
                let x = Double(col) / Double(res)
                let val = evaluateClassicChladniSuperposition(
                    bodyKindRaw: bodyKindRaw,
                    m: safeM,
                    n: safeN,
                    couplingWeight: signFactor * blend,
                    x: x,
                    y: y
                )
                field[row * sideCount + col] = val
                peakAbs = max(peakAbs, abs(val))
            }
        }

        let segments = extractZeroContours(field: field, resolution: res, isCircularDomain: bodyKindRaw == 2)
        let strikeAmp = abs(
            evaluateClassicChladniSuperposition(
                bodyKindRaw: bodyKindRaw,
                m: safeM,
                n: safeN,
                couplingWeight: signFactor * blend,
                x: min(max(Double(strikePoint.x), 0.0), 1.0),
                y: min(max(Double(strikePoint.y), 0.0), 1.0)
            )
        ) / peakAbs

        let pickupAmp = abs(
            evaluateClassicChladniSuperposition(
                bodyKindRaw: bodyKindRaw,
                m: safeM,
                n: safeN,
                couplingWeight: signFactor * blend,
                x: min(max(Double(pickupPoint.x), 0.0), 1.0),
                y: min(max(Double(pickupPoint.y), 0.0), 1.0)
            )
        ) / peakAbs

        let formula: String
        switch bodyKindRaw {
        case 0:
            formula = "Free Beam Mode \(safeM)"
        case 2:
            formula = "Bessel Membrane (\(max(0, safeM - 1)), \(safeN))"
        default:
            let op = signFactor >= 0 ? "+" : "-"
            formula = "Chladni Plate (\(safeM), \(safeN)) \(op) (\(safeN), \(safeM))"
        }

        return ChladniPatternSnapshot(
            modeFormulaLabel: formula,
            gridResolution: res,
            nodalSegments: segments,
            amplitudeAtStrikePoint: min(max(strikeAmp, 0.0), 1.0),
            amplitudeAtPickupPoint: min(max(pickupAmp, 0.0), 1.0)
        )
    }

    /// 【业务意图】：在已提取的克拉尼节线集合中搜索距离目标坐标最近的精确垂足吸附坐标（限制在引擎合法敲击域 `[0.06, 0.94]^2` 内）。
    /// 【边界条件】：若当前基频模态无内部节线（如薄板 (1,1) 基频或圆膜 (0,1) 基频），安全返回原输入坐标。
    /// 【副作用说明】：纯几何线段垂足查询。
    public static func nearestPointOnNodalLines(to target: CGPoint, in snapshot: ChladniPatternSnapshot) -> CGPoint {
        guard !snapshot.nodalSegments.isEmpty else {
            return target
        }
        var bestPoint = target
        var bestDistSq = Double.greatestFiniteMagnitude
        let tx = Double(target.x)
        let ty = Double(target.y)

        for seg in snapshot.nodalSegments {
            let proj = seg.closestPoint(to: target)
            // 保证吸附点位于合法引擎内部敲击域 [0.06, 0.94]^2
            guard proj.x >= 0.06, proj.x <= 0.94, proj.y >= 0.06, proj.y <= 0.94 else {
                continue
            }
            let dx = Double(proj.x) - tx
            let dy = Double(proj.y) - ty
            let d2 = dx * dx + dy * dy
            if d2 < bestDistSq {
                bestDistSq = d2
                bestPoint = proj
            }
        }
        return bestDistSq.isFinite ? bestPoint : target
    }

    /// 【业务意图】：返回指定谐振体与泛音阶次（`0..7`）的标准物理声学公式英文标题。
    /// 【边界条件】：索引越界自动钳位。
    /// 【副作用说明】：纯字符串格式化。
    public static func eigenModeTitle(bodyKindRaw: Int, partialIndex: Int) -> String {
        let p = min(max(partialIndex, 0), 7)
        switch bodyKindRaw {
        case 0:
            let sym = (p % 2 == 0) ? "Symmetric" : "Antisymmetric"
            return "Free-Bar Bending M\(p + 1) (\(sym))"
        case 2:
            let root = circularBesselRoots[p]
            return "Bessel Shell (\(root.m), \(root.n)) · j=\(String(format: "%.2f", root.root))"
        default:
            let pair = plateModePairs[p]
            return "Kirchhoff Plate (\(pair.mx), \(pair.ny))"
        }
    }

    private static func evaluateEngineEigenDisplacement(
        bodyKindRaw: Int,
        partialIndex: Int,
        modulus: Double,
        aspect: Double,
        x: Double,
        y: Double
    ) -> Double {
        let p = min(max(partialIndex, 0), 7)
        switch bodyKindRaw {
        case 0:
            let beta = freeBeamBetaRoots[p]
            let xi = min(max(x, 0.02), 0.98) - 0.5
            let halfB = 0.5 * beta
            let eta = y - 0.5
            let anticlastic = 1.0 - 0.14 * eta * eta
            if (p % 2) == 0 {
                let ratio = Foundation.cos(halfB) / Foundation.cosh(halfB)
                return (Foundation.cos(beta * xi) - ratio * Foundation.cosh(beta * xi)) * anticlastic
            } else {
                let ratio = Foundation.sin(halfB) / Foundation.sinh(halfB)
                return (Foundation.sin(beta * xi) + ratio * Foundation.sinh(beta * xi)) * anticlastic
            }
        case 2:
            let dx = (x - 0.5) * 2.0
            let dy = (y - 0.5) * 2.0
            let r = min(0.99, (dx * dx + dy * dy).squareRoot())
            let theta = Foundation.atan2(dy, dx)
            let spec = circularBesselRoots[p]
            let bessel = evaluateBesselJ(order: spec.m, z: spec.root * r)
            if spec.m == 0 {
                return bessel
            }
            // 在圆心及节径线 sin(m * theta) == 0 上显式展现 m 条克拉尼节径星线；注意与 C++ 圆膜中心 r=0 消隐完全一致
            return bessel * Foundation.sin(Double(spec.m) * theta + 0.5 * Double.pi * Double(spec.m % 2))
        default:
            let pair = plateModePairs[p]
            _ = modulus
            _ = aspect
            return Foundation.sin(Double(pair.mx) * Double.pi * x) * Foundation.sin(Double(pair.ny) * Double.pi * y)
        }
    }

    private static func evaluateClassicChladniSuperposition(
        bodyKindRaw: Int,
        m: Int,
        n: Int,
        couplingWeight: Double,
        x: Double,
        y: Double
    ) -> Double {
        switch bodyKindRaw {
        case 0:
            let xi = x - 0.5
            let eta = y - 0.5
            let k = Double(m) * Double.pi
            let beamWave = (m % 2 == 1) ? Foundation.cos(k * xi) : Foundation.sin(k * xi)
            return beamWave * (1.0 - 0.18 * eta * eta)
        case 2:
            let dx = (x - 0.5) * 2.0
            let dy = (y - 0.5) * 2.0
            let r = (dx * dx + dy * dy).squareRoot()
            let theta = Foundation.atan2(dy, dx)
            let azimM = max(0, m - 1)
            let approxRoot = (Double(azimM) * 1.35 + Double(n) * 2.4048)
            let besselVal = evaluateBesselJ(order: azimM, z: approxRoot * r)
            let angularVal = azimM == 0 ? 1.0 : Foundation.cos(Double(azimM) * theta + 0.25 * Double.pi)
            return besselVal * angularVal
        default:
            let mp = Double(m) * Double.pi
            let np = Double(n) * Double.pi
            let term1 = Foundation.cos(mp * x) * Foundation.cos(np * y)
            let term2 = Foundation.cos(np * x) * Foundation.cos(mp * y)
            return term1 + couplingWeight * term2
        }
    }

    private static func evaluateBesselJ(order m: Int, z: Double) -> Double {
        let halfZ = 0.5 * z
        var term = 1.0
        if m > 0 {
            for p in 1...m {
                term *= (halfZ / Double(p))
            }
        }
        var sum = term
        let negQuarterZ2 = -0.25 * z * z
        for k in 1...14 {
            term *= negQuarterZ2 / Double(k * (k + m))
            sum += term
            if abs(term) < 1.0e-8 {
                break
            }
        }
        return sum
    }

    private static func extractZeroContours(
        field: [Double],
        resolution: Int,
        isCircularDomain: Bool
    ) -> [ChladniNodalSegment] {
        let side = resolution + 1
        let invRes = 1.0 / Double(resolution)
        var segments: [ChladniNodalSegment] = []
        segments.reserveCapacity(resolution * 4)

        func interpolateZero(_ vA: Double, _ vB: Double) -> Double {
            let denom = vA - vB
            guard abs(denom) > 1.0e-12 else { return 0.5 }
            return min(max(vA / denom, 0.0), 1.0)
        }

        for row in 0..<resolution {
            let y0 = Double(row) * invRes
            let y1 = Double(row + 1) * invRes

            for col in 0..<resolution {
                let x0 = Double(col) * invRes
                let x1 = Double(col + 1) * invRes

                if isCircularDomain {
                    let cx = 0.5 * (x0 + x1) - 0.5
                    let cy = 0.5 * (y0 + y1) - 0.5
                    if (cx * cx + cy * cy) > 0.235 {
                        continue
                    }
                }

                let vBL = field[row * side + col]
                let vBR = field[row * side + (col + 1)]
                let vTR = field[(row + 1) * side + (col + 1)]
                let vTL = field[(row + 1) * side + col]

                var mask = 0
                if vBL >= 0.0 { mask |= 1 }
                if vBR >= 0.0 { mask |= 2 }
                if vTR >= 0.0 { mask |= 4 }
                if vTL >= 0.0 { mask |= 8 }

                if mask == 0 || mask == 15 {
                    continue
                }

                let pBottom = (x0 + interpolateZero(vBL, vBR) * invRes, y0)
                let pRight  = (x1, y0 + interpolateZero(vBR, vTR) * invRes)
                let pTop    = (x0 + interpolateZero(vTL, vTR) * invRes, y1)
                let pLeft   = (x0, y0 + interpolateZero(vBL, vTL) * invRes)
                let centerAvg = 0.25 * (vBL + vBR + vTR + vTL)

                switch mask {
                case 1, 14:
                    segments.append(ChladniNodalSegment(startX: pLeft.0, startY: pLeft.1, endX: pBottom.0, endY: pBottom.1))
                case 2, 13:
                    segments.append(ChladniNodalSegment(startX: pBottom.0, startY: pBottom.1, endX: pRight.0, endY: pRight.1))
                case 3, 12:
                    segments.append(ChladniNodalSegment(startX: pLeft.0, startY: pLeft.1, endX: pRight.0, endY: pRight.1))
                case 4, 11:
                    segments.append(ChladniNodalSegment(startX: pRight.0, startY: pRight.1, endX: pTop.0, endY: pTop.1))
                case 6, 9:
                    segments.append(ChladniNodalSegment(startX: pBottom.0, startY: pBottom.1, endX: pTop.0, endY: pTop.1))
                case 7, 8:
                    segments.append(ChladniNodalSegment(startX: pLeft.0, startY: pLeft.1, endX: pTop.0, endY: pTop.1))
                case 5:
                    if centerAvg >= 0.0 {
                        segments.append(ChladniNodalSegment(startX: pLeft.0, startY: pLeft.1, endX: pTop.0, endY: pTop.1))
                        segments.append(ChladniNodalSegment(startX: pBottom.0, startY: pBottom.1, endX: pRight.0, endY: pRight.1))
                    } else {
                        segments.append(ChladniNodalSegment(startX: pLeft.0, startY: pLeft.1, endX: pBottom.0, endY: pBottom.1))
                        segments.append(ChladniNodalSegment(startX: pRight.0, startY: pRight.1, endX: pTop.0, endY: pTop.1))
                    }
                case 10:
                    if centerAvg >= 0.0 {
                        segments.append(ChladniNodalSegment(startX: pLeft.0, startY: pLeft.1, endX: pBottom.0, endY: pBottom.1))
                        segments.append(ChladniNodalSegment(startX: pRight.0, startY: pRight.1, endX: pTop.0, endY: pTop.1))
                    } else {
                        segments.append(ChladniNodalSegment(startX: pLeft.0, startY: pLeft.1, endX: pTop.0, endY: pTop.1))
                        segments.append(ChladniNodalSegment(startX: pBottom.0, startY: pBottom.1, endX: pRight.0, endY: pRight.1))
                    }
                default:
                    break
                }
            }
        }
        return segments
    }
}
