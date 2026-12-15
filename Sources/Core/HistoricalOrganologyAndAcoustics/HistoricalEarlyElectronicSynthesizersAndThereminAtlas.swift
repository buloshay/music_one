import Foundation

/// 早期电子乐器与经典合成器发声架构枚举。
/// 【职责说明】按物理发声原理区分外差射频振荡、机电音轮、减法模拟电压控制、西海岸波折、调频 FM 与早期数字采样。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】单一职责原则（SRP），为电子乐器学编目提供清晰的发声拓扑分类。
public enum ElectronicSynthesisArchitecture: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 射频外差拍频振荡（如 Theremin、Ondes Martenot）。
    case heterodyneRadioFrequency = "HETERODYNE_RF"
    /// 机电旋转音轮与电磁拾音（如 Hammond B-3）。
    case electromechanicalTonewheel = "ELECTROMECHANICAL_TONEWHEEL"
    /// 霓虹管/晶闸管次谐波分频振荡（如 Trautonium）。
    case subharmonicSawtooth = "SUBHARMONIC_SAWTOOTH"
    /// 东海岸减法压控合成（VCO -> VCF -> VCA，如 Moog / ARP / Prophet）。
    case eastCoastSubtractive = "EAST_COAST_SUBTRACTIVE"
    /// 西海岸复合波折与低通门控（LPG，如 Buchla 100）。
    case westCoastWavefolder = "WEST_COAST_WAVEFOLDER"
    /// 数字相位调制 / FM 算子合成（如 Yamaha DX7）。
    case digitalPhaseModulationFM = "DIGITAL_PM_FM"
    /// 早期 8-bit 数字波表与内存采样（如 Fairlight CMI）。
    case earlyDigitalSampling = "EARLY_DIGITAL_SAMPLING"

    /// 返回用户界面可读英文架构名称。
    public var displayName: String {
        switch self {
        case .heterodyneRadioFrequency: return "Heterodyne RF Beat"
        case .electromechanicalTonewheel: return "Electromechanical Tonewheel"
        case .subharmonicSawtooth: return "Subharmonic Relaxation"
        case .eastCoastSubtractive: return "East Coast Subtractive"
        case .westCoastWavefolder: return "West Coast Wavefolder"
        case .digitalPhaseModulationFM: return "Digital FM / Phase Modulation"
        case .earlyDigitalSampling: return "Early Digital Sampling"
        }
    }
}

/// 历史里程碑电子乐器规格结构体。
/// 【职责说明】记录早期电子乐器与经典合成器的发明年份、设计师/厂商、发声架构、最大复音数、音高控制界面与核心物理参数。
/// 【设计模式】不可变值对象（Immutable Value Object）。
/// 【设计原则】开闭原则（OCP），便于在图谱目录中持续扩充历史型号。
public struct HistoricalElectronicInstrumentSpec: Sendable, Equatable, Hashable, Identifiable {
    /// 乐器唯一标识符。
    public let id: String
    /// 英文官方型号名称。
    public let title: String
    /// 首次发布年份。
    public let releaseYear: Int
    /// 发明人或制造厂商名称。
    public let creatorOrManufacturer: String
    /// 发声物理架构类型。
    public let architecture: ElectronicSynthesisArchitecture
    /// 最大复音数（1 代表单音）。
    public let maxPolyphony: Int
    /// 主音高控制介质描述（纯英文）。
    public let pitchControllerDescription: String
    /// 典型基频覆盖范围下限（Hz）。
    public let minFrequencyHz: Double
    /// 典型基频覆盖范围上限（Hz）。
    public let maxFrequencyHz: Double
    /// 核心声学/电路标志特性说明（纯英文）。
    public let signatureAcousticTrait: String

    /// 初始化历史电子乐器规格。
    public init(
        id: String,
        title: String,
        releaseYear: Int,
        creatorOrManufacturer: String,
        architecture: ElectronicSynthesisArchitecture,
        maxPolyphony: Int,
        pitchControllerDescription: String,
        minFrequencyHz: Double,
        maxFrequencyHz: Double,
        signatureAcousticTrait: String
    ) {
        self.id = id
        self.title = title
        self.releaseYear = releaseYear
        self.creatorOrManufacturer = creatorOrManufacturer
        self.architecture = architecture
        self.maxPolyphony = maxPolyphony
        self.pitchControllerDescription = pitchControllerDescription
        self.minFrequencyHz = minFrequencyHz
        self.maxFrequencyHz = maxFrequencyHz
        self.signatureAcousticTrait = signatureAcousticTrait
    }
}

/// Hammond 音轮齿轮比音准评估结构体。
/// 【职责说明】记录 12 个半音音轮的真实机械齿数比、实际输出频率、与 12-TET 等程律的音分偏差。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），将机电齿轮近似有理数误差清晰暴露给音律分析界面。
public struct HammondTonewheelGearAudit: Sendable, Equatable {
    /// 半音名称（如 "C", "C#", ..., "B"）。
    public let pitchClassName: String
    /// 驱动齿轮齿数（分子）。
    public let driveGearTeeth: Int
    /// 从动音轮齿轮齿数（分母）。
    public let drivenGearTeeth: Int
    /// 机械音轮在 60 Hz 同步电机驱动下的真实基频（Hz，基准八度）。
    public let actualFrequencyHz: Double
    /// 12-TET 理论等程频率（Hz，A4 = 440 Hz 基准）。
    public let equalTemperamentFrequencyHz: Double
    /// 与 12-TET 的精确音分偏差（cents）。
    public let centsDeviationFrom12TET: Double

    /// 初始化 Hammond 音轮齿轮比评估结构体。
    public init(
        pitchClassName: String,
        driveGearTeeth: Int,
        drivenGearTeeth: Int,
        actualFrequencyHz: Double,
        equalTemperamentFrequencyHz: Double,
        centsDeviationFrom12TET: Double
    ) {
        self.pitchClassName = pitchClassName
        self.driveGearTeeth = driveGearTeeth
        self.drivenGearTeeth = drivenGearTeeth
        self.actualFrequencyHz = actualFrequencyHz
        self.equalTemperamentFrequencyHz = equalTemperamentFrequencyHz
        self.centsDeviationFrom12TET = centsDeviationFrom12TET
    }
}

/// 特雷门琴外差拍频与手距电容响应评估结构体。
/// 【职责说明】描述在特定手掌-天线距离下，天线等效电容、可变射频振荡频率、外差音频拍频与半音灵敏度（半音/厘米）。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），清晰刻画特雷门琴非线性手距-音高演奏特性。
public struct ThereminHeterodyneAudit: Sendable, Equatable {
    /// 手掌至垂直音高天线的距离（厘米）。
    public let handDistanceCm: Double
    /// 手掌引入的额外寄生电容（皮法 pF）。
    public let handCapacitancePicoFarads: Double
    /// 可变射频振荡器瞬时频率（Hz）。
    public let variableOscillatorHz: Double
    /// 外差检波输出音频基频（Hz）。
    public let audioBeatFrequencyHz: Double
    /// 当前手距处的音高灵敏度（半音 / 厘米）。
    public let pitchSensitivitySemitonesPerCm: Double

    /// 初始化特雷门琴外差拍频评估结构体。
    public init(
        handDistanceCm: Double,
        handCapacitancePicoFarads: Double,
        variableOscillatorHz: Double,
        audioBeatFrequencyHz: Double,
        pitchSensitivitySemitonesPerCm: Double
    ) {
        self.handDistanceCm = handDistanceCm
        self.handCapacitancePicoFarads = handCapacitancePicoFarads
        self.variableOscillatorHz = variableOscillatorHz
        self.audioBeatFrequencyHz = audioBeatFrequencyHz
        self.pitchSensitivitySemitonesPerCm = pitchSensitivitySemitonesPerCm
    }
}

/// 历史早期电子乐器图谱、特雷门外差与 Hammond 音轮物理引擎。
/// 【职责说明】收录 14 件 1920–1983 年里程碑电子乐器，提供特雷门琴 LC 射频拍频建模、Hammond B-3 12 声部真实齿轮比音差检验以及 9 拉杆（16' 至 1'）泛音谱合成计算。
/// 【设计模式】无状态纯函数引擎 + 静态权威图谱目录（Stateless Atlas & Physics Solver）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），数据与解算逻辑完全解耦。
public enum HistoricalEarlyElectronicSynthesizersAndThereminAtlas: Sendable {
    /// 14 件经典早期电子乐器与合成器历史编目。
    public static let landmarkInstruments: [HistoricalElectronicInstrumentSpec] = [
        HistoricalElectronicInstrumentSpec(
            id: "theremin_1920",
            title: "RCA Victor Theremin",
            releaseYear: 1920,
            creatorOrManufacturer: "Leon Theremin",
            architecture: .heterodyneRadioFrequency,
            maxPolyphony: 1,
            pitchControllerDescription: "Touchless vertical capacitive rod antenna",
            minFrequencyHz: 65.4,
            maxFrequencyHz: 1568.0,
            signatureAcousticTrait: "Continuous heterodyne RF beat sine-like timbre with expressive hand vibrato"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "ondes_martenot_1928",
            title: "Ondes Martenot",
            releaseYear: 1928,
            creatorOrManufacturer: "Maurice Martenot",
            architecture: .heterodyneRadioFrequency,
            maxPolyphony: 1,
            pitchControllerDescription: "Suspended ribbon ring and lateral-vibrato keyboard",
            minFrequencyHz: 32.7,
            maxFrequencyHz: 4186.0,
            signatureAcousticTrait: "Palme sympathetic-string resonator and Metallique gong diffuseur"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "trautonium_1930",
            title: "Mixtur-Trautonium",
            releaseYear: 1930,
            creatorOrManufacturer: "Friedrich Trautwein & Oskar Sala",
            architecture: .subharmonicSawtooth,
            maxPolyphony: 2,
            pitchControllerDescription: "Pressure-sensitive resistance wire manual",
            minFrequencyHz: 27.5,
            maxFrequencyHz: 3520.0,
            signatureAcousticTrait: "Four-voice subharmonic undertone mixtures with formant bandpass filters"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "hammond_b3_1955",
            title: "Hammond B-3 Console Organ",
            releaseYear: 1955,
            creatorOrManufacturer: "Laurens Hammond",
            architecture: .electromechanicalTonewheel,
            maxPolyphony: 61,
            pitchControllerDescription: "Dual 61-key waterfall manuals plus 25-note pedalboard",
            minFrequencyHz: 32.7,
            maxFrequencyHz: 5919.9,
            signatureAcousticTrait: "91 phonic tonewheels, 9 harmonic drawbars, and scanner vibrato"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "rca_mark_ii_1957",
            title: "RCA Mark II Sound Synthesizer",
            releaseYear: 1957,
            creatorOrManufacturer: "Harry Olson & Herbert Belar",
            architecture: .eastCoastSubtractive,
            maxPolyphony: 4,
            pitchControllerDescription: "Binary punched paper-tape sequencer",
            minFrequencyHz: 40.0,
            maxFrequencyHz: 10000.0,
            signatureAcousticTrait: "12 vacuum-tube tuning-fork oscillators with resonant filter banks"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "buchla_100_1963",
            title: "Buchla 100 Series Modular",
            releaseYear: 1963,
            creatorOrManufacturer: "Don Buchla",
            architecture: .westCoastWavefolder,
            maxPolyphony: 4,
            pitchControllerDescription: "Capacitive touch-plate non-keyboard controllers",
            minFrequencyHz: 20.0,
            maxFrequencyHz: 16000.0,
            signatureAcousticTrait: "Complex timbre-modulating oscillators and vactrol low-pass gates"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "moog_modular_iiip_1967",
            title: "Moog Modular IIIp",
            releaseYear: 1967,
            creatorOrManufacturer: "Robert Moog",
            architecture: .eastCoastSubtractive,
            maxPolyphony: 2,
            pitchControllerDescription: "1V/oct 61-note keyboard and ribbon controller",
            minFrequencyHz: 16.35,
            maxFrequencyHz: 12000.0,
            signatureAcousticTrait: "904A 24 dB/oct transistor ladder filter with warm overdrive saturation"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "ems_vcs3_1969",
            title: "EMS VCS3 Putney",
            releaseYear: 1969,
            creatorOrManufacturer: "Peter Zinovieff & David Cockerell",
            architecture: .eastCoastSubtractive,
            maxPolyphony: 1,
            pitchControllerDescription: "16x16 pin-matrix patching and spring-loaded joystick",
            minFrequencyHz: 18.0,
            maxFrequencyHz: 10000.0,
            signatureAcousticTrait: "18 dB/oct diode ladder filter, ring modulator, and spring reverb"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "minimoog_model_d_1970",
            title: "Minimoog Model D",
            releaseYear: 1970,
            creatorOrManufacturer: "Moog Music",
            architecture: .eastCoastSubtractive,
            maxPolyphony: 1,
            pitchControllerDescription: "44-key monophonic keyboard with pitch and modulation wheels",
            minFrequencyHz: 24.5,
            maxFrequencyHz: 8372.0,
            signatureAcousticTrait: "Three discrete VCOs feeding an overdriveable 24 dB/oct ladder filter"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "arp_2600_1971",
            title: "ARP 2600 Semi-Modular",
            releaseYear: 1971,
            creatorOrManufacturer: "Alan R. Pearlman",
            architecture: .eastCoastSubtractive,
            maxPolyphony: 2,
            pitchControllerDescription: "Duophonic 49-key controller with normalized patch jacks",
            minFrequencyHz: 16.0,
            maxFrequencyHz: 12000.0,
            signatureAcousticTrait: "Precision 4012/4072 24 dB/oct filter, sample-and-hold, and dual speakers"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "yamaha_cs80_1977",
            title: "Yamaha CS-80 Polyphonic",
            releaseYear: 1977,
            creatorOrManufacturer: "Yamaha Corporation",
            architecture: .eastCoastSubtractive,
            maxPolyphony: 8,
            pitchControllerDescription: "61-key polyphonic aftertouch keyboard and full-width ribbon",
            minFrequencyHz: 32.7,
            maxFrequencyHz: 8372.0,
            signatureAcousticTrait: "Dual parallel synth layers with independent 12 dB/oct HPF and LPF"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "prophet_5_1978",
            title: "Sequential Circuits Prophet-5",
            releaseYear: 1978,
            creatorOrManufacturer: "Dave Smith & John Bowen",
            architecture: .eastCoastSubtractive,
            maxPolyphony: 5,
            pitchControllerDescription: "61-key microprocessor-scanned keyboard with patch memory",
            minFrequencyHz: 32.7,
            maxFrequencyHz: 8372.0,
            signatureAcousticTrait: "Poly-Mod cross-modulation and SSM2040 / CEM3320 resonant filters"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "fairlight_cmi_1979",
            title: "Fairlight CMI Series I/IIx",
            releaseYear: 1979,
            creatorOrManufacturer: "Peter Vogel & Kim Ryrie",
            architecture: .earlyDigitalSampling,
            maxPolyphony: 8,
            pitchControllerDescription: "73-key velocity keyboard with CRT light-pen waveform editor",
            minFrequencyHz: 32.7,
            maxFrequencyHz: 15000.0,
            signatureAcousticTrait: "8-bit 30 kHz digital sampling with Page R real-time pattern composer"
        ),
        HistoricalElectronicInstrumentSpec(
            id: "yamaha_dx7_1983",
            title: "Yamaha DX7 Digital FM",
            releaseYear: 1983,
            creatorOrManufacturer: "John Chowning & Yamaha",
            architecture: .digitalPhaseModulationFM,
            maxPolyphony: 16,
            pitchControllerDescription: "61-key velocity and channel-aftertouch keyboard",
            minFrequencyHz: 27.5,
            maxFrequencyHz: 14080.0,
            signatureAcousticTrait: "6-operator 32-algorithm digital phase modulation with 12-bit DAC warmth"
        )
    ]

    /// Hammond B-3 同步音轮 12 半音真实齿轮齿数比（驱动齿数 / 从动齿数）。
    public static let hammondGearRatios: [(name: String, drive: Int, driven: Int, semitoneFromA: Int)] = [
        ("C",  85, 104, -9),
        ("C#", 71,  82, -8),
        ("D",  67,  73, -7),
        ("D#", 35,  36, -6),
        ("E",  69,  67, -5),
        ("F",  12,  11, -4),
        ("F#", 37,  32, -3),
        ("G",  49,  40, -2),
        ("G#", 48,  37, -1),
        ("A",  11,   8,  0),
        ("A#", 67,  46,  1),
        ("B",  54,  35,  2)
    ]

    /// 计算特雷门琴在指定手掌-天线距离处的射频电容、可变振荡频率、外差拍频与演奏灵敏度。
    /// - Parameters:
    ///   - handDistanceCm: 手掌与垂直音高天线的距离（厘米，典型 2–65 cm）。
    ///   - fixedOscillatorHz: 内部参考固定射频振荡器频率（Hz，典型 285,000 Hz）。
    ///   - tankInductanceMicroHenries: 可变振荡槽路电感 $L$（微亨，典型 1200 µH）。
    ///   - baseTankCapacitancePicoFarads: 无手靠近时的基础并联电容 $C_0$（皮法 pF）。
    /// - Returns: `ThereminHeterodyneAudit` 外差物理评估结果。
    public static func evaluateThereminHeterodyne(
        handDistanceCm: Double,
        fixedOscillatorHz: Double = 285_000.0,
        tankInductanceMicroHenries: Double = 1200.0,
        baseTankCapacitancePicoFarads: Double = 259.9
    ) -> ThereminHeterodyneAudit {
        let d = max(1.0, min(80.0, handDistanceCm))
        let fVar = thereminOscillatorFrequency(
            distanceCm: d,
            inductanceMicroH: tankInductanceMicroHenries,
            baseCapPF: baseTankCapacitancePicoFarads
        )
        let fVarPlus = thereminOscillatorFrequency(
            distanceCm: d + 0.5,
            inductanceMicroH: tankInductanceMicroHenries,
            baseCapPF: baseTankCapacitancePicoFarads
        )
        let handCap = 12.5 / (d + 1.8)
        let beatHz = max(0.0, fixedOscillatorHz - fVar)
        let beatPlusHz = max(0.0, fixedOscillatorHz - fVarPlus)
        let sensitivitySemitonesPerCm: Double
        if beatHz > 20.0 && beatPlusHz > 20.0 {
            sensitivitySemitonesPerCm = abs(12.0 * log2(beatHz / beatPlusHz)) / 0.5
        } else {
            sensitivitySemitonesPerCm = 0.0
        }

        return ThereminHeterodyneAudit(
            handDistanceCm: d,
            handCapacitancePicoFarads: handCap,
            variableOscillatorHz: fVar,
            audioBeatFrequencyHz: beatHz,
            pitchSensitivitySemitonesPerCm: sensitivitySemitonesPerCm
        )
    }

    /// 审计 Hammond B-3 全部 12 个半音音轮在 60 Hz 同步电机（主轴 1200 RPM = 20 RPS，标准 16 齿音轮盘）下的精确齿轮频率与 12-TET 音分偏差。
    /// - Parameter mainsFrequencyHz: 交流电网同步频率（北美 60.0 Hz；欧洲 50.0 Hz 需换用齿轮箱，默认 60.0 Hz）。
    /// - Returns: 12 个半音的 `HammondTonewheelGearAudit` 列表。
    public static func auditHammondTonewheelGearRatios(
        mainsFrequencyHz: Double = 60.0
    ) -> [HammondTonewheelGearAudit] {
        // 60 Hz 同步电机经减速后基准轴速 20 RPS，乘以 16 瓣音轮基础倍数 = 320 Hz
        let referenceShaftFactor = (mainsFrequencyHz / 60.0) * 320.0
        return hammondGearRatios.map { entry in
            let actualHz = referenceShaftFactor * (Double(entry.drive) / Double(entry.driven))
            let equalHz = 440.0 * pow(2.0, Double(entry.semitoneFromA) / 12.0)
            let cents = 1200.0 * log2(actualHz / equalHz)
            return HammondTonewheelGearAudit(
                pitchClassName: entry.name,
                driveGearTeeth: entry.drive,
                drivenGearTeeth: entry.driven,
                actualFrequencyHz: actualHz,
                equalTemperamentFrequencyHz: equalHz,
                centsDeviationFrom12TET: cents
            )
        }
    }

    /// 根据 Hammond B-3 九根拉杆（0...8 档位，对应 16', 5-1/3', 8', 4', 2-2/3', 2', 1-3/5', 1-1/3', 1'）合成音高泛音幅值谱。
    /// - Parameters:
    ///   - fundamentalHz: 8' 基音频率（Hz）。
    ///   - drawbarSettings: 9 个 0...8 的整数档位数组（不足 9 个补 0，超出截断）。
    /// - Returns: 各激活拉杆的 `(footageLabel, frequencyHz, linearAmplitude)` 数组。
    public static func synthesizeHammondDrawbarSpectrum(
        fundamentalHz: Double,
        drawbarSettings: [Int]
    ) -> [(footageLabel: String, frequencyHz: Double, linearAmplitude: Double)] {
        // 真实 Hammond 拉杆谐波倍率（含 12-TET 近似五度 2^(7/12) 与大三度 2^(16/12) 音轮映射）
        let drawbarSpecs: [(label: String, ratio: Double)] = [
            ("16'", 0.5),
            ("5-1/3'", 1.5),
            ("8'", 1.0),
            ("4'", 2.0),
            ("2-2/3'", 3.0),
            ("2'", 4.0),
            ("1-3/5'", 5.0),
            ("1-1/3'", 6.0),
            ("1'", 8.0)
        ]

        var result: [(String, Double, Double)] = []
        for idx in 0..<drawbarSpecs.count {
            let level = idx < drawbarSettings.count ? max(0, min(8, drawbarSettings[idx])) : 0
            guard level > 0 else { continue }
            // 每档递增约 3 dB，档位 8 = 1.0
            let linearAmp = pow(10.0, Double(level - 8) * 3.0 / 20.0)
            let freq = max(20.0, fundamentalHz) * drawbarSpecs[idx].ratio
            result.append((drawbarSpecs[idx].label, freq, linearAmp))
        }
        return result
    }

    /// 计算特雷门可变 LC 射频振荡器的瞬时频率。
    private static func thereminOscillatorFrequency(
        distanceCm: Double,
        inductanceMicroH: Double,
        baseCapPF: Double
    ) -> Double {
        let handCapPF = 12.5 / (distanceCm + 1.8)
        let totalCapFarads = max(1e-12, (baseCapPF + handCapPF) * 1e-12)
        let inductanceHenries = max(1e-9, inductanceMicroH * 1e-6)
        return 1.0 / (2.0 * Double.pi * sqrt(inductanceHenries * totalCapFarads))
    }
}
