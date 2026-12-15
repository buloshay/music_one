import Foundation

/// 【职责说明】封装离散状态空间卡尔曼滤波器（Kalman Filter）对含噪节拍周期或钟表日差序列的追踪估计报告。
/// 【设计模式】状态估计报告对象（Estimation DTO）。
/// 【设计原则】统计学透明原则：输出滤波后状态估计、最终卡尔曼增益、噪声方差压缩比与残差均方根。
public struct KalmanTempoAndBeatTrackingReport: Sendable, Codable, Equatable {
    /// 最终估计的稳态周期（毫秒）或频率状态值。
    public let finalEstimatedPeriodMs: Double
    /// 最终估计的一阶漂移速率（毫秒/拍）。
    public let finalEstimatedDriftMsPerBeat: Double
    /// 稳态收敛后的位置卡尔曼增益 $K_0 \in (0, 1)$。
    public let steadyStateKalmanGain: Double
    /// 原始测量噪声标准差（毫秒）。
    public let rawMeasurementJitterMs: Double
    /// 卡尔曼滤波后的估计误差标准差（毫秒）。
    public let filteredResidualJitterMs: Double
    /// 噪声抖动抑制比（分贝，$20 \log_{10}(\sigma_{\text{raw}} / \sigma_{\text{filt}})$）。
    public let jitterAttenuationDecibels: Double
    /// 逐拍滤波估计序列（毫秒）。
    public let filteredSeriesMs: [Double]

    /// 初始化卡尔曼滤波追踪报告。
    public init(
        finalEstimatedPeriodMs: Double,
        finalEstimatedDriftMsPerBeat: Double,
        steadyStateKalmanGain: Double,
        rawMeasurementJitterMs: Double,
        filteredResidualJitterMs: Double,
        jitterAttenuationDecibels: Double,
        filteredSeriesMs: [Double]
    ) {
        self.finalEstimatedPeriodMs = finalEstimatedPeriodMs
        self.finalEstimatedDriftMsPerBeat = finalEstimatedDriftMsPerBeat
        self.steadyStateKalmanGain = steadyStateKalmanGain
        self.rawMeasurementJitterMs = rawMeasurementJitterMs
        self.filteredResidualJitterMs = filteredResidualJitterMs
        self.jitterAttenuationDecibels = jitterAttenuationDecibels
        self.filteredSeriesMs = filteredSeriesMs
    }
}

/// 【职责说明】封装二阶比例-积分数字锁相环（PI-DPLL）在 MIDI 时钟或节拍同步下的锁定性能评估报告。
/// 【设计模式】控制系统报告对象（Control System DTO）。
/// 【设计原则】控制理论严谨原则：显式输出环路自然频率、阻尼比、稳态相位误差与抖动传递带宽。
public struct DigitalPhaseLockedLoopReport: Sendable, Codable, Equatable {
    /// 环路自然角频率（赫兹）。
    public let loopNaturalFrequencyHz: Double
    /// 环路阻尼比 $\zeta$（0.707 为巴特沃斯最优临界阻尼）。
    public let dampingRatioZeta: Double
    /// 最终收敛相位误差（毫秒）。
    public let finalPhaseErrorMs: Double
    /// 瞬态追踪过程中的最大相位超调量（毫秒）。
    public let peakPhaseOvershootMs: Double
    /// 是否在评估周期末尾实现稳定锁定（相位误差低于 2.5 ms）。
    public let isPhaseLocked: Bool
    /// 逐周期相位误差演化轨迹（毫秒）。
    public let phaseErrorTrajectoryMs: [Double]

    /// 初始化数字锁相环报告。
    public init(
        loopNaturalFrequencyHz: Double,
        dampingRatioZeta: Double,
        finalPhaseErrorMs: Double,
        peakPhaseOvershootMs: Double,
        isPhaseLocked: Bool,
        phaseErrorTrajectoryMs: [Double]
    ) {
        self.loopNaturalFrequencyHz = loopNaturalFrequencyHz
        self.dampingRatioZeta = dampingRatioZeta
        self.finalPhaseErrorMs = finalPhaseErrorMs
        self.peakPhaseOvershootMs = peakPhaseOvershootMs
        self.isPhaseLocked = isPhaseLocked
        self.phaseErrorTrajectoryMs = phaseErrorTrajectoryMs
    }
}

/// 【职责说明】封装单平均时间步长 $\tau$ 处的阿伦方差（Allan Variance）与阿伦偏差（ADEV）振荡器稳定度点。
/// 【设计模式】时频计量数据点（Time-Frequency Metrology DTO）。
/// 【设计原则】IEEE 1139 频标计量标准对齐原则：通过重叠阿伦方差区分白相位噪声、闪变噪声与随机游走漂移。
public struct AllanDeviationPoint: Identifiable, Sendable, Codable, Equatable {
    /// 聚类步长唯一标识。
    public let id: String
    /// 聚类平均因子 $m$（每个平均窗口包含的原始采样点数）。
    public let averagingClusterM: Int
    /// 对应的平均时间 $\tau = m \cdot \tau_0$（秒）。
    public let averagingTimeTauSeconds: Double
    /// 阿伦方差 $\sigma_y^2(\tau)$。
    public let allanVariance: Double
    /// 阿伦偏差 $\sigma_y(\tau) = \sqrt{\sigma_y^2(\tau)}$（无量纲相对频率稳定度）。
    public let allanDeviation: Double

    /// 初始化阿伦偏差数据点。
    public init(
        id: String,
        averagingClusterM: Int,
        averagingTimeTauSeconds: Double,
        allanVariance: Double,
        allanDeviation: Double
    ) {
        self.id = id
        self.averagingClusterM = averagingClusterM
        self.averagingTimeTauSeconds = averagingTimeTauSeconds
        self.allanVariance = allanVariance
        self.allanDeviation = allanDeviation
    }
}

/// 【职责说明】状态空间卡尔曼节拍追踪、二阶 PI 数字锁相环（DPLL）与 IEEE 1139 阿伦方差（Allan Variance）振荡器稳定度分析引擎。
/// 【设计模式】无状态领域控制与计量引擎（Stateless Control & Metrology Engine）。
/// 【设计原则】数值稳健性原则：采用 Joseph 稳定协方差更新思想与重叠阿伦方差估计器降低小样本置信区间波动。
public enum StateSpaceKalmanTrackingAndPhaseLockedLoopEngine: Sendable {
    /// 运行二维常速度状态空间卡尔曼滤波器 $[T_k, \dot{T}_k]^T$ 追踪含抖动的拍间间隔序列（或机械表走时周期序列）。
    public static func runTwoStateKalmanTracker(
        measuredPeriodsMs: [Double],
        processNoiseVariance: Double = 0.08,
        measurementNoiseVariance: Double = 4.5
    ) -> KalmanTempoAndBeatTrackingReport {
        guard let first = measuredPeriodsMs.first, measuredPeriodsMs.count >= 2 else {
            return KalmanTempoAndBeatTrackingReport(
                finalEstimatedPeriodMs: measuredPeriodsMs.first ?? 500.0,
                finalEstimatedDriftMsPerBeat: 0.0,
                steadyStateKalmanGain: 0.0,
                rawMeasurementJitterMs: 0.0,
                filteredResidualJitterMs: 0.0,
                jitterAttenuationDecibels: 0.0,
                filteredSeriesMs: measuredPeriodsMs
            )
        }

        let q = max(1e-6, processNoiseVariance)
        let r = max(1e-4, measurementNoiseVariance)

        // 状态向量 x = [period, drift]，2x2 协方差矩阵 P
        var x0 = first
        var x1 = 0.0
        var p00 = r
        var p01 = 0.0
        var p10 = 0.0
        var p11 = 1.0

        var filtered: [Double] = []
        filtered.reserveCapacity(measuredPeriodsMs.count)
        var lastGain0 = 0.0

        for z in measuredPeriodsMs {
            // 1. 预测步：x = F x, P = F P F^T + Q（F = [[1, 1], [0, 1]]）
            let predX0 = x0 + x1
            let predX1 = x1
            let predP00 = p00 + p10 + p01 + p11 + q
            let predP01 = p01 + p11
            let predP10 = p10 + p11
            let predP11 = p11 + q * 0.25

            // 2. 更新步：观测矩阵 H = [1, 0]
            let innovation = z - predX0
            let s = max(1e-9, predP00 + r)
            let k0 = predP00 / s
            let k1 = predP10 / s
            lastGain0 = k0

            x0 = predX0 + k0 * innovation
            x1 = predX1 + k1 * innovation

            p00 = (1.0 - k0) * predP00
            p01 = (1.0 - k0) * predP01
            p10 = predP10 - k1 * predP00
            p11 = max(1e-9, predP11 - k1 * predP01)

            filtered.append(x0)
        }

        let rawMean = measuredPeriodsMs.reduce(0.0, +) / Double(measuredPeriodsMs.count)
        let rawVar = measuredPeriodsMs.reduce(0.0) { $0 + pow($1 - rawMean, 2.0) } / Double(measuredPeriodsMs.count)
        let filtMean = filtered.reduce(0.0, +) / Double(filtered.count)
        let filtVar = filtered.reduce(0.0) { $0 + pow($1 - filtMean, 2.0) } / Double(filtered.count)

        let rawStd = sqrt(max(1e-12, rawVar))
        let filtStd = sqrt(max(1e-12, filtVar))
        let attenDb = 20.0 * log10(max(1e-6, rawStd / max(1e-6, filtStd)))

        return KalmanTempoAndBeatTrackingReport(
            finalEstimatedPeriodMs: x0,
            finalEstimatedDriftMsPerBeat: x1,
            steadyStateKalmanGain: lastGain0,
            rawMeasurementJitterMs: rawStd,
            filteredResidualJitterMs: filtStd,
            jitterAttenuationDecibels: attenDb,
            filteredSeriesMs: filtered
        )
    }

    /// 仿真二阶比例-积分数字锁相环（PI-DPLL）追踪外部 MIDI/节拍相位阶跃或斜坡偏移的锁定动态。
    public static func simulatePiDigitalPhaseLockedLoop(
        externalEventTimesMs: [Double],
        initialLocalPeriodMs: Double = 500.0,
        loopNaturalFrequencyHz: Double = 0.25,
        dampingRatioZeta: Double = 0.707
    ) -> DigitalPhaseLockedLoopReport {
        guard externalEventTimesMs.count >= 2 else {
            return DigitalPhaseLockedLoopReport(
                loopNaturalFrequencyHz: loopNaturalFrequencyHz,
                dampingRatioZeta: dampingRatioZeta,
                finalPhaseErrorMs: 0.0,
                peakPhaseOvershootMs: 0.0,
                isPhaseLocked: true,
                phaseErrorTrajectoryMs: []
            )
        }

        let zeta = max(0.25, min(2.0, dampingRatioZeta))
        let wn = 2.0 * Double.pi * max(0.05, min(2.0, loopNaturalFrequencyHz))
        let dtSec = max(0.05, initialLocalPeriodMs / 1000.0)

        // 离散化二阶环路比例增益 Kp 与积分增益 Ki
        let kp = min(0.85, 2.0 * zeta * wn * dtSec)
        let ki = min(0.45, wn * wn * dtSec * dtSec)

        var localTimeMs = externalEventTimesMs[0]
        var localPeriodMs = max(100.0, initialLocalPeriodMs)
        var integralAccum = 0.0

        var errors: [Double] = []
        errors.reserveCapacity(externalEventTimesMs.count)
        var peakAbsErr = 0.0

        for idx in 0..<externalEventTimesMs.count {
            let phaseErr = externalEventTimesMs[idx] - localTimeMs
            errors.append(phaseErr)
            peakAbsErr = max(peakAbsErr, abs(phaseErr))

            integralAccum += ki * phaseErr
            let controlDelta = kp * phaseErr + integralAccum
            localPeriodMs = max(80.0, min(2000.0, localPeriodMs + integralAccum * 0.25))
            localTimeMs += localPeriodMs + controlDelta
        }

        let finalErr = errors.last ?? 0.0
        return DigitalPhaseLockedLoopReport(
            loopNaturalFrequencyHz: loopNaturalFrequencyHz,
            dampingRatioZeta: zeta,
            finalPhaseErrorMs: finalErr,
            peakPhaseOvershootMs: peakAbsErr,
            isPhaseLocked: abs(finalErr) <= 2.5,
            phaseErrorTrajectoryMs: errors
        )
    }

    /// 计算相对频率偏差序列 $y[n]$ 在多尺度聚类因子 $m \in \{1, 2, 4, 8, 16, \dots\}$ 上的重叠阿伦方差（Overlapping Allan Variance）。
    public static func computeOverlappingAllanDeviation(
        fractionalFrequencySeries: [Double],
        baseSampleIntervalTau0Seconds: Double = 1.0
    ) -> [AllanDeviationPoint] {
        let n = fractionalFrequencySeries.count
        guard n >= 6 else { return [] }
        let tau0 = max(1e-6, baseSampleIntervalTau0Seconds)

        // 构造离散相位积分序列 x[k] = tau0 * sum_{i=0}^{k-1} y[i]
        var phaseX = [Double](repeating: 0.0, count: n + 1)
        for i in 0..<n {
            phaseX[i + 1] = phaseX[i] + fractionalFrequencySeries[i] * tau0
        }

        var points: [AllanDeviationPoint] = []
        var m = 1
        while 2 * m < n {
            let tau = Double(m) * tau0
            let termCount = n - 2 * m + 1
            var sumSq = 0.0
            for j in 0..<termCount {
                let secondDiff = phaseX[j + 2 * m] - 2.0 * phaseX[j + m] + phaseX[j]
                sumSq += secondDiff * secondDiff
            }
            let avar = sumSq / (2.0 * tau * tau * Double(max(1, termCount)))
            let adev = sqrt(max(0.0, avar))

            points.append(
                AllanDeviationPoint(
                    id: "adev_m\(m)",
                    averagingClusterM: m,
                    averagingTimeTauSeconds: tau,
                    allanVariance: avar,
                    allanDeviation: adev
                )
            )
            m *= 2
        }
        return points
    }
}
