import Foundation

/// 三维矩形房间几何与六面墙体吸声系数配置结构体。
/// 【职责说明】定义房间长宽高尺寸（米）、六面墙体（±X、±Y、±Z）能量吸声系数以及环境温湿度，供镜像声源法（ISM）计算精确反射路径。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），将建筑声学边界条件与反射射线求解解耦。
public struct RectangularRoomAcousticBoundary: Sendable, Equatable, Hashable {
    /// 房间 X 轴长度（米）。
    public let lengthX: Double
    /// 房间 Y 轴宽度（米）。
    public let widthY: Double
    /// 房间 Z 轴高度（米）。
    public let heightZ: Double
    /// 六面墙体能量吸声系数 `[xMin, xMax, yMin, yMax, zFloor, zCeiling]`（每项 0.01...0.99）。
    public let wallAbsorptionCoefficients: [Double]
    /// 环境气温（°C，用于计算声速与空气高频衰减）。
    public let temperatureCelsius: Double
    /// 环境相对湿度（%，典型 35%–65%）。
    public let relativeHumidityPercent: Double

    /// 初始化三维矩形房间声学边界。
    public init(
        lengthX: Double,
        widthY: Double,
        heightZ: Double,
        wallAbsorptionCoefficients: [Double],
        temperatureCelsius: Double = 20.0,
        relativeHumidityPercent: Double = 50.0
    ) {
        self.lengthX = max(1.5, lengthX)
        self.widthY = max(1.5, widthY)
        self.heightZ = max(1.8, heightZ)
        var padded = wallAbsorptionCoefficients.map { max(0.01, min(0.99, $0.isFinite ? $0 : 0.2)) }
        while padded.count < 6 {
            padded.append(0.18)
        }
        self.wallAbsorptionCoefficients = Array(padded.prefix(6))
        self.temperatureCelsius = temperatureCelsius
        self.relativeHumidityPercent = max(5.0, min(99.0, relativeHumidityPercent))
    }

    /// 返回房间内部总容积（立方米）。
    public var volumeCubicMeters: Double {
        lengthX * widthY * heightZ
    }

    /// 返回房间六面总内表面积（平方米）。
    public var totalSurfaceAreaSquareMeters: Double {
        2.0 * (lengthX * widthY + lengthX * heightZ + widthY * heightZ)
    }

    /// 返回 Sabine 等效总吸声面积（平方米 Sabin）。
    public var totalAbsorptionSabins: Double {
        let aX = widthY * heightZ
        let aY = lengthX * heightZ
        let aZ = lengthX * widthY
        return aX * (wallAbsorptionCoefficients[0] + wallAbsorptionCoefficients[1])
            + aY * (wallAbsorptionCoefficients[2] + wallAbsorptionCoefficients[3])
            + aZ * (wallAbsorptionCoefficients[4] + wallAbsorptionCoefficients[5])
    }
}

/// 镜像声源法（ISM）单条早期反射路径结构体。
/// 【职责说明】记录每一条直达或虚声源反射声的反射阶数、传播距离、到达时间（ms）及球面扩散与墙面吸收后的声压幅值。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），可直接渲染反射图（Reflectogram）或合成房间脉冲响应（RIR）。
public struct ImageSourceReflectionTap: Sendable, Equatable, Hashable {
    /// 反射总阶数（0 为直达声，1 为一阶墙面反射，以此类推）。
    public let reflectionOrder: Int
    /// 声波总传播路径长度（米）。
    public let propagationDistanceMeters: Double
    /// 相对发声时刻的到达延迟（毫秒）。
    public let arrivalTimeMs: Double
    /// 包含 $1/r$ 几何扩散与各墙面反射系数 $\sqrt{1-\alpha}$ 乘积的归一化声压幅值。
    public let linearPressureAmplitude: Double
    /// 相对直达声的衰减电平（dB）。
    public let relativeLevelDb: Double

    /// 初始化单条镜像反射路径结构体。
    public init(
        reflectionOrder: Int,
        propagationDistanceMeters: Double,
        arrivalTimeMs: Double,
        linearPressureAmplitude: Double,
        relativeLevelDb: Double
    ) {
        self.reflectionOrder = reflectionOrder
        self.propagationDistanceMeters = propagationDistanceMeters
        self.arrivalTimeMs = arrivalTimeMs
        self.linearPressureAmplitude = linearPressureAmplitude
        self.relativeLevelDb = relativeLevelDb
    }
}

/// ISO 3382 脉冲响应能量衰减与明晰度审计报告结构体。
/// 【职责说明】汇集 Schroeder 反向积分推导的早期衰减时间 EDT、$T_{20}$、$T_{30}$、语音明晰度 $C_{50}$、音乐明晰度 $C_{80}$、中心时间 $T_S$ 及清晰度 $D_{50}$。
/// 【设计模式】数据传输对象（DTO）。
/// 【设计原则】接口隔离原则（ISP），全面呈现 ISO 3382-1 厅堂音质核心客观参量。
public struct Iso3382ImpulseResponseAudit: Sendable, Equatable {
    /// 早期衰减时间 EDT（0 至 -10 dB 斜率外推至 -60 dB，秒）。
    public let earlyDecayTimeSeconds: Double
    /// $T_{20}$ 混响时间（-5 至 -25 dB 斜率外推至 -60 dB，秒）。
    public let t20ReverberationSeconds: Double
    /// $T_{30}$ 混响时间（-5 至 -35 dB 斜率外推至 -60 dB，秒）。
    public let t30ReverberationSeconds: Double
    /// 语音明晰度 $C_{50} = 10\log_{10}(E_{0..50\mathrm{ms}} / E_{50\mathrm{ms}..\infty})$（dB）。
    public let speechClarityC50Db: Double
    /// 音乐明晰度 $C_{80} = 10\log_{10}(E_{0..80\mathrm{ms}} / E_{80\mathrm{ms}..\infty})$（dB）。
    public let musicClarityC80Db: Double
    /// 语音清晰度百分比 $D_{50} = E_{0..50\mathrm{ms}} / E_{\mathrm{total}}$（%）。
    public let definitionD50Percent: Double
    /// 脉冲响应能量重心时间 $T_S$（毫秒）。
    public let centerTimeTsMs: Double

    /// 初始化 ISO 3382 脉冲响应审计报告。
    public init(
        earlyDecayTimeSeconds: Double,
        t20ReverberationSeconds: Double,
        t30ReverberationSeconds: Double,
        speechClarityC50Db: Double,
        musicClarityC80Db: Double,
        definitionD50Percent: Double,
        centerTimeTsMs: Double
    ) {
        self.earlyDecayTimeSeconds = earlyDecayTimeSeconds
        self.t20ReverberationSeconds = t20ReverberationSeconds
        self.t30ReverberationSeconds = t30ReverberationSeconds
        self.speechClarityC50Db = speechClarityC50Db
        self.musicClarityC80Db = musicClarityC80Db
        self.definitionD50Percent = definitionD50Percent
        self.centerTimeTsMs = centerTimeTsMs
    }
}

/// 三维镜像声源法（Allen-Berkley ISM）与 ISO 3382 Schroeder 能量衰减引擎。
/// 【职责说明】实现三维矩形房间高阶镜像声源精确射线追踪、Schroeder 反向累积能量衰减曲线（EDC）最小二乘回归提取 $EDT/T_{20}/T_{30}$ 以及 $C_{50}/C_{80}/D_{50}/T_S$ 全套厅堂音质计算。
/// 【设计模式】无状态纯函数建筑声学求解器（Stateless Room Acoustics Solver）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），所有几何与积分计算均确定性可复现。
public enum RoomAcousticRayTracingImageSourceMethodAndSchroederEdcEngine: Sendable {
    /// 执行 Allen-Berkley 三维矩形房间镜像声源法，生成按到达时间升序排列的直达与多阶反射抽头。
    /// - Parameters:
    ///   - room: 房间边界与墙体吸声配置。
    ///   - sourcePosition: 声源三维坐标 `(x, y, z)`（米）。
    ///   - listenerPosition: 听音者三维坐标 `(x, y, z)`（米）。
    ///   - maxReflectionOrder: 最大反射阶数（1...4，默认 3 阶）。
    /// - Returns: 按到达时间升序排列的 `ImageSourceReflectionTap` 数组。
    public static func traceImageSources(
        room: RectangularRoomAcousticBoundary,
        sourcePosition: (x: Double, y: Double, z: Double),
        listenerPosition: (x: Double, y: Double, z: Double),
        maxReflectionOrder: Int = 3
    ) -> [ImageSourceReflectionTap] {
        let order = max(0, min(4, maxReflectionOrder))
        let speedOfSound = 331.3 + 0.606 * room.temperatureCelsius
        let refl = room.wallAbsorptionCoefficients.map { sqrt(max(0.0, 1.0 - $0)) }

        let sx = max(0.1, min(room.lengthX - 0.1, sourcePosition.x))
        let sy = max(0.1, min(room.widthY - 0.1, sourcePosition.y))
        let sz = max(0.1, min(room.heightZ - 0.1, sourcePosition.z))
        let lx = max(0.1, min(room.lengthX - 0.1, listenerPosition.x))
        let ly = max(0.1, min(room.widthY - 0.1, listenerPosition.y))
        let lz = max(0.1, min(room.heightZ - 0.1, listenerPosition.z))

        let directDist = max(0.05, sqrt(pow(sx - lx, 2.0) + pow(sy - ly, 2.0) + pow(sz - lz, 2.0)))
        let directPressure = 1.0 / directDist

        var taps: [ImageSourceReflectionTap] = []
        for nx in -order...order {
            for ny in -order...order {
                for nz in -order...order {
                    let totalOrder = abs(nx) + abs(ny) + abs(nz)
                    if totalOrder > order { continue }

                    let imgX = imageCoordinate(src: sx, dim: room.lengthX, index: nx)
                    let imgY = imageCoordinate(src: sy, dim: room.widthY, index: ny)
                    let imgZ = imageCoordinate(src: sz, dim: room.heightZ, index: nz)

                    let dx = imgX - lx
                    let dy = imgY - ly
                    let dz = imgZ - lz
                    let dist = max(0.05, sqrt(dx * dx + dy * dy + dz * dz))

                    let gainX = wallReflectionGain(index: nx, rNeg: refl[0], rPos: refl[1])
                    let gainY = wallReflectionGain(index: ny, rNeg: refl[2], rPos: refl[3])
                    let gainZ = wallReflectionGain(index: nz, rNeg: refl[4], rPos: refl[5])

                    let pressure = (gainX * gainY * gainZ) / dist
                    let relDb = 20.0 * log10(max(1e-9, pressure / directPressure))
                    let delayMs = (dist / speedOfSound) * 1000.0

                    taps.append(
                        ImageSourceReflectionTap(
                            reflectionOrder: totalOrder,
                            propagationDistanceMeters: dist,
                            arrivalTimeMs: delayMs,
                            linearPressureAmplitude: pressure,
                            relativeLevelDb: relDb
                        )
                    )
                }
            }
        }
        return taps.sorted { $0.arrivalTimeMs < $1.arrivalTimeMs }
    }

    /// 对任意实值房间脉冲响应（RIR）执行 ISO 3382 Schroeder 反向累积能量衰减与明晰度全指标审计。
    /// - Parameters:
    ///   - impulseResponse: 房间脉冲响应时域样本数组。
    ///   - sampleRateHz: 采样率（Hz，默认 48000）。
    /// - Returns: `Iso3382ImpulseResponseAudit` 厅堂客观音质报告。
    public static func analyzeImpulseResponseIso3382(
        impulseResponse: [Double],
        sampleRateHz: Double = 48_000.0
    ) -> Iso3382ImpulseResponseAudit {
        guard impulseResponse.count >= 64 else {
            return Iso3382ImpulseResponseAudit(
                earlyDecayTimeSeconds: 0.0,
                t20ReverberationSeconds: 0.0,
                t30ReverberationSeconds: 0.0,
                speechClarityC50Db: 0.0,
                musicClarityC80Db: 0.0,
                definitionD50Percent: 100.0,
                centerTimeTsMs: 0.0
            )
        }
        let fs = max(8000.0, sampleRateHz)
        let n = impulseResponse.count

        // 定位直达声主峰作为 t = 0 参考原点
        var peakIdx = 0
        var peakAbs = 0.0
        for i in 0..<n {
            let a = abs(impulseResponse[i])
            if a > peakAbs {
                peakAbs = a
                peakIdx = i
            }
        }

        let tailCount = n - peakIdx
        var edc = [Double](repeating: 0.0, count: tailCount)
        var runningEnergy = 0.0
        var weightedTimeSum = 0.0
        var e50 = 0.0
        var e80 = 0.0
        let samples50ms = Int((0.050 * fs).rounded())
        let samples80ms = Int((0.080 * fs).rounded())

        for j in stride(from: tailCount - 1, through: 0, by: -1) {
            let s = impulseResponse[peakIdx + j]
            let e = s * s
            runningEnergy += e
            edc[j] = runningEnergy
            weightedTimeSum += (Double(j) / fs) * e
            if j <= samples50ms { e50 += e }
            if j <= samples80ms { e80 += e }
        }

        let totalEnergy = max(1e-18, runningEnergy)
        let edcDb = edc.map { 10.0 * log10(max(1e-12, $0 / totalEnergy)) }

        let edt = estimateDecayTimeFromRange(edcDb: edcDb, sampleRateHz: fs, startDb: 0.0, endDb: -10.0)
        let t20 = estimateDecayTimeFromRange(edcDb: edcDb, sampleRateHz: fs, startDb: -5.0, endDb: -25.0)
        let t30 = estimateDecayTimeFromRange(edcDb: edcDb, sampleRateHz: fs, startDb: -5.0, endDb: -35.0)

        let late50 = max(1e-18, totalEnergy - e50)
        let late80 = max(1e-18, totalEnergy - e80)
        let c50 = 10.0 * log10(max(1e-12, e50 / late50))
        let c80 = 10.0 * log10(max(1e-12, e80 / late80))
        let d50Pct = (e50 / totalEnergy) * 100.0
        let tsMs = (weightedTimeSum / totalEnergy) * 1000.0

        return Iso3382ImpulseResponseAudit(
            earlyDecayTimeSeconds: edt,
            t20ReverberationSeconds: t20,
            t30ReverberationSeconds: t30,
            speechClarityC50Db: c50,
            musicClarityC80Db: c80,
            definitionD50Percent: d50Pct,
            centerTimeTsMs: tsMs
        )
    }

    /// 依 Allen-Berkley 奇数翻转公式计算单轴镜像坐标。
    private static func imageCoordinate(src: Double, dim: Double, index: Int) -> Double {
        let isOdd = (abs(index) % 2) == 1
        return Double(index) * dim + (isOdd ? (dim - src) : src)
    }

    /// 计算单轴方向正负两面墙体累计反射压力增益乘积。
    private static func wallReflectionGain(index: Int, rNeg: Double, rPos: Double) -> Double {
        if index == 0 { return 1.0 }
        let absIdx = abs(index)
        let negCount: Int
        let posCount: Int
        if index > 0 {
            posCount = (absIdx + 1) / 2
            negCount = absIdx / 2
        } else {
            negCount = (absIdx + 1) / 2
            posCount = absIdx / 2
        }
        return pow(rNeg, Double(negCount)) * pow(rPos, Double(posCount))
    }

    /// 对 Schroeder 衰减曲线在指定 dB 窗口内执行最小二乘线性回归并外推 60 dB 混响时间。
    private static func estimateDecayTimeFromRange(
        edcDb: [Double],
        sampleRateHz: Double,
        startDb: Double,
        endDb: Double
    ) -> Double {
        var sumT = 0.0
        var sumY = 0.0
        var sumTT = 0.0
        var sumTY = 0.0
        var count = 0

        for i in 0..<edcDb.count {
            let y = edcDb[i]
            if y <= startDb && y >= endDb {
                let t = Double(i) / sampleRateHz
                sumT += t
                sumY += y
                sumTT += t * t
                sumTY += t * y
                count += 1
            } else if y < endDb && count > 2 {
                break
            }
        }
        guard count >= 2 else { return 0.0 }
        let n = Double(count)
        let denom = n * sumTT - sumT * sumT
        guard abs(denom) > 1e-12 else { return 0.0 }
        let slopeDbPerSec = (n * sumTY - sumT * sumY) / denom
        guard slopeDbPerSec < -1e-4 else { return 0.0 }
        return -60.0 / slopeDbPerSec
    }
}
