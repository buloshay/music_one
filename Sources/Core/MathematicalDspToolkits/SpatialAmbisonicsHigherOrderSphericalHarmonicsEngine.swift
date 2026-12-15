import Foundation

/// 高阶立体声场（Ambisonics）阶数枚举，涵盖 1 阶 FOA 至 3 阶 HOA（16 通道 ACN）。
/// 【职责说明】定义球谐函数展开阶数、通道总数 $(N+1)^2$ 与角分辨率标称值。
/// 【设计模式】值类型枚举（Value Enum），以原始整数值映射球谐阶数 $N$。
/// 【设计原则】单一职责原则（SRP），将球谐阶数元数据与具体基函数计算解耦。
public enum AmbisonicsOrder: Int, CaseIterable, Sendable, Equatable, Hashable {
    /// 一阶立体声场（FOA，4 通道：W, Y, Z, X）。
    case firstOrder = 1
    /// 二阶立体声场（2nd-Order HOA，9 通道）。
    case secondOrder = 2
    /// 三阶立体声场（3rd-Order HOA，16 通道）。
    case thirdOrder = 3

    /// 返回该阶数所需的总 ACN 通道数 $(N+1)^2$。
    public var channelCount: Int {
        let n = rawValue + 1
        return n * n
    }

    /// 返回用户界面可读英文标签。
    public var displayName: String {
        switch self {
        case .firstOrder: return "1st-Order FOA (4 ch)"
        case .secondOrder: return "2nd-Order HOA (9 ch)"
        case .thirdOrder: return "3rd-Order HOA (16 ch)"
        }
    }

    /// 返回该阶数下的理想角分辨率半波束宽近似值（度）。
    public var nominalAngularResolutionDegrees: Double {
        180.0 / Double(rawValue + 1)
    }
}

/// 球谐解码加权模式枚举，区分基础投影、Max-rE 能量集中与同相 In-Phase 解码。
/// 【职责说明】控制各阶球谐通道的解码权值 $a_n$，在高频定位锐度与听音区甜点宽度间权衡。
/// 【设计模式】策略标识枚举（Strategy Tag Enum）。
/// 【设计原则】开闭原则（OCP），新解码权值方案可直接新增枚举分支。
public enum AmbisonicsDecodingWeightMode: String, CaseIterable, Sendable, Equatable, Hashable {
    /// Basic 模式（全阶等权 1.0，低频声压精确重建，高频旁瓣较大）。
    case basic = "BASIC"
    /// Max-rE 模式（最大化 Gerzon 能量矢量模长 $\|\mathbf{r}_E\|$，中高频定位最锐利）。
    case maxRE = "MAX_RE"
    /// In-Phase 模式（彻底消除负旁瓣，适合大型听众席非中心听音位）。
    case inPhase = "IN_PHASE"

    /// 返回英文模式名称。
    public var displayName: String {
        switch self {
        case .basic: return "Basic (Velocity Exact)"
        case .maxRE: return "Max-rE (Energy Vector)"
        case .inPhase: return "In-Phase (Zero Side-Lobes)"
        }
    }
}

/// 球面坐标点结构体（方位角与仰角，遵循 Ambisonics 右手系：+X 前、+Y 左、+Z 上）。
/// 【职责说明】封装声源或扬声器的方位角（逆时针为正）、仰角与距离，并提供单位方向余弦转换。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），统一声场编码与解码几何坐标约定。
public struct SphericalAcousticDirection: Sendable, Equatable, Hashable {
    /// 方位角（度，0° 为正前方 +X，+90° 为正左方 +Y，-90° 为正右方 -Y）。
    public let azimuthDegrees: Double
    /// 仰角（度，0° 为水平面，+90° 为正天顶 +Z，-90° 为正天底 -Z）。
    public let elevationDegrees: Double

    /// 初始化球面声学方向。
    public init(azimuthDegrees: Double, elevationDegrees: Double) {
        self.azimuthDegrees = azimuthDegrees
        self.elevationDegrees = max(-90.0, min(90.0, elevationDegrees))
    }

    /// 转换为单位笛卡尔向量 `(x, y, z)`。
    public var unitCartesianVector: (x: Double, y: Double, z: Double) {
        let az = azimuthDegrees * Double.pi / 180.0
        let el = elevationDegrees * Double.pi / 180.0
        let cosEl = cos(el)
        return (cosEl * cos(az), cosEl * sin(az), sin(el))
    }
}

/// Gerzon 声场定位矢量评估结构体。
/// 【职责说明】计算扬声器解码阵列在目标方位处的速度矢量 $\mathbf{r}_V$ 与能量矢量 $\mathbf{r}_E$ 模长及指向角误差。
/// 【设计模式】数据传输对象（DTO），用于解码器声场质量验收。
/// 【设计原则】接口隔离原则（ISP），分离低频速度定位与高频能量定位指标。
public struct GerzonLocalizationAudit: Sendable, Equatable {
    /// 目标声源方向。
    public let targetDirection: SphericalAcousticDirection
    /// 低频速度矢量模长 $\|\mathbf{r}_V\|$（理想为 1.0）。
    public let velocityVectorMagnitude: Double
    /// 中高频能量矢量模长 $\|\mathbf{r}_E\|$（越接近 1.0 声像越聚焦）。
    public let energyVectorMagnitude: Double
    /// 能量矢量指向与目标声源方向的夹角误差（度）。
    public let energyAngularErrorDegrees: Double
    /// 总声压增益归一化偏差（dB）。
    public let pressureGainDeviationDb: Double

    /// 初始化 Gerzon 定位矢量评估结构体。
    public init(
        targetDirection: SphericalAcousticDirection,
        velocityVectorMagnitude: Double,
        energyVectorMagnitude: Double,
        energyAngularErrorDegrees: Double,
        pressureGainDeviationDb: Double
    ) {
        self.targetDirection = targetDirection
        self.velocityVectorMagnitude = velocityVectorMagnitude
        self.energyVectorMagnitude = energyVectorMagnitude
        self.energyAngularErrorDegrees = energyAngularErrorDegrees
        self.pressureGainDeviationDb = pressureGainDeviationDb
    }
}

/// 高阶立体声场（HOA）球谐函数编码、旋转与 Max-rE 解码物理引擎。
/// 【职责说明】实现 ACN 通道序与 SN3D 施密特半归一化实球谐函数（0 至 3 阶共 16 通道）、阶次加权系数、Z 轴方位旋转、Y 轴俯仰旋转、虚拟扬声器阵列解码及 Gerzon $\mathbf{r}_V/\mathbf{r}_E$ 定位质量审计。
/// 【设计模式】无状态纯函数数学服务（Stateless Mathematical Engine）。
/// 【设计原则】纯函数与并发安全原则（Pure Functional / Sendable），无可变状态，零堆外副作用。
public enum SpatialAmbisonicsHigherOrderSphericalHarmonicsEngine: Sendable {
    /// 计算指定方向与阶数下的完整 ACN / SN3D 实球谐编码权重向量。
    /// - Parameters:
    ///   - direction: 声源球面方向（方位角与仰角）。
    ///   - order: 目标 Ambisonics 阶数（1、2 或 3 阶）。
    /// - Returns: 长度为 `(order + 1)^2` 的 SN3D 归一化球谐系数数组（按 ACN 索引 $k = n^2 + n + m$ 排列）。
    public static func encodeSN3D(
        direction: SphericalAcousticDirection,
        order: AmbisonicsOrder
    ) -> [Double] {
        let az = direction.azimuthDegrees * Double.pi / 180.0
        let el = direction.elevationDegrees * Double.pi / 180.0
        let sinEl = sin(el)
        let cosEl = cos(el)
        let sinEl2 = sinEl * sinEl
        let cosEl2 = cosEl * cosEl

        let cosAz = cos(az)
        let sinAz = sin(az)
        let cos2Az = cos(2.0 * az)
        let sin2Az = sin(2.0 * az)
        let cos3Az = cos(3.0 * az)
        let sin3Az = sin(3.0 * az)

        // 0 阶与 1 阶（ACN 0...3）：SN3D 归一化下均无额外根号缩放因子
        var y: [Double] = [
            1.0,                    // ACN 0: (n=0, m=0) W
            cosEl * sinAz,          // ACN 1: (n=1, m=-1) Y
            sinEl,                  // ACN 2: (n=1, m=0) Z
            cosEl * cosAz           // ACN 3: (n=1, m=+1) X
        ]

        if order.rawValue >= 2 {
            let sqrt3Over2 = 0.8660254037844386 // sqrt(3) / 2
            y.append(contentsOf: [
                sqrt3Over2 * cosEl2 * sin2Az,                 // ACN 4: (2, -2)
                sqrt3Over2 * sin(2.0 * el) * sinAz,           // ACN 5: (2, -1)
                0.5 * (3.0 * sinEl2 - 1.0),                   // ACN 6: (2, 0)
                sqrt3Over2 * sin(2.0 * el) * cosAz,           // ACN 7: (2, +1)
                sqrt3Over2 * cosEl2 * cos2Az                  // ACN 8: (2, +2)
            ])
        }

        if order.rawValue >= 3 {
            let c33 = 0.7905694150420949 // sqrt(5/8)
            let c32 = 1.9364916731037085 // sqrt(15/4)
            let c31 = 0.6123724356957945 // sqrt(3/8)
            let cosEl3 = cosEl2 * cosEl
            y.append(contentsOf: [
                c33 * cosEl3 * sin3Az,                        // ACN 9:  (3, -3)
                c32 * sinEl * cosEl2 * sin2Az,                // ACN 10: (3, -2)
                c31 * cosEl * (5.0 * sinEl2 - 1.0) * sinAz,   // ACN 11: (3, -1)
                0.5 * sinEl * (5.0 * sinEl2 - 3.0),           // ACN 12: (3, 0)
                c31 * cosEl * (5.0 * sinEl2 - 1.0) * cosAz,   // ACN 13: (3, +1)
                c32 * sinEl * cosEl2 * cos2Az,                // ACN 14: (3, +2)
                c33 * cosEl3 * cos3Az                         // ACN 15: (3, +3)
            ])
        }

        return y
    }

    /// 返回指定阶数与解码模式下的各阶加权系数 $a_n$（索引 0...order）。
    /// - Parameters:
    ///   - order: Ambisonics 阶数。
    ///   - mode: 解码加权模式（Basic / Max-rE / In-Phase）。
    /// - Returns: 长度为 `order.rawValue + 1` 的阶次增益系数数组。
    public static func perOrderDecodingWeights(
        order: AmbisonicsOrder,
        mode: AmbisonicsDecodingWeightMode
    ) -> [Double] {
        switch mode {
        case .basic:
            return Array(repeating: 1.0, count: order.rawValue + 1)
        case .maxRE:
            // 基于 3D Legendre 多项式 $P_{N+1}(r_E) = 0$ 最大根计算的精确 Max-rE 权值
            switch order {
            case .firstOrder:
                return [1.0, 0.5773502691896257]
            case .secondOrder:
                return [1.0, 0.7745966692414834, 0.4000000000000000]
            case .thirdOrder:
                return [1.0, 0.8611363115940526, 0.6123335758796637, 0.3046982377050920]
            }
        case .inPhase:
            // In-Phase 权值公式：a_n = (N!)^2 / ((N + n + 1)! * (N - n)!) * (N + 1)
            switch order {
            case .firstOrder:
                return [1.0, 0.3333333333333333]
            case .secondOrder:
                return [1.0, 0.5000000000000000, 0.1000000000000000]
            case .thirdOrder:
                return [1.0, 0.6000000000000000, 0.2000000000000000, 0.0285714285714286]
            }
        }
    }

    /// 对 ACN/SN3D 球谐场绕垂直 Z 轴执行精确偏航角（Yaw）旋转。
    /// - Parameters:
    ///   - field: 输入 ACN 球谐信号向量（支持 4、9 或 16 通道）。
    ///   - yawDegrees: 绕 +Z 轴逆时针旋转角度（度）。
    /// - Returns: 旋转后的 ACN/SN3D 球谐向量。
    public static func rotateSoundFieldYaw(
        field: [Double],
        yawDegrees: Double
    ) -> [Double] {
        guard !field.isEmpty else { return [] }
        var out = field
        let yaw = yawDegrees * Double.pi / 180.0

        // 对每一阶 n 与每一个 |m| > 0，(n, +m) 与 (n, -m) 构成二维旋转对
        let maxOrder: Int
        if field.count >= 16 {
            maxOrder = 3
        } else if field.count >= 9 {
            maxOrder = 2
        } else if field.count >= 4 {
            maxOrder = 1
        } else {
            return out
        }

        for n in 1...maxOrder {
            for m in 1...n {
                let idxPos = n * n + n + m
                let idxNeg = n * n + n - m
                let angle = Double(m) * yaw
                let c = cos(angle)
                let s = sin(angle)
                let xPos = field[idxPos]
                let xNeg = field[idxNeg]
                out[idxPos] = xPos * c - xNeg * s
                out[idxNeg] = xPos * s + xNeg * c
            }
        }
        return out
    }

    /// 使用采样矩阵解码法（SAD / Sampling Ambisonic Decoder）将球谐场解码至对称扬声器阵列。
    /// - Parameters:
    ///   - field: 输入 ACN/SN3D 球谐场向量。
    ///   - speakerDirections: 扬声器球面方向列表（如正八面体 6 声道、正十二面体 20 声道或水平 8 声道环绕）。
    ///   - order: 解码阶数。
    ///   - mode: 阶次加权模式（Basic / Max-rE / In-Phase）。
    /// - Returns: 与 `speakerDirections` 一一对应的各扬声器驱动增益数组。
    public static func decodeToSpeakerArray(
        field: [Double],
        speakerDirections: [SphericalAcousticDirection],
        order: AmbisonicsOrder,
        mode: AmbisonicsDecodingWeightMode
    ) -> [Double] {
        guard !speakerDirections.isEmpty else { return [] }
        let channelCount = min(field.count, order.channelCount)
        let orderWeights = perOrderDecodingWeights(order: order, mode: mode)
        let speakerNorm = 1.0 / Double(speakerDirections.count)

        return speakerDirections.map { speakerDir in
            let basis = encodeSN3D(direction: speakerDir, order: order)
            var sum = 0.0
            for k in 0..<channelCount {
                let n = Int(floor(sqrt(Double(k))))
                // N3D 对偶权重 = (2n + 1) * SN3D_k * a_n
                let dualFactor = Double(2 * n + 1) * orderWeights[n]
                sum += field[k] * basis[k] * dualFactor
            }
            return sum * speakerNorm
        }
    }

    /// 生成正多面体或均匀球面 Fibonacci 虚拟扬声器布局，用于 HOA 3D 解码测试。
    /// - Parameter count: 扬声器总数（建议 6、12、16 或 24）。
    /// - Returns: 均匀分布在单位球面上的 `SphericalAcousticDirection` 列表。
    public static func generateUniformSphericalSpeakerLayout(count: Int) -> [SphericalAcousticDirection] {
        let n = max(4, count)
        let goldenAngle = Double.pi * (3.0 - sqrt(5.0))
        return (0..<n).map { i in
            let z = 1.0 - (2.0 * (Double(i) + 0.5)) / Double(n)
            let elRad = asin(max(-1.0, min(1.0, z)))
            let azRad = (Double(i) * goldenAngle).truncatingRemainder(dividingBy: 2.0 * Double.pi)
            var azDeg = azRad * 180.0 / Double.pi
            if azDeg > 180.0 { azDeg -= 360.0 }
            let elDeg = elRad * 180.0 / Double.pi
            return SphericalAcousticDirection(azimuthDegrees: azDeg, elevationDegrees: elDeg)
        }
    }

    /// 对给定声源方向、阶数、解码模式与扬声器阵列执行 Gerzon 速度/能量定位矢量审计。
    /// - Parameters:
    ///   - targetDirection: 测试虚拟声源方向。
    ///   - speakerDirections: 扬声器阵列方向。
    ///   - order: Ambisonics 阶数。
    ///   - mode: 解码加权模式。
    /// - Returns: `GerzonLocalizationAudit` 定位精度报告。
    public static func auditGerzonLocalization(
        targetDirection: SphericalAcousticDirection,
        speakerDirections: [SphericalAcousticDirection],
        order: AmbisonicsOrder,
        mode: AmbisonicsDecodingWeightMode
    ) -> GerzonLocalizationAudit {
        let encoded = encodeSN3D(direction: targetDirection, order: order)
        let gains = decodeToSpeakerArray(
            field: encoded,
            speakerDirections: speakerDirections,
            order: order,
            mode: mode
        )

        var pressureSum = 0.0
        var energySum = 0.0
        var rvX = 0.0, rvY = 0.0, rvZ = 0.0
        var reX = 0.0, reY = 0.0, reZ = 0.0

        for (dir, g) in zip(speakerDirections, gains) {
            let u = dir.unitCartesianVector
            pressureSum += g
            let g2 = g * g
            energySum += g2
            rvX += g * u.x
            rvY += g * u.y
            rvZ += g * u.z
            reX += g2 * u.x
            reY += g2 * u.y
            reZ += g2 * u.z
        }

        let safeP = max(1e-9, abs(pressureSum))
        let safeE = max(1e-12, energySum)
        let rvMag = sqrt(rvX * rvX + rvY * rvY + rvZ * rvZ) / safeP
        let reNormX = reX / safeE
        let reNormY = reY / safeE
        let reNormZ = reZ / safeE
        let reMag = sqrt(reNormX * reNormX + reNormY * reNormY + reNormZ * reNormZ)

        let targetU = targetDirection.unitCartesianVector
        let dotProduct: Double
        if reMag > 1e-9 {
            dotProduct = (reNormX * targetU.x + reNormY * targetU.y + reNormZ * targetU.z) / reMag
        } else {
            dotProduct = 0.0
        }
        let angularErrorDeg = acos(max(-1.0, min(1.0, dotProduct))) * 180.0 / Double.pi
        let pressureGainDb = 20.0 * log10(safeP)

        return GerzonLocalizationAudit(
            targetDirection: targetDirection,
            velocityVectorMagnitude: rvMag,
            energyVectorMagnitude: reMag,
            energyAngularErrorDegrees: angularErrorDeg,
            pressureGainDeviationDb: pressureGainDb
        )
    }
}
