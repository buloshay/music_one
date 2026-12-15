import Foundation

/// 【职责说明】定义反馈延迟网络（FDN）正交散射矩阵的类型，涵盖豪斯霍尔德反射矩阵、沃尔什-哈达玛矩阵与 Jot 旋转正交矩阵。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分不同无损酉矩阵的回声密度增长速率与计算复杂度。
public enum FdnFeedbackMatrixTopology: String, CaseIterable, Sendable, Codable {
    /// 豪斯霍尔德反射矩阵（$H = I - \frac{2}{N} \mathbf{1}\mathbf{1}^T$，复杂度 $O(N)$）。
    case householderReflection
    /// 归一化沃尔什-哈达玛矩阵（$H_N = \frac{1}{\sqrt{N}} \otimes \begin{bmatrix}1 & 1\\ 1 & -1\end{bmatrix}$，快速蝶形 $O(N \log N)$）。
    case walshHadamard
    /// 块对角旋转叠加豪斯霍尔德混合正交矩阵（Jot Rotated Orthogonal）。
    case jotRotatedOrthogonal

    /// 英文可读矩阵名称。
    public var displayName: String {
        switch self {
        case .householderReflection:
            return "Householder Reflection Matrix"
        case .walshHadamard:
            return "Normalized Walsh-Hadamard Matrix"
        case .jotRotatedOrthogonal:
            return "Jot Rotated Orthogonal Matrix"
        }
    }
}

/// 【职责说明】封装反馈延迟网络（FDN）单条延迟线的质数长度、衰减增益与低通阻尼系数。
/// 【设计模式】不可变值对象模式（Immutable Value Object）。
/// 【设计原则】数值无损原则：为每条互质延迟线独立绑定精确的 $T_{60}$ 衰减吸收滤波器参数。
public struct FdnDelayLineSpecification: Identifiable, Sendable, Codable, Equatable {
    /// 延迟线唯一标识。
    public let id: String
    /// 通道索引。
    public let channelIndex: Int
    /// 互质延迟长度（采样点数）。
    public let delaySamples: Int
    /// 对应的物理往返声程时间（毫秒）。
    public let delayMilliseconds: Double
    /// 直流参考衰减增益 $g_{\text{DC}} = 10^{-3 \tau / T_{60,\text{DC}}}$。
    public let dcDecayGain: Double
    /// 奈奎斯特频率衰减增益 $g_{\text{Nyq}} = 10^{-3 \tau / T_{60,\text{HF}}}$。
    public let nyquistDecayGain: Double
    /// 一阶低通吸收滤波器极点系数 $p \in [0, 0.99)$。
    public let onePoleDampingCoefficient: Double

    /// 初始化单条 FDN 延迟线规格。
    public init(
        id: String,
        channelIndex: Int,
        delaySamples: Int,
        delayMilliseconds: Double,
        dcDecayGain: Double,
        nyquistDecayGain: Double,
        onePoleDampingCoefficient: Double
    ) {
        self.id = id
        self.channelIndex = channelIndex
        self.delaySamples = delaySamples
        self.delayMilliseconds = delayMilliseconds
        self.dcDecayGain = dcDecayGain
        self.nyquistDecayGain = nyquistDecayGain
        self.onePoleDampingCoefficient = onePoleDampingCoefficient
    }
}

/// 【职责说明】封装完整反馈延迟网络（FDN）的配置方案，包含正交矩阵、互质延迟分配、模态密度与正交误差验证。
/// 【设计模式】领域聚合根模式（Domain Aggregate）。
/// 【设计原则】数学自检原则：内嵌酉矩阵正交性误差 $\|A^T A - I\|_F$，保证无损原型不发散。
public struct FdnReverbArchitectureBlueprint: Sendable, Codable, Equatable {
    /// 反馈矩阵拓扑。
    public let topology: FdnFeedbackMatrixTopology
    /// 延迟线通道总数（4、8 或 16）。
    public let channelCount: Int
    /// 采样率（赫兹）。
    public let sampleRateHz: Double
    /// 目标低频混响时间 $T_{60,\text{DC}}$（秒）。
    public let lowFrequencyRt60Seconds: Double
    /// 目标高频混响时间 $T_{60,\text{HF}}$（秒）。
    public let highFrequencyRt60Seconds: Double
    /// 扁平化 $N \times N$ 正交反馈矩阵（行主序）。
    public let feedbackMatrixRowMajor: [Double]
    /// 矩阵正交性 Frobenius 误差 $\|A^T A - I\|_F$（理想值为 0）。
    public let orthogonalityFrobeniusError: Double
    /// 各通道互质延迟线配置列表。
    public let delayLines: [FdnDelayLineSpecification]
    /// 估计的模态密度（每赫兹共振峰数量，Jot 标准要求 $\ge 0.15 \cdot T_{60}$）。
    public let modalDensityModesPerHz: Double
    /// 估计的初始回声密度（每秒反射脉冲数）。
    public let initialEchoDensityPerSecond: Double

    /// 初始化 FDN 混响架构蓝图。
    public init(
        topology: FdnFeedbackMatrixTopology,
        channelCount: Int,
        sampleRateHz: Double,
        lowFrequencyRt60Seconds: Double,
        highFrequencyRt60Seconds: Double,
        feedbackMatrixRowMajor: [Double],
        orthogonalityFrobeniusError: Double,
        delayLines: [FdnDelayLineSpecification],
        modalDensityModesPerHz: Double,
        initialEchoDensityPerSecond: Double
    ) {
        self.topology = topology
        self.channelCount = channelCount
        self.sampleRateHz = sampleRateHz
        self.lowFrequencyRt60Seconds = lowFrequencyRt60Seconds
        self.highFrequencyRt60Seconds = highFrequencyRt60Seconds
        self.feedbackMatrixRowMajor = feedbackMatrixRowMajor
        self.orthogonalityFrobeniusError = orthogonalityFrobeniusError
        self.delayLines = delayLines
        self.modalDensityModesPerHz = modalDensityModesPerHz
        self.initialEchoDensityPerSecond = initialEchoDensityPerSecond
    }
}

/// 【职责说明】封装 Thiran 最大平坦群延迟全通分数延迟滤波器系数（用于波导弦乐精确音高调谐）。
/// 【设计模式】DSP 滤波器配置对象（Filter DTO）。
/// 【设计原则】全通无损原则：确保全通滤波器幅频响应恒等于 1，不引入额外音色衰减。
public struct ThiranAllpassFractionalDelay: Sendable, Codable, Equatable {
    /// 全通滤波器阶数 $N$（通常为 1 至 4）。
    public let order: Int
    /// 目标总延迟采样数 $D = N - 0.5 + \delta$。
    public let targetDelaySamples: Double
    /// 分母多项式系数 $a_0 = 1, a_1, \dots, a_N$（分子为倒序 $a_N, \dots, a_0$）。
    public let denominatorCoefficients: [Double]
    /// 在直流处的精确相位延迟（采样点）。
    public let dcPhaseDelaySamples: Double
    /// 是否满足全极点位于单位圆内的稳定性条件。
    public let isStable: Bool

    /// 初始化 Thiran 分数延迟全通滤波器。
    public init(
        order: Int,
        targetDelaySamples: Double,
        denominatorCoefficients: [Double],
        dcPhaseDelaySamples: Double,
        isStable: Bool
    ) {
        self.order = order
        self.targetDelaySamples = targetDelaySamples
        self.denominatorCoefficients = denominatorCoefficients
        self.dcPhaseDelaySamples = dcPhaseDelaySamples
        self.isStable = isStable
    }
}

/// 【职责说明】封装 Karplus-Strong / 数字波导钢琴弦刚性色散全通级联仿真参数。
/// 【设计模式】物理建模配置对象（Physical Model DTO）。
/// 【设计原则】声学保真原则：精确刻画钢弦抗弯刚度导致的泛音拉伸系数 $B$ 与相位群速度加快。
public struct WaveguideStringDispersionDesign: Sendable, Codable, Equatable {
    /// 目标弦基频（赫兹）。
    public let fundamentalFrequencyHz: Double
    /// 钢琴弦非谐性刚度系数 $B$（例如中音区约 $0.0002$ 至 $0.0008$）。
    public let inharmonicityFactorB: Double
    /// 整数延迟线主长度（采样点）。
    public let integerDelaySamples: Int
    /// 分数延迟补偿量（采样点）。
    public let fractionalDelaySamples: Double
    /// 级联全通色散滤波器一阶系数 $a_d$。
    public let dispersionAllpassCoefficient: Double
    /// 串联色散全通节数。
    public let dispersionStageCount: Int
    /// 第 10 泛音因刚性色散产生的向上音分偏移（音分）。
    public let tenthPartialStretchCents: Double

    /// 初始化波导弦色散设计方案。
    public init(
        fundamentalFrequencyHz: Double,
        inharmonicityFactorB: Double,
        integerDelaySamples: Int,
        fractionalDelaySamples: Double,
        dispersionAllpassCoefficient: Double,
        dispersionStageCount: Int,
        tenthPartialStretchCents: Double
    ) {
        self.fundamentalFrequencyHz = fundamentalFrequencyHz
        self.inharmonicityFactorB = inharmonicityFactorB
        self.integerDelaySamples = integerDelaySamples
        self.fractionalDelaySamples = fractionalDelaySamples
        self.dispersionAllpassCoefficient = dispersionAllpassCoefficient
        self.dispersionStageCount = dispersionStageCount
        self.tenthPartialStretchCents = tenthPartialStretchCents
    }
}

/// 【职责说明】封装二维数字波导网格（2D Digital Waveguide Mesh）单次散射步进后的声压场统计结果。
/// 【设计模式】物理场快照对象（Field Snapshot DTO）。
/// 【设计原则】能量守恒监测原则：跟踪网格总声能与最大声压幅值，验证无损边界反射稳定性。
public struct WaveguideMesh2DSnapshot: Sendable, Codable, Equatable {
    /// 网格宽度（节点数）。
    public let width: Int
    /// 网格高度（节点数）。
    public let height: Int
    /// 已推进的时间步数。
    public let timeStepIndex: Int
    /// 网格中心拾音点声压值。
    public let centerPickupPressure: Double
    /// 全局最大绝对声压值。
    public let peakAbsolutePressure: Double
    /// 网格总离散动能/势能代理值 $\sum p_{i,j}^2$。
    public let totalAcousticEnergyProxy: Double

    /// 初始化二维波导网格快照。
    public init(
        width: Int,
        height: Int,
        timeStepIndex: Int,
        centerPickupPressure: Double,
        peakAbsolutePressure: Double,
        totalAcousticEnergyProxy: Double
    ) {
        self.width = width
        self.height = height
        self.timeStepIndex = timeStepIndex
        self.centerPickupPressure = centerPickupPressure
        self.peakAbsolutePressure = peakAbsolutePressure
        self.totalAcousticEnergyProxy = totalAcousticEnergyProxy
    }
}

/// 【职责说明】数字波导物理建模散射、反馈延迟网络（FDN）正交矩阵与 Thiran 分数延迟引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】高内聚与可验证性原则：所有矩阵正交性、互质延迟分配、Thiran 多项式与 2D 网格散射均可独立单元测试。
public enum WaveguidePhysicalModelingScatteringAndFdnEngine: Sendable {
    /// 生成指定维度与拓扑的 $N \times N$ 反馈延迟网络（FDN）完整蓝图。
    public static func designFdnReverbArchitecture(
        topology: FdnFeedbackMatrixTopology,
        channelCount: Int,
        minDelayMilliseconds: Double,
        maxDelayMilliseconds: Double,
        lowFrequencyRt60Seconds: Double,
        highFrequencyRt60Seconds: Double,
        sampleRateHz: Double = 48_000.0
    ) -> FdnReverbArchitectureBlueprint {
        let supportedN = normalizePowerOfTwoChannelCount(channelCount)
        let safeFs = max(8_000.0, sampleRateHz)
        let safeMinMs = max(5.0, minDelayMilliseconds)
        let safeMaxMs = max(safeMinMs + 8.0, maxDelayMilliseconds)
        let rtLow = max(0.15, lowFrequencyRt60Seconds)
        let rtHigh = max(0.08, min(rtLow, highFrequencyRt60Seconds))

        let matrix = generateOrthogonalMatrix(topology: topology, size: supportedN)
        let orthoErr = computeOrthogonalityFrobeniusError(matrixRowMajor: matrix, size: supportedN)

        let primeSamples = allocateCoprimeDelaySamples(
            count: supportedN,
            minSamples: Int((safeMinMs / 1000.0) * safeFs),
            maxSamples: Int((safeMaxMs / 1000.0) * safeFs)
        )

        var delaySpecs: [FdnDelayLineSpecification] = []
        delaySpecs.reserveCapacity(supportedN)
        var sumDelaySeconds = 0.0
        var sumInverseDelay = 0.0

        for idx in 0..<supportedN {
            let samples = primeSamples[idx]
            let tauSeconds = Double(samples) / safeFs
            let tauMs = tauSeconds * 1000.0
            sumDelaySeconds += tauSeconds
            sumInverseDelay += (1.0 / max(1e-6, tauSeconds))

            let gDc = pow(10.0, (-3.0 * tauSeconds) / rtLow)
            let gNyq = pow(10.0, (-3.0 * tauSeconds) / rtHigh)
            // 一阶低通吸收滤波器 H(z) = g_DC * (1 - p) / (1 - p z^-1)，令 |H(pi)| = g_Nyq
            let ratio = max(0.05, min(0.999, gNyq / max(1e-9, gDc)))
            let dampingPole = max(0.0, min(0.96, (1.0 - ratio) / (1.0 + ratio)))

            delaySpecs.append(
                FdnDelayLineSpecification(
                    id: "fdn_ch_\(idx)",
                    channelIndex: idx,
                    delaySamples: samples,
                    delayMilliseconds: tauMs,
                    dcDecayGain: gDc,
                    nyquistDecayGain: gNyq,
                    onePoleDampingCoefficient: dampingPole
                )
            )
        }

        // Jot 理论：模态密度 = 总延迟时间之和（秒/赫兹 = 模态/赫兹）
        let modalDensity = sumDelaySeconds
        let initialEchoDensity = sumInverseDelay

        return FdnReverbArchitectureBlueprint(
            topology: topology,
            channelCount: supportedN,
            sampleRateHz: safeFs,
            lowFrequencyRt60Seconds: rtLow,
            highFrequencyRt60Seconds: rtHigh,
            feedbackMatrixRowMajor: matrix,
            orthogonalityFrobeniusError: orthoErr,
            delayLines: delaySpecs,
            modalDensityModesPerHz: modalDensity,
            initialEchoDensityPerSecond: initialEchoDensity
        )
    }

    /// 设计 $N$ 阶 Thiran 最大平坦群延迟全通分数延迟滤波器（闭式连乘公式）。
    public static func designThiranAllpass(
        order: Int,
        targetDelaySamples: Double
    ) -> ThiranAllpassFractionalDelay {
        let n = max(1, min(6, order))
        // Thiran 稳定性要求 D > N - 1（通常推荐 N - 0.5 <= D <= N + 0.5）
        let d = max(Double(n) - 0.49, targetDelaySamples)
        var coeffs = [Double](repeating: 0.0, count: n + 1)
        coeffs[0] = 1.0

        for k in 1...n {
            let sign = (k % 2 == 0) ? 1.0 : -1.0
            let binom = binomialCoefficient(n: n, k: k)
            var product = 1.0
            for j in 0...n {
                let num = d - Double(n) + Double(j)
                let den = d - Double(n) + Double(k) + Double(j)
                if abs(den) > 1e-12 {
                    product *= (num / den)
                }
            }
            coeffs[k] = sign * binom * product
        }

        let stable = d > Double(n) - 0.99 && coeffs.allSatisfy { $0.isFinite }
        return ThiranAllpassFractionalDelay(
            order: n,
            targetDelaySamples: d,
            denominatorCoefficients: coeffs,
            dcPhaseDelaySamples: d,
            isStable: stable
        )
    }

    /// 规划数字波导钢琴/吉他弦的整数延迟、分数延迟与抗弯刚度色散全通级联参数。
    public static func designWaveguideStringDispersion(
        fundamentalFrequencyHz: Double,
        inharmonicityFactorB: Double,
        sampleRateHz: Double = 48_000.0
    ) -> WaveguideStringDispersionDesign {
        let f0 = max(27.5, min(4186.0, fundamentalFrequencyHz))
        let b = max(0.0, min(0.015, inharmonicityFactorB))
        let fs = max(8_000.0, sampleRateHz)

        let totalPeriodSamples = fs / f0
        // 预留 0.5 采样点给环路低通阻尼滤波器的相位延迟
        let usableDelay = max(4.0, totalPeriodSamples - 0.5)
        let integerPart = max(2, Int(floor(usableDelay)) - 1)
        let fractionalPart = usableDelay - Double(integerPart)

        // 依据非谐性系数 B 映射级联全通色散阶数与系数（Rauhala-Välimäki 近似）
        let stageCount = b < 0.00015 ? 2 : (b < 0.0006 ? 4 : 6)
        let rawCoeff = -0.35 - min(0.52, sqrt(b) * 14.5)
        let safeCoeff = max(-0.88, min(-0.05, rawCoeff))

        // 第 10 泛音物理拉伸：f_10 = 10 * f0 * sqrt(1 + 100 * B)
        let stretchRatio = sqrt(1.0 + 100.0 * b)
        let stretchCents = 1200.0 * log2(stretchRatio)

        return WaveguideStringDispersionDesign(
            fundamentalFrequencyHz: f0,
            inharmonicityFactorB: b,
            integerDelaySamples: integerPart,
            fractionalDelaySamples: fractionalPart,
            dispersionAllpassCoefficient: safeCoeff,
            dispersionStageCount: stageCount,
            tenthPartialStretchCents: stretchCents
        )
    }

    /// 运行二维矩形数字波导网格（2D Rectilinear Waveguide Mesh）无损/有损膜面波动仿真。
    public static func simulateTwoDimensionalWaveguideMesh(
        width: Int,
        height: Int,
        steps: Int,
        boundaryReflectionCoefficient: Double = -0.985,
        dampingFactor: Double = 0.996
    ) -> WaveguideMesh2DSnapshot {
        let w = max(5, min(32, width))
        let h = max(5, min(32, height))
        let totalSteps = max(1, min(400, steps))
        let rBound = max(-1.0, min(1.0, boundaryReflectionCoefficient))
        let damp = max(0.85, min(1.0, dampingFactor))

        var pPrev = [Double](repeating: 0.0, count: w * h)
        var pCurr = [Double](repeating: 0.0, count: w * h)
        var pNext = [Double](repeating: 0.0, count: w * h)

        // 在网格中心施加高斯平滑初始激励脉冲
        let cx = w / 2
        let cy = h / 2
        for y in 0..<h {
            for x in 0..<w {
                let dx = Double(x - cx)
                let dy = Double(y - cy)
                let r2 = dx * dx + dy * dy
                pCurr[y * w + x] = exp(-r2 / 1.8)
            }
        }

        for _ in 0..<totalSteps {
            for y in 0..<h {
                for x in 0..<w {
                    let idx = y * w + x
                    if x == 0 || x == w - 1 || y == 0 || y == h - 1 {
                        // 边缘节点应用声压反射系数
                        let ix = min(w - 2, max(1, x))
                        let iy = min(h - 2, max(1, y))
                        pNext[idx] = rBound * pCurr[iy * w + ix]
                    } else {
                        // 四邻域波导散射方程：p(t+1) = 0.5 * (p_N + p_S + p_E + p_W) - p(t-1)
                        let sumNeighbors = pCurr[(y - 1) * w + x]
                            + pCurr[(y + 1) * w + x]
                            + pCurr[y * w + (x - 1)]
                            + pCurr[y * w + (x + 1)]
                        pNext[idx] = damp * (0.5 * sumNeighbors - pPrev[idx])
                    }
                }
            }
            pPrev = pCurr
            pCurr = pNext
        }

        var peakAbs = 0.0
        var energySum = 0.0
        for value in pCurr {
            peakAbs = max(peakAbs, abs(value))
            energySum += value * value
        }

        return WaveguideMesh2DSnapshot(
            width: w,
            height: h,
            timeStepIndex: totalSteps,
            centerPickupPressure: pCurr[cy * w + cx],
            peakAbsolutePressure: peakAbs,
            totalAcousticEnergyProxy: energySum
        )
    }

    /// 将任意通道数归一化为 4、8 或 16（二的幂次，兼容哈达玛矩阵构造）。
    private static func normalizePowerOfTwoChannelCount(_ requested: Int) -> Int {
        if requested <= 4 { return 4 }
        if requested <= 8 { return 8 }
        return 16
    }

    /// 构造指定拓扑的 $N \times N$ 正交散射矩阵。
    private static func generateOrthogonalMatrix(
        topology: FdnFeedbackMatrixTopology,
        size: Int
    ) -> [Double] {
        switch topology {
        case .householderReflection:
            var mat = [Double](repeating: -2.0 / Double(size), count: size * size)
            for i in 0..<size {
                mat[i * size + i] += 1.0
            }
            return mat

        case .walshHadamard:
            var h = [1.0]
            var currentSize = 1
            while currentSize < size {
                let nextSize = currentSize * 2
                var nextH = [Double](repeating: 0.0, count: nextSize * nextSize)
                for r in 0..<currentSize {
                    for c in 0..<currentSize {
                        let val = h[r * currentSize + c]
                        nextH[r * nextSize + c] = val
                        nextH[r * nextSize + (c + currentSize)] = val
                        nextH[(r + currentSize) * nextSize + c] = val
                        nextH[(r + currentSize) * nextSize + (c + currentSize)] = -val
                    }
                }
                h = nextH
                currentSize = nextSize
            }
            let norm = 1.0 / sqrt(Double(size))
            return h.map { $0 * norm }

        case .jotRotatedOrthogonal:
            // 先构造 Householder，再右乘 2x2 Givens 块旋转矩阵保持严格正交性
            let base = generateOrthogonalMatrix(topology: .householderReflection, size: size)
            var rotated = base
            for block in stride(from: 0, to: size, by: 2) {
                let angle = 0.42 + Double(block) * 0.27
                let c = cos(angle)
                let s = sin(angle)
                for row in 0..<size {
                    let a = base[row * size + block]
                    let b = base[row * size + block + 1]
                    rotated[row * size + block] = a * c - b * s
                    rotated[row * size + block + 1] = a * s + b * c
                }
            }
            return rotated
        }
    }

    /// 计算矩阵正交性误差 $\|A^T A - I\|_F$。
    private static func computeOrthogonalityFrobeniusError(
        matrixRowMajor: [Double],
        size: Int
    ) -> Double {
        var sqSum = 0.0
        for i in 0..<size {
            for j in 0..<size {
                var dot = 0.0
                for k in 0..<size {
                    dot += matrixRowMajor[k * size + i] * matrixRowMajor[k * size + j]
                }
                let expected = (i == j) ? 1.0 : 0.0
                let diff = dot - expected
                sqSum += diff * diff
            }
        }
        return sqrt(sqSum)
    }

    /// 在给定采样点区间内对数均匀分配互质（质数）延迟长度，避免共振峰重叠与金属梳状染色。
    private static func allocateCoprimeDelaySamples(
        count: Int,
        minSamples: Int,
        maxSamples: Int
    ) -> [Int] {
        let low = max(67, minSamples)
        let high = max(low + count * 17, maxSamples)
        let ratio = pow(Double(high) / Double(low), 1.0 / Double(max(1, count - 1)))

        var usedPrimes: Set<Int> = []
        var result: [Int] = []
        result.reserveCapacity(count)

        for idx in 0..<count {
            let target = Int(round(Double(low) * pow(ratio, Double(idx))))
            var candidate = max(3, target | 1)
            while !isPrimeNumber(candidate) || usedPrimes.contains(candidate) {
                candidate += 2
            }
            usedPrimes.insert(candidate)
            result.append(candidate)
        }
        return result
    }

    /// 确定性素性检测（试除法）。
    private static func isPrimeNumber(_ value: Int) -> Bool {
        if value < 2 { return false }
        if value == 2 || value == 3 { return true }
        if value % 2 == 0 || value % 3 == 0 { return false }
        var d = 5
        while d * d <= value {
            if value % d == 0 || value % (d + 2) == 0 {
                return false
            }
            d += 6
        }
        return true
    }

    /// 计算组合数 $\binom{n}{k}$。
    private static func binomialCoefficient(n: Int, k: Int) -> Double {
        if k <= 0 || k >= n { return 1.0 }
        let m = min(k, n - k)
        var res = 1.0
        for i in 1...m {
            res *= Double(n - m + i) / Double(i)
        }
        return res
    }
}
