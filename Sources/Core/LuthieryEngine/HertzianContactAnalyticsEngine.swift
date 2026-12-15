import Foundation

/// 【职责说明】：描述赫兹非线性琴槌接触加载-卸载循环曲线上的单个（压陷微米深度、接触牛顿力）采样点。
/// 【设计模式】：滞回曲线绘图值对象（Hysteresis Loop Point DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），供 Piece 2 `MalletHysteresisCurveCanvas` 零逻辑渲染加载与回弹能量损耗环。
public struct HertzianHysteresisSample: Sendable, Equatable, Codable {
    /// 接触经历时刻（微秒）
    public let elapsedMicroseconds: Double
    /// 琴槌毛毡压陷深度（微米，um）
    public let indentationMicrometers: Double
    /// 瞬时法向接触力（牛顿，N）
    public let contactForceNewtons: Double
    /// 是否处于压缩加载上升沿（false 表示弹性恢复卸载下降沿）
    public let isLoadingPhase: Bool

    /// 【业务意图】：构造单点赫兹接触轨迹样本。
    /// 【边界条件】：深度与接触力均强制钳位为非负有限数。
    /// 【副作用说明】：纯值初始化。
    public init(
        elapsedMicroseconds: Double,
        indentationMicrometers: Double,
        contactForceNewtons: Double,
        isLoadingPhase: Bool
    ) {
        self.elapsedMicroseconds = max(0.0, elapsedMicroseconds)
        self.indentationMicrometers = indentationMicrometers.isFinite ? max(0.0, indentationMicrometers) : 0.0
        self.contactForceNewtons = contactForceNewtons.isFinite ? max(0.0, contactForceNewtons) : 0.0
        self.isLoadingPhase = isLoadingPhase
    }
}

/// 【职责说明】：汇总一次琴槌接触过程的接触微秒数、峰值力、频谱能量质心、滞回能量耗散率及完整滞回环采样曲线。
/// 【设计模式】：不可变物理仿真诊断报告（Hertzian Contact Diagnostic Report）。
/// 【设计原则】：遵循接口隔离原则（ISP），为制琴工坊仪表盘与单测提供完整可证伪声学指标。
public struct HertzianContactReport: Sendable, Equatable, Codable {
    /// 实时音频采样率下的离散脉冲样本长度
    public let contactDurationSamples: Int
    /// 连续高精度积分测得的真实物理接触时长（微秒）
    public let contactDurationMicroseconds: Double
    /// 峰值法向接触力（牛顿）
    public let peakForceNewtons: Double
    /// 最大毛毡/接触面压陷深度（微米）
    public let peakIndentationMicrometers: Double
    /// 激励脉冲离散傅里叶幅度谱能量质心（Hz）
    public let spectralCentroidHz: Double
    /// Hunt-Crossley 粘弹性滞回环消耗的机械能百分比 [0.0, 100.0]
    public let hysteresisEnergyLossPercent: Double
    /// 降采样至 <= 96 点的完整加载-卸载滞回环轨迹
    public let hysteresisLoopSamples: [HertzianHysteresisSample]
}

/// 【职责说明】：桥接底层 C++17 `PolyAnalyzeHertzianPulseC` 并预计算 Hunt-Crossley 接触力-位移滞回曲线的制琴物理分析器。
/// 【设计模式】：纯函数物理仿真服务（Stateless Contact Mechanics Analytics Service）。
/// 【设计原则】：遵循单一职责原则（SRP），严禁在 SwiftUI 视图绘制期做微分方程步进，所有轨迹均在此预计算为不可变报告。
public enum HertzianContactAnalyticsEngine {
    /// 【业务意图】：针对指定采样率、撞击力度 [0.05, 1.0]、琴槌刚度 [0.0, 1.0] 与弹珠类别生成完整赫兹接触诊断报告。
    /// 【边界条件】：所有输入参数自动做有限数钳位；输出样本点数控制在 80 点左右兼顾曲线丝滑度与内存紧凑性。
    /// 【副作用说明】：纯函数无状态计算。
    public static func evaluateContactMechanics(
        sampleRate: Double = 48_000.0,
        normalizedVelocity: Double,
        malletHardnessNormalized: Double,
        marbleProfileIndex: Int = 0
    ) -> HertzianContactReport {
        let safeFs = min(max(sampleRate.isFinite ? sampleRate : 48_000.0, 22_050.0), 96_000.0)
        let safeVel = min(max(normalizedVelocity.isFinite ? normalizedVelocity : 0.5, 0.05), 1.0)
        let rawHardness = min(max(malletHardnessNormalized.isFinite ? malletHardnessNormalized : 0.5, 0.0), 1.0)
        let profileIdx = ((marbleProfileIndex % 6) + 6) % 6

        let cTelemetry = PolyAnalyzeHertzianPulseC(
            Float(safeFs),
            Float(safeVel),
            Float(rawHardness),
            UInt8(profileIdx)
        )

        // 同步积分高精度 F(delta) 滞回环曲线与加载/卸载功积分（W_load vs W_unload）
        let effectiveHardness = (profileIdx == 5) ? (rawHardness * 0.25) : rawHardness
        let v0 = 0.22 + 5.98 * Foundation.pow(safeVel, 1.35)
        let massKg: Double = {
            switch profileIdx {
            case 1: return 0.0195
            case 3: return 0.0110
            case 4: return 0.0125
            case 5: return 0.0160
            default: return 0.0085
            }
        }()
        let stiffnessKh = 2.4e6 * Foundation.pow(92.0, effectiveHardness)
        let alpha = (0.14 - 0.10 * effectiveHardness) / max(0.20, v0)

        let totalMicrosec = max(12.0, Double(cTelemetry.contactDurationMicroseconds))
        let simSteps = 320
        let dt = (totalMicrosec * 1.0e-6 * 1.15) / Double(simSteps)

        var delta = 0.0
        var vel = v0
        var workLoading = 0.0
        var workUnloading = 0.0
        var denseSamples: [HertzianHysteresisSample] = []
        denseSamples.reserveCapacity(simSteps + 2)
        denseSamples.append(
            HertzianHysteresisSample(
                elapsedMicroseconds: 0.0,
                indentationMicrometers: 0.0,
                contactForceNewtons: 0.0,
                isLoadingPhase: true
            )
        )

        for step in 1...simSteps {
            let prevDelta = delta
            delta += vel * dt
            if delta <= 0.0 && step > 2 {
                denseSamples.append(
                    HertzianHysteresisSample(
                        elapsedMicroseconds: Double(step) * dt * 1.0e6,
                        indentationMicrometers: 0.0,
                        contactForceNewtons: 0.0,
                        isLoadingPhase: false
                    )
                )
                break
            }
            let posDelta = max(0.0, delta)
            let force = stiffnessKh * posDelta * posDelta.squareRoot() * max(0.0, 1.0 + alpha * vel)
            let dDelta = posDelta - prevDelta
            if vel >= 0.0 {
                workLoading += force * max(0.0, dDelta)
            } else {
                workUnloading += force * max(0.0, -dDelta)
            }
            vel -= (force / massKg) * dt

            denseSamples.append(
                HertzianHysteresisSample(
                    elapsedMicroseconds: Double(step) * dt * 1.0e6,
                    indentationMicrometers: posDelta * 1.0e6,
                    contactForceNewtons: force,
                    isLoadingPhase: vel >= 0.0
                )
            )
        }

        let strideStep = max(1, denseSamples.count / 80)
        var compactLoop: [HertzianHysteresisSample] = []
        for idx in stride(from: 0, to: denseSamples.count, by: strideStep) {
            compactLoop.append(denseSamples[idx])
        }
        if let last = denseSamples.last, compactLoop.last != last {
            compactLoop.append(last)
        }

        let lossPct: Double
        if workLoading > 1.0e-9 {
            lossPct = min(max(((workLoading - workUnloading) / workLoading) * 100.0, 0.0), 95.0)
        } else {
            lossPct = 0.0
        }

        return HertzianContactReport(
            contactDurationSamples: Int(cTelemetry.contactDurationSamples),
            contactDurationMicroseconds: Double(cTelemetry.contactDurationMicroseconds),
            peakForceNewtons: Double(cTelemetry.peakContactForceNewtons),
            peakIndentationMicrometers: Double(cTelemetry.peakIndentationMeters) * 1.0e6,
            spectralCentroidHz: Double(cTelemetry.spectralCentroidHz),
            hysteresisEnergyLossPercent: lossPct,
            hysteresisLoopSamples: compactLoop
        )
    }
}
