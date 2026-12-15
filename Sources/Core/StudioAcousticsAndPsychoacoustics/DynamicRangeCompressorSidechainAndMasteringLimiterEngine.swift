import Foundation

/// 【职责说明】定义录音棚与母带动态范围压缩器的模拟电路增益控制拓扑（VCA、光学光电管、场效应管、可变跨导电子管）。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分不同模拟器件的起音时间、非线性释放尾音与谐波染色机制。
public enum CompressorCircuitTopology: String, CaseIterable, Sendable, Codable {
    /// 压控放大器前馈型（Feed-Forward VCA，精确快速，如 SSL G-Bus / API 2500）。
    case feedForwardVca
    /// 场效应管反馈型（Feed-Back FET，超快微秒级起音与奇次谐波，如 UREI 1176）。
    case feedbackFet
    /// 光学 T4B 电致发光反馈型（Electro-Optical，程序相关双段释放，如 Teletronix LA-2A）。
    case electroOpticalT4b
    /// 可变跨导电子管反馈型（Variable-Mu Tube，平滑渐进压缩比，如 Fairchild 670 / Manley）。
    case variableMuTube
    /// 桥式二极管反馈型（Diode Bridge，经典英式控台温润染色，如 Neve 33609）。
    case diodeBridge

    /// 英文可读拓扑名称。
    public var displayName: String {
        switch self {
        case .feedForwardVca:
            return "Feed-Forward VCA"
        case .feedbackFet:
            return "Feed-Back FET"
        case .electroOpticalT4b:
            return "Electro-Optical (T4B Cell)"
        case .variableMuTube:
            return "Variable-Mu Vacuum Tube"
        case .diodeBridge:
            return "Diode Bridge"
        }
    }
}

/// 【职责说明】封装世界经典录音棚硬件压缩器与母带限制器的工程档案规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】硬件参数保真原则：保留精确起音/释放时间区间、压缩比、输入变压器染色与典型应用场景。
public struct ClassicMasteringCompressorSpec: Identifiable, Sendable, Codable, Equatable {
    /// 硬件压缩器唯一代码。
    public let id: String
    /// 经典型号名称（纯英文）。
    public let modelName: String
    /// 问世年份。
    public let yearIntroduced: Int
    /// 电路增益控制拓扑。
    public let circuitTopology: CompressorCircuitTopology
    /// 最快起音时间（毫秒）。
    public let fastestAttackMs: Double
    /// 最慢释放时间（毫秒）。
    public let slowestReleaseMs: Double
    /// 典型软拐点宽度（分贝）。
    public let characteristicKneeWidthDb: Double
    /// 标称参考压缩比（例如 4.0 表示 4:1）。
    public let nominalRatio: Double
    /// 满载变压器与电子管典型总谐波失真（THD %）。
    public let nominalThdPercent: Double
    /// 典型母带/混音应用定位（纯英文）。
    public let primaryStudioRole: String

    /// 初始化经典硬件压缩器规格。
    public init(
        id: String,
        modelName: String,
        yearIntroduced: Int,
        circuitTopology: CompressorCircuitTopology,
        fastestAttackMs: Double,
        slowestReleaseMs: Double,
        characteristicKneeWidthDb: Double,
        nominalRatio: Double,
        nominalThdPercent: Double,
        primaryStudioRole: String
    ) {
        self.id = id
        self.modelName = modelName
        self.yearIntroduced = yearIntroduced
        self.circuitTopology = circuitTopology
        self.fastestAttackMs = fastestAttackMs
        self.slowestReleaseMs = slowestReleaseMs
        self.characteristicKneeWidthDb = characteristicKneeWidthDb
        self.nominalRatio = nominalRatio
        self.nominalThdPercent = nominalThdPercent
        self.primaryStudioRole = primaryStudioRole
    }
}

/// 【职责说明】封装动态压缩器或前瞻砖墙限制器批量处理后的增益衰减统计与波峰因数变化报告。
/// 【设计模式】DSP 分析报告对象（Analysis Result DTO）。
/// 【设计原则】母带透明度原则：同步输出最大增益衰减、平均增益衰减、波峰因数压缩量与真实峰值余量。
public struct DynamicProcessorTelemetryReport: Sendable, Codable, Equatable {
    /// 输入峰值电平（dBFS）。
    public let inputPeakDbfs: Double
    /// 输出峰值电平（dBFS）。
    public let outputPeakDbfs: Double
    /// 最大瞬时增益衰减（分贝，非正值）。
    public let maxGainReductionDb: Double
    /// 平均持续增益衰减（分贝，非正值）。
    public let meanGainReductionDb: Double
    /// 输入波峰因数（分贝）。
    public let inputCrestFactorDb: Double
    /// 输出波峰因数（分贝）。
    public let outputCrestFactorDb: Double
    /// 输出样本序列。
    public let outputSamples: [Double]
    /// 逐样本增益衰减曲线（分贝）。
    public let gainReductionCurveDb: [Double]

    /// 初始化动态处理器遥测报告。
    public init(
        inputPeakDbfs: Double,
        outputPeakDbfs: Double,
        maxGainReductionDb: Double,
        meanGainReductionDb: Double,
        inputCrestFactorDb: Double,
        outputCrestFactorDb: Double,
        outputSamples: [Double],
        gainReductionCurveDb: [Double]
    ) {
        self.inputPeakDbfs = inputPeakDbfs
        self.outputPeakDbfs = outputPeakDbfs
        self.maxGainReductionDb = maxGainReductionDb
        self.meanGainReductionDb = meanGainReductionDb
        self.inputCrestFactorDb = inputCrestFactorDb
        self.outputCrestFactorDb = outputCrestFactorDb
        self.outputSamples = outputSamples
        self.gainReductionCurveDb = gainReductionCurveDb
    }
}

/// 【职责说明】动态范围压缩器、软拐点静态传输曲线、解耦式起音/释放包络追踪器与母带前瞻砖墙限制器引擎。
/// 【设计模式】无状态领域 DSP 引擎（Stateless DSP Engine）。
/// 【设计原则】防抽吸与数值稳定原则：采用 Giannoulis-Massberg-Reiss（JAES 2012）平滑对数域分支包络检测器与精确二次软拐点。
public enum DynamicRangeCompressorSidechainAndMasteringLimiterEngine: Sendable {
    /// 10 台世界传奇录音棚与母带压缩器档案库。
    public static let classicHardwareCatalog: [ClassicMasteringCompressorSpec] = [
        ClassicMasteringCompressorSpec(
            id: "comp_fairchild_670",
            modelName: "Fairchild 670 Stereo Limiter",
            yearIntroduced: 1959,
            circuitTopology: .variableMuTube,
            fastestAttackMs: 0.2,
            slowestReleaseMs: 25000.0,
            characteristicKneeWidthDb: 12.0,
            nominalRatio: 6.0,
            nominalThdPercent: 0.95,
            primaryStudioRole: "Mastering & Orchestral Bus Glue"
        ),
        ClassicMasteringCompressorSpec(
            id: "comp_teletronix_la2a",
            modelName: "Teletronix LA-2A Leveling Amplifier",
            yearIntroduced: 1965,
            circuitTopology: .electroOpticalT4b,
            fastestAttackMs: 10.0,
            slowestReleaseMs: 5000.0,
            characteristicKneeWidthDb: 10.0,
            nominalRatio: 3.5,
            nominalThdPercent: 0.75,
            primaryStudioRole: "Vocal & Acoustic Bass Leveling"
        ),
        ClassicMasteringCompressorSpec(
            id: "comp_urei_1176_rev_d",
            modelName: "UREI 1176LN Blackface Rev D",
            yearIntroduced: 1967,
            circuitTopology: .feedbackFet,
            fastestAttackMs: 0.02,
            slowestReleaseMs: 1100.0,
            characteristicKneeWidthDb: 3.0,
            nominalRatio: 8.0,
            nominalThdPercent: 0.88,
            primaryStudioRole: "Snare, Percussion & Aggressive Vocals"
        ),
        ClassicMasteringCompressorSpec(
            id: "comp_neve_33609",
            modelName: "Neve 33609 Stereo Limiter/Compressor",
            yearIntroduced: 1985,
            circuitTopology: .diodeBridge,
            fastestAttackMs: 3.0,
            slowestReleaseMs: 1500.0,
            characteristicKneeWidthDb: 6.0,
            nominalRatio: 3.0,
            nominalThdPercent: 0.62,
            primaryStudioRole: "Drum Bus & Symphonic Mastering"
        ),
        ClassicMasteringCompressorSpec(
            id: "comp_ssl_g_bus",
            modelName: "SSL 4000 G-Series Bus Compressor",
            yearIntroduced: 1987,
            circuitTopology: .feedForwardVca,
            fastestAttackMs: 0.1,
            slowestReleaseMs: 1200.0,
            characteristicKneeWidthDb: 4.0,
            nominalRatio: 4.0,
            nominalThdPercent: 0.18,
            primaryStudioRole: "Mix Bus Punch & Auto-Release Cohesion"
        ),
        ClassicMasteringCompressorSpec(
            id: "comp_api_2500",
            modelName: "API 2500 Stereo Bus Compressor",
            yearIntroduced: 2001,
            circuitTopology: .feedForwardVca,
            fastestAttackMs: 0.03,
            slowestReleaseMs: 2000.0,
            characteristicKneeWidthDb: 5.0,
            nominalRatio: 4.0,
            nominalThdPercent: 0.28,
            primaryStudioRole: "Thrust Sidechain Drum & Master Bus"
        ),
        ClassicMasteringCompressorSpec(
            id: "comp_manley_varimu",
            modelName: "Manley Stereo Variable-Mu Limiter",
            yearIntroduced: 1994,
            circuitTopology: .variableMuTube,
            fastestAttackMs: 25.0,
            slowestReleaseMs: 8000.0,
            characteristicKneeWidthDb: 14.0,
            nominalRatio: 2.5,
            nominalThdPercent: 0.55,
            primaryStudioRole: "2-Bus Harmonic Density & Mastering"
        ),
        ClassicMasteringCompressorSpec(
            id: "comp_tubetech_cl1b",
            modelName: "Tube-Tech CL 1B Opto Compressor",
            yearIntroduced: 1991,
            circuitTopology: .electroOpticalT4b,
            fastestAttackMs: 0.5,
            slowestReleaseMs: 10000.0,
            characteristicKneeWidthDb: 8.0,
            nominalRatio: 4.0,
            nominalThdPercent: 0.48,
            primaryStudioRole: "Lead Vocal & Acoustic Solo Polish"
        ),
        ClassicMasteringCompressorSpec(
            id: "comp_distressor_el8",
            modelName: "Empirical Labs EL8 Distressor",
            yearIntroduced: 1996,
            circuitTopology: .feedbackFet,
            fastestAttackMs: 0.05,
            slowestReleaseMs: 3500.0,
            characteristicKneeWidthDb: 4.5,
            nominalRatio: 6.0,
            nominalThdPercent: 1.45,
            primaryStudioRole: "Parallel Drum Crush & Tape Harmonics"
        ),
        ClassicMasteringCompressorSpec(
            id: "comp_shadow_hills_master",
            modelName: "Shadow Hills Mastering Compressor",
            yearIntroduced: 2009,
            circuitTopology: .feedForwardVca,
            fastestAttackMs: 0.1,
            slowestReleaseMs: 1200.0,
            characteristicKneeWidthDb: 7.0,
            nominalRatio: 3.0,
            nominalThdPercent: 0.52,
            primaryStudioRole: "Dual-Stage Opto + Discrete VCA Mastering"
        )
    ]

    /// 计算带二次平滑软拐点（Quadratic Soft Knee）的静态压缩传输特性输出电平（dBFS）。
    public static func evaluateSoftKneeStaticCurveDb(
        inputLevelDb: Double,
        thresholdDb: Double,
        ratio: Double,
        kneeWidthDb: Double
    ) -> Double {
        let safeRatio = max(1.0, ratio)
        let w = max(0.0, kneeWidthDb)
        let over = inputLevelDb - thresholdDb

        if w <= 1e-6 {
            // 硬拐点
            return over > 0.0 ? (thresholdDb + over / safeRatio) : inputLevelDb
        }

        if 2.0 * over < -w {
            return inputLevelDb
        } else if 2.0 * abs(over) <= w {
            // 二次平滑过渡区：y = x + ((1/R - 1) * (x - T + W/2)^2) / (2W)
            let term = over + 0.5 * w
            return inputLevelDb + ((1.0 / safeRatio - 1.0) * term * term) / (2.0 * w)
        } else {
            return thresholdDb + over / safeRatio
        }
    }

    /// 运行 Giannoulis-Massberg-Reiss（2012）解耦对数域前馈软拐点动态压缩器并返回完整遥测报告。
    public static func processFeedForwardCompressor(
        inputSamples: [Double],
        thresholdDb: Double,
        ratio: Double,
        kneeWidthDb: Double,
        attackMilliseconds: Double,
        releaseMilliseconds: Double,
        makeupGainDb: Double = 0.0,
        sampleRateHz: Double = 48_000.0
    ) -> DynamicProcessorTelemetryReport {
        guard !inputSamples.isEmpty else {
            return DynamicProcessorTelemetryReport(
                inputPeakDbfs: -120.0,
                outputPeakDbfs: -120.0,
                maxGainReductionDb: 0.0,
                meanGainReductionDb: 0.0,
                inputCrestFactorDb: 0.0,
                outputCrestFactorDb: 0.0,
                outputSamples: [],
                gainReductionCurveDb: []
            )
        }

        let fs = max(8_000.0, sampleRateHz)
        let alphaAttack = exp(-1.0 / max(1.0, (max(0.02, attackMilliseconds) / 1000.0) * fs))
        let alphaRelease = exp(-1.0 / max(1.0, (max(2.0, releaseMilliseconds) / 1000.0) * fs))
        let makeupLinear = pow(10.0, makeupGainDb / 20.0)

        var output = [Double](repeating: 0.0, count: inputSamples.count)
        var grCurve = [Double](repeating: 0.0, count: inputSamples.count)
        var smoothedGrDb = 0.0

        var inPeak = 1e-9
        var outPeak = 1e-9
        var inSqSum = 0.0
        var outSqSum = 0.0
        var maxGrDb = 0.0
        var sumGrDb = 0.0

        for idx in 0..<inputSamples.count {
            let x = inputSamples[idx]
            let absX = abs(x)
            inPeak = max(inPeak, absX)
            inSqSum += x * x

            let xDb = 20.0 * log10(max(1e-6, absX))
            let targetOutDb = evaluateSoftKneeStaticCurveDb(
                inputLevelDb: xDb,
                thresholdDb: thresholdDb,
                ratio: ratio,
                kneeWidthDb: kneeWidthDb
            )
            let instantaneousGrDb = min(0.0, targetOutDb - xDb)

            // 解耦式起音/释放包络追踪：瞬态衰减采用 alphaAttack，恢复采用 alphaRelease
            if instantaneousGrDb < smoothedGrDb {
                smoothedGrDb = alphaAttack * smoothedGrDb + (1.0 - alphaAttack) * instantaneousGrDb
            } else {
                smoothedGrDb = alphaRelease * smoothedGrDb + (1.0 - alphaRelease) * instantaneousGrDb
            }

            let linearGain = pow(10.0, smoothedGrDb / 20.0) * makeupLinear
            let y = x * linearGain
            output[idx] = y
            grCurve[idx] = smoothedGrDb

            outPeak = max(outPeak, abs(y))
            outSqSum += y * y
            maxGrDb = min(maxGrDb, smoothedGrDb)
            sumGrDb += smoothedGrDb
        }

        let inRms = sqrt(inSqSum / Double(inputSamples.count))
        let outRms = sqrt(outSqSum / Double(output.count))
        let inPeakDb = 20.0 * log10(inPeak)
        let outPeakDb = 20.0 * log10(outPeak)
        let inCrestDb = 20.0 * log10(inPeak / max(1e-9, inRms))
        let outCrestDb = 20.0 * log10(outPeak / max(1e-9, outRms))

        return DynamicProcessorTelemetryReport(
            inputPeakDbfs: inPeakDb,
            outputPeakDbfs: outPeakDb,
            maxGainReductionDb: maxGrDb,
            meanGainReductionDb: sumGrDb / Double(grCurve.count),
            inputCrestFactorDb: inCrestDb,
            outputCrestFactorDb: outCrestDb,
            outputSamples: output,
            gainReductionCurveDb: grCurve
        )
    }

    /// 运行母带前瞻砖墙限制器（Lookahead Brickwall Limiter），确保输出严格不超过目标真实峰值上限（如 -1.0 dBTP）。
    public static func processLookaheadBrickwallLimiter(
        inputSamples: [Double],
        ceilingDbfs: Double = -1.0,
        lookaheadSamples: Int = 32,
        releaseMilliseconds: Double = 60.0,
        sampleRateHz: Double = 48_000.0
    ) -> DynamicProcessorTelemetryReport {
        guard !inputSamples.isEmpty else {
            return DynamicProcessorTelemetryReport(
                inputPeakDbfs: -120.0,
                outputPeakDbfs: -120.0,
                maxGainReductionDb: 0.0,
                meanGainReductionDb: 0.0,
                inputCrestFactorDb: 0.0,
                outputCrestFactorDb: 0.0,
                outputSamples: [],
                gainReductionCurveDb: []
            )
        }

        let ceilingLinear = pow(10.0, min(0.0, ceilingDbfs) / 20.0)
        let look = max(1, min(256, lookaheadSamples))
        let fs = max(8_000.0, sampleRateHz)
        let alphaRelease = exp(-1.0 / max(1.0, (max(5.0, releaseMilliseconds) / 1000.0) * fs))
        let n = inputSamples.count

        // 计算滑动前瞻窗口局部峰值包络
        var targetGain = [Double](repeating: 1.0, count: n)
        for i in 0..<n {
            let endIdx = min(n - 1, i + look)
            var localPeak = 1e-9
            for j in i...endIdx {
                localPeak = max(localPeak, abs(inputSamples[j]))
            }
            targetGain[i] = localPeak > ceilingLinear ? (ceilingLinear / localPeak) : 1.0
        }

        var output = [Double](repeating: 0.0, count: n)
        var grCurve = [Double](repeating: 0.0, count: n)
        var currentGain = 1.0
        var inPeak = 1e-9
        var outPeak = 1e-9
        var inSqSum = 0.0
        var outSqSum = 0.0
        var maxGrDb = 0.0
        var sumGrDb = 0.0

        for i in 0..<n {
            let x = inputSamples[i]
            inPeak = max(inPeak, abs(x))
            inSqSum += x * x

            if targetGain[i] < currentGain {
                currentGain = targetGain[i]
            } else {
                currentGain = alphaRelease * currentGain + (1.0 - alphaRelease) * targetGain[i]
            }

            let y = max(-ceilingLinear, min(ceilingLinear, x * currentGain))
            let grDb = 20.0 * log10(max(1e-6, currentGain))
            output[i] = y
            grCurve[i] = grDb

            outPeak = max(outPeak, abs(y))
            outSqSum += y * y
            maxGrDb = min(maxGrDb, grDb)
            sumGrDb += grDb
        }

        let inRms = sqrt(inSqSum / Double(n))
        let outRms = sqrt(outSqSum / Double(n))
        return DynamicProcessorTelemetryReport(
            inputPeakDbfs: 20.0 * log10(inPeak),
            outputPeakDbfs: 20.0 * log10(outPeak),
            maxGainReductionDb: maxGrDb,
            meanGainReductionDb: sumGrDb / Double(n),
            inputCrestFactorDb: 20.0 * log10(inPeak / max(1e-9, inRms)),
            outputCrestFactorDb: 20.0 * log10(outPeak / max(1e-9, outRms)),
            outputSamples: output,
            gainReductionCurveDb: grCurve
        )
    }
}
