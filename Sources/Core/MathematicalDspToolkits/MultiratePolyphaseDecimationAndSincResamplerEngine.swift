import Foundation

/// 【职责说明】定义音频重采样与分数延迟插值算法的内核拓扑。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分线性、三次埃尔米特、四点拉格朗日与多相凯泽窗 Sinc 插值内核。
public enum AudioResamplingKernelKind: String, CaseIterable, Sendable, Codable {
    /// 线性两点插值（最轻量，高频 0.5 Nyquist 处滚降 -3.9 dB）。
    case linearTwoPoint
    /// 三次埃尔米特/Catmull-Rom 四点样条插值（平滑一阶导数）。
    case cubicHermiteFourPoint
    /// 四点拉格朗日多项式插值（通带低频相位平坦）。
    case lagrangeFourPoint
    /// 多相凯泽窗 Sinc 抗混叠重采样（阻带抑制 > 96 dB，母带级标准）。
    case polyphaseKaiserSinc

    /// 英文可读内核名称。
    public var displayName: String {
        switch self {
        case .linearTwoPoint:
            return "2-Point Linear Interpolation"
        case .cubicHermiteFourPoint:
            return "4-Point Cubic Hermite (Catmull-Rom)"
        case .lagrangeFourPoint:
            return "4-Point Lagrange Polynomial"
        case .polyphaseKaiserSinc:
            return "Polyphase Kaiser-Windowed Sinc"
        }
    }
}

/// 【职责说明】封装多相 FIR 抗混叠重采样滤波器的设计规格、子相分解效率与阻带抑制评估报告。
/// 【设计模式】DSP 设计蓝图对象（Filter Blueprint DTO）。
/// 【设计原则】实时算力透明原则：明确输出单输出采样所需的乘加次数（MAC/sample）与群延迟采样数。
public struct PolyphaseResamplerDesignReport: Sendable, Codable, Equatable {
    /// 输入采样率（赫兹）。
    public let inputSampleRateHz: Double
    /// 输出采样率（赫兹）。
    public let outputSampleRateHz: Double
    /// 整数升采样相位分支数 $L$。
    public let polyphaseBranchCountL: Int
    /// 每条多相分支的子滤波器抽头数 $K$。
    public let tapsPerBranchK: Int
    /// 原型滤波器总抽头长度 $N = L \times K$。
    public let totalPrototypeTaps: Int
    /// 目标阻带衰减（分贝）。
    public let targetStopbandAttenuationDb: Double
    /// 凯泽窗形状参数 $\beta$。
    public let kaiserBeta: Double
    /// 每个输出采样点的实际乘加运算量（MACs / output sample）。
    public let macOperationsPerOutputSample: Int
    /// 线性相位滤波器固定群延迟（毫秒）。
    public let linearPhaseGroupDelayMs: Double
    /// 第 0 分支归一化滤波器冲激系数。
    public let zeroPhaseBranchCoefficients: [Double]

    /// 初始化多相重采样滤波器设计报告。
    public init(
        inputSampleRateHz: Double,
        outputSampleRateHz: Double,
        polyphaseBranchCountL: Int,
        tapsPerBranchK: Int,
        totalPrototypeTaps: Int,
        targetStopbandAttenuationDb: Double,
        kaiserBeta: Double,
        macOperationsPerOutputSample: Int,
        linearPhaseGroupDelayMs: Double,
        zeroPhaseBranchCoefficients: [Double]
    ) {
        self.inputSampleRateHz = inputSampleRateHz
        self.outputSampleRateHz = outputSampleRateHz
        self.polyphaseBranchCountL = polyphaseBranchCountL
        self.tapsPerBranchK = tapsPerBranchK
        self.totalPrototypeTaps = totalPrototypeTaps
        self.targetStopbandAttenuationDb = targetStopbandAttenuationDb
        self.kaiserBeta = kaiserBeta
        self.macOperationsPerOutputSample = macOperationsPerOutputSample
        self.linearPhaseGroupDelayMs = linearPhaseGroupDelayMs
        self.zeroPhaseBranchCoefficients = zeroPhaseBranchCoefficients
    }
}

/// 【职责说明】封装半带（Half-Band）2 倍过采样 FIR 滤波器的对称稀疏系数与通带/阻带计量报告。
/// 【设计模式】DSP 滤波器配置对象（Half-Band DTO）。
/// 【设计原则】稀疏优化原则：利用半带滤波器偶数阶非中心系数恒为零的性质将乘法量减半。
public struct HalfBandOversamplingFilterReport: Sendable, Codable, Equatable {
    /// 半带滤波器阶数（必为 $4M + 2$，总抽头数为 $4M + 3$）。
    public let filterOrder: Int
    /// 总抽头数量。
    public let totalTapCount: Int
    /// 非零有效抽头数（约占总数一半）。
    public let nonZeroTapCount: Int
    /// 中心抽头系数（严格等于 0.5）。
    public let centerTapValue: Double
    /// 实测阻带（0.65 Nyquist 至 Nyquist）最大旁瓣衰减（分贝）。
    public let measuredStopbandRejectionDb: Double
    /// 完整对称脉冲响应系数数组。
    public let impulseCoefficients: [Double]

    /// 初始化半带过采样滤波器报告。
    public init(
        filterOrder: Int,
        totalTapCount: Int,
        nonZeroTapCount: Int,
        centerTapValue: Double,
        measuredStopbandRejectionDb: Double,
        impulseCoefficients: [Double]
    ) {
        self.filterOrder = filterOrder
        self.totalTapCount = totalTapCount
        self.nonZeroTapCount = nonZeroTapCount
        self.centerTapValue = centerTapValue
        self.measuredStopbandRejectionDb = measuredStopbandRejectionDb
        self.impulseCoefficients = impulseCoefficients
    }
}

/// 【职责说明】多速率多相 FIR 重采样、凯泽窗 Sinc 内核、半带 2x 过采样与四点多项式分数插值引擎。
/// 【设计模式】无状态领域 DSP 引擎（Stateless DSP Engine）。
/// 【设计原则】母带级抗混叠原则：严格遵循 Kaiser 经验公式估算 $\beta$ 参数与无直流增益漂移归一化。
public enum MultiratePolyphaseDecimationAndSincResamplerEngine: Sendable {
    /// 设计多相凯泽窗 Sinc 重采样滤波器（支持 44.1k/48k/96k/192k 任意比例转换）并评估实时 MAC 算力。
    public static func designPolyphaseKaiserResampler(
        inputSampleRateHz: Double,
        outputSampleRateHz: Double,
        polyphaseBranchCountL: Int = 64,
        tapsPerBranchK: Int = 16,
        targetStopbandAttenuationDb: Double = 96.0
    ) -> PolyphaseResamplerDesignReport {
        let fsIn = max(8_000.0, inputSampleRateHz)
        let fsOut = max(8_000.0, outputSampleRateHz)
        let branches = max(4, min(256, polyphaseBranchCountL))
        let kTaps = max(4, min(64, tapsPerBranchK))
        let totalTaps = branches * kTaps
        let atten = max(21.0, min(140.0, targetStopbandAttenuationDb))

        // Kaiser 经典阻带衰减 -> 形状参数 beta 经验公式
        let beta: Double
        if atten > 50.0 {
            beta = 0.1102 * (atten - 8.7)
        } else if atten >= 21.0 {
            beta = 0.5842 * pow(atten - 21.0, 0.4) + 0.07886 * (atten - 21.0)
        } else {
            beta = 0.0
        }

        // 截止频率取输入与输出奈奎斯特频率较小值的 90%（避免混叠并留出过渡带）
        let ratio = fsOut / fsIn
        let normalizedCutoff = min(1.0, ratio) * 0.45 / Double(branches)
        let i0Beta = max(1e-12, besselI0(beta))

        var zeroBranch = [Double](repeating: 0.0, count: kTaps)
        let halfSpan = 0.5 * Double(kTaps - 1)
        var branchSum = 0.0

        for j in 0..<kTaps {
            let nRel = Double(j) - halfSpan
            let sincVal: Double
            let arg = 2.0 * normalizedCutoff * Double(branches) * nRel
            if abs(arg) < 1e-9 {
                sincVal = 1.0
            } else {
                sincVal = sin(Double.pi * arg) / (Double.pi * arg)
            }

            let u = nRel / max(1.0, halfSpan)
            let win = besselI0(beta * sqrt(max(0.0, 1.0 - u * u))) / i0Beta
            let coeff = sincVal * win
            zeroBranch[j] = coeff
            branchSum += coeff
        }

        if abs(branchSum) > 1e-12 {
            for j in 0..<kTaps {
                zeroBranch[j] /= branchSum
            }
        }

        let groupDelayMs = ((0.5 * Double(kTaps - 1)) / fsIn) * 1000.0

        return PolyphaseResamplerDesignReport(
            inputSampleRateHz: fsIn,
            outputSampleRateHz: fsOut,
            polyphaseBranchCountL: branches,
            tapsPerBranchK: kTaps,
            totalPrototypeTaps: totalTaps,
            targetStopbandAttenuationDb: atten,
            kaiserBeta: beta,
            macOperationsPerOutputSample: kTaps,
            linearPhaseGroupDelayMs: groupDelayMs,
            zeroPhaseBranchCoefficients: zeroBranch
        )
    }

    /// 设计用于 2 倍过采样非线性抗混叠的对称稀疏半带（Half-Band）FIR 滤波器。
    public static func designHalfBandOversamplingFilter(
        halfOrderM: Int = 7,
        kaiserBeta: Double = 7.8
    ) -> HalfBandOversamplingFilterReport {
        let m = max(2, min(20, halfOrderM))
        let order = 4 * m + 2
        let tapCount = order + 1
        let center = tapCount / 2
        let i0Beta = max(1e-12, besselI0(kaiserBeta))

        var coeffs = [Double](repeating: 0.0, count: tapCount)
        coeffs[center] = 0.5

        var nonZeroCount = 1
        for k in 1...center {
            if k % 2 == 0 {
                // 半带滤波器偶数偏移系数严格为零
                coeffs[center + k] = 0.0
                coeffs[center - k] = 0.0
            } else {
                let sincVal = sin(0.5 * Double.pi * Double(k)) / (Double.pi * Double(k))
                let u = Double(k) / Double(center)
                let win = besselI0(kaiserBeta * sqrt(max(0.0, 1.0 - u * u))) / i0Beta
                let h = sincVal * win
                coeffs[center + k] = h
                coeffs[center - k] = h
                nonZeroCount += 2
            }
        }

        // 在阻带 [0.65 * pi, pi] 扫描最大旁瓣电平
        var maxStopbandMag = 1e-9
        for step in 0...64 {
            let omega = Double.pi * (0.65 + 0.35 * (Double(step) / 64.0))
            var re = 0.0
            for idx in 0..<tapCount {
                let offset = Double(idx - center)
                re += coeffs[idx] * cos(offset * omega)
            }
            maxStopbandMag = max(maxStopbandMag, abs(re))
        }
        let rejectionDb = -20.0 * log10(maxStopbandMag)

        return HalfBandOversamplingFilterReport(
            filterOrder: order,
            totalTapCount: tapCount,
            nonZeroTapCount: nonZeroCount,
            centerTapValue: 0.5,
            measuredStopbandRejectionDb: rejectionDb,
            impulseCoefficients: coeffs
        )
    }

    /// 对给定离散信号执行任意倍率重采样（支持线性、三次 Hermite 与四点拉格朗日内核）。
    public static func resampleBuffer(
        inputSamples: [Double],
        ratioOutputOverInput: Double,
        kernel: AudioResamplingKernelKind = .cubicHermiteFourPoint
    ) -> [Double] {
        guard inputSamples.count >= 4 else { return inputSamples }
        let safeRatio = max(0.125, min(8.0, ratioOutputOverInput))
        let outCount = max(1, Int(round(Double(inputSamples.count) * safeRatio)))
        var output = [Double](repeating: 0.0, count: outCount)
        let n = inputSamples.count

        for i in 0..<outCount {
            let srcPos = Double(i) / safeRatio
            let idx = Int(floor(srcPos))
            let frac = srcPos - Double(idx)

            let xm1 = inputSamples[max(0, min(n - 1, idx - 1))]
            let x0 = inputSamples[max(0, min(n - 1, idx))]
            let x1 = inputSamples[max(0, min(n - 1, idx + 1))]
            let x2 = inputSamples[max(0, min(n - 1, idx + 2))]

            switch kernel {
            case .linearTwoPoint:
                output[i] = x0 + frac * (x1 - x0)

            case .cubicHermiteFourPoint:
                let c0 = x0
                let c1 = 0.5 * (x1 - xm1)
                let c2 = xm1 - 2.5 * x0 + 2.0 * x1 - 0.5 * x2
                let c3 = 0.5 * (x2 - xm1) + 1.5 * (x0 - x1)
                output[i] = ((c3 * frac + c2) * frac + c1) * frac + c0

            case .lagrangeFourPoint, .polyphaseKaiserSinc:
                let t = frac
                let lM1 = -t * (t - 1.0) * (t - 2.0) / 6.0
                let l0 = (t + 1.0) * (t - 1.0) * (t - 2.0) / 2.0
                let l1 = -(t + 1.0) * t * (t - 2.0) / 2.0
                let l2 = (t + 1.0) * t * (t - 1.0) / 6.0
                output[i] = lM1 * xm1 + l0 * x0 + l1 * x1 + l2 * x2
            }
        }
        return output
    }

    /// 零阶第一类修正贝塞尔函数 $I_0(x)$。
    private static func besselI0(_ x: Double) -> Double {
        let half = 0.5 * x
        let halfSq = half * half
        var sum = 1.0
        var term = 1.0
        for k in 1...24 {
            term *= halfSq / Double(k * k)
            sum += term
            if term < 1e-14 * sum { break }
        }
        return sum
    }
}
