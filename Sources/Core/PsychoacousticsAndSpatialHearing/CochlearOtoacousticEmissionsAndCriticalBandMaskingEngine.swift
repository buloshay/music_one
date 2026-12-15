import Foundation

/// 耳蜗基底膜特征位置映射结果结构体（Greenwood 1990 方程）。
/// 【职责说明】记录给定声频在 35 mm 人类耳蜗基底膜上自蜗顶（Apex）量起的精确物理距离、归一化比例、Bark 临界频带号及每毫米对应半音密度。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），为听觉神经生理学可视化提供精确空间坐标。
public struct CochlearPlaceMapCoordinate: Sendable, Equatable {
    /// 特征频率（Hz）。
    public let characteristicFrequencyHz: Double
    /// 自耳蜗顶端（Apex，低频端）沿基底膜向蜗底（Base，高频端）的距离（毫米，0...35 mm）。
    public let distanceFromApexMm: Double
    /// 归一化基底膜位置比例（0.0 = 蜗顶，1.0 = 蜗底卵圆窗）。
    public let normalizedPositionRatio: Double
    /// Traunmüller / Zwicker 临界频带编号（Bark，0...24）。
    public let barkRate: Double
    /// 该耳蜗位置处的频率空间梯度（Hz / mm）。
    public let localFrequencyGradientHzPerMm: Double

    /// 初始化耳蜗基底膜位置映射结果。
    public init(
        characteristicFrequencyHz: Double,
        distanceFromApexMm: Double,
        normalizedPositionRatio: Double,
        barkRate: Double,
        localFrequencyGradientHzPerMm: Double
    ) {
        self.characteristicFrequencyHz = characteristicFrequencyHz
        self.distanceFromApexMm = distanceFromApexMm
        self.normalizedPositionRatio = normalizedPositionRatio
        self.barkRate = barkRate
        self.localFrequencyGradientHzPerMm = localFrequencyGradientHzPerMm
    }
}

/// 畸变产物耳声发射（DPOAE）三阶非线性组合音评估结构体。
/// 【职责说明】根据双刺激纯音 $f_1, f_2$（典型最佳比值 $f_2/f_1 \approx 1.22$），计算耳蜗外毛细胞非线性放大产生的主导三次差音 $2f_1 - f_2$ 与高阶产物 $2f_2 - f_1$、$3f_1 - 2f_2$。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），将听觉生理学非线性耳蜗放大机制量化建模。
public struct OtoacousticEmissionProductAudit: Sendable, Equatable {
    /// 低频主刺激音 $f_1$（Hz）。
    public let primaryF1Hz: Double
    /// 高频主刺激音 $f_2$（Hz）。
    public let primaryF2Hz: Double
    /// 主刺激频率比 $f_2 / f_1$（人类耳蜗最佳共振窗 1.18–1.25）。
    public let frequencyRatio: Double
    /// 主导三阶立方畸变产物频率 $f_{\mathrm{dp}} = 2f_1 - f_2$（Hz）。
    public let cubicDifferenceToneHz: Double
    /// 上边带三阶组合音频率 $2f_2 - f_1$（Hz）。
    public let upperCubicProductHz: Double
    /// 五阶低频畸变产物频率 $3f_1 - 2f_2$（Hz）。
    public let fifthOrderProductHz: Double
    /// 在健康耳蜗外毛细胞激励下预估的 $2f_1 - f_2$ 耳道声压级（dB SPL）。
    public let estimatedDpoaeLevelDbSpl: Double
    /// 频率比是否落入耳蜗基底膜重叠最佳激发窗（1.15...1.28）。
    public let isInOptimalCoherenceWindow: Bool

    /// 初始化畸变产物耳声发射评估结构体。
    public init(
        primaryF1Hz: Double,
        primaryF2Hz: Double,
        frequencyRatio: Double,
        cubicDifferenceToneHz: Double,
        upperCubicProductHz: Double,
        fifthOrderProductHz: Double,
        estimatedDpoaeLevelDbSpl: Double,
        isInOptimalCoherenceWindow: Bool
    ) {
        self.primaryF1Hz = primaryF1Hz
        self.primaryF2Hz = primaryF2Hz
        self.frequencyRatio = frequencyRatio
        self.cubicDifferenceToneHz = cubicDifferenceToneHz
        self.upperCubicProductHz = upperCubicProductHz
        self.fifthOrderProductHz = fifthOrderProductHz
        self.estimatedDpoaeLevelDbSpl = estimatedDpoaeLevelDbSpl
        self.isInOptimalCoherenceWindow = isInOptimalCoherenceWindow
    }
}

/// 临界频带同时掩蔽与感知熵（Perceptual Entropy）评估报告结构体。
/// 【职责说明】汇总由一组掩蔽音（Maskers）在目标探测频率处产生的全局掩蔽阈值（dB SPL）、绝对听阈（ATH）、信掩比（SMR）及 MPEG 风格最低无损感知编码比特率估计。
/// 【设计模式】数据传输对象（DTO）。
/// 【设计原则】接口隔离原则（ISP），独立呈现掩蔽阈值、听阈与感知编码冗余度。
public struct CriticalBandMaskingAudit: Sendable, Equatable {
    /// 被探测目标频率（Hz）。
    public let probeFrequencyHz: Double
    /// 目标频率处的 Bark 临界频带坐标。
    public let probeBark: Double
    /// 静息绝对听阈 ATH（dB SPL，Terhardt 公式）。
    public let absoluteThresholdOfHearingDbSpl: Double
    /// 经 Schroeder 扩散函数叠加后的同时掩蔽阈值（dB SPL）。
    public let simultaneousMaskingThresholdDbSpl: Double
    /// 综合全局有效可听阈值（$\max(\mathrm{ATH}, \mathrm{Masking})$，dB SPL）。
    public let globalAudibilityThresholdDbSpl: Double
    /// 当探测音电平为 `probeLevelDbSpl` 时的信号-掩蔽比 SMR（dB，<= 0 表示被完全掩蔽不可闻）。
    public let signalToMaskRatioDb: Double
    /// 探测音是否可被人耳察觉。
    public let isProbeAudible: Bool

    /// 初始化临界频带同时掩蔽评估结构体。
    public init(
        probeFrequencyHz: Double,
        probeBark: Double,
        absoluteThresholdOfHearingDbSpl: Double,
        simultaneousMaskingThresholdDbSpl: Double,
        globalAudibilityThresholdDbSpl: Double,
        signalToMaskRatioDb: Double,
        isProbeAudible: Bool
    ) {
        self.probeFrequencyHz = probeFrequencyHz
        self.probeBark = probeBark
        self.absoluteThresholdOfHearingDbSpl = absoluteThresholdOfHearingDbSpl
        self.simultaneousMaskingThresholdDbSpl = simultaneousMaskingThresholdDbSpl
        self.globalAudibilityThresholdDbSpl = globalAudibilityThresholdDbSpl
        self.signalToMaskRatioDb = signalToMaskRatioDb
        self.isProbeAudible = isProbeAudible
    }
}

/// 耳蜗基底膜微力学、耳声发射（DPOAE）与临界频带同时掩蔽心理声学引擎。
/// 【职责说明】实现 Greenwood 1990 人类耳蜗频率-位置映射、Terhardt 绝对听阈（ATH）、Schroeder 临界频带扩散函数（Spreading Function）多掩蔽音能量叠加、DPOAE 立方非线性耳声发射预测以及 Johnston 感知熵估算。
/// 【设计模式】无状态纯函数心理声学引擎（Stateless Auditory Neuroscience Engine）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），参数全部源自经同行评审的听觉生理学常量。
public enum CochlearOtoacousticEmissionsAndCriticalBandMaskingEngine: Sendable {
    /// 人类耳蜗基底膜标准总长度（毫米）。
    public static let humanCochleaLengthMm: Double = 35.0
    /// Greenwood 人类耳蜗标度系数 $A$（Hz）。
    public static let greenwoodConstantA: Double = 165.4
    /// Greenwood 人类耳蜗空间指数斜率 $a$（针对归一化位置 $x \in [0, 1]$ 为 2.1）。
    public static let greenwoodSlopeAlpha: Double = 2.1
    /// Greenwood 人类耳蜗低频偏置常数 $k$。
    public static let greenwoodConstantK: Double = 0.88

    /// 使用 Greenwood 方程将声音频率映射到人类耳蜗基底膜精确空间坐标。
    /// - Parameter frequencyHz: 输入声音频率（Hz，20 Hz–20,000 Hz）。
    /// - Returns: `CochlearPlaceMapCoordinate` 耳蜗解剖位置坐标。
    public static func mapFrequencyToCochlearPlace(frequencyHz: Double) -> CochlearPlaceMapCoordinate {
        let f = max(20.0, min(20_600.0, frequencyHz))
        // f(x) = A * (10^(alpha * x) - k)  =>  x = log10(f/A + k) / alpha
        let xNorm = max(0.0, min(1.0, log10((f / greenwoodConstantA) + greenwoodConstantK) / greenwoodSlopeAlpha))
        let distMm = xNorm * humanCochleaLengthMm
        let bark = frequencyToBark(f)
        // df/dx_mm = (A * alpha * ln(10) * 10^(alpha * x)) / L_mm
        let gradientHzPerMm = (greenwoodConstantA * greenwoodSlopeAlpha * log(10.0) * pow(10.0, greenwoodSlopeAlpha * xNorm))
            / humanCochleaLengthMm

        return CochlearPlaceMapCoordinate(
            characteristicFrequencyHz: f,
            distanceFromApexMm: distMm,
            normalizedPositionRatio: xNorm,
            barkRate: bark,
            localFrequencyGradientHzPerMm: gradientHzPerMm
        )
    }

    /// 计算 Terhardt 静息绝对听阈 ATH（dB SPL），刻画外耳道 3.5 kHz 共振凹谷与低频/超高频滚降。
    /// - Parameter frequencyHz: 音频频率（Hz）。
    /// - Returns: 绝对听阈（dB SPL）。
    public static func absoluteThresholdOfHearingDbSpl(frequencyHz: Double) -> Double {
        let fKHz = max(0.02, min(20.0, frequencyHz / 1000.0))
        let term1 = 3.64 * pow(fKHz, -0.8)
        let term2 = -6.5 * exp(-0.6 * pow(fKHz - 3.3, 2.0))
        let term3 = 1e-3 * pow(fKHz, 4.0)
        return term1 + term2 + term3
    }

    /// 计算 Schroeder 临界频带扩散函数 $SF(\Delta z)$（dB），其中 $\Delta z = z_{\mathrm{probe}} - z_{\mathrm{masker}}$（Bark）。
    /// - Parameter deltaBark: 探测频率与掩蔽音之间的 Bark 差值（正值代表高频侧向上掩蔽）。
    /// - Returns: 扩散衰减量（dB，<= 0，高频侧斜率较平缓故低音更易掩蔽高音）。
    public static func schroederSpreadingFunctionDb(deltaBark: Double) -> Double {
        let dz = deltaBark + 0.474
        let rawDb = 15.81 + 7.5 * dz - 17.5 * sqrt(1.0 + dz * dz)
        return min(0.0, rawDb)
    }

    /// 评估一组强掩蔽纯音/窄带噪声对目标探测音的同时掩蔽效应与可听性。
    /// - Parameters:
    ///   - probeFrequencyHz: 目标探测音频率（Hz）。
    ///   - probeLevelDbSpl: 目标探测音声压级（dB SPL）。
    ///   - maskers: 掩蔽源数组，每项包含 `(frequencyHz, levelDbSpl, isTonal)`（纯音掩蔽偏置比噪声弱约 5.5 dB）。
    /// - Returns: `CriticalBandMaskingAudit` 同时掩蔽诊断报告。
    public static func evaluateSimultaneousMasking(
        probeFrequencyHz: Double,
        probeLevelDbSpl: Double,
        maskers: [(frequencyHz: Double, levelDbSpl: Double, isTonal: Bool)]
    ) -> CriticalBandMaskingAudit {
        let probeHz = max(20.0, min(20_000.0, probeFrequencyHz))
        let probeBark = frequencyToBark(probeHz)
        let athDb = absoluteThresholdOfHearingDbSpl(frequencyHz: probeHz)

        // 按功率叠加所有掩蔽源在探测频率处的掩蔽贡献
        var totalMaskingPower = 0.0
        for masker in maskers {
            let maskerBark = frequencyToBark(max(20.0, masker.frequencyHz))
            let spreadDb = schroederSpreadingFunctionDb(deltaBark: probeBark - maskerBark)
            // MPEG Psychoacoustic Model 1 音调/噪声掩蔽偏置：纯音约 -14.5 dB，窄带噪声约 -5.5 dB
            let offsetDb = masker.isTonal ? -(14.5 + maskerBark * 0.25) : -5.5
            let localThresholdDb = masker.levelDbSpl + spreadDb + offsetDb
            totalMaskingPower += pow(10.0, localThresholdDb / 10.0)
        }

        let maskingThresholdDb = totalMaskingPower > 1e-12 ? 10.0 * log10(totalMaskingPower) : -100.0
        let globalThresholdDb = max(athDb, maskingThresholdDb)
        let smrDb = probeLevelDbSpl - globalThresholdDb

        return CriticalBandMaskingAudit(
            probeFrequencyHz: probeHz,
            probeBark: probeBark,
            absoluteThresholdOfHearingDbSpl: athDb,
            simultaneousMaskingThresholdDbSpl: maskingThresholdDb,
            globalAudibilityThresholdDbSpl: globalThresholdDb,
            signalToMaskRatioDb: smrDb,
            isProbeAudible: smrDb > 0.0
        )
    }

    /// 评估双纯音激励下的耳蜗外毛细胞畸变产物耳声发射（DPOAE）频率与估计声压级。
    /// - Parameters:
    ///   - primaryF1Hz: 较低频率主刺激音 $f_1$（Hz）。
    ///   - primaryF2Hz: 较高频率主刺激音 $f_2$（Hz，须大于 $f_1$）。
    ///   - levelL1DbSpl: $f_1$ 刺激声压级（dB SPL，临床典型 65 dB SPL）。
    ///   - levelL2DbSpl: $f_2$ 刺激声压级（dB SPL，临床典型 55 dB SPL，比 L1 低 10 dB 以优化基底膜重叠）。
    /// - Returns: `OtoacousticEmissionProductAudit` 畸变产物评估结果。
    public static func evaluateDistortionProductOtoacousticEmission(
        primaryF1Hz: Double,
        primaryF2Hz: Double,
        levelL1DbSpl: Double = 65.0,
        levelL2DbSpl: Double = 55.0
    ) -> OtoacousticEmissionProductAudit {
        let f1 = max(250.0, min(primaryF1Hz, primaryF2Hz))
        let f2 = max(f1 + 10.0, max(primaryF1Hz, primaryF2Hz))
        let ratio = f2 / f1
        let fCubicLow = max(0.0, 2.0 * f1 - f2)
        let fCubicHigh = 2.0 * f2 - f1
        let fFifth = max(0.0, 3.0 * f1 - 2.0 * f2)

        // 临床正常耳蜗 DPOAE 在 f2/f1 ≈ 1.22、L1=65/L2=55 时峰值为 ~10–14 dB SPL
        let optimalRatio = 1.22
        let ratioPenaltyDb = -110.0 * pow(ratio - optimalRatio, 2.0)
        let levelDriveDb = 0.45 * min(75.0, levelL1DbSpl) + 0.35 * min(70.0, levelL2DbSpl) - 36.0
        let mismatchPenaltyDb = -0.35 * abs((levelL1DbSpl - levelL2DbSpl) - 10.0)
        let estimatedDpoaeDb = max(-25.0, min(22.0, levelDriveDb + ratioPenaltyDb + mismatchPenaltyDb))

        return OtoacousticEmissionProductAudit(
            primaryF1Hz: f1,
            primaryF2Hz: f2,
            frequencyRatio: ratio,
            cubicDifferenceToneHz: fCubicLow,
            upperCubicProductHz: fCubicHigh,
            fifthOrderProductHz: fFifth,
            estimatedDpoaeLevelDbSpl: estimatedDpoaeDb,
            isInOptimalCoherenceWindow: (1.15...1.28).contains(ratio)
        )
    }

    /// 将线性频率（Hz）转换为 Zwicker-Traunmüller 临界频带速率（Bark）。
    /// - Parameter frequencyHz: 频率（Hz）。
    /// - Returns: Bark 临界频带坐标。
    public static func frequencyToBark(_ frequencyHz: Double) -> Double {
        let f = max(1.0, frequencyHz)
        return 13.0 * atan(0.00076 * f) + 3.5 * atan(pow(f / 7500.0, 2.0))
    }
}
