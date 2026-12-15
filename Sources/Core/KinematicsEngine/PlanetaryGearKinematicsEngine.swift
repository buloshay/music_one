import CoreGraphics
import Foundation

/// 【职责说明】：汇总多轮行星齿轮或同心陀飞轮系的最小公倍数（LCM）复合周期、各轮精确理论角速度及拍比相干指标。
/// 【设计模式】：运动学解析报告值对象（Planetary Polyrhythm Kinematics Summary）。
/// 【设计原则】：遵循单一职责原则（SRP），为主舞台顶部精密仪表与无缝磁带循环自动定长器提供精确整数周期解。
public struct PlanetaryPolyrhythmSummary: Sendable, Equatable, Codable {
    /// 活跃转子的边数/齿数列表
    public let activeToothCounts: [Int]
    /// 所有活跃转子完整复位重合所需的最小公倍数复合拍数（LCM）
    public let leastCommonMultipleCycleBeats: Int
    /// 以 4/4 小节折算的无缝循环建议最少整小节数
    public let recommendedSeamlessLoopBars: Int
    /// 在给定 BPM 与速率倍率下，各转子（0..4）的理论自转角速度（rad/s）
    public let theoreticalAngularVelocitiesRadPerSec: [Double]
}

/// 【职责说明】：提供多拓扑行星齿轮无滑移啮合理论值验证、复合拍比最小公倍数（LCM）周期求解及双球碰撞/马格努斯偏转桥接验证服务。
/// 【设计模式】：纯数学运动学领域服务（Stateless Horological Kinematics Service）。
/// 【设计原则】：遵循单一职责原则（SRP），将齿轮比数论计算与视图表现层彻底分离。
public enum PlanetaryGearKinematicsEngine {
    /// 【业务意图】：计算两个正整数的最大公约数（欧几里得辗转相除法）。
    /// 【边界条件】：非正输入自动取绝对值下界 1。
    /// 【副作用说明】：纯数学函数。
    public static func greatestCommonDivisor(_ a: Int, _ b: Int) -> Int {
        var x = max(1, abs(a))
        var y = max(1, abs(b))
        while y != 0 {
            let r = x % y
            x = y
            y = r
        }
        return max(1, x)
    }

    /// 【业务意图】：计算两个正整数的最小公倍数，并对极端大质数乘积施加安全上限防整数溢出。
    /// 【边界条件】：输出上限钳位在 4096 拍以内。
    /// 【副作用说明】：纯数学函数。
    public static func leastCommonMultiple(_ a: Int, _ b: Int) -> Int {
        let safeA = max(1, abs(a))
        let safeB = max(1, abs(b))
        let gcd = greatestCommonDivisor(safeA, safeB)
        let raw = (safeA / gcd) * safeB
        return min(raw, 4096)
    }

    /// 【业务意图】：分析当前 5 个转子边数配置下的无滑移行星齿轮角速度理论分布与最小公倍数无缝循环周期。
    /// 【边界条件】：在 `isPlanetaryGearTrain == true` 时，严格按 $\omega_k = -\omega_0 (N_0 / N_k)$ 计算从动行星轮反向啮合角速度。
    /// 【副作用说明】：纯函数无状态计算。
    public static func summarizeGearTrain(
        rotorSides: [Int],
        tempoBpm: Double,
        motionRateMultiplier: Double,
        isPlanetaryGearTrain: Bool
    ) -> PlanetaryPolyrhythmSummary {
        let safeBpm = min(max(tempoBpm.isFinite ? tempoBpm : 96.0, 30.0), 220.0)
        let safeMult = min(max(motionRateMultiplier.isFinite ? motionRateMultiplier : 1.0, 0.0), 2.5)
        let paddedSides: [Int] = (0..<5).map { idx in
            idx < rotorSides.count ? rotorSides[idx] : 0
        }

        let activeCounts = paddedSides.filter { $0 >= 3 }
        var lcmBeats = 1
        for count in activeCounts {
            lcmBeats = leastCommonMultiple(lcmBeats, count)
        }
        let recommendedBars = min(32, max(1, (lcmBeats + 3) / 4))

        let beatsPerSec = safeBpm / 60.0
        let sunOmega0 = beatsPerSec * (0.5 * Double.pi) * safeMult
        let sunTeeth = Double(max(3, paddedSides[0]))

        let harmonicTourbillonMultipliers: [Double] = [1.0, -4.0 / 3.0, 5.0 / 3.0, -2.0, 2.5]
        var omegas = [Double](repeating: 0.0, count: 5)

        for idx in 0..<5 {
            guard paddedSides[idx] >= 3 else {
                omegas[idx] = 0.0
                continue
            }
            if isPlanetaryGearTrain {
                if idx == 0 {
                    omegas[0] = sunOmega0
                } else {
                    let planetTeeth = Double(max(3, paddedSides[idx]))
                    omegas[idx] = -sunOmega0 * (sunTeeth / planetTeeth)
                }
            } else {
                omegas[idx] = sunOmega0 * harmonicTourbillonMultipliers[idx]
            }
        }

        return PlanetaryPolyrhythmSummary(
            activeToothCounts: activeCounts,
            leastCommonMultipleCycleBeats: lcmBeats,
            recommendedSeamlessLoopBars: recommendedBars,
            theoreticalAngularVelocitiesRadPerSec: omegas
        )
    }

    /// 【业务意图】：调用底层 C++17 二维刚体碰撞核验证双弹珠对撞前后的速度矢量与二维总动量误差范数。
    /// 【边界条件】：覆盖全部 6 类 `MarbleMassProfile` 质量映射。
    /// 【副作用说明】：纯函数无状态验证。
    public static func evaluatePairwiseMomentumConservation(
        profileARaw: Int,
        positionA: CGPoint,
        velocityA: CGVector,
        profileBRaw: Int,
        positionB: CGPoint,
        velocityB: CGVector,
        restitution: Double = 1.0
    ) -> (velocityAfterA: CGVector, velocityAfterB: CGVector, momentumErrorNorm: Double) {
        let res = PolySimulatePairwiseCollisionC(
            UInt8(((profileARaw % 6) + 6) % 6),
            Float(positionA.x),
            Float(positionA.y),
            Float(velocityA.dx),
            Float(velocityA.dy),
            UInt8(((profileBRaw % 6) + 6) % 6),
            Float(positionB.x),
            Float(positionB.y),
            Float(velocityB.dx),
            Float(velocityB.dy),
            Float(min(max(restitution, 0.0), 1.0))
        )
        let errX = Double(res.totalMomentumAfterX - res.totalMomentumBeforeX)
        let errY = Double(res.totalMomentumAfterY - res.totalMomentumBeforeY)
        let norm = (errX * errX + errY * errY).squareRoot()
        return (
            CGVector(dx: Double(res.outVelAX), dy: Double(res.outVelAY)),
            CGVector(dx: Double(res.outVelBX), dy: Double(res.outVelBY)),
            norm
        )
    }

    /// 【业务意图】：调用底层 C++17 马格努斯自旋积分核计算零重力自由飞行轨迹终点。
    /// 【边界条件】：正自旋（逆时针 spin > 0）沿 +X 轴飞行时必然向 +Y 侧发生马格努斯横向升力偏转。
    /// 【副作用说明】：纯函数无状态计算。
    public static func simulateMagnusFreeFlightEndpoint(
        initialVelocity: CGVector,
        spinRadPerSec: Double,
        dtSec: Double = 0.002,
        steps: Int = 250
    ) -> CGPoint {
        var outX: Float = 0.0
        var outY: Float = 0.0
        PolySimulateFreeFlightMagnusC(
            Float(initialVelocity.dx),
            Float(initialVelocity.dy),
            Float(spinRadPerSec),
            Float(dtSec),
            UInt32(min(max(steps, 1), 4096)),
            &outX,
            &outY
        )
        return CGPoint(x: Double(outX), y: Double(outY))
    }
}
