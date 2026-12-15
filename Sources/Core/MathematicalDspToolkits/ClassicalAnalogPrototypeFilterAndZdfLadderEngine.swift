import Foundation

/// 【职责说明】定义经典模拟原型滤波器家族，涵盖巴特沃斯、切比雪夫 I/II 型与贝塞尔-汤姆逊最大平坦群延迟滤波器。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分幅频平坦度、过渡带陡峭度与相位线性度目标。
public enum AnalogFilterPrototypeFamily: String, CaseIterable, Sendable, Codable {
    /// 巴特沃斯最大平坦通带滤波器（Butterworth Maximally Flat Magnitude）。
    case butterworth
    /// 切比雪夫 I 型通带等波纹滤波器（Chebyshev Type I Equiripple Passband）。
    case chebyshevTypeI
    /// 切比雪夫 II 型阻带等波纹滤波器（Chebyshev Type II Inverse Chebyshev）。
    case chebyshevTypeII
    /// 贝塞尔-汤姆逊最大平坦群延迟滤波器（Bessel-Thomson Maximally Flat Group Delay）。
    case besselThomson

    /// 英文显示名称。
    public var displayName: String {
        switch self {
        case .butterworth:
            return "Butterworth Maximally Flat"
        case .chebyshevTypeI:
            return "Chebyshev Type I (Passband Ripple)"
        case .chebyshevTypeII:
            return "Chebyshev Type II (Stopband Ripple)"
        case .besselThomson:
            return "Bessel-Thomson Linear Phase"
        }
    }
}

/// 【职责说明】表示复平面上的极点或零点坐标（用于 s 域模拟原型或 z 域双线性变换结果）。
/// 【设计模式】不可变值对象模式（Immutable Value Object）。
/// 【设计原则】值语义原则：确保复数极零点运算无可变状态副作用。
public struct ComplexPoleZeroPoint: Sendable, Codable, Equatable {
    /// 实部 $\sigma$ 或 $\operatorname{Re}(z)$。
    public let real: Double
    /// 虚部 $\omega$ 或 $\operatorname{Im}(z)$。
    public let imaginary: Double

    /// 极点或零点的模长 $|s|$ 或 $|z|$。
    public var magnitude: Double {
        hypot(real, imaginary)
    }

    /// 极点或零点的辐角（弧度）。
    public var angleRadians: Double {
        atan2(imaginary, real)
    }

    /// 初始化复平面坐标点。
    public init(real: Double, imaginary: Double) {
        self.real = real
        self.imaginary = imaginary
    }
}

/// 【职责说明】表示二阶数字双二阶节（Direct Form II Transposed Biquad Section）的归一化系数。
/// 【设计模式】数字信号处理系数载体（DSP Coefficient DTO）。
/// 【设计原则】数值稳定性原则：通过级联二阶节避免高阶直接型多项式的极点漂移。
public struct DigitalBiquadCoefficients: Identifiable, Sendable, Codable, Equatable {
    /// 二阶节唯一标识。
    public let id: String
    /// 前馈系数 $b_0$。
    public let b0: Double
    /// 前馈系数 $b_1$。
    public let b1: Double
    /// 前馈系数 $b_2$。
    public let b2: Double
    /// 反馈系数 $a_1$（对应 $1 + a_1 z^{-1} + a_2 z^{-2}$）。
    public let a1: Double
    /// 反馈系数 $a_2$。
    public let a2: Double

    /// 初始化数字二阶节系数。
    public init(id: String, b0: Double, b1: Double, b2: Double, a1: Double, a2: Double) {
        self.id = id
        self.b0 = b0
        self.b1 = b1
        self.b2 = b2
        self.a1 = a1
        self.a2 = a2
    }
}

/// 【职责说明】封装双线性变换级联数字滤波器的完整设计结果与频域响应摘要。
/// 【设计模式】聚合结果对象（Aggregate Result DTO）。
/// 【设计原则】高内聚原则：统一管理模拟极点、预畸变截止频率与数字级联二阶节。
public struct AnalogPrototypeDigitalFilterDesign: Sendable, Codable, Equatable {
    /// 模拟原型家族类型。
    public let family: AnalogFilterPrototypeFamily
    /// 滤波器阶数（2 至 8 阶）。
    public let order: Int
    /// 目标 -3 dB 截止频率（赫兹）。
    public let cutoffFrequencyHz: Double
    /// 采样率（赫兹）。
    public let sampleRateHz: Double
    /// 双线性变换预畸变模拟角频率 $\Omega_c = 2 f_s \tan(\pi f_c / f_s)$。
    public let prewarpedAnalogOmega: Double
    /// 归一化模拟原型 s 平面极点列表。
    public let analogPrototypePoles: [ComplexPoleZeroPoint]
    /// 级联数字二阶节系数列表。
    public let biquadSections: [DigitalBiquadCoefficients]
    /// 通带截止频率处的群延迟（毫秒）。
    public let cutoffGroupDelayMilliseconds: Double
    /// 阶跃响应估计过冲百分比（%）。
    public let estimatedStepOvershootPercent: Double

    /// 初始化模拟原型数字滤波器设计结果。
    public init(
        family: AnalogFilterPrototypeFamily,
        order: Int,
        cutoffFrequencyHz: Double,
        sampleRateHz: Double,
        prewarpedAnalogOmega: Double,
        analogPrototypePoles: [ComplexPoleZeroPoint],
        biquadSections: [DigitalBiquadCoefficients],
        cutoffGroupDelayMilliseconds: Double,
        estimatedStepOvershootPercent: Double
    ) {
        self.family = family
        self.order = order
        self.cutoffFrequencyHz = cutoffFrequencyHz
        self.sampleRateHz = sampleRateHz
        self.prewarpedAnalogOmega = prewarpedAnalogOmega
        self.analogPrototypePoles = analogPrototypePoles
        self.biquadSections = biquadSections
        self.cutoffGroupDelayMilliseconds = cutoffGroupDelayMilliseconds
        self.estimatedStepOvershootPercent = estimatedStepOvershootPercent
    }
}

/// 【职责说明】封装零延迟反馈（ZDF/TPT）四极点 Moog 晶体管梯形滤波器在非线性驱动下的单步或批次仿真快照。
/// 【设计模式】仿真状态快照对象（Simulation Snapshot DTO）。
/// 【设计原则】单一职责原则（SRP）：分离四级积分器状态、自激阈值与谐波失真评估。
public struct ZdfMoogLadderSimulationReport: Sendable, Codable, Equatable {
    /// 标称截止频率（赫兹）。
    public let cutoffFrequencyHz: Double
    /// 共振反馈系数 $k \in [0, 4.2]$（$k = 4.0$ 为线性自激临界点）。
    public let resonanceFeedbackK: Double
    /// 输入饱和驱动增益（模拟晶体管对管热电压 $V_T$ 过载）。
    public let transistorDriveGain: Double
    /// 四极点梯形滤波器在截止频率处的直流补偿增益。
    public let passbandCompensationGain: Double
    /// 输出脉冲响应能量峰值。
    public let peakOutputAmplitude: Double
    /// 估计的三次谐波失真比（THD3，百分比）。
    public let thirdHarmonicDistortionPercent: Double
    /// 是否处于自激振荡状态。
    public let isSelfOscillating: Bool
    /// 输出采样波形片段（用于示波器渲染）。
    public let outputSamples: [Double]

    /// 初始化 ZDF Moog 梯形滤波器仿真报告。
    public init(
        cutoffFrequencyHz: Double,
        resonanceFeedbackK: Double,
        transistorDriveGain: Double,
        passbandCompensationGain: Double,
        peakOutputAmplitude: Double,
        thirdHarmonicDistortionPercent: Double,
        isSelfOscillating: Bool,
        outputSamples: [Double]
    ) {
        self.cutoffFrequencyHz = cutoffFrequencyHz
        self.resonanceFeedbackK = resonanceFeedbackK
        self.transistorDriveGain = transistorDriveGain
        self.passbandCompensationGain = passbandCompensationGain
        self.peakOutputAmplitude = peakOutputAmplitude
        self.thirdHarmonicDistortionPercent = thirdHarmonicDistortionPercent
        self.isSelfOscillating = isSelfOscillating
        self.outputSamples = outputSamples
    }
}

/// 【职责说明】封装 Oberheim SEM 拓扑保留变换状态变量滤波器（TPT SVF）的四路并行输出响应。
/// 【设计模式】值对象模式（Value Object）。
/// 【设计原则】并行无耦合原则：单次矩阵求逆同时提供低通、带通、高通与陷波输出。
public struct TptStateVariableFilterFrame: Sendable, Codable, Equatable {
    /// 低通输出（Low-Pass）。
    public let lowPass: Double
    /// 带通输出（Band-Pass）。
    public let bandPass: Double
    /// 高通输出（High-Pass）。
    public let highPass: Double
    /// 陷波输出（Notch = LP + HP）。
    public let notch: Double

    /// 初始化 TPT SVF 单帧四路输出。
    public init(lowPass: Double, bandPass: Double, highPass: Double, notch: Double) {
        self.lowPass = lowPass
        self.bandPass = bandPass
        self.highPass = highPass
        self.notch = notch
    }
}

/// 【职责说明】经典模拟原型滤波器（Butterworth/Chebyshev/Bessel-Thomson）双线性变换设计器与零延迟反馈（ZDF/TPT）Moog 梯形及 Oberheim SVF 物理建模求解器。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】数学严格性原则：采用预畸变双线性变换与梯形积分（Trapezoidal Rule）确保高频截止不发散且共振调谐精确。
public enum ClassicalAnalogPrototypeFilterAndZdfLadderEngine: Sendable {
    /// 贝塞尔-汤姆逊 2 阶至 6 阶预计算归一化 s 平面左半平面极点表（按 3 dB 带宽归一化）。
    private static let normalizedBesselPolesByOrder: [Int: [ComplexPoleZeroPoint]] = [
        2: [
            ComplexPoleZeroPoint(real: -1.10160, imaginary: 0.63601),
            ComplexPoleZeroPoint(real: -1.10160, imaginary: -0.63601)
        ],
        3: [
            ComplexPoleZeroPoint(real: -1.32268, imaginary: 0.0),
            ComplexPoleZeroPoint(real: -1.04741, imaginary: 0.99926),
            ComplexPoleZeroPoint(real: -1.04741, imaginary: -0.99926)
        ],
        4: [
            ComplexPoleZeroPoint(real: -1.37007, imaginary: 0.41025),
            ComplexPoleZeroPoint(real: -1.37007, imaginary: -0.41025),
            ComplexPoleZeroPoint(real: -0.99521, imaginary: 1.25711),
            ComplexPoleZeroPoint(real: -0.99521, imaginary: -1.25711)
        ],
        5: [
            ComplexPoleZeroPoint(real: -1.50232, imaginary: 0.0),
            ComplexPoleZeroPoint(real: -1.38088, imaginary: 0.71791),
            ComplexPoleZeroPoint(real: -1.38088, imaginary: -0.71791),
            ComplexPoleZeroPoint(real: -0.95768, imaginary: 1.47112),
            ComplexPoleZeroPoint(real: -0.95768, imaginary: -1.47112)
        ],
        6: [
            ComplexPoleZeroPoint(real: -1.57149, imaginary: 0.32090),
            ComplexPoleZeroPoint(real: -1.57149, imaginary: -0.32090),
            ComplexPoleZeroPoint(real: -1.38186, imaginary: 0.97147),
            ComplexPoleZeroPoint(real: -1.38186, imaginary: -0.97147),
            ComplexPoleZeroPoint(real: -0.93066, imaginary: 1.66186),
            ComplexPoleZeroPoint(real: -0.93066, imaginary: -1.66186)
        ]
    ]

    /// 设计指定模拟原型家族的级联数字低通滤波器，返回 s 平面极点、双线性变换二阶节与群延迟估计。
    public static func designDigitalLowPassFilter(
        family: AnalogFilterPrototypeFamily,
        order: Int,
        cutoffFrequencyHz: Double,
        sampleRateHz: Double = 48_000.0,
        rippleDecibels: Double = 1.0
    ) -> AnalogPrototypeDigitalFilterDesign {
        let safeOrder = max(2, min(8, order))
        let safeFs = max(8_000.0, sampleRateHz)
        let safeFc = max(20.0, min(safeFs * 0.45, cutoffFrequencyHz))
        let safeRipple = max(0.05, min(6.0, rippleDecibels))

        let prewarpedOmega = 2.0 * safeFs * tan((Double.pi * safeFc) / safeFs)
        let analogPoles = computeNormalizedAnalogPoles(
            family: family,
            order: safeOrder,
            rippleDecibels: safeRipple
        )

        let sections = bilinearTransformPolesToBiquads(
            analogPoles: analogPoles,
            prewarpedOmega: prewarpedOmega,
            sampleRateHz: safeFs
        )

        let groupDelayMs = evaluateCascadeGroupDelayMilliseconds(
            sections: sections,
            frequencyHz: safeFc,
            sampleRateHz: safeFs
        )
        let overshootPercent = estimateStepOvershootPercent(
            family: family,
            order: safeOrder,
            rippleDecibels: safeRipple
        )

        return AnalogPrototypeDigitalFilterDesign(
            family: family,
            order: safeOrder,
            cutoffFrequencyHz: safeFc,
            sampleRateHz: safeFs,
            prewarpedAnalogOmega: prewarpedOmega,
            analogPrototypePoles: analogPoles,
            biquadSections: sections,
            cutoffGroupDelayMilliseconds: groupDelayMs,
            estimatedStepOvershootPercent: overshootPercent
        )
    }

    /// 计算级联数字二阶节在给定频率处的幅频响应（分贝）与相位响应（弧度）。
    public static func evaluateFrequencyResponse(
        sections: [DigitalBiquadCoefficients],
        frequencyHz: Double,
        sampleRateHz: Double
    ) -> (magnitudeDecibels: Double, phaseRadians: Double) {
        let omega = (2.0 * Double.pi * max(1.0, frequencyHz)) / max(1_000.0, sampleRateHz)
        let c1 = cos(-omega)
        let s1 = sin(-omega)
        let c2 = cos(-2.0 * omega)
        let s2 = sin(-2.0 * omega)

        var totalMag = 1.0
        var totalPhase = 0.0

        for sec in sections {
            let numR = sec.b0 + sec.b1 * c1 + sec.b2 * c2
            let numI = sec.b1 * s1 + sec.b2 * s2
            let denR = 1.0 + sec.a1 * c1 + sec.a2 * c2
            let denI = sec.a1 * s1 + sec.a2 * s2

            let numMag = hypot(numR, numI)
            let denMag = max(1e-12, hypot(denR, denI))
            totalMag *= (numMag / denMag)
            totalPhase += atan2(numI, numR) - atan2(denI, denR)
        }

        let db = 20.0 * log10(max(1e-9, totalMag))
        return (magnitudeDecibels: db, phaseRadians: totalPhase)
    }

    /// 仿真零延迟反馈（ZDF/TPT）四极点 Moog 晶体管梯形滤波器对输入缓冲区的非线性响应。
    public static func simulateZdfMoogLadder(
        inputSamples: [Double],
        cutoffFrequencyHz: Double,
        resonanceFeedbackK: Double,
        transistorDriveGain: Double = 1.25,
        sampleRateHz: Double = 48_000.0
    ) -> ZdfMoogLadderSimulationReport {
        let safeFs = max(8_000.0, sampleRateHz)
        let safeFc = max(20.0, min(safeFs * 0.42, cutoffFrequencyHz))
        let k = max(0.0, min(4.2, resonanceFeedbackK))
        let drive = max(0.2, min(6.0, transistorDriveGain))

        // 梯形积分预畸变参数 g = tan(pi * fc / fs), G = g / (1 + g)
        let g = tan((Double.pi * safeFc) / safeFs)
        let bigG = g / (1.0 + g)
        let g2 = bigG * bigG
        let g3 = g2 * bigG
        let g4 = g3 * bigG

        var s1 = 0.0
        var s2 = 0.0
        var s3 = 0.0
        var s4 = 0.0

        let compensation = 1.0 + 0.5 * k
        var output: [Double] = []
        output.reserveCapacity(inputSamples.count)
        var peakAmp = 0.0

        for xRaw in inputSamples {
            // 求解无延迟反馈回路：u = (x_driven - k * S) / (1 + k * G^4)
            let sFeedback = g3 * s1 + g2 * s2 + bigG * s3 + s4
            let xDriven = tanh(xRaw * drive * compensation)
            let u = (xDriven - k * sFeedback) / (1.0 + k * g4)

            // 级联四级 TPT 单极点饱和积分器
            let v1 = (tanh(u) - s1) * bigG
            let y1 = v1 + s1
            s1 = y1 + v1

            let v2 = (y1 - s2) * bigG
            let y2 = v2 + s2
            s2 = y2 + v2

            let v3 = (y2 - s3) * bigG
            let y3 = v3 + s3
            s3 = y3 + v3

            let v4 = (y3 - s4) * bigG
            let y4 = v4 + s4
            s4 = y4 + v4

            peakAmp = max(peakAmp, abs(y4))
            output.append(y4)
        }

        // 双曲正切级数展开 tanh(x) ≈ x - x^3/3 对应的三次谐波失真估计
        let thd3Percent = min(38.0, (pow(min(2.5, drive * 0.45), 2.0) / 3.0) * 100.0)

        return ZdfMoogLadderSimulationReport(
            cutoffFrequencyHz: safeFc,
            resonanceFeedbackK: k,
            transistorDriveGain: drive,
            passbandCompensationGain: compensation,
            peakOutputAmplitude: peakAmp,
            thirdHarmonicDistortionPercent: thd3Percent,
            isSelfOscillating: k >= 3.92,
            outputSamples: output
        )
    }

    /// 运行 Oberheim SEM 拓扑保留状态变量滤波器（TPT SVF）批量处理，返回每帧 LP/BP/HP/Notch 输出。
    public static func processTptStateVariableFilter(
        inputSamples: [Double],
        cutoffFrequencyHz: Double,
        qualityFactorQ: Double,
        sampleRateHz: Double = 48_000.0
    ) -> [TptStateVariableFilterFrame] {
        let safeFs = max(8_000.0, sampleRateHz)
        let safeFc = max(20.0, min(safeFs * 0.45, cutoffFrequencyHz))
        let safeQ = max(0.35, min(25.0, qualityFactorQ))

        let g = tan((Double.pi * safeFc) / safeFs)
        let k = 1.0 / safeQ
        let a1 = 1.0 / (1.0 + g * (g + k))
        let a2 = g * a1
        let a3 = g * a2

        var ic1eq = 0.0
        var ic2eq = 0.0
        var frames: [TptStateVariableFilterFrame] = []
        frames.reserveCapacity(inputSamples.count)

        for v0 in inputSamples {
            let v3 = v0 - ic2eq
            let v1 = a1 * ic1eq + a2 * v3
            let v2 = ic2eq + a2 * ic1eq + a3 * v3

            ic1eq = 2.0 * v1 - ic1eq
            ic2eq = 2.0 * v2 - ic2eq

            let low = v2
            let band = v1
            let high = v0 - k * v1 - v2
            let notch = low + high

            frames.append(
                TptStateVariableFilterFrame(
                    lowPass: low,
                    bandPass: band,
                    highPass: high,
                    notch: notch
                )
            )
        }
        return frames
    }

    /// 计算归一化模拟原型滤波器在 s 平面左半平面的极点分布。
    private static func computeNormalizedAnalogPoles(
        family: AnalogFilterPrototypeFamily,
        order: Int,
        rippleDecibels: Double
    ) -> [ComplexPoleZeroPoint] {
        switch family {
        case .butterworth:
            return (0..<order).map { k in
                let theta = Double.pi * (2.0 * Double(k) + Double(order) + 1.0) / (2.0 * Double(order))
                return ComplexPoleZeroPoint(real: cos(theta), imaginary: sin(theta))
            }

        case .chebyshevTypeI:
            let epsilon = sqrt(max(1e-6, pow(10.0, rippleDecibels / 10.0) - 1.0))
            let mu = asinh(1.0 / epsilon) / Double(order)
            let sinhMu = sinh(mu)
            let coshMu = cosh(mu)
            return (0..<order).map { k in
                let angle = Double.pi * (2.0 * Double(k) + 1.0) / (2.0 * Double(order))
                return ComplexPoleZeroPoint(
                    real: -sinhMu * sin(angle),
                    imaginary: coshMu * cos(angle)
                )
            }

        case .chebyshevTypeII:
            let stopbandAttenDb = max(20.0, rippleDecibels * 24.0)
            let epsilon = 1.0 / sqrt(max(1.0, pow(10.0, stopbandAttenDb / 10.0) - 1.0))
            let mu = asinh(1.0 / epsilon) / Double(order)
            let sinhMu = sinh(mu)
            let coshMu = cosh(mu)
            return (0..<order).map { k in
                let angle = Double.pi * (2.0 * Double(k) + 1.0) / (2.0 * Double(order))
                let sr = -sinhMu * sin(angle)
                let si = coshMu * cos(angle)
                let denom = max(1e-9, sr * sr + si * si)
                return ComplexPoleZeroPoint(real: sr / denom, imaginary: -si / denom)
            }

        case .besselThomson:
            let clamped = max(2, min(6, order))
            return normalizedBesselPolesByOrder[clamped] ?? normalizedBesselPolesByOrder[4] ?? []
        }
    }

    /// 将模拟左半平面极点配对并通过双线性变换映射为级联数字二阶节。
    private static func bilinearTransformPolesToBiquads(
        analogPoles: [ComplexPoleZeroPoint],
        prewarpedOmega: Double,
        sampleRateHz: Double
    ) -> [DigitalBiquadCoefficients] {
        let twoFs = 2.0 * sampleRateHz
        var used = Array(repeating: false, count: analogPoles.count)
        var sections: [DigitalBiquadCoefficients] = []
        var sectionIndex = 0

        for i in 0..<analogPoles.count where !used[i] {
            let p1 = analogPoles[i]
            used[i] = true

            // 查找共轭配对极点
            var conjugateIdx: Int?
            for j in (i + 1)..<analogPoles.count where !used[j] {
                let p2 = analogPoles[j]
                if abs(p1.real - p2.real) < 1e-4 && abs(p1.imaginary + p2.imaginary) < 1e-4 {
                    conjugateIdx = j
                    break
                }
            }

            if let cj = conjugateIdx {
                used[cj] = true
                let sigma = p1.real * prewarpedOmega
                let omega = p1.imaginary * prewarpedOmega
                // 模拟二阶分母：s^2 + alpha*s + beta
                let alpha = -2.0 * sigma
                let beta = sigma * sigma + omega * omega

                let k2 = twoFs * twoFs
                let a0 = k2 + alpha * twoFs + beta
                let a1 = (2.0 * beta - 2.0 * k2) / a0
                let a2 = (k2 - alpha * twoFs + beta) / a0
                let bGain = beta / a0

                sections.append(
                    DigitalBiquadCoefficients(
                        id: "biquad_\(sectionIndex)",
                        b0: bGain,
                        b1: 2.0 * bGain,
                        b2: bGain,
                        a1: a1,
                        a2: a2
                    )
                )
            } else {
                // 单一实极点一阶节封装为二阶节
                let sigma = -p1.real * prewarpedOmega
                let a0 = twoFs + sigma
                let bGain = sigma / a0
                let a1 = (sigma - twoFs) / a0

                sections.append(
                    DigitalBiquadCoefficients(
                        id: "biquad_\(sectionIndex)",
                        b0: bGain,
                        b1: bGain,
                        b2: 0.0,
                        a1: a1,
                        a2: 0.0
                    )
                )
            }
            sectionIndex += 1
        }

        return sections
    }

    /// 通过有限差分计算级联滤波器在目标频率处的群延迟（毫秒）。
    private static func evaluateCascadeGroupDelayMilliseconds(
        sections: [DigitalBiquadCoefficients],
        frequencyHz: Double,
        sampleRateHz: Double
    ) -> Double {
        let deltaHz = max(0.5, frequencyHz * 0.005)
        let fLow = max(1.0, frequencyHz - deltaHz)
        let fHigh = min(sampleRateHz * 0.49, frequencyHz + deltaHz)

        let pLow = evaluateFrequencyResponse(sections: sections, frequencyHz: fLow, sampleRateHz: sampleRateHz).phaseRadians
        let pHigh = evaluateFrequencyResponse(sections: sections, frequencyHz: fHigh, sampleRateHz: sampleRateHz).phaseRadians

        var dPhase = pHigh - pLow
        while dPhase > Double.pi { dPhase -= 2.0 * Double.pi }
        while dPhase < -Double.pi { dPhase += 2.0 * Double.pi }

        let dOmega = 2.0 * Double.pi * max(1e-6, fHigh - fLow)
        let groupDelaySeconds = max(0.0, -dPhase / dOmega)
        return groupDelaySeconds * 1000.0
    }

    /// 依据经典模拟原型控制理论估算阶跃响应过冲百分比。
    private static func estimateStepOvershootPercent(
        family: AnalogFilterPrototypeFamily,
        order: Int,
        rippleDecibels: Double
    ) -> Double {
        switch family {
        case .butterworth:
            return min(22.0, max(4.3, Double(order - 1) * 3.1 + 1.2))
        case .chebyshevTypeI:
            return min(42.0, 9.5 + Double(order) * 2.8 + rippleDecibels * 5.2)
        case .chebyshevTypeII:
            return min(28.0, 5.5 + Double(order) * 2.1)
        case .besselThomson:
            return min(1.2, 0.35 + Double(order) * 0.12)
        }
    }
}
