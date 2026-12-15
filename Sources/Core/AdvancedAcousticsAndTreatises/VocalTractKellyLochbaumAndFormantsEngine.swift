import Foundation

/// 【职责说明】：标识人类声道发声模式与共振峰集群类别（标准元音、美声歌手共振峰、图瓦呼麦双音泛音、鼻化元音与耳语摩擦态）。
/// 【设计模式】：声道发声模式枚举（Vocal Phonation Mode Enumeration）。
/// 【设计原则】：遵循开闭原则（OCP）与纯英文界面规范。
public enum VocalTractPhonationMode: String, CaseIterable, Identifiable, Sendable {
    /// 经典中性口语与合唱元音共振峰
    case classicalSpokenVowel = "Classical Vowel"
    /// 歌剧美声歌手共振峰（2.8-3.2 kHz 喉上管簇集）
    case operaticSingersFormant = "Operatic Singer's Formant"
    /// 图瓦/蒙古呼麦 Sygyt 窄带单谐波锁频共鸣
    case tuvanKhoomeiOvertone = "Tuvan Khoomei Overtone"
    /// 法语/鼻腔耦合双通道反共振峰元音
    case nasalizedCoupledTract = "Nasalized Coupled Tract"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述单个国际音标（IPA）元音或呼麦共鸣态的 5 阶共振峰频率、带宽、16 段声道截面积函数（cm^2）与声道总长基准。
/// 【设计模式】：不可变声道解剖与共振峰档案（Immutable IPA Vocal Tract Entry）。
/// 【设计原则】：遵循值类型不可变性原则，所有声道面积严格大于零以保证 Kelly-Lochbaum 反射系数绝对值小于 1（严格无源稳定）。
public struct VocalTractVowelEntry: Identifiable, Sendable {
    /// 音标档案编号（VOW-01 .. VOW-20）
    public let id: String
    /// 英文可读名称与音标标签（纯 ASCII）
    public let vowelLabel: String
    /// 发声模式分类
    public let mode: VocalTractPhonationMode
    /// 第一共振峰 F1 频率（Hz，开口度决定）
    public let f1Hz: Double
    /// 第二共振峰 F2 频率（Hz，舌位前后决定）
    public let f2Hz: Double
    /// 第三共振峰 F3 频率（Hz，唇圆度与舌尖决定）
    public let f3Hz: Double
    /// 第四共振峰 F4 频率（Hz，喉上管决定）
    public let f4Hz: Double
    /// 第五共振峰 F5 频率（Hz）
    public let f5Hz: Double
    /// 对应 5 阶共振峰半功率带宽（Hz）
    public let bandwidthsHz: [Double]
    /// 从声门（index 0）到嘴唇（index 15）的 16 段声道截面积函数（cm^2）
    public let areaFunctionCm2_16: [Double]
    /// 声道物理总长度（cm，成人男声约 17.5 cm，女声约 14.8 cm）
    public let tractLengthCm: Double
    /// 纯英文声学特征注解
    public let phoneticNote: String

    /// 构造声道元音共振峰档案条目
    public init(
        id: String,
        vowelLabel: String,
        mode: VocalTractPhonationMode,
        f1Hz: Double,
        f2Hz: Double,
        f3Hz: Double,
        f4Hz: Double,
        f5Hz: Double,
        bandwidthsHz: [Double],
        areaFunctionCm2_16: [Double],
        tractLengthCm: Double,
        phoneticNote: String
    ) {
        self.id = id
        self.vowelLabel = vowelLabel
        self.mode = mode
        self.f1Hz = f1Hz
        self.f2Hz = f2Hz
        self.f3Hz = f3Hz
        self.f4Hz = f4Hz
        self.f5Hz = f5Hz
        self.bandwidthsHz = bandwidthsHz
        self.areaFunctionCm2_16 = areaFunctionCm2_16
        self.tractLengthCm = tractLengthCm
        self.phoneticNote = phoneticNote
    }
}

/// 【职责说明】：汇总 16 段 Kelly-Lochbaum 反射系数格型网络、Liljencrants-Fant 声门脉冲波形、声道传输矩阵频响与歌手共振峰/呼麦锁频增益评估。
/// 【设计模式】：声道声学求解只读快照（Immutable Vocal Tract Solver Report）。
/// 【设计原则】：保持纯值语义，供天文台可视化与单元测试直接消费。
public struct VocalTractKellyLochbaumReport: Sendable {
    /// 对应的元音档案编号
    public let vowelID: String
    /// 声道缩放系数（1.0 = 成人男声基准，0.85 = 女声，0.70 = 童声）
    public let tractLengthScale: Double
    /// 声门基频 F0（Hz）
    public let glottalF0Hz: Double
    /// 15 级 Kelly-Lochbaum 散射反射系数 k_i ∈ (-1, 1)
    public let reflectionCoefficients15: [Double]
    /// 反射网络是否满足严格无源稳定条件（max |k_i| < 0.995）
    public let isStrictlyPassiveLattice: Bool
    /// 缩放后的前 5 阶共振峰频率（Hz）
    public let scaledFormantsHz: [Double]
    /// 64 点单周期 Liljencrants-Fant 声门气流导数脉冲
    public let lfGlottalDerivative64: [Double]
    /// 32 频点声道传递函数幅度响应（120 Hz .. 5500 Hz，dB）
    public let tractTransferResponseDb32: [Double]
    /// 2.6..3.3 kHz 歌手共振峰（Singer's Formant）集群能量增益（dB）
    public let singersFormantClusterDb: Double
    /// 呼麦（Khoomei）被声道共振峰锁定的最强谐波阶次（例如第 6..12 谐波）
    public let lockedOvertoneHarmonicIndex: Int
    /// 该锁定谐波对应的精确发声频率（Hz）
    public let lockedOvertoneFrequencyHz: Double

    /// 构造声道 Kelly-Lochbaum 求解报告
    public init(
        vowelID: String,
        tractLengthScale: Double,
        glottalF0Hz: Double,
        reflectionCoefficients15: [Double],
        isStrictlyPassiveLattice: Bool,
        scaledFormantsHz: [Double],
        lfGlottalDerivative64: [Double],
        tractTransferResponseDb32: [Double],
        singersFormantClusterDb: Double,
        lockedOvertoneHarmonicIndex: Int,
        lockedOvertoneFrequencyHz: Double
    ) {
        self.vowelID = vowelID
        self.tractLengthScale = tractLengthScale
        self.glottalF0Hz = glottalF0Hz
        self.reflectionCoefficients15 = reflectionCoefficients15
        self.isStrictlyPassiveLattice = isStrictlyPassiveLattice
        self.scaledFormantsHz = scaledFormantsHz
        self.lfGlottalDerivative64 = lfGlottalDerivative64
        self.tractTransferResponseDb32 = tractTransferResponseDb32
        self.singersFormantClusterDb = singersFormantClusterDb
        self.lockedOvertoneHarmonicIndex = lockedOvertoneHarmonicIndex
        self.lockedOvertoneFrequencyHz = lockedOvertoneFrequencyHz
    }
}

/// 【职责说明】：提供 20 组国际音标元音与呼麦/美声声道档案、16 段 Kelly-Lochbaum 散射反射求解器、Liljencrants-Fant (LF) 声门激励源与歌手共振峰/呼麦泛音锁频引擎。
/// 【设计模式】：声学语音学与物理声道求解门面（Vocal Tract Phonetics & Kelly-Lochbaum Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性求解规范，严格保护除零与无源反射边界。
public enum VocalTractKellyLochbaumAndFormantsEngine {
    /// 20 组经典元音、美声歌手共振峰与图瓦呼麦声道档案（VOW-01 .. VOW-20）
    public static let all20VocalTractEntries: [VocalTractVowelEntry] = [
        VocalTractVowelEntry(
            id: "VOW-01",
            vowelLabel: "Cardinal [a] (Father)",
            mode: .classicalSpokenVowel,
            f1Hz: 730.0, f2Hz: 1090.0, f3Hz: 2440.0, f4Hz: 3400.0, f5Hz: 4250.0,
            bandwidthsHz: [70.0, 95.0, 120.0, 165.0, 210.0],
            areaFunctionCm2_16: [0.5, 0.7, 0.9, 1.1, 1.3, 1.5, 1.8, 2.2, 3.0, 4.2, 5.4, 6.2, 6.8, 6.5, 5.8, 5.2],
            tractLengthCm: 17.5,
            phoneticNote: "Wide oral horn paired with narrow pharyngeal constriction giving high F1 and close F2."
        ),
        VocalTractVowelEntry(
            id: "VOW-02",
            vowelLabel: "Cardinal [i] (Fleece)",
            mode: .classicalSpokenVowel,
            f1Hz: 270.0, f2Hz: 2290.0, f3Hz: 3010.0, f4Hz: 3550.0, f5Hz: 4450.0,
            bandwidthsHz: [45.0, 85.0, 130.0, 170.0, 220.0],
            areaFunctionCm2_16: [0.6, 2.4, 3.8, 4.6, 4.8, 4.2, 3.2, 1.8, 0.7, 0.35, 0.3, 0.45, 0.8, 1.5, 2.1, 2.5],
            tractLengthCm: 17.2,
            phoneticNote: "Narrow palatal constriction yields low Helmholtz F1 and maximally separated high F2."
        ),
        VocalTractVowelEntry(
            id: "VOW-03",
            vowelLabel: "Cardinal [u] (Goose)",
            mode: .classicalSpokenVowel,
            f1Hz: 300.0, f2Hz: 870.0, f3Hz: 2240.0, f4Hz: 3280.0, f5Hz: 4120.0,
            bandwidthsHz: [50.0, 75.0, 115.0, 160.0, 200.0],
            areaFunctionCm2_16: [0.6, 1.8, 3.1, 3.6, 2.5, 1.1, 0.5, 0.45, 0.9, 2.4, 4.5, 5.2, 4.2, 2.2, 0.8, 0.45],
            tractLengthCm: 18.8,
            phoneticNote: "Double-Helmholtz cavity with protruding rounded lips elongating tract to lower F1 and F2."
        ),
        VocalTractVowelEntry(
            id: "VOW-04",
            vowelLabel: "Cardinal [e] (Face Close)",
            mode: .classicalSpokenVowel,
            f1Hz: 390.0, f2Hz: 2030.0, f3Hz: 2650.0, f4Hz: 3420.0, f5Hz: 4300.0,
            bandwidthsHz: [55.0, 88.0, 125.0, 165.0, 210.0],
            areaFunctionCm2_16: [0.6, 1.9, 3.0, 3.5, 3.4, 2.8, 2.0, 1.2, 0.8, 0.75, 0.9, 1.3, 2.0, 2.8, 3.2, 3.4],
            tractLengthCm: 17.4,
            phoneticNote: "Close-mid front vowel bridging [i] brilliance and open pharyngeal warmth."
        ),
        VocalTractVowelEntry(
            id: "VOW-05",
            vowelLabel: "Cardinal [o] (Goat Close)",
            mode: .classicalSpokenVowel,
            f1Hz: 450.0, f2Hz: 840.0, f3Hz: 2410.0, f4Hz: 3320.0, f5Hz: 4180.0,
            bandwidthsHz: [60.0, 82.0, 120.0, 160.0, 205.0],
            areaFunctionCm2_16: [0.55, 1.2, 1.8, 1.6, 1.0, 0.7, 0.9, 1.8, 3.2, 4.8, 5.6, 5.4, 4.1, 2.4, 1.2, 0.85],
            tractLengthCm: 18.3,
            phoneticNote: "Rounded back-mid cavity producing concentrated dark F1/F2 cluster below 900 Hz."
        ),
        VocalTractVowelEntry(
            id: "VOW-06",
            vowelLabel: "Open-Mid [eh] (Dress)",
            mode: .classicalSpokenVowel,
            f1Hz: 530.0, f2Hz: 1840.0, f3Hz: 2480.0, f4Hz: 3450.0, f5Hz: 4320.0,
            bandwidthsHz: [62.0, 92.0, 125.0, 165.0, 210.0],
            areaFunctionCm2_16: [0.6, 1.5, 2.2, 2.6, 2.6, 2.3, 1.8, 1.4, 1.3, 1.5, 1.9, 2.5, 3.2, 3.8, 4.0, 4.1],
            tractLengthCm: 17.4,
            phoneticNote: "Balanced neutral-front tube offering uniform harmonic envelope for choral blend."
        ),
        VocalTractVowelEntry(
            id: "VOW-07",
            vowelLabel: "Near-Open [ae] (Trap)",
            mode: .classicalSpokenVowel,
            f1Hz: 660.0, f2Hz: 1720.0, f3Hz: 2410.0, f4Hz: 3480.0, f5Hz: 4360.0,
            bandwidthsHz: [68.0, 96.0, 128.0, 170.0, 215.0],
            areaFunctionCm2_16: [0.55, 0.9, 1.2, 1.4, 1.7, 2.1, 2.4, 2.6, 2.8, 3.2, 3.8, 4.5, 5.1, 5.5, 5.4, 5.0],
            tractLengthCm: 17.3,
            phoneticNote: "Flared front oral cavity yielding bright theatrical brassy upper-mid presence."
        ),
        VocalTractVowelEntry(
            id: "VOW-08",
            vowelLabel: "Central Schwa [@] (Neutral)",
            mode: .classicalSpokenVowel,
            f1Hz: 500.0, f2Hz: 1500.0, f3Hz: 2500.0, f4Hz: 3500.0, f5Hz: 4500.0,
            bandwidthsHz: [60.0, 90.0, 120.0, 160.0, 200.0],
            areaFunctionCm2_16: [2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5, 2.5],
            tractLengthCm: 17.15,
            phoneticNote: "Uniform quarter-wave cylinder with exact odd-harmonic resonances at 500, 1500, 2500, 3500 Hz."
        ),
        VocalTractVowelEntry(
            id: "VOW-09",
            vowelLabel: "Front Rounded [y] (French Tu)",
            mode: .classicalSpokenVowel,
            f1Hz: 280.0, f2Hz: 1850.0, f3Hz: 2150.0, f4Hz: 3310.0, f5Hz: 4160.0,
            bandwidthsHz: [48.0, 82.0, 105.0, 160.0, 205.0],
            areaFunctionCm2_16: [0.6, 2.3, 3.6, 4.2, 4.0, 3.2, 1.9, 0.9, 0.45, 0.4, 0.7, 1.5, 2.3, 1.8, 0.9, 0.55],
            tractLengthCm: 18.2,
            phoneticNote: "High palatal tongue of [i] combined with lip rounding that pulls F3 close to F2."
        ),
        VocalTractVowelEntry(
            id: "VOW-10",
            vowelLabel: "Open Back Rounded [aw] (Thought)",
            mode: .classicalSpokenVowel,
            f1Hz: 570.0, f2Hz: 840.0, f3Hz: 2410.0, f4Hz: 3340.0, f5Hz: 4200.0,
            bandwidthsHz: [64.0, 84.0, 122.0, 165.0, 205.0],
            areaFunctionCm2_16: [0.55, 0.8, 1.0, 1.1, 1.2, 1.4, 1.9, 2.8, 4.1, 5.2, 5.8, 5.4, 4.3, 3.1, 2.0, 1.5],
            tractLengthCm: 18.0,
            phoneticNote: "Deep pharyngeal horn with moderate lip rounding for dark orchestral vowel foundation."
        ),
        VocalTractVowelEntry(
            id: "VOW-11",
            vowelLabel: "Operatic Tenor [a] (Squillo)",
            mode: .operaticSingersFormant,
            f1Hz: 680.0, f2Hz: 1120.0, f3Hz: 2680.0, f4Hz: 2940.0, f5Hz: 3210.0,
            bandwidthsHz: [65.0, 90.0, 88.0, 85.0, 95.0],
            areaFunctionCm2_16: [0.35, 0.42, 0.50, 2.8, 3.9, 3.6, 3.1, 2.8, 3.5, 4.6, 5.6, 6.4, 6.8, 6.5, 6.0, 5.5],
            tractLengthCm: 18.4,
            phoneticNote: "Lowered larynx expands pharynx >6:1 over epilarynx, clustering F3/F4/F5 at 2.9 kHz."
        ),
        VocalTractVowelEntry(
            id: "VOW-12",
            vowelLabel: "Operatic Baritone [o] (Chiaroscuro)",
            mode: .operaticSingersFormant,
            f1Hz: 440.0, f2Hz: 860.0, f3Hz: 2560.0, f4Hz: 2820.0, f5Hz: 3100.0,
            bandwidthsHz: [58.0, 80.0, 85.0, 82.0, 92.0],
            areaFunctionCm2_16: [0.38, 0.45, 0.52, 3.1, 4.0, 2.8, 1.6, 1.5, 2.6, 4.2, 5.4, 5.2, 4.0, 2.5, 1.5, 1.1],
            tractLengthCm: 18.9,
            phoneticNote: "Dark chiaroscuro low formants coupled with piercing 2.8 kHz singer's ring cutting through orchestra."
        ),
        VocalTractVowelEntry(
            id: "VOW-13",
            vowelLabel: "Operatic Soprano [i] (Formant Tuned)",
            mode: .operaticSingersFormant,
            f1Hz: 490.0, f2Hz: 2150.0, f3Hz: 2880.0, f4Hz: 3150.0, f5Hz: 3480.0,
            bandwidthsHz: [55.0, 88.0, 92.0, 95.0, 110.0],
            areaFunctionCm2_16: [0.32, 0.40, 0.48, 2.4, 3.8, 4.2, 3.4, 2.0, 1.1, 0.85, 0.95, 1.4, 2.2, 3.1, 3.8, 4.2],
            tractLengthCm: 15.2,
            phoneticNote: "Jaw-drop F1 tuning tracks upper soprano pitch while retaining epilaryngeal sparkle."
        ),
        VocalTractVowelEntry(
            id: "VOW-14",
            vowelLabel: "Operatic Mezzo [e] (Velvet Ring)",
            mode: .operaticSingersFormant,
            f1Hz: 460.0, f2Hz: 1890.0, f3Hz: 2620.0, f4Hz: 2900.0, f5Hz: 3180.0,
            bandwidthsHz: [58.0, 85.0, 88.0, 86.0, 98.0],
            areaFunctionCm2_16: [0.36, 0.44, 0.50, 2.7, 3.6, 3.2, 2.4, 1.7, 1.2, 1.1, 1.4, 2.0, 2.8, 3.5, 4.0, 4.2],
            tractLengthCm: 16.4,
            phoneticNote: "Rich mezzo-soprano pharyngeal volume balancing warm chest harmonics with 2.9 kHz sheen."
        ),
        VocalTractVowelEntry(
            id: "VOW-15",
            vowelLabel: "Tuvan Sygyt (Harmonic 8 Whistle)",
            mode: .tuvanKhoomeiOvertone,
            f1Hz: 340.0, f2Hz: 1180.0, f3Hz: 1240.0, f4Hz: 3120.0, f5Hz: 4200.0,
            bandwidthsHz: [42.0, 32.0, 34.0, 145.0, 200.0],
            areaFunctionCm2_16: [0.45, 1.2, 2.4, 3.5, 4.0, 3.2, 1.8, 0.55, 0.25, 0.22, 0.35, 1.1, 2.8, 2.2, 0.9, 0.55],
            tractLengthCm: 17.8,
            phoneticNote: "Retroflex tongue tip merges F2 and F3 into an ultra-narrow Q>35 bandpass locking harmonic 8."
        ),
        VocalTractVowelEntry(
            id: "VOW-16",
            vowelLabel: "Tuvan Sygyt High (Harmonic 10 Flute)",
            mode: .tuvanKhoomeiOvertone,
            f1Hz: 320.0, f2Hz: 1470.0, f3Hz: 1540.0, f4Hz: 3250.0, f5Hz: 4300.0,
            bandwidthsHz: [40.0, 30.0, 32.0, 150.0, 205.0],
            areaFunctionCm2_16: [0.45, 1.3, 2.6, 3.8, 4.2, 3.4, 2.0, 0.65, 0.24, 0.20, 0.28, 0.85, 2.4, 2.5, 1.3, 0.85],
            tractLengthCm: 17.5,
            phoneticNote: "Forward alveolar constriction tunes merged F2/F3 peak onto 10th overtone above 147 Hz drone."
        ),
        VocalTractVowelEntry(
            id: "VOW-17",
            vowelLabel: "Tuvan Khoomei Mid (Harmonic 6)",
            mode: .tuvanKhoomeiOvertone,
            f1Hz: 380.0, f2Hz: 890.0, f3Hz: 960.0, f4Hz: 2980.0, f5Hz: 4050.0,
            bandwidthsHz: [46.0, 36.0, 38.0, 145.0, 195.0],
            areaFunctionCm2_16: [0.48, 1.1, 2.0, 2.8, 3.1, 2.4, 1.2, 0.45, 0.28, 0.35, 0.95, 2.2, 3.4, 2.6, 1.1, 0.65],
            tractLengthCm: 18.2,
            phoneticNote: "Rounded oral sub-cavity tunes merged F2/F3 onto pure 6th partial (octave + fifth above drone)."
        ),
        VocalTractVowelEntry(
            id: "VOW-18",
            vowelLabel: "Kargyraa Subharmonic Cavern",
            mode: .tuvanKhoomeiOvertone,
            f1Hz: 420.0, f2Hz: 780.0, f3Hz: 2260.0, f4Hz: 3150.0, f5Hz: 4020.0,
            bandwidthsHz: [52.0, 58.0, 110.0, 155.0, 195.0],
            areaFunctionCm2_16: [0.40, 0.75, 1.4, 2.2, 2.9, 2.6, 1.8, 1.2, 1.6, 2.8, 4.4, 5.2, 4.6, 3.2, 1.8, 1.1],
            tractLengthCm: 19.1,
            phoneticNote: "Ventricular-fold period-doubling drone paired with cavernous low-F1/F2 throat resonance."
        ),
        VocalTractVowelEntry(
            id: "VOW-19",
            vowelLabel: "French Nasal [an~] (Chanson)",
            mode: .nasalizedCoupledTract,
            f1Hz: 540.0, f2Hz: 1020.0, f3Hz: 2380.0, f4Hz: 3340.0, f5Hz: 4210.0,
            bandwidthsHz: [115.0, 125.0, 150.0, 185.0, 225.0],
            areaFunctionCm2_16: [0.55, 0.85, 1.2, 1.6, 2.2, 2.5, 2.7, 3.0, 3.5, 4.3, 5.1, 5.5, 5.4, 4.8, 4.0, 3.4],
            tractLengthCm: 17.8,
            phoneticNote: "Lowered velum opens nasal side-branch, broadening F1 bandwidth and introducing 1.2 kHz anti-formant."
        ),
        VocalTractVowelEntry(
            id: "VOW-20",
            vowelLabel: "French Nasal [on~] (Bon)",
            mode: .nasalizedCoupledTract,
            f1Hz: 410.0, f2Hz: 810.0, f3Hz: 2340.0, f4Hz: 3290.0, f5Hz: 4150.0,
            bandwidthsHz: [108.0, 118.0, 145.0, 180.0, 220.0],
            areaFunctionCm2_16: [0.55, 1.1, 1.7, 1.9, 1.5, 1.2, 1.4, 2.1, 3.2, 4.5, 5.1, 4.7, 3.6, 2.2, 1.2, 0.8],
            tractLengthCm: 18.4,
            phoneticNote: "Velopharyngeal coupling adds warm 280 Hz nasal murmur pole beneath rounded back cavity."
        )
    ]

    /// 生成单周期 64 点 Liljencrants-Fant (LF) 声门气流导数脉冲（用于物理声道激励源）
    public static func synthesizeLiljencrantsFantGlottalPulse64(
        openQuotientOq: Double = 0.58,
        speedQuotientSq: Double = 2.4,
        returnPhaseFractionTa: Double = 0.045
    ) -> [Double] {
        let oq = min(0.85, max(0.32, openQuotientOq))
        let sq = min(4.0, max(1.2, speedQuotientSq))
        let ta = min(0.15, max(0.01, returnPhaseFractionTa))
        let tp = oq * sq / (1.0 + sq)
        let te = oq

        var pulse = [Double](repeating: 0.0, count: 64)
        let omegaG = Double.pi / max(0.05, tp)
        let alpha = 2.4 / max(0.1, te)

        for i in 0..<64 {
            let t = Double(i) / 64.0
            if t < te {
                let raw = exp(alpha * (t - te)) * sin(omegaG * t)
                pulse[i] = raw
            } else {
                let dt = t - te
                let eps = 1.0 / max(0.005, ta)
                let decay = -exp(-eps * dt) + exp(-eps * (1.0 - te))
                pulse[i] = decay
            }
        }

        let maxAbs = max(1e-6, pulse.map { abs($0) }.max() ?? 1.0)
        return pulse.map { $0 / maxAbs }
    }

    /// 计算 16 段声道 Kelly-Lochbaum 散射反射系数、传递函数频谱、歌手共振峰增益与呼麦泛音锁频阶次
    public static func evaluateVocalTractLattice(
        entry: VocalTractVowelEntry,
        tractLengthScale: Double = 1.0,
        glottalF0Hz: Double = 146.832,
        epilarynxConstrictionBoost: Double = 0.0
    ) -> VocalTractKellyLochbaumReport {
        let scale = min(1.35, max(0.65, tractLengthScale))
        let f0 = min(880.0, max(55.0, glottalF0Hz))
        let epiBoost = min(1.0, max(0.0, epilarynxConstrictionBoost))

        // 应用喉上管缩窄增强（前 3 段面积缩小以激发 2.8-3.2 kHz 歌手共振峰）
        var areas = entry.areaFunctionCm2_16
        if areas.count < 16 {
            areas.append(contentsOf: repeatElement(2.5, count: 16 - areas.count))
        }
        for seg in 0..<3 {
            areas[seg] = max(0.18, areas[seg] * (1.0 - 0.42 * epiBoost))
        }

        // 计算 15 级 Kelly-Lochbaum 反射系数 k_i = (A_i - A_{i+1}) / (A_i + A_{i+1})
        var kCoeffs: [Double] = []
        kCoeffs.reserveCapacity(15)
        var maxAbsK = 0.0
        for i in 0..<15 {
            let aCurr = max(0.05, areas[i])
            let aNext = max(0.05, areas[i + 1])
            let ki = (aCurr - aNext) / (aCurr + aNext)
            let clampedKi = min(0.992, max(-0.992, ki))
            kCoeffs.append(clampedKi)
            maxAbsK = max(maxAbsK, abs(clampedKi))
        }

        // 依据声道缩放比反比缩放共振峰频率（声道越短，共振峰越高）
        let freqScale = 1.0 / scale
        let sf1 = entry.f1Hz * freqScale
        let sf2 = entry.f2Hz * freqScale
        let sf3 = entry.f3Hz * freqScale
        // 喉上管缩窄时将 F4/F5 向 2.95 kHz 歌手共振峰靠拢
        let sf4Base = entry.f4Hz * freqScale
        let sf5Base = entry.f5Hz * freqScale
        let sf4 = sf4Base + (2920.0 - sf4Base) * 0.45 * epiBoost
        let sf5 = sf5Base + (3160.0 - sf5Base) * 0.45 * epiBoost
        let scaledFormants = [sf1, sf2, sf3, sf4, sf5]

        var bws = entry.bandwidthsHz
        if bws.count < 5 {
            bws.append(contentsOf: repeatElement(120.0, count: 5 - bws.count))
        }

        // 级联 5 阶全极点共振峰滤波器响应 + 鼻腔反共振峰（若为鼻化元音）合成 32 频点频响
        let fMin = 120.0
        let fMax = 5500.0
        var responseDb32: [Double] = []
        responseDb32.reserveCapacity(32)
        var singerBandSumDb = 0.0
        var singerBandCount = 0

        for idx in 0..<32 {
            let frac = Double(idx) / 31.0
            let freq = fMin * pow(fMax / fMin, frac)
            var magSq = 1.0
            for m in 0..<5 {
                let fm = scaledFormants[m]
                let bw = max(20.0, bws[m] * (1.0 - 0.25 * epiBoost))
                let num = fm * fm + (bw * 0.5) * (bw * 0.5)
                let df = freq - fm
                let den = df * df + (bw * 0.5) * (bw * 0.5)
                magSq *= (num / max(1.0, den))
            }
            // 声门辐射高通 +6 dB/oct 与 声门谱倾斜 -12 dB/oct 净斜率约 -6 dB/oct
            let tilt = 1.0 / max(1.0, (freq / 220.0))
            var linearAmp = sqrt(max(1e-8, magSq)) * tilt
            if entry.mode == .nasalizedCoupledTract {
                // 鼻腔旁路在 1220 Hz 附近产生约 -9 dB 反共振峰零点
                let notchDist = abs(freq - 1220.0) / 180.0
                let notchAtten = 0.35 + 0.65 * (notchDist * notchDist) / (1.0 + notchDist * notchDist)
                linearAmp *= notchAtten
            }
            let db = 20.0 * log10(max(1e-5, linearAmp))
            responseDb32.append(db)

            if freq >= 2600.0 && freq <= 3300.0 {
                singerBandSumDb += db
                singerBandCount += 1
            }
        }

        let meanDb = responseDb32.reduce(0.0, +) / Double(max(1, responseDb32.count))
        let singerClusterDb: Double
        if singerBandCount > 0 {
            singerClusterDb = (singerBandSumDb / Double(singerBandCount)) - meanDb
        } else {
            singerClusterDb = 0.0
        }

        // 计算在当前基频 F0 下，第 2..16 阶谐波中落入 F2/F3 增益峰最强的呼麦锁定泛音
        var bestHarmonic = 6
        var bestScore = -1e9
        for n in 2...16 {
            let fn = f0 * Double(n)
            var score = 0.0
            for m in 1...2 {
                let df = fn - scaledFormants[m]
                let halfBw = max(18.0, bws[m] * 0.5)
                score += 1.0 / (1.0 + (df * df) / (halfBw * halfBw))
            }
            if score > bestScore {
                bestScore = score
                bestHarmonic = n
            }
        }

        let lfPulse = synthesizeLiljencrantsFantGlottalPulse64(
            openQuotientOq: entry.mode == .operaticSingersFormant ? 0.52 : 0.60,
            speedQuotientSq: entry.mode == .tuvanKhoomeiOvertone ? 2.9 : 2.3,
            returnPhaseFractionTa: entry.mode == .tuvanKhoomeiOvertone ? 0.025 : 0.045
        )

        return VocalTractKellyLochbaumReport(
            vowelID: entry.id,
            tractLengthScale: scale,
            glottalF0Hz: f0,
            reflectionCoefficients15: kCoeffs,
            isStrictlyPassiveLattice: maxAbsK < 0.995,
            scaledFormantsHz: scaledFormants,
            lfGlottalDerivative64: lfPulse,
            tractTransferResponseDb32: responseDb32,
            singersFormantClusterDb: singerClusterDb,
            lockedOvertoneHarmonicIndex: bestHarmonic,
            lockedOvertoneFrequencyHz: f0 * Double(bestHarmonic)
        )
    }
}
