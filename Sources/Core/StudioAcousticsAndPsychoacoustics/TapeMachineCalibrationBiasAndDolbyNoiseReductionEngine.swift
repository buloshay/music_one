import Foundation

/// 磁带录音机均衡标准枚举，涵盖北美 NAB、欧洲 IEC/CCIR 与高速 AES/IEC2 曲线。
/// 【职责说明】定义不同磁带速度与地区制式下的时间常数对（低频提升与高频滚降），用于磁头回放均衡与预加重建模。
/// 【设计模式】值类型枚举（Value Enum），提供只读时间常数与转折频率查询。
/// 【设计原则】单一职责原则（SRP），将国际磁带标准化参数与 DSP 滤波器计算解耦。
public enum AnalogTapeEqualizationStandard: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 北美 NAB 15 ips 标准（3180 µs / 50 µs）。
    case nab15Ips = "NAB_15_IPS"
    /// 欧洲 IEC1 / CCIR 15 ips 标准（∞ / 35 µs）。
    case iec15Ips = "IEC_15_IPS"
    /// 专业母带 AES / IEC2 30 ips 标准（∞ / 17.5 µs）。
    case aes30Ips = "AES_30_IPS"
    /// 经典广播 NAB 7.5 ips 标准（3180 µs / 50 µs）。
    case nab7HalfIps = "NAB_7_5_IPS"
    /// 欧洲 IEC1 7.5 ips 标准（∞ / 70 µs）。
    case iec7HalfIps = "IEC_7_5_IPS"
    /// 卡式磁带 Type I 铁粉标准（3180 µs / 120 µs）。
    case cassetteTypeI = "CASSETTE_TYPE_I"
    /// 卡式磁带 Type II 铬带 / Type IV 金属带标准（3180 µs / 70 µs）。
    case cassetteTypeII = "CASSETTE_TYPE_II"

    /// 返回用户界面可读英文标准名称。
    public var displayName: String {
        switch self {
        case .nab15Ips: return "NAB 15 ips (3180/50 us)"
        case .iec15Ips: return "IEC/CCIR 15 ips (35 us)"
        case .aes30Ips: return "AES/IEC2 30 ips (17.5 us)"
        case .nab7HalfIps: return "NAB 7.5 ips (3180/50 us)"
        case .iec7HalfIps: return "IEC 7.5 ips (70 us)"
        case .cassetteTypeI: return "Cassette Type I (120 us)"
        case .cassetteTypeII: return "Cassette Type II/IV (70 us)"
        }
    }

    /// 返回低频时间常数 $t_1$（微秒）；`nil` 表示无低频搁架拐点（IEC/AES 无限时间常数）。
    public var lowFrequencyTimeConstantMicros: Double? {
        switch self {
        case .nab15Ips, .nab7HalfIps, .cassetteTypeI, .cassetteTypeII:
            return 3180.0
        case .iec15Ips, .aes30Ips, .iec7HalfIps:
            return nil
        }
    }

    /// 返回高频时间常数 $t_2$（微秒）。
    public var highFrequencyTimeConstantMicros: Double {
        switch self {
        case .nab15Ips, .nab7HalfIps: return 50.0
        case .iec15Ips: return 35.0
        case .aes30Ips: return 17.5
        case .iec7HalfIps, .cassetteTypeII: return 70.0
        case .cassetteTypeI: return 120.0
        }
    }

    /// 返回标称走带线速度（米/秒）。
    public var tapeSpeedMetersPerSecond: Double {
        switch self {
        case .aes30Ips: return 0.762
        case .nab15Ips, .iec15Ips: return 0.381
        case .nab7HalfIps, .iec7HalfIps: return 0.1905
        case .cassetteTypeI, .cassetteTypeII: return 0.047625
        }
    }
}

/// 磁带配方规格结构体，描述典型氧化铁母带与高偏磁配方的磁学参数。
/// 【职责说明】封装磁带矫顽力、剩磁通量、参考工作电平（nWb/m）、最大输出电平 MOL 与本底噪声参数。
/// 【设计模式】不可变值对象（Immutable Value Object），作为磁带仿真与校准基准。
/// 【设计原则】开闭原则（OCP），新配方通过静态目录扩展而非修改计算核心。
public struct MagneticTapeFormulationSpec: Sendable, Equatable, Hashable, Identifiable {
    /// 配方唯一标识符。
    public let id: String
    /// 英文商业配方名称。
    public let title: String
    /// 矫顽力（奥斯特 Oe）。
    public let coercivityOersteds: Double
    /// 标称 0 VU 参考磁通密度（nWb/m）。
    public let referenceFluxNanoWebersPerMeter: Double
    /// 1 kHz 3% THD 最大输出电平 MOL（相对 250 nWb/m 的 dB 值）。
    public let mol1kHzDb: Double
    /// 10 kHz 饱和输出电平 SOL（相对 250 nWb/m 的 dB 值）。
    public let sol10kHzDb: Double
    /// 推荐 10 kHz 过偏磁衰减量（dB），用于确定最佳偏磁电流工作点。
    public let recommendedOverbias10kHzDb: Double
    /// 叠印比（Print-Through，dB，24 小时 20°C 储存后主信号与前/后回声之差）。
    public let printThroughRatioDb: Double
    /// 磁性涂层厚度（微米）。
    public let coatingThicknessMicrons: Double
    /// 聚酯带基总厚度（微米）。
    public let baseFilmThicknessMicrons: Double

    /// 初始化磁带配方规格。
    public init(
        id: String,
        title: String,
        coercivityOersteds: Double,
        referenceFluxNanoWebersPerMeter: Double,
        mol1kHzDb: Double,
        sol10kHzDb: Double,
        recommendedOverbias10kHzDb: Double,
        printThroughRatioDb: Double,
        coatingThicknessMicrons: Double,
        baseFilmThicknessMicrons: Double
    ) {
        self.id = id
        self.title = title
        self.coercivityOersteds = coercivityOersteds
        self.referenceFluxNanoWebersPerMeter = referenceFluxNanoWebersPerMeter
        self.mol1kHzDb = mol1kHzDb
        self.sol10kHzDb = sol10kHzDb
        self.recommendedOverbias10kHzDb = recommendedOverbias10kHzDb
        self.printThroughRatioDb = printThroughRatioDb
        self.coatingThicknessMicrons = coatingThicknessMicrons
        self.baseFilmThicknessMicrons = baseFilmThicknessMicrons
    }
}

/// 磁头几何与间隙损耗评估报告结构体。
/// 【职责说明】汇集特定频率下的磁头间隙损耗、磁头-磁带间距 Wallace 损耗、涂层自退磁厚度损耗及低频轮廓效应（Head Bump）。
/// 【设计模式】数据传输对象（DTO），供磁带机校准仪表与频响曲线渲染消费。
/// 【设计原则】接口隔离原则（ISP），将各项物理损耗独立呈现便于分项诊断。
public struct TapeHeadResponseAudit: Sendable, Equatable {
    /// 被评估音频频率（Hz）。
    public let frequencyHz: Double
    /// 磁带上记录的物理波长 $\lambda = v / f$（微米）。
    public let recordedWavelengthMicrons: Double
    /// 磁头间隙损耗 $20\log_{10}|\mathrm{sinc}(\pi g_{\mathrm{eff}}/\lambda)|$（dB）。
    public let gapLossDb: Double
    /// Wallace 间距损耗 $-54.6 \cdot d / \lambda$（dB）。
    public let spacingLossDb: Double
    /// 磁层厚度自退磁损耗（dB）。
    public let thicknessLossDb: Double
    /// 极靴轮廓效应（Head Bump）低频波动（dB）。
    public let headBumpDb: Double
    /// 回放均衡标准补偿增益（dB）。
    public let playbackEqGainDb: Double
    /// 合成净频响偏差（dB）。
    public let netResponseDb: Double

    /// 初始化磁头几何与间隙损耗评估报告。
    public init(
        frequencyHz: Double,
        recordedWavelengthMicrons: Double,
        gapLossDb: Double,
        spacingLossDb: Double,
        thicknessLossDb: Double,
        headBumpDb: Double,
        playbackEqGainDb: Double,
        netResponseDb: Double
    ) {
        self.frequencyHz = frequencyHz
        self.recordedWavelengthMicrons = recordedWavelengthMicrons
        self.gapLossDb = gapLossDb
        self.spacingLossDb = spacingLossDb
        self.thicknessLossDb = thicknessLossDb
        self.headBumpDb = headBumpDb
        self.playbackEqGainDb = playbackEqGainDb
        self.netResponseDb = netResponseDb
    }
}

/// 偏磁校准扫描结果结构体。
/// 【职责说明】记录在给定高频偏磁电流比例下，1 kHz 灵敏度、10 kHz 灵敏度、3 次谐波失真与偏磁噪声变化。
/// 【设计模式】不可变快照（Value Snapshot），支撑偏磁电流曲线绘制与自动寻优。
/// 【设计原则】单一职责原则（SRP），仅承载偏磁工作点物理度量。
public struct TapeBiasCalibrationPoint: Sendable, Equatable {
    /// 归一化偏磁电流比例（1.0 代表 10 kHz 峰值偏磁电流）。
    public let normalizedBiasCurrent: Double
    /// 1 kHz 相对灵敏度变化（dB）。
    public let sensitivity1kHzDb: Double
    /// 10 kHz 相对峰值灵敏度的过偏磁衰减（dB，<= 0）。
    public let overbiasDrop10kHzDb: Double
    /// 预估 3 次谐波失真率 THD3（%）。
    public let thirdHarmonicDistortionPercent: Double
    /// 高频调制噪声相对恶化量（dB）。
    public let modulationNoiseDeltaDb: Double

    /// 初始化偏磁校准扫描结果。
    public init(
        normalizedBiasCurrent: Double,
        sensitivity1kHzDb: Double,
        overbiasDrop10kHzDb: Double,
        thirdHarmonicDistortionPercent: Double,
        modulationNoiseDeltaDb: Double
    ) {
        self.normalizedBiasCurrent = normalizedBiasCurrent
        self.sensitivity1kHzDb = sensitivity1kHzDb
        self.overbiasDrop10kHzDb = overbiasDrop10kHzDb
        self.thirdHarmonicDistortionPercent = thirdHarmonicDistortionPercent
        self.modulationNoiseDeltaDb = modulationNoiseDeltaDb
    }
}

/// 杜比降噪系统类型枚举。
/// 【职责说明】区分专业母带四频段 Dolby A、民用单滑频段 Dolby B、双级 Dolby C 与光谱录制 Dolby SR 压扩架构。
/// 【设计模式】策略标识枚举（Strategy Tag Enum），驱动压扩传输函数计算。
/// 【设计原则】开闭原则（OCP），便于扩展 dbx Type I/II 或 Telcom c4 压扩器。
public enum DolbyNoiseReductionSystem: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 专业四频段 Dolby A（80 Hz / 80–3k / 3k+ / 9k+，标称 10–15 dB 降噪）。
    case dolbyA = "DOLBY_A"
    /// 卡带单滑动高频段 Dolby B（标称 10 dB 高频降噪）。
    case dolbyB = "DOLBY_B"
    /// 卡带双级串行 Dolby C（标称 20 dB 宽带高频降噪）。
    case dolbyC = "DOLBY_C"
    /// 专业母带光谱录制 Dolby SR（多级固定+滑动频段，标称 24 dB 降噪）。
    case dolbySR = "DOLBY_SR"

    /// 返回英文系统名称。
    public var displayName: String {
        switch self {
        case .dolbyA: return "Dolby A (4-Band Studio)"
        case .dolbyB: return "Dolby B (Sliding HF)"
        case .dolbyC: return "Dolby C (Dual-Stage)"
        case .dolbySR: return "Dolby SR (Spectral Recording)"
        }
    }

    /// 返回该降噪系统在 5 kHz 处的最大标称降噪量（dB）。
    public var nominalNoiseReduction5kHzDb: Double {
        switch self {
        case .dolbyA: return 10.0
        case .dolbyB: return 10.0
        case .dolbyC: return 20.0
        case .dolbySR: return 24.0
        }
    }
}

/// 杜比压扩传输评估结构体。
/// 【职责说明】报告给定输入电平与频率下的编码提升量、解码衰减量、校准电平失配误差与有效信噪比改善。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），明确区分编码侧、解码侧与失配跟踪误差。
public struct DolbyCompandingTransferAudit: Sendable, Equatable {
    /// 降噪系统制式。
    public let system: DolbyNoiseReductionSystem
    /// 评估频率（Hz）。
    public let frequencyHz: Double
    /// 输入信号电平（dB 相对 Dolby 参考电平）。
    public let inputLevelDbRelDolby: Double
    /// 编码端（Record）增益提升（dB）。
    public let encodeBoostDb: Double
    /// 解码端（Playback）增益衰减（dB）。
    public let decodeCutDb: Double
    /// 当磁带回放电平偏移 `calibrationMismatchDb` 时引入的净频响跟踪误差（dB）。
    public let mistrackingErrorDb: Double
    /// 有效降噪改善量（dB）。
    public let effectiveNoiseReductionDb: Double

    /// 初始化杜比压扩传输评估结构体。
    public init(
        system: DolbyNoiseReductionSystem,
        frequencyHz: Double,
        inputLevelDbRelDolby: Double,
        encodeBoostDb: Double,
        decodeCutDb: Double,
        mistrackingErrorDb: Double,
        effectiveNoiseReductionDb: Double
    ) {
        self.system = system
        self.frequencyHz = frequencyHz
        self.inputLevelDbRelDolby = inputLevelDbRelDolby
        self.encodeBoostDb = encodeBoostDb
        self.decodeCutDb = decodeCutDb
        self.mistrackingErrorDb = mistrackingErrorDb
        self.effectiveNoiseReductionDb = effectiveNoiseReductionDb
    }
}

/// 磁带机物理校准、偏磁、叠印与杜比降噪综合解算引擎。
/// 【职责说明】提供经典模拟母带配方目录、NAB/IEC/AES 均衡曲线计算、磁头间隙与 Wallace 间距损耗模型、偏磁寻优扫描、叠印温度时间增长预测、颤抖调制指数及 Dolby A/B/C/SR 压扩失配仿真。
/// 【设计模式】无状态纯函数物理服务（Stateless Physics Engine），全部方法为线程安全纯计算。
/// 【设计原则】依赖倒置与纯函数原则（DIP / Pure Functional），无共享可变状态，满足 Swift 6 严格并发。
public enum TapeMachineCalibrationBiasAndDolbyNoiseReductionEngine: Sendable {
    /// 专业模拟母带与经典磁带配方目录。
    public static let classicFormulations: [MagneticTapeFormulationSpec] = [
        MagneticTapeFormulationSpec(
            id: "ampex_456",
            title: "Ampex / Quantegy 456 Grand Master",
            coercivityOersteds: 320.0,
            referenceFluxNanoWebersPerMeter: 250.0,
            mol1kHzDb: 6.5,
            sol10kHzDb: -1.5,
            recommendedOverbias10kHzDb: 3.0,
            printThroughRatioDb: 56.0,
            coatingThicknessMicrons: 13.5,
            baseFilmThicknessMicrons: 36.5
        ),
        MagneticTapeFormulationSpec(
            id: "quantegy_gp9",
            title: "Quantegy GP9 High-Output Master",
            coercivityOersteds: 370.0,
            referenceFluxNanoWebersPerMeter: 355.0,
            mol1kHzDb: 9.5,
            sol10kHzDb: 1.0,
            recommendedOverbias10kHzDb: 3.5,
            printThroughRatioDb: 58.0,
            coatingThicknessMicrons: 14.0,
            baseFilmThicknessMicrons: 36.0
        ),
        MagneticTapeFormulationSpec(
            id: "basf_sm900",
            title: "BASF / RTM SM900 Studio Master",
            coercivityOersteds: 375.0,
            referenceFluxNanoWebersPerMeter: 355.0,
            mol1kHzDb: 9.0,
            sol10kHzDb: 0.8,
            recommendedOverbias10kHzDb: 3.5,
            printThroughRatioDb: 59.0,
            coatingThicknessMicrons: 14.2,
            baseFilmThicknessMicrons: 35.8
        ),
        MagneticTapeFormulationSpec(
            id: "basf_sm911",
            title: "BASF / RTM SM911 Standard Bias",
            coercivityOersteds: 330.0,
            referenceFluxNanoWebersPerMeter: 250.0,
            mol1kHzDb: 6.8,
            sol10kHzDb: -1.0,
            recommendedOverbias10kHzDb: 3.0,
            printThroughRatioDb: 57.0,
            coatingThicknessMicrons: 13.0,
            baseFilmThicknessMicrons: 35.0
        ),
        MagneticTapeFormulationSpec(
            id: "scotch_250",
            title: "3M Scotch 250 Classic Mastering",
            coercivityOersteds: 350.0,
            referenceFluxNanoWebersPerMeter: 250.0,
            mol1kHzDb: 7.2,
            sol10kHzDb: -0.5,
            recommendedOverbias10kHzDb: 3.2,
            printThroughRatioDb: 55.5,
            coatingThicknessMicrons: 13.8,
            baseFilmThicknessMicrons: 36.2
        ),
        MagneticTapeFormulationSpec(
            id: "agfa_pem468",
            title: "Agfa / Pyral PEM 468 Broadcast",
            coercivityOersteds: 340.0,
            referenceFluxNanoWebersPerMeter: 320.0,
            mol1kHzDb: 7.5,
            sol10kHzDb: -0.2,
            recommendedOverbias10kHzDb: 3.0,
            printThroughRatioDb: 62.0,
            coatingThicknessMicrons: 12.0,
            baseFilmThicknessMicrons: 36.0
        ),
        MagneticTapeFormulationSpec(
            id: "tdk_sa90",
            title: "TDK SA-90 Type II Super Avilyn",
            coercivityOersteds: 640.0,
            referenceFluxNanoWebersPerMeter: 160.0,
            mol1kHzDb: 2.5,
            sol10kHzDb: -6.5,
            recommendedOverbias10kHzDb: 2.0,
            printThroughRatioDb: 52.0,
            coatingThicknessMicrons: 4.5,
            baseFilmThicknessMicrons: 9.0
        ),
        MagneticTapeFormulationSpec(
            id: "maxell_mx90",
            title: "Maxell MX-90 Type IV Metal Particle",
            coercivityOersteds: 1100.0,
            referenceFluxNanoWebersPerMeter: 250.0,
            mol1kHzDb: 5.5,
            sol10kHzDb: -2.0,
            recommendedOverbias10kHzDb: 2.2,
            printThroughRatioDb: 54.0,
            coatingThicknessMicrons: 4.0,
            baseFilmThicknessMicrons: 9.0
        )
    ]

    /// 计算给定磁带均衡标准在目标频率处的回放均衡增益（dB，归一化到 1 kHz = 0 dB）。
    /// - Parameters:
    ///   - standard: 磁带均衡制式（NAB/IEC/AES/Cassette）。
    ///   - frequencyHz: 音频频率（Hz）。
    /// - Returns: 相对 1 kHz 的回放均衡增益（dB）。
    public static func playbackEqualizationGainDb(
        standard: AnalogTapeEqualizationStandard,
        frequencyHz: Double
    ) -> Double {
        let f = max(5.0, frequencyHz)
        let rawTarget = rawPlaybackMagnitudeSquared(standard: standard, frequencyHz: f)
        let rawRef = rawPlaybackMagnitudeSquared(standard: standard, frequencyHz: 1000.0)
        return 10.0 * log10(max(1e-12, rawTarget / max(1e-12, rawRef)))
    }

    /// 计算单频点下的磁头间隙损耗、Wallace 间距损耗、涂层厚度损耗与极靴 Head Bump 综合频响。
    /// - Parameters:
    ///   - standard: 磁带走带速度与回放均衡标准。
    ///   - formulation: 磁带配方规格。
    ///   - frequencyHz: 测试频率（Hz）。
    ///   - playbackGapMicrons: 回放磁头物理间隙宽度（微米，典型 1.5–3.0 µm）。
    ///   - headToTapeSpacingMicrons: 磁头-磁带等效气隙（微米，典型 0.10–0.35 µm）。
    ///   - poleFaceLengthMillimeters: 磁头极靴与磁带贴合总长度（毫米，典型 6.0–12.0 mm，决定 Head Bump 频率）。
    /// - Returns: 包含分项损耗与净频响的 `TapeHeadResponseAudit`。
    public static func evaluateHeadResponse(
        standard: AnalogTapeEqualizationStandard,
        formulation: MagneticTapeFormulationSpec,
        frequencyHz: Double,
        playbackGapMicrons: Double = 2.0,
        headToTapeSpacingMicrons: Double = 0.18,
        poleFaceLengthMillimeters: Double = 8.5
    ) -> TapeHeadResponseAudit {
        let f = max(10.0, frequencyHz)
        let speedMicronsPerSec = standard.tapeSpeedMetersPerSecond * 1_000_000.0
        let wavelengthMicrons = speedMicronsPerSec / f

        // 有效磁间隙约比光学机械间隙宽 12%（边缘磁通弥散）
        let effectiveGap = max(0.2, playbackGapMicrons) * 1.12
        let gapRatio = effectiveGap / wavelengthMicrons
        let sincValue: Double
        if gapRatio < 1e-6 {
            sincValue = 1.0
        } else {
            let arg = Double.pi * gapRatio
            sincValue = abs(sin(arg) / arg)
        }
        let gapLossDb = 20.0 * log10(max(1e-6, sincValue))

        // Wallace 间距损耗公式：-54.6 * d / lambda
        let spacing = max(0.0, headToTapeSpacingMicrons)
        let spacingLossDb = -54.6 * (spacing / wavelengthMicrons)

        // 磁层厚度损耗：(1 - exp(-2*pi*delta/lambda)) / (2*pi*delta/lambda)
        let kDelta = (2.0 * Double.pi * max(0.5, formulation.coatingThicknessMicrons)) / wavelengthMicrons
        let thicknessFactor = kDelta < 1e-6 ? 1.0 : (1.0 - exp(-kDelta)) / kDelta
        let thicknessLossDb = 20.0 * log10(max(1e-6, thicknessFactor))

        // 极靴轮廓效应（Head Bump）：当波长接近极靴接触长度整数分频时产生低频波动
        let poleMicrons = max(1000.0, poleFaceLengthMillimeters * 1000.0)
        let poleRatio = poleMicrons / wavelengthMicrons
        let envelope = exp(-0.42 * max(0.0, poleRatio - 1.0)) * (poleRatio < 0.25 ? poleRatio / 0.25 : 1.0)
        let headBumpDb = 1.65 * envelope * cos(2.0 * Double.pi * poleRatio - 0.65)

        let eqGainDb = playbackEqualizationGainDb(standard: standard, frequencyHz: f)
        // 磁头电磁感应电压正比于频率 (+6 dB/oct)，叠加物理损耗与回放 EQ 后得到平坦度偏差
        let inductiveSlopeDb = 20.0 * log10(f / 1000.0)
        let refAuditLoss = referenceLossAt1kHz(
            standard: standard,
            formulation: formulation,
            effectiveGap: effectiveGap,
            spacing: spacing
        )
        let netResponseDb = (inductiveSlopeDb + gapLossDb + spacingLossDb + thicknessLossDb + headBumpDb + eqGainDb) - refAuditLoss

        return TapeHeadResponseAudit(
            frequencyHz: f,
            recordedWavelengthMicrons: wavelengthMicrons,
            gapLossDb: gapLossDb,
            spacingLossDb: spacingLossDb,
            thicknessLossDb: thicknessLossDb,
            headBumpDb: headBumpDb,
            playbackEqGainDb: eqGainDb,
            netResponseDb: netResponseDb
        )
    }

    /// 扫描偏磁电流范围并生成校准曲线，识别最接近配方推荐过偏磁衰减点的最佳偏磁电流。
    /// - Parameters:
    ///   - formulation: 磁带配方规格。
    ///   - biasSamples: 归一化偏磁电流采样点数组（如 `stride(from: 0.70, through: 1.50, by: 0.05)`）。
    /// - Returns: 对应的 `TapeBiasCalibrationPoint` 数组。
    public static func sweepBiasCalibrationCurve(
        formulation: MagneticTapeFormulationSpec,
        biasSamples: [Double]
    ) -> [TapeBiasCalibrationPoint] {
        let coercivityFactor = max(0.6, min(1.8, formulation.coercivityOersteds / 340.0))
        return biasSamples.map { rawBias in
            let b = max(0.4, min(2.0, rawBias))
            // 1 kHz 灵敏度峰值约在 b = 1.12，过偏磁后缓慢下降
            let sens1k = -8.5 * pow(b - 1.12, 2.0) + 0.45 * log(b)
            // 10 kHz 灵敏度峰值位于 b = 1.0，右侧呈 steeper 自擦除衰减
            let delta10k = b - 1.0
            let drop10k: Double
            if delta10k >= 0.0 {
                drop10k = -19.5 * pow(delta10k, 1.55) / sqrt(coercivityFactor)
            } else {
                drop10k = -26.0 * pow(-delta10k, 1.8)
            }
            // THD3 在欠偏磁区极高，在过偏磁 1.18~1.30 处达到最低谷
            let thdBase = 0.28 + 3.4 * exp(-5.2 * max(0.0, b - 0.55)) + 1.85 * pow(max(0.0, b - 1.26), 2.0)
            let modNoiseDelta = -1.6 * min(1.0, max(-1.0, (b - 1.05) * 2.5)) + 0.9 * pow(max(0.0, b - 1.35), 2.0)

            return TapeBiasCalibrationPoint(
                normalizedBiasCurrent: b,
                sensitivity1kHzDb: sens1k,
                overbiasDrop10kHzDb: drop10k,
                thirdHarmonicDistortionPercent: thdBase,
                modulationNoiseDeltaDb: modNoiseDelta
            )
        }
    }

    /// 估算母带在不同储存时长与环境温度下的叠印（Print-Through）回声电平（dB，相对主信号）。
    /// - Parameters:
    ///   - formulation: 磁带配方规格。
    ///   - storageHours: 卷绕储存时长（小时）。
    ///   - temperatureCelsius: 储存环境温度（摄氏度）。
    ///   - isTailOutWound: 是否采用尾出（Tail-Out）卷绕；尾出可使最强叠印落于主信号之后（Post-Echo），听感掩蔽增益约 4 dB。
    /// - Returns: 相对主信号的叠印电平（负 dB 值，越负越干净）。
    public static func estimatePrintThroughEchoDb(
        formulation: MagneticTapeFormulationSpec,
        storageHours: Double,
        temperatureCelsius: Double,
        isTailOutWound: Bool
    ) -> Double {
        let clampedHours = max(0.1, storageHours)
        // 经典磁粘滞叠印随时间呈对数增长：每 10 倍时间恶化约 2.0 dB
        let timeGrowthDb = 2.0 * log10(clampedHours / 24.0)
        // 温度效应：高于 20°C 每升高 10°C 叠印恶化约 1.8 dB
        let tempGrowthDb = 0.18 * (temperatureCelsius - 20.0)
        let tailOutPerceptualMaskingDb = isTailOutWound ? -4.0 : 0.0
        let netRatioDb = formulation.printThroughRatioDb - timeGrowthDb - tempGrowthDb - tailOutPerceptualMaskingDb
        return -max(24.0, min(85.0, netRatioDb))
    }

    /// 计算给定走带颤抖（Wow & Flutter）峰值频偏与调制频率下的瞬时音高摆动（音分）与 FM 边带调制指数。
    /// - Parameters:
    ///   - peakWeightedFlutterPercent: DIN 45507 加权颤抖峰值百分比（如 0.04%）。
    ///   - carrierFrequencyHz: 被录音调载波频率（Hz，如 3150 Hz）。
    ///   - flutterRateHz: 颤抖调制速率（Hz，如 4 Hz 慢颤或 18 Hz 快抖）。
    /// - Returns: 元组（峰值音高偏移音分 `peakPitchDeviationCents`、FM 调制指数 `fmModulationIndex`、一阶边带电平 `firstSidebandDb`）。
    public static func analyzeWowAndFlutterModulation(
        peakWeightedFlutterPercent: Double,
        carrierFrequencyHz: Double,
        flutterRateHz: Double
    ) -> (peakPitchDeviationCents: Double, fmModulationIndex: Double, firstSidebandDb: Double) {
        let frac = max(1e-6, abs(peakWeightedFlutterPercent) / 100.0)
        let cents = 1200.0 * log2(1.0 + frac)
        let deltaF = max(10.0, carrierFrequencyHz) * frac
        let beta = deltaF / max(0.1, flutterRateHz)
        // 小调制指数下 J_1(beta) ≈ beta / 2
        let j1Approx = min(0.5819, beta * 0.5 / (1.0 + 0.125 * beta * beta))
        let sidebandDb = 20.0 * log10(max(1e-8, j1Approx))
        return (cents, beta, sidebandDb)
    }

    /// 评估 Dolby A/B/C/SR 压扩系统的编码提升、解码衰减与校准失配跟踪误差。
    /// - Parameters:
    ///   - system: 杜比降噪系统类型。
    ///   - frequencyHz: 信号频率（Hz）。
    ///   - inputLevelDbRelDolby: 输入电平（dB，0 dB 为 Dolby 参考磁通电平 200 nWb/m）。
    ///   - calibrationMismatchDb: 磁带回放灵敏度偏移（dB，0 表示完美校准）。
    /// - Returns: `DolbyCompandingTransferAudit` 评估结果。
    public static func evaluateDolbyCompanding(
        system: DolbyNoiseReductionSystem,
        frequencyHz: Double,
        inputLevelDbRelDolby: Double,
        calibrationMismatchDb: Double = 0.0
    ) -> DolbyCompandingTransferAudit {
        let f = max(20.0, frequencyHz)
        let bandWeight = dolbyFrequencyWeight(system: system, frequencyHz: f)
        let maxBoost = system.nominalNoiseReduction5kHzDb * bandWeight

        // 低于 -40 dB 处施加满额提升，向 0 dB 过渡区采用平滑双曲压缩曲线
        let encodeBoost = maxBoost * compandingLevelFactor(levelDb: inputLevelDbRelDolby, system: system)
        let tapeRecordedLevel = inputLevelDbRelDolby + encodeBoost + calibrationMismatchDb
        // 解码器根据回放到的电平反推衰减量
        let decodeCut = -maxBoost * compandingLevelFactor(levelDb: tapeRecordedLevel - encodeBoost, system: system)
        let mistrackingError = encodeBoost + decodeCut + calibrationMismatchDb - calibrationMismatchDb
        let effectiveNR = max(0.0, -decodeCut)

        return DolbyCompandingTransferAudit(
            system: system,
            frequencyHz: f,
            inputLevelDbRelDolby: inputLevelDbRelDolby,
            encodeBoostDb: encodeBoost,
            decodeCutDb: decodeCut,
            mistrackingErrorDb: mistrackingError,
            effectiveNoiseReductionDb: effectiveNR
        )
    }

    /// 计算未归一化回放均衡幅频响应平方 $|H(j\omega)|^2$。
    private static func rawPlaybackMagnitudeSquared(
        standard: AnalogTapeEqualizationStandard,
        frequencyHz: Double
    ) -> Double {
        let omega = 2.0 * Double.pi * frequencyHz
        let t2 = standard.highFrequencyTimeConstantMicros * 1e-6
        let highTerm = 1.0 + (omega * t2) * (omega * t2)
        if let t1Micros = standard.lowFrequencyTimeConstantMicros {
            let t1 = t1Micros * 1e-6
            let lowTerm = 1.0 + 1.0 / max(1e-12, (omega * t1) * (omega * t1))
            return highTerm * lowTerm
        }
        return highTerm
    }

    /// 计算 1 kHz 参考频点的综合损耗偏置，用于将频响曲线归一化至 1 kHz = 0 dB。
    private static func referenceLossAt1kHz(
        standard: AnalogTapeEqualizationStandard,
        formulation: MagneticTapeFormulationSpec,
        effectiveGap: Double,
        spacing: Double
    ) -> Double {
        let lambda1k = (standard.tapeSpeedMetersPerSecond * 1_000_000.0) / 1000.0
        let gapRatio = effectiveGap / lambda1k
        let arg = Double.pi * gapRatio
        let sinc1k = gapRatio < 1e-6 ? 1.0 : abs(sin(arg) / arg)
        let gapLoss = 20.0 * log10(max(1e-6, sinc1k))
        let spacingLoss = -54.6 * (spacing / lambda1k)
        let kDelta = (2.0 * Double.pi * max(0.5, formulation.coatingThicknessMicrons)) / lambda1k
        let thickFactor = kDelta < 1e-6 ? 1.0 : (1.0 - exp(-kDelta)) / kDelta
        let thickLoss = 20.0 * log10(max(1e-6, thickFactor))
        return gapLoss + spacingLoss + thickLoss
    }

    /// 计算不同杜比制式在目标频率处的有效工作权重（0...1）。
    private static func dolbyFrequencyWeight(
        system: DolbyNoiseReductionSystem,
        frequencyHz: Double
    ) -> Double {
        switch system {
        case .dolbyA:
            // 四频段覆盖全频带，9 kHz 以上叠加第 4 频段额外 5 dB
            return frequencyHz >= 9000.0 ? 1.45 : 1.0
        case .dolbyB:
            let ratio = frequencyHz / 1200.0
            return (ratio * ratio) / (1.0 + ratio * ratio)
        case .dolbyC:
            let ratio = frequencyHz / 500.0
            return (ratio * ratio) / (1.0 + ratio * ratio)
        case .dolbySR:
            // 光谱录制在 100 Hz–15 kHz 宽带保持极高有效权重
            let lowRoll = (frequencyHz / 60.0) / sqrt(1.0 + pow(frequencyHz / 60.0, 2.0))
            return min(1.0, max(0.35, lowRoll))
        }
    }

    /// 计算杜比压扩器随信号电平变化的激活系数（0...1）。
    private static func compandingLevelFactor(
        levelDb: Double,
        system: DolbyNoiseReductionSystem
    ) -> Double {
        let kneeCenter: Double
        let slopeWidth: Double
        switch system {
        case .dolbyA:
            kneeCenter = -24.0
            slopeWidth = 10.0
        case .dolbyB:
            kneeCenter = -20.0
            slopeWidth = 9.0
        case .dolbyC:
            kneeCenter = -26.0
            slopeWidth = 12.0
        case .dolbySR:
            kneeCenter = -28.0
            slopeWidth = 14.0
        }
        let z = (levelDb - kneeCenter) / slopeWidth
        return 1.0 / (1.0 + exp(z))
    }
}
