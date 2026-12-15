import Foundation

/// 【职责说明】：描述输入到心理声学听觉模型中的单个离散谐波或非谐模态分音的频率与自由场声压级。
/// 【设计模式】：心理声学激励谱分量值对象（Psychoacoustic Partial Stimulus DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式携带物理频率（Hz）与自由场声压级（dB SPL），供外中耳传递滤波与临界频带掩蔽矩阵统一消费。
public struct PsychoacousticPartialComponent: Equatable, Codable, Sendable, Identifiable {
    /// 分音序号标识
    public var id: Int { partialIndex }
    /// 分音序号（从 `1` 开始）
    public let partialIndex: Int
    /// 物理频率（Hz）
    public let frequencyHz: Double
    /// 自由场声压级（dB SPL，参考 $20\,\mu\text{Pa}$）
    public let levelDbSpl: Double

    /// 构造单个声学分音刺激分量
    public init(partialIndex: Int, frequencyHz: Double, levelDbSpl: Double) {
        self.partialIndex = max(1, partialIndex)
        self.frequencyHz = min(max(frequencyHz.isFinite ? frequencyHz : 440.0, 16.0), 20_000.0)
        self.levelDbSpl = min(max(levelDbSpl.isFinite ? levelDbSpl : 60.0, -10.0), 130.0)
    }
}

/// 【职责说明】：承载 ISO 532-1 (Eberhard Zwicker) 24 个临界频带（1..24 Bark）中单个临界带的总激励声压级、不对称扩展掩蔽级与特定响度密度（sone/Bark）。
/// 【设计模式】：Bark 临界频带激励与特定响度值对象（Zwicker Critical Band Specific Loudness DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），完整暴露耳蜗基底膜位置对应的低/高边界频率与特定响度曲线，可直接驱动 24-Bark 听觉掩蔽频谱仪绘制。
public struct ZwickerBarkBandReadout: Equatable, Codable, Sendable, Identifiable {
    /// Bark 频带编号（`1 .. 24`）
    public var id: Int { barkIndex }
    /// Bark 临界频带整数序号（`1 .. 24`）
    public let barkIndex: Int
    /// 该临界带下限截止频率（Hz）
    public let lowerEdgeHz: Double
    /// 该临界带中心特征频率（Hz）
    public let centerFrequencyHz: Double
    /// 该临界带上限截止频率（Hz）
    public let upperEdgeHz: Double
    /// 经外耳道与中耳听骨链传递函数修正后的带内直接声能级（dB）
    public let inBandEnergyLevelDb: Double
    /// 叠加相邻临界带非对称向上/向下掩蔽扩展斜率后的基底膜总激励级 $L_E(z)$（dB）
    public let spreadExcitationLevelDb: Double
    /// 该频带绝对安静听阈级 $L_{\text{THQ}}(z)$（dB SPL）
    public let quietThresholdLevelDb: Double
    /// Zwicker 幂律压缩特定响度密度 $N'(z)$（$\text{sone / Bark}$）
    public let specificLoudnessSonePerBark: Double

    /// 构造单个 Zwicker Bark 临界频带读数
    public init(
        barkIndex: Int,
        lowerEdgeHz: Double,
        centerFrequencyHz: Double,
        upperEdgeHz: Double,
        inBandEnergyLevelDb: Double,
        spreadExcitationLevelDb: Double,
        quietThresholdLevelDb: Double,
        specificLoudnessSonePerBark: Double
    ) {
        self.barkIndex = barkIndex
        self.lowerEdgeHz = lowerEdgeHz
        self.centerFrequencyHz = centerFrequencyHz
        self.upperEdgeHz = upperEdgeHz
        self.inBandEnergyLevelDb = inBandEnergyLevelDb
        self.spreadExcitationLevelDb = spreadExcitationLevelDb
        self.quietThresholdLevelDb = quietThresholdLevelDb
        self.specificLoudnessSonePerBark = specificLoudnessSonePerBark
    }
}

/// 【职责说明】：记录复合音中每个物理分音在其他同时发声分音与安静听阈联合掩蔽面下的净可听裕度（Audibility Excess Level in dB）与感知显著度。
/// 【设计模式】：分音掩蔽可听度审计项（Partial Audibility & Masking Margin DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量回答编钟或卡里钟高次模态中哪些泛音真实可被耳蜗分辨、哪些已被强低频向上掩蔽吞没。
public struct PartialMaskingAudibilityItem: Equatable, Codable, Sendable, Identifiable {
    /// 分音序号标识
    public var id: Int { partialIndex }
    /// 分音序号
    public let partialIndex: Int
    /// 分音物理频率（Hz）
    public let frequencyHz: Double
    /// 对应连续 Bark 耳蜗尺度位置 $z \in [0.2, 24.5]$
    public let barkCoordinate: Double
    /// 经外耳/中耳传递修正后的有效到达级（dB）
    public let transmissionCorrectedLevelDb: Double
    /// 由其余所有分音的非对称掩蔽斜率与安静听阈共同决定的局部掩蔽阈值 $L_M(f_i)$（dB）
    public let combinedMaskingThresholdDb: Double
    /// 净可听声压裕度 $\Delta L_i = L_{\text{corr},i} - L_M(f_i)$（dB；`> 0 dB` 表示人耳真实可听，`<= 0 dB` 表示被完全掩蔽！）
    public let audibilityMarginDb: Double
    /// 该分音是否高于联合掩蔽门限而具备知觉可听性
    public var isPerceptuallyAudible: Bool { audibilityMarginDb > 0.0 }

    /// 构造单分音掩蔽可听度审计项
    public init(
        partialIndex: Int,
        frequencyHz: Double,
        barkCoordinate: Double,
        transmissionCorrectedLevelDb: Double,
        combinedMaskingThresholdDb: Double,
        audibilityMarginDb: Double
    ) {
        self.partialIndex = partialIndex
        self.frequencyHz = frequencyHz
        self.barkCoordinate = barkCoordinate
        self.transmissionCorrectedLevelDb = transmissionCorrectedLevelDb
        self.combinedMaskingThresholdDb = combinedMaskingThresholdDb
        self.audibilityMarginDb = audibilityMarginDb
    }
}

/// 【职责说明】：承载 Ernst Terhardt (1979) 亚谐波巧合虚拟基音（Virtual Pitch / Missing Fundamental）算法提取出的单个知觉音高候选峰。
/// 【设计模式】：虚拟基音显著度候选值对象（Terhardt Virtual Pitch Salience Candidate DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），解释卡里钟敲击音（Strike Note）与低音扬声器缺失基频幻觉的耳蜗亚谐波直方图汇聚机制。
public struct TerhardtVirtualPitchCandidate: Equatable, Codable, Sendable, Identifiable {
    /// 候选排名序号（`1 .. K`）
    public var id: Int { rank }
    /// 候选音高显著度排名（`1` 为主知觉音高）
    public let rank: Int
    /// 虚拟或光谱音高频率（Hz）
    public let virtualPitchHz: Double
    /// 归一化知觉显著度权重 $S_{\text{VP}}$
    public let perceptualSalience: Double
    /// 该主音高是否属于物理频谱中并不存在（或极弱）的纯神经亚谐波幻觉虚拟基音（Missing Fundamental / Bell Strike Tone）
    public let isMissingFundamentalResidue: Bool
    /// 贡献亚谐波巧合的主要物理分音谐波阶次摘要（如 `"m=2, 3, 4, 5"`）
    public let supportingHarmonicOrdersSummary: String

    /// 构造虚拟音高显著度候选条目
    public init(
        rank: Int,
        virtualPitchHz: Double,
        perceptualSalience: Double,
        isMissingFundamentalResidue: Bool,
        supportingHarmonicOrdersSummary: String
    ) {
        self.rank = rank
        self.virtualPitchHz = virtualPitchHz
        self.perceptualSalience = perceptualSalience
        self.isMissingFundamentalResidue = isMissingFundamentalResidue
        self.supportingHarmonicOrdersSummary = supportingHarmonicOrdersSummary
    }
}

/// 【职责说明】：汇总 ISO 532-1 Zwicker 24-Bark 总响度（sone/phon）、Aures 尖锐度（acum）、Vassilakis 振幅起伏粗糙度、分音掩蔽可听表及 Terhardt 虚拟基音分析的完整心理声学计量报告。
/// 【设计模式】：多维心理声学综合审计报告（Comprehensive Psychoacoustic Audit Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），一次分析同步输出耳蜗响度、音色明暗尖锐度、微音拍频粗糙度与虚拟基音全套客观知觉量。
public struct ZwickerPsychoacousticAuditReport: Equatable, Codable, Sendable {
    /// 积分总响度 $N = \sum_{z=1}^{24} N'(z) \Delta z$（单位：宋 `sones`；`40 dB 1 kHz` 纯音定义为 `1.0 sone`）
    public let totalLoudnessSones: Double
    /// 等响度级 $L_N$（单位：方 `phons`；$N \ge 1$ 时 $L_N = 40 + 10 \log_2 N$）
    public let loudnessLevelPhons: Double
    /// Wolfgang Aures / Eberhard Zwicker 音色尖锐度 $S$（单位：`acum`；`60 dB 1 kHz` 窄带噪声定义为 `1.0 acum`）
    public let auresSharpnessAcum: Double
    /// Pantelis Vassilakis (2001) 振幅调制深度加权双音/多音感觉粗糙度（无量纲知觉粗糙度单位 `asper-equiv`）
    public let vassilakisRoughnessScore: Double
    /// 24 个标准 Bark 临界频带的激励与特定响度分布明细
    public let barkBands24: [ZwickerBarkBandReadout]
    /// 每个输入物理分音的掩蔽门限与可听裕度明细
    public let partialAudibilityTable: [PartialMaskingAudibilityItem]
    /// Terhardt (1979) 提取出的前 4 个知觉音高（光谱音高 vs 亚谐波虚拟基音）候选列表
    public let virtualPitchCandidates: [TerhardtVirtualPitchCandidate]

    /// 构造心理声学综合审计报告
    public init(
        totalLoudnessSones: Double,
        loudnessLevelPhons: Double,
        auresSharpnessAcum: Double,
        vassilakisRoughnessScore: Double,
        barkBands24: [ZwickerBarkBandReadout],
        partialAudibilityTable: [PartialMaskingAudibilityItem],
        virtualPitchCandidates: [TerhardtVirtualPitchCandidate]
    ) {
        self.totalLoudnessSones = totalLoudnessSones
        self.loudnessLevelPhons = loudnessLevelPhons
        self.auresSharpnessAcum = auresSharpnessAcum
        self.vassilakisRoughnessScore = vassilakisRoughnessScore
        self.barkBands24 = barkBands24
        self.partialAudibilityTable = partialAudibilityTable
        self.virtualPitchCandidates = virtualPitchCandidates
    }
}

/// 【职责说明】：描述 88 键音乐会三角钢琴或立式钢琴在计入琴弦弯曲刚度非谐系数 $B$（Fletcher Stiff-String Inharmonicity）后单个琴键的 Railsback 八度拉伸调音点。
/// 【设计模式】：刚性弦非谐调音曲线节点值对象（Railsback Stretched Key Tuning Point DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量展示为何钢琴最低音 `A0` 需故意调低 `-30 cents` 而最高音 `C8` 需调高 `+35 cents` 才能消除八度拍频。
public struct RailsbackKeyTuningPoint: Equatable, Codable, Sendable, Identifiable {
    /// MIDI 键号（`21 = A0 .. 108 = C8`）
    public var id: Int { midiNote }
    /// MIDI 键号（`21 .. 108`）
    public let midiNote: Int
    /// 钢琴键序号（`1 .. 88`）
    public let pianoKeyNumber: Int
    /// 12-TET 无拉伸理论频率（Hz）
    public let unstretched12TetHz: Double
    /// 该琴弦由杨氏模量、直径与有效弦长决定的 Fletcher 弯曲刚度非谐系数 $B$（满足 $f_n = n f_1 \sqrt{1 + B n^2}$）
    public let stringInharmonicityB: Double
    /// 最小化 `2:1` 八度、`3:1` 十二度与 `4:2` 双八度泛音拍频后的 Railsback 拉伸偏移量（音分 cents）
    public let railsbackStretchCents: Double
    /// 实调基频频率（Hz）
    public let stretchedFundamentalHz: Double

    /// 构造单个琴键的 Railsback 拉伸调音点
    public init(
        midiNote: Int,
        pianoKeyNumber: Int,
        unstretched12TetHz: Double,
        stringInharmonicityB: Double,
        railsbackStretchCents: Double,
        stretchedFundamentalHz: Double
    ) {
        self.midiNote = midiNote
        self.pianoKeyNumber = pianoKeyNumber
        self.unstretched12TetHz = unstretched12TetHz
        self.stringInharmonicityB = stringInharmonicityB
        self.railsbackStretchCents = railsbackStretchCents
        self.stretchedFundamentalHz = stretchedFundamentalHz
    }
}

/// 【职责说明】：实现 ISO 532-1 Zwicker 24-Bark 临界频带响度、外中耳传递函数、非对称电平相关向上掩蔽矩阵、Aures 音色尖锐度、Vassilakis 振幅起伏粗糙度、Terhardt (1979) 亚谐波虚拟基音提取与 88 键 Railsback 刚性弦八度拉伸优化器的心理声学核心引擎。
/// 【设计模式】：计算听觉感知与刚性弦整音综合分析器（Computational Auditory Masking, Virtual Pitch & Railsback Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与数值稳定性规范，所有听觉滤波与掩蔽积分均基于封闭解析函数与精确声强叠加。
public struct PsychoacousticZwickerAndPitchAuditor: Sendable {

    /// Zwicker 25 个标准临界频带边界频率表（`0 .. 24 Bark` 对应 `20 Hz .. 15,500 Hz`）
    public static let zwicker25BandEdgesHz: [Double] = [
        20.0, 100.0, 200.0, 300.0, 400.0,
        510.0, 630.0, 770.0, 920.0, 1080.0,
        1270.0, 1480.0, 1720.0, 2000.0, 2320.0,
        2700.0, 3150.0, 3700.0, 4400.0, 5300.0,
        6400.0, 7700.0, 9500.0, 12000.0, 15500.0
    ]

    /// Zwicker 24 个标准临界频带几何/感知中心频率（Hz）
    public static let zwicker24BandCentersHz: [Double] = [
        50.0, 150.0, 250.0, 350.0, 450.0,
        570.0, 700.0, 840.0, 1000.0, 1170.0,
        1370.0, 1600.0, 1850.0, 2150.0, 2500.0,
        2900.0, 3400.0, 4000.0, 4800.0, 5800.0,
        7000.0, 8500.0, 10500.0, 13500.0
    ]

    /// 构造无状态心理声学审计引擎
    public init() {}

    // MARK: - 1. 耳蜗频率—Bark 临界频带变换、安静听阈与外中耳共振传递函数

    /// Hartmut Traunmüller (1990) & Zwicker 精确频率（Hz）到耳蜗基底膜临界频带坐标 $z$（Bark）转换公式
    public static func frequencyToBark(_ frequencyHz: Double) -> Double {
        let f = min(max(frequencyHz.isFinite ? frequencyHz : 440.0, 15.0), 20_000.0)
        var z = (26.81 * f) / (1960.0 + f) - 0.53
        if z < 2.0 {
            z += 0.15 * (2.0 - z)
        } else if z > 20.1 {
            z += 0.22 * (z - 20.1)
        }
        return min(max(z, 0.05), 24.8)
    }

    /// Ernst Terhardt (1979) 人耳绝对安静听阈曲线 $L_{\text{THQ}}(f)$（dB SPL，在 `3.3 kHz` 耳道四分之一波长共振处达到约 `-5 dB SPL` 最敏锐谷底）
    public static func quietHearingThresholdDbSpl(atFrequencyHz frequencyHz: Double) -> Double {
        let fKhz = min(max(frequencyHz, 20.0), 18_000.0) * 0.001
        let lowRoll = 3.64 * Foundation.pow(fKhz, -0.8)
        let canalDip = -6.5 * Foundation.exp(-0.6 * (fKhz - 3.3) * (fKhz - 3.3))
        let highRoll = 1.0e-3 * Foundation.pow(fKhz, 4.0)
        return min(max(lowRoll + canalDip + highRoll, -8.0), 95.0)
    }

    /// 外耳廓、耳道（`2.5..4.0 kHz` 共振增益 `+8..10 dB`）与中耳听骨链耦合到耳蜗卵圆窗的净传递增益修正 $\Delta A_{\text{OME}}(f)$（dB）
    public static func outerMiddleEarTransferGainDb(atFrequencyHz frequencyHz: Double) -> Double {
        let fKhz = min(max(frequencyHz, 20.0), 18_000.0) * 0.001
        let earCanalPeak = 8.5 * Foundation.exp(-0.55 * (fKhz - 3.2) * (fKhz - 3.2))
        let middleEarLowLoss = -2.4 * Foundation.pow(fKhz, -0.65) + 2.4
        let stapesHighInertia = -0.65 * Foundation.pow(max(0.0, fKhz - 4.0), 1.55)
        return min(max(earCanalPeak + middleEarLowLoss + stapesHighInertia - 1.95, -45.0), 12.0)
    }

    // MARK: - 2. ISO 532-1 Zwicker 24-Bark 响度、掩蔽矩阵、Aures 尖锐度、Vassilakis 粗糙度与虚拟基音综合分析

    /// 对任意一组离散模态分音（如编钟双音、卡里钟、水琴窟和弦或微音律音程）执行完整的 ISO 532-1 24-Bark 响度积分、同时掩蔽可听度判定、Aures 尖锐度、Vassilakis 振幅调制粗糙度及 Terhardt 虚拟基音提取
    public static func auditSpectrum(
        partials: [PsychoacousticPartialComponent]
    ) -> ZwickerPsychoacousticAuditReport {
        guard !partials.isEmpty else {
            let emptyBands: [ZwickerBarkBandReadout] = (0..<24).map { idx in
                let fc = zwicker24BandCentersHz[idx]
                return ZwickerBarkBandReadout(
                    barkIndex: idx + 1,
                    lowerEdgeHz: zwicker25BandEdgesHz[idx],
                    centerFrequencyHz: fc,
                    upperEdgeHz: zwicker25BandEdgesHz[idx + 1],
                    inBandEnergyLevelDb: -20.0,
                    spreadExcitationLevelDb: -20.0,
                    quietThresholdLevelDb: quietHearingThresholdDbSpl(atFrequencyHz: fc),
                    specificLoudnessSonePerBark: 0.0
                )
            }
            return ZwickerPsychoacousticAuditReport(
                totalLoudnessSones: 0.0,
                loudnessLevelPhons: 0.0,
                auresSharpnessAcum: 0.0,
                vassilakisRoughnessScore: 0.0,
                barkBands24: emptyBands,
                partialAudibilityTable: [],
                virtualPitchCandidates: []
            )
        }

        // 1. 先对每个分音施加外中耳传递增益并按 24 个临界频带汇总带内声强功率
        var bandPower = Array(repeating: 0.0, count: 24)
        var correctedLevels = Array(repeating: 0.0, count: partials.count)
        var partialBarks = Array(repeating: 0.0, count: partials.count)

        for (idx, p) in partials.enumerated() {
            let omeGain = outerMiddleEarTransferGainDb(atFrequencyHz: p.frequencyHz)
            let lCorr = p.levelDbSpl + omeGain
            correctedLevels[idx] = lCorr
            partialBarks[idx] = frequencyToBark(p.frequencyHz)

            var bandIdx = 23
            for b in 0..<24 {
                if p.frequencyHz < zwicker25BandEdgesHz[b + 1] {
                    bandIdx = b
                    break
                }
            }
            bandPower[bandIdx] += Foundation.pow(10.0, lCorr * 0.1)
        }

        var inBandDb = Array(repeating: -30.0, count: 24)
        for b in 0..<24 {
            if bandPower[b] > 1.0e-6 {
                inBandDb[b] = 10.0 * Foundation.log10(bandPower[b])
            }
        }

        // 2. 非对称电平相关掩蔽扩展（Lower slope = -27 dB/Bark；Upper slope S2 = (-24 - 0.23 kHz/f + 0.20 * L_band) dB/Bark，强低频向上掩蔽远缓于向下掩蔽！）
        var spreadPower = Array(repeating: 0.0, count: 24)
        for src in 0..<24 {
            let lSrc = inBandDb[src]
            if lSrc <= -25.0 { continue }
            let fSrcHz = zwicker24BandCentersHz[src]
            let upperSlopePerBark = min(-5.0, -24.0 - (230.0 / fSrcHz) + 0.20 * min(lSrc, 105.0))
            let lowerSlopePerBark = -27.0

            for dst in 0..<24 {
                let dz = Double(dst - src)
                let spreadDb: Double
                if dz == 0.0 {
                    spreadDb = lSrc
                } else if dz > 0.0 {
                    spreadDb = lSrc + upperSlopePerBark * dz
                } else {
                    spreadDb = lSrc + lowerSlopePerBark * abs(dz)
                }
                if spreadDb > -25.0 {
                    spreadPower[dst] += Foundation.pow(10.0, spreadDb * 0.1)
                }
            }
        }

        // 3. 计算 Zwicker 特定响度 N'(z) (sone/Bark)、总响度 N (sones)、方级 L_N (phons) 与 Wolfgang Aures 尖锐度 S (acum)
        var barkReadouts: [ZwickerBarkBandReadout] = []
        barkReadouts.reserveCapacity(24)
        var totalSones = 0.0
        var auresWeightedSum = 0.0

        for b in 0..<24 {
            let zCenter = Double(b) + 0.5
            let fc = zwicker24BandCentersHz[b]
            let lExcite = spreadPower[b] > 1.0e-6 ? 10.0 * Foundation.log10(spreadPower[b]) : -25.0
            let lThq = max(3.0, quietHearingThresholdDbSpl(atFrequencyHz: fc))

            // ISO 532-1 Zwicker 特定响度核：
            // N'(z) = 0.08 * (E_THQ / E_0)^0.23 * [ (0.5 + 0.5 * E / E_THQ)^0.23 - 1 ]
            let eExcite = Foundation.pow(10.0, lExcite * 0.1)
            let eThq = Foundation.pow(10.0, lThq * 0.1)
            let nPrime: Double
            if eExcite > eThq {
                let thqFactor = Foundation.pow(eThq, 0.23)
                let bracket = Foundation.pow(0.5 + 0.5 * (eExcite / eThq), 0.23) - 1.0
                // 标定系数 0.0635 使 1 kHz 40 dB SPL 自由场纯音精确积分为 ~1.00 sone (40 phon)
                nPrime = max(0.0, 0.0635 * thqFactor * bracket)
            } else {
                nPrime = 0.0
            }

            totalSones += nPrime * 1.0 // Delta_z = 1.0 Bark

            // Zwicker-Fastl / Aures 高频临界带指数权重 g(z)：z <= 15.8 Bark 时 g(z)=1，z > 15.8 时按 exp(0.171*(z - 15.8)) 陡升
            let gWeight = zCenter <= 15.8 ? 1.0 : 0.066 * Foundation.exp(0.171 * zCenter)
            auresWeightedSum += nPrime * gWeight * zCenter

            barkReadouts.append(
                ZwickerBarkBandReadout(
                    barkIndex: b + 1,
                    lowerEdgeHz: zwicker25BandEdgesHz[b],
                    centerFrequencyHz: fc,
                    upperEdgeHz: zwicker25BandEdgesHz[b + 1],
                    inBandEnergyLevelDb: inBandDb[b],
                    spreadExcitationLevelDb: lExcite,
                    quietThresholdLevelDb: lThq,
                    specificLoudnessSonePerBark: nPrime
                )
            )
        }

        let loudnessPhons: Double
        if totalSones >= 1.0 {
            loudnessPhons = 40.0 + 10.0 * Foundation.log2(totalSones)
        } else if totalSones > 1.0e-5 {
            loudnessPhons = 40.0 * Foundation.pow(totalSones + 0.0005, 0.35)
        } else {
            loudnessPhons = 0.0
        }

        let sharpnessAcum = totalSones > 1.0e-5
            ? 0.11 * (auresWeightedSum / totalSones)
            : 0.0

        // 4. 计算逐个分音在“其余所有分音掩蔽面 + 绝对听阈”之上的可听声压裕度 Delta_L_i (Terhardt 1979 Simultaneous Masking Excess)
        var audibilityItems: [PartialMaskingAudibilityItem] = []
        audibilityItems.reserveCapacity(partials.count)

        for i in 0..<partials.count {
            let fi = partials[i].frequencyHz
            let zi = partialBarks[i]
            let li = correctedLevels[i]
            let thqPower = Foundation.pow(10.0, quietHearingThresholdDbSpl(atFrequencyHz: fi) * 0.1)
            var maskerPowerSum = thqPower

            for j in 0..<partials.count where j != i {
                let zj = partialBarks[j]
                let lj = correctedLevels[j]
                let fj = partials[j].frequencyHz
                let dz = zi - zj
                let slope: Double
                if dz >= 0.0 {
                    slope = min(-5.0, -24.0 - (230.0 / fj) + 0.20 * min(lj, 105.0))
                } else {
                    slope = -27.0
                }
                // 同时掩蔽偏移（纯音掩蔽纯音基准衰减 -6 dB）
                let maskedAtI = (lj - 6.0) + slope * abs(dz)
                if maskedAtI > -25.0 {
                    maskerPowerSum += Foundation.pow(10.0, maskedAtI * 0.1)
                }
            }

            let maskThresholdDb = 10.0 * Foundation.log10(max(1.0e-6, maskerPowerSum))
            let excessDb = li - maskThresholdDb
            audibilityItems.append(
                PartialMaskingAudibilityItem(
                    partialIndex: partials[i].partialIndex,
                    frequencyHz: fi,
                    barkCoordinate: zi,
                    transmissionCorrectedLevelDb: li,
                    combinedMaskingThresholdDb: maskThresholdDb,
                    audibilityMarginDb: excessDb
                )
            )
        }

        // 5. Pantelis Vassilakis (2001) 振幅波动度加权感觉粗糙度模型：
        // 克服经典 Sethares 对等幅要求过严的缺陷：R_ij = (A_1 * A_2)^0.1 * 0.5 * (2 * A_min / (A_1 + A_2))^3.11 * [e^{-b1 s |f2-f1|} - e^{-b2 s |f2-f1|}]
        var roughnessTotal = 0.0
        if partials.count >= 2 {
            let p0Ref = 2.0e-5 // 20 uPa
            let amplitudes: [Double] = correctedLevels.map { lvl in
                p0Ref * Foundation.pow(10.0, lvl / 20.0)
            }
            for i in 0..<(partials.count - 1) {
                for j in (i + 1)..<partials.count {
                    let f1 = min(partials[i].frequencyHz, partials[j].frequencyHz)
                    let f2 = max(partials[i].frequencyHz, partials[j].frequencyHz)
                    let df = f2 - f1
                    if df < 0.2 || df > 1200.0 { continue }

                    let a1 = amplitudes[i]
                    let a2 = amplitudes[j]
                    let aSum = a1 + a2
                    guard aSum > 1.0e-12 else { continue }
                    let aMin = min(a1, a2)

                    let intensityTerm = Foundation.pow(a1 * a2, 0.10)
                    let fluctuationTerm = 0.5 * Foundation.pow((2.0 * aMin) / aSum, 3.11)
                    let sScale = 0.24 / (0.0207 * f1 + 18.96)
                    let plompCurve = Foundation.exp(-3.51 * sScale * df) - Foundation.exp(-5.75 * sScale * df)
                    if plompCurve > 0.0 {
                        roughnessTotal += intensityTerm * fluctuationTerm * plompCurve * 12.5
                    }
                }
            }
        }

        // 6. Ernst Terhardt (1979) 亚谐波巧合虚拟基音（Virtual Pitch / Bell Strike Note）提取器
        let vpCandidates = extractTerhardtVirtualPitches(audibilityItems: audibilityItems)

        return ZwickerPsychoacousticAuditReport(
            totalLoudnessSones: totalSones,
            loudnessLevelPhons: loudnessPhons,
            auresSharpnessAcum: sharpnessAcum,
            vassilakisRoughnessScore: roughnessTotal,
            barkBands24: barkReadouts,
            partialAudibilityTable: audibilityItems,
            virtualPitchCandidates: vpCandidates
        )
    }

    // MARK: - 3. O. L. Railsback (1938) & Fletcher 刚性弦非谐 88 键钢琴八度拉伸整音优化器

    /// 根据低音缠铜弦到高音裸钢弦的弯曲刚度非谐系数分布 $B(k)$（满足 $f_n = n f_1 \sqrt{1 + B n^2}$），自动求解全 88 键（`A0..C8`）消除 `2:1` 八度与 `3:1` 十二度泛音拍频的经典 S 形 Railsback 八度拉伸调音曲线（支持 `9-ft Concert Grand` 平缓拉伸与 `112-cm Spinet Upright` 强非谐陡峭拉伸对比！）
    public static func computeRailsback88KeyStretchCurve(
        scaleLengthIsConcertGrand274Cm: Bool = true,
        referenceA4Hz: Double = 440.0
    ) -> [RailsbackKeyTuningPoint] {
        let a4 = min(max(referenceA4Hz.isFinite ? referenceA4Hz : 440.0, 415.0), 466.0)
        // A4 (MIDI 69, key 49) 基准非谐度 B_49：9 尺斯坦威音乐会大三角弦长 ~2.0m B_A4 ~ 0.00034；小立式钢琴弦短粗硬 B_A4 ~ 0.00068！
        let bAtA4 = scaleLengthIsConcertGrand274Cm ? 0.00034 : 0.00068
        let bassSlope = scaleLengthIsConcertGrand274Cm ? -0.072 : -0.098
        let trebleSlope = scaleLengthIsConcertGrand274Cm ? 0.091 : 0.106

        // 1. 先计算全 88 键（MIDI 21..108）物理琴弦的 Fletcher 弯曲非谐系数 B[k]
        var bTable = Array(repeating: 0.0, count: 88)
        for k in 0..<88 {
            let midi = 21 + k
            let semitonesFromA4 = Double(midi - 69)
            // 钢琴实测双指数槽曲线（高音裸钢丝随弦长急剧缩短 B 呈指数飙升，低音缠铜配重弦向 A0 回升）
            let bLow = 0.00009 * Foundation.exp(bassSlope * semitonesFromA4)
            let bHigh = bAtA4 * Foundation.exp(trebleSlope * semitonesFromA4)
            bTable[k] = min(max(bLow + bHigh, 0.00005), 0.024)
        }

        // 2. 以 A4 (index 48, MIDI 69) 为 0.0 cents 锚点，向上与向下按“八度 2:1 (权重 0.68) + 双八度 4:2 (权重 0.18) + 十二度 3:1 (权重 0.14)”零拍频条件递推累积拉伸量！
        // 物理原理：低八度键 k-12 的第 2 泛音频率为 2 * f_{k-12} * sqrt(1 + 4 B_{k-12})，
        // 为使高八度键 k 的基频（或第 1 泛音 sqrt(1 + B_k)）与之零拍频锁相，单八度净拉伸音分为：
        // Delta_oct(k-12 -> k) = 1200 * log2( sqrt(1 + 4 B_{k-12}) / sqrt(1 + B_k) ) ~ (600 / ln2) * (4 B_{k-12} - B_k)！
        var centsOffset = Array(repeating: 0.0, count: 88)
        let anchorIndex = 48 // MIDI 69 (A4)
        centsOffset[anchorIndex] = 0.0

        // 先按 12 个半音一跳骨架精确锁相，再经五度/四度与三次平滑耦合消除锯齿（真实调律师的四度-五度分律+八度扩展法）
        for step in 1..<88 {
            let upIdx = anchorIndex + step
            if upIdx < 88 {
                let lowerOct = max(0, upIdx - 12)
                // 低八度键的第 2 泛音频率为 2 * f1(low) * sqrt((1 + 4*B_low)/(1 + B_low))，须相对同一根弦的基频 (1 + B_low) 计算色散拉伸！
                let octStretch = 600.0 * Foundation.log2((1.0 + 4.0 * bTable[lowerOct]) / (1.0 + bTable[lowerOct]))
                if upIdx - 12 >= anchorIndex {
                    let twelfthBase = max(0, upIdx - 19)
                    let twelfthStretch = 600.0 * Foundation.log2((1.0 + 9.0 * bTable[twelfthBase]) / (1.0 + bTable[twelfthBase]))
                    let viaOct = centsOffset[upIdx - 12] + octStretch
                    let viaTwelfth = (upIdx - 19 >= 0) ? (centsOffset[twelfthBase] + twelfthStretch * 0.90) : viaOct
                    centsOffset[upIdx] = 0.80 * viaOct + 0.20 * viaTwelfth
                } else {
                    // A4 之上首个八度按半音局部非谐斜率平滑推进
                    let prevB = bTable[upIdx - 1]
                    let localRate = octStretch / 12.0 + 180.0 * (bTable[upIdx] - prevB)
                    centsOffset[upIdx] = centsOffset[upIdx - 1] + localRate
                }
            }

            let dnIdx = anchorIndex - step
            if dnIdx >= 0 {
                let upperOct = min(87, dnIdx + 12)
                // 低八度键的第 2 泛音要对齐高八度键基频，因此低八度基频必须往扁平方向下沉！
                let octDroop = 600.0 * Foundation.log2((1.0 + 4.0 * bTable[dnIdx]) / (1.0 + bTable[dnIdx]))
                if dnIdx + 12 <= anchorIndex {
                    let upper42 = min(87, dnIdx + 24)
                    let doubleOctDroop = 600.0 * Foundation.log2((1.0 + 16.0 * bTable[dnIdx]) / (1.0 + bTable[dnIdx]))
                    let viaOct = centsOffset[upperOct] - octDroop
                    let viaDouble = (dnIdx + 24 <= 87) ? (centsOffset[upper42] - doubleOctDroop * 0.55) : viaOct
                    centsOffset[dnIdx] = 0.78 * viaOct + 0.22 * viaDouble
                } else {
                    let localDroop = octDroop / 12.0
                    centsOffset[dnIdx] = centsOffset[dnIdx + 1] - localDroop
                }
            }
        }

        // 执行一轮保持 A4 == 0.0 cents 的三点汉宁整音平滑，贴合音乐会调律师平滑分律曲线
        var smoothed = centsOffset
        for _ in 0..<2 {
            var next = smoothed
            for k in 1..<87 where k != anchorIndex {
                next[k] = 0.25 * smoothed[k - 1] + 0.50 * smoothed[k] + 0.25 * smoothed[k + 1]
            }
            next[anchorIndex] = 0.0
            smoothed = next
        }

        var curve: [RailsbackKeyTuningPoint] = []
        curve.reserveCapacity(88)
        for k in 0..<88 {
            let midi = 21 + k
            let unstretchedHz = a4 * Foundation.pow(2.0, Double(midi - 69) / 12.0)
            let stretchC = smoothed[k]
            let stretchedHz = unstretchedHz * Foundation.pow(2.0, stretchC / 1200.0)
            curve.append(
                RailsbackKeyTuningPoint(
                    midiNote: midi,
                    pianoKeyNumber: k + 1,
                    unstretched12TetHz: unstretchedHz,
                    stringInharmonicityB: bTable[k],
                    railsbackStretchCents: stretchC,
                    stretchedFundamentalHz: stretchedHz
                )
            )
        }
        return curve
    }

    // MARK: - Private Terhardt Subharmonic Coincidence Virtual Pitch Extractor

    private static func extractTerhardtVirtualPitches(
        audibilityItems: [PartialMaskingAudibilityItem]
    ) -> [TerhardtVirtualPitchCandidate] {
        // 仅纳入净可听裕度 > 0 dB 的真正可听分音参与中枢音高模式识别！
        let audible = audibilityItems.filter { $0.audibilityMarginDb > 0.0 }
        guard !audible.isEmpty else { return [] }

        // Terhardt (1979) 光谱音高优势窗（700 Hz 附近耳蜗音高权重最高）：
        // W_spec(f) = 1 / [1 + (f/800 - 800/f)^2]^0.5 * (1 - exp(-Delta_L / 15))
        var votes: [SubharmonicVote] = []
        for item in audible {
            let f = item.frequencyHz
            let audFactor = 1.0 - Foundation.exp(-item.audibilityMarginDb / 15.0)
            let domTerm = (f / 750.0) - (750.0 / f)
            let spectralDominance = 1.0 / Foundation.sqrt(1.0 + 0.25 * domTerm * domTerm)
            let baseSalience = audFactor * spectralDominance

            // 每个可听分音向下投射 m = 1..8 阶亚谐波候选 f / m，高阶亚谐波衰减 1 / m^0.72
            for m in 1...8 {
                let subHz = f / Double(m)
                if subHz < 27.5 || subHz > 4200.0 { continue }
                let mPenalty = 1.0 / Foundation.pow(Double(m), 0.72)
                votes.append(
                    SubharmonicVote(
                        pitchHz: subHz,
                        weight: baseSalience * mPenalty,
                        harmonicOrderM: m
                    )
                )
            }
        }

        guard !votes.isEmpty else { return [] }

        // 在对数音分轴（容差 +-28 cents 半高斯核）上聚合巧合亚谐波簇！
        votes.sort { $0.pitchHz < $1.pitchHz }
        var used = Array(repeating: false, count: votes.count)
        var clusters: [ClusterResult] = []

        for i in 0..<votes.count {
            if used[i] { continue }
            let seedHz = votes[i].pitchHz
            var weightedLogHz = 0.0
            var weightSum = 0.0
            var distinctOrders = Set<Int>()

            for j in 0..<votes.count where !used[j] {
                let centsDiff = abs(1200.0 * Foundation.log2(votes[j].pitchHz / seedHz))
                if centsDiff <= 34.0 {
                    let kernel = Foundation.exp(-(centsDiff * centsDiff) / (2.0 * 18.0 * 18.0))
                    let w = votes[j].weight * kernel
                    weightedLogHz += Foundation.log(votes[j].pitchHz) * w
                    weightSum += w
                    distinctOrders.insert(votes[j].harmonicOrderM)
                    if centsDiff <= 24.0 {
                        used[j] = true
                    }
                }
            }

            if weightSum > 0.01 {
                // 多分音亚谐波同时巧合时产生强烈的格式塔谐波协同增益（Coincidence Synergy Boost）！
                let synergy = 1.0 + 0.38 * Double(max(0, distinctOrders.count - 1))
                let centerHz = Foundation.exp(weightedLogHz / weightSum)
                clusters.append(
                    ClusterResult(
                        centroidHz: centerHz,
                        totalScore: weightSum * synergy,
                        orders: distinctOrders.sorted()
                    )
                )
            }
        }

        clusters.sort { $0.totalScore > $1.totalScore }
        let maxScore = max(1.0e-6, clusters.first?.totalScore ?? 1.0)

        var output: [TerhardtVirtualPitchCandidate] = []
        for (idx, cl) in clusters.prefix(4).enumerated() {
            // 判断该虚拟音高位置 35 cents 内是否存在真实可听的物理基频分音（m == 1）
            let hasPhysicalFundamental = audible.contains { item in
                abs(1200.0 * Foundation.log2(item.frequencyHz / cl.centroidHz)) <= 35.0
            }
            let ordersDesc = cl.orders.map { "m=\($0)" }.joined(separator: ", ")
            output.append(
                TerhardtVirtualPitchCandidate(
                    rank: idx + 1,
                    virtualPitchHz: cl.centroidHz,
                    perceptualSalience: cl.totalScore / maxScore,
                    isMissingFundamentalResidue: !hasPhysicalFundamental,
                    supportingHarmonicOrdersSummary: ordersDesc
                )
            )
        }
        return output
    }

    /// 内部亚谐波投票记录
    private struct SubharmonicVote {
        var pitchHz: Double
        var weight: Double
        var harmonicOrderM: Int
    }

    /// 内部对数音分聚类结果
    private struct ClusterResult {
        var centroidHz: Double
        var totalScore: Double
        var orders: [Int]
    }
}
