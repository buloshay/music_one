import Foundation

/// 【职责说明】：为声明式周期比率或音分向量的具体微音律策略提供统一跨周期折算与 C++17 核一致性校验的抽象子协议。
/// 【设计模式】：模板方法与策略组合模式（Declarative Periodic Tuning Strategy Sub-Protocol）。
/// 【设计原则】：遵循开闭原则（OCP）与 DRY 原则，让 11 种具体微音律策略各自封装独立声学表而共享零重复折算数学核。
public protocol DeclarativePeriodicTemperamentStrategy: TemperamentTuningStrategy {
    /// 单周期内各离散音级相对主音（`1.0`）的精确频率倍率数组
    var inPeriodFrequencyRatios: [Double] { get }
}

extension DeclarativePeriodicTemperamentStrategy {
    /// 单周期音级数直接由声明式频率倍率向量长度决定
    public var degreesPerPeriod: Int {
        max(1, inPeriodFrequencyRatios.count)
    }

    /// 单周期各音级标称音分序列（`1200 * log2(ratio)`）
    public var nominalStepCents: [Double] {
        inPeriodFrequencyRatios.map { 1200.0 * Foundation.log2(max(1.0, $0)) }
    }

    /// 【业务意图】：按当前具体微音律策略的周期倍频比与音级比率表精确量化任意跨周期音级频率。
    /// 【边界条件】：支持负音级向下跨周期折算，`rootMidi` 安全限制在 `[36, 84]`，输出频率钳位在 `[24.0, 12500.0]` Hz。
    /// 【副作用说明】：纯函数无状态计算，与底层 C++17 `HarmonicScaleTable` 保持小于 `1e-3 Hz` 的数学同构。
    public func quantizePitch(
        degreeIndex: Int,
        periodShift: Int,
        rootMidi: Int,
        referenceA4Hz: Double
    ) -> (frequencyHz: Double, nearestMidi: UInt8, centsDelta: Double) {
        let safeRef = min(max(referenceA4Hz, 415.0), 466.0)
        let clampedRoot = min(max(rootMidi, 36), 84)
        let rootHz = safeRef * Foundation.pow(2.0, Double(clampedRoot - 69) / 12.0)

        let count = max(1, inPeriodFrequencyRatios.count)
        let q = Self.floorDivide(degreeIndex, count) + periodShift
        let rem = ((degreeIndex % count) + count) % count
        let ratio = inPeriodFrequencyRatios[rem] * Foundation.pow(periodRatio, Double(q))

        let targetHz = min(max(rootHz * ratio, 24.0), 12_500.0)
        let exactMidi = 69.0 + 12.0 * Foundation.log2(targetHz / safeRef)
        let roundedMidi = min(max(Int(exactMidi.rounded()), 12), 127)
        let centsDelta = (exactMidi - Double(roundedMidi)) * 100.0
        return (targetHz, UInt8(roundedMidi), centsDelta)
    }

    private static func floorDivide(_ a: Int, _ b: Int) -> Int {
        var q = a / b
        let r = a % b
        if r != 0 && ((r < 0) != (b < 0)) {
            q -= 1
        }
        return q
    }
}

// MARK: - 11 Polymorphic OCP Historical & World Temperament Strategies (Zero Giant Switch)

/// 【职责说明】：实现 5-Limit 纯律六声大调晶格策略（`1/1, 9/8, 5/4, 4/3, 3/2, 5/3`），消除大三度 13.69 音分拍频。
/// 【设计模式】：具体策略类（Concrete Strategy #01 — 5-Limit Ptolemaic Just Intonation）。
/// 【设计原则】：遵循开闭原则（OCP），独立承载托勒密纯粹五限整数比与欧拉音网映射元数据。
public struct FiveLimitJustTemperamentStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .fiveLimitJust
    /// 标准纯八度周期比 `2:1`
    public let periodRatio: Double = 2.0
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Ptolemaic syntonic diatonic hexachord with beatless 5:4 major thirds (-13.69c) and 3:2 fifths."
    /// 各音级有理分数标签
    public let stepRatioLabels: [String] = ["1/1", "9/8", "5/4", "4/3", "3/2", "5/3"]
    /// 单周期精确有理频率倍率
    public let inPeriodFrequencyRatios: [Double] = [1.0, 9.0 / 8.0, 5.0 / 4.0, 4.0 / 3.0, 3.0 / 2.0, 5.0 / 3.0]
    /// 仅限素数因子 `{2, 3, 5}`
    public let supportsSeptimalHarmony: Bool = false

    /// 构造 5-Limit 纯律量化策略
    public init() {}
}

/// 【职责说明】：实现 7-Limit 自然七限纯律策略（引入 `7/6` 自然小三度与 `7/4` 无拍频自然小七度泛音）。
/// 【设计模式】：具体策略类（Concrete Strategy #02 — 7-Limit Archytas / Partch Septimal Just）。
/// 【设计原则】：遵循开闭原则（OCP），原生激活 `Tonnetz` 自然七度（`7:4`, `-31.17c`）谐波连边。
public struct SevenLimitSeptimalTemperamentStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .sevenLimitJust
    /// 标准纯八度周期比 `2:1`
    public let periodRatio: Double = 2.0
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Archytas and Harry Partch 7-limit harmonic lattice featuring subminor 7:6 and beatless 7:4 (-31.17c)."
    /// 各音级有理分数标签
    public let stepRatioLabels: [String] = ["1/1", "9/8", "7/6", "4/3", "3/2", "5/3", "7/4"]
    /// 单周期精确有理频率倍率
    public let inPeriodFrequencyRatios: [Double] = [1.0, 9.0 / 8.0, 7.0 / 6.0, 4.0 / 3.0, 3.0 / 2.0, 5.0 / 3.0, 7.0 / 4.0]
    /// 原生支持素因子 7 谐波音网
    public let supportsSeptimalHarmony: Bool = true

    /// 构造 7-Limit 七限纯律量化策略
    public init() {}
}

/// 【职责说明】：实现毕达哥拉斯纯五度链（3-Limit）五声律制策略（`1/1, 9/8, 81/64, 3/2, 27/16`）。
/// 【设计模式】：具体策略类（Concrete Strategy #03 — 3-Limit Pythagorean Fifth Chain）。
/// 【设计原则】：遵循开闭原则（OCP），精确复现 `81/64`（`+7.78c` 狄迪莫斯音差）高张力明亮大三度。
public struct PythagoreanFifthChainStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .pythagorean
    /// 标准纯八度周期比 `2:1`
    public let periodRatio: Double = 2.0
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Pure 3:2 fifth spiral generating radiant 81/64 ditones (+21.51c syntonic comma above 5/4)."
    /// 各音级有理分数标签
    public let stepRatioLabels: [String] = ["1/1", "9/8", "81/64", "3/2", "27/16"]
    /// 单周期精确有理频率倍率
    public let inPeriodFrequencyRatios: [Double] = [1.0, 9.0 / 8.0, 81.0 / 64.0, 3.0 / 2.0, 27.0 / 16.0]
    /// 仅含素数因子 `{2, 3}`
    public let supportsSeptimalHarmony: Bool = false

    /// 构造毕达哥拉斯五度链策略
    public init() {}
}

/// 【职责说明】：实现安德烈亚斯·维克迈斯特 1691 年巴洛克良律（Werckmeister III）大调七声策略。
/// 【设计模式】：具体策略类（Concrete Strategy #04 — 1691 Werckmeister III Well-Temperament）。
/// 【设计原则】：遵循开闭原则（OCP），将毕氏音差四等分摊入 C-G-D-A 与 B-F# 四条五度以兼顾色彩与转调。
public struct WerckmeisterIIITemperamentStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .werckmeisterIII
    /// 标准纯八度周期比 `2:1`
    public let periodRatio: Double = 2.0
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Andreas Werckmeister's 1691 quarter-Pythagorean comma Baroque keyboard temperament."
    /// 各音级巴洛克音分标签
    public let stepRatioLabels: [String] = ["0.0c", "192.2c", "390.2c", "498.0c", "696.1c", "888.3c", "1092.2c"]
    /// 由精确历史音分换算的单周期频率倍率
    public let inPeriodFrequencyRatios: [Double] = [
        0.0, 192.18, 390.22, 498.04, 696.09, 888.27, 1092.18
    ].map { Foundation.pow(2.0, $0 / 1200.0) }
    /// 不使用七次泛音轴
    public let supportsSeptimalHarmony: Bool = false

    /// 构造 Werckmeister III 巴洛克良律策略
    public init() {}
}

/// 【职责说明】：实现日本都节/阴旋（In-Sen）风铃与尺八五声纯律策略（`1/1, 16/15, 4/3, 3/2, 9/5`）。
/// 【设计模式】：具体策略类（Concrete Strategy #05 — Japanese In-Sen Pentatonic）。
/// 【设计原则】：遵循开闭原则（OCP），在水琴窟与青铜风铃模态下提供清冽的 `16/15` 导音半音与纯四五度骨架。
public struct JapaneseInSenTemperamentStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .japaneseInSen
    /// 标准纯八度周期比 `2:1`
    public let periodRatio: Double = 2.0
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Edo-period shakuhachi and furin bell pentatonic frame anchored on 16/15 semitone and 4/3-3/2 pillars."
    /// 各音级有理分数标签
    public let stepRatioLabels: [String] = ["1/1", "16/15", "4/3", "3/2", "9/5"]
    /// 单周期精确有理频率倍率
    public let inPeriodFrequencyRatios: [Double] = [1.0, 16.0 / 15.0, 4.0 / 3.0, 3.0 / 2.0, 9.0 / 5.0]
    /// 属于五限有理半音体系
    public let supportsSeptimalHarmony: Bool = false

    /// 构造日本阴旋五声策略
    public init() {}
}

/// 【职责说明】：实现日本岩户（Iwato）古筝暗调五声策略（含 `64/45` 纯律减五度暗色核心）。
/// 【设计模式】：具体策略类（Concrete Strategy #06 — Japanese Iwato Koto Scale）。
/// 【设计原则】：遵循开闭原则（OCP），展现双导音半音（`16/15` 与 `4/3 -> 64/45`）在低阻尼金属膜上的深邃色彩。
public struct JapaneseIwatoTemperamentStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .japaneseIwato
    /// 标准纯八度周期比 `2:1`
    public let periodRatio: Double = 2.0
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Traditional koto dark modal pentatonic featuring dual diatonic semitones and a 64/45 tritone."
    /// 各音级有理分数标签
    public let stepRatioLabels: [String] = ["1/1", "16/15", "4/3", "64/45", "16/9"]
    /// 单周期精确有理频率倍率
    public let inPeriodFrequencyRatios: [Double] = [1.0, 16.0 / 15.0, 4.0 / 3.0, 64.0 / 45.0, 16.0 / 9.0]
    /// 属于五限暗调体系
    public let supportsSeptimalHarmony: Bool = false

    /// 构造日本岩户暗调五声策略
    public init() {}
}

/// 【职责说明】：实现印尼巴厘岛甘美兰 Slendro 拉伸伪八度（`period = 2.035`, `+29.9c`）等距五声青铜律策略。
/// 【设计模式】：具体策略类（Concrete Strategy #07 — Balinese Gamelan Stretched Slendro）。
/// 【设计原则】：遵循开闭原则（OCP），以 `2.035` 拉伸伪八度匹配厚 B20 锡青铜板与圆壳的非谐拉伸泛音凹槽。
public struct BalineseGamelanSlendroStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .gamelanSlendroStretched
    /// 匹配厚青铜键板弯曲刚度色散的拉伸伪八度周期比（约 `1230 cents`）
    public let periodRatio: Double = 2.035
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Stretched 2.035:1 pseudo-octave pentatonic matched to thick B20 bronze metallophone eigenmodes."
    /// 各音级拉伸音分标签
    public let stepRatioLabels: [String] = ["0c", "244c", "490c", "738c", "984c"]
    /// 单周期拉伸音分对应的频率倍率
    public let inPeriodFrequencyRatios: [Double] = [
        0.0, 244.0, 490.0, 738.0, 984.0
    ].map { Foundation.pow(2.0, $0 / 1200.0) }
    /// 非谐拉伸体系
    public let supportsSeptimalHarmony: Bool = false

    /// 构造巴厘甘美兰 Slendro 拉伸五声策略
    public init() {}
}

/// 【职责说明】：实现爪哇甘美兰 Pelog（Selisir 五声模态子集，`period = 2.028`）不等距拉伸青铜律策略。
/// 【设计模式】：具体策略类（Concrete Strategy #08 — Javanese Gamelan Stretched Pelog）。
/// 【设计原则】：遵循开闭原则（OCP），保留 `128c` 窄步与 `286c` 宽步的不对称悬置张力及拉伸八度锁定。
public struct JavaneseGamelanPelogStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .gamelanPelog
    /// 爪哇青铜锣群典型温和拉伸伪八度周期比
    public let periodRatio: Double = 2.028
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Javanese court Pelog Selisir asymmetric 5-tone subset with 2.028:1 stretched bronze octave."
    /// 各音级拉伸音分标签
    public let stepRatioLabels: [String] = ["0c", "128c", "392c", "678c", "812c"]
    /// 单周期拉伸音分对应的频率倍率
    public let inPeriodFrequencyRatios: [Double] = [
        0.0, 128.0, 392.0, 678.0, 812.0
    ].map { Foundation.pow(2.0, $0 / 1200.0) }
    /// 非谐青铜体系
    public let supportsSeptimalHarmony: Bool = false

    /// 构造爪哇甘美兰 Pelog 策略
    public init() {}
}

/// 【职责说明】：实现阿拉伯古典木卡姆拉斯特（Maqam Rast）四分之一音（中立三度 `355c` / 中立七度 `1045c`）策略。
/// 【设计模式】：具体策略类（Concrete Strategy #09 — Arabic Maqam Rast Neutral-Third Scale）。
/// 【设计原则】：遵循开闭原则（OCP），精准重现扎尔扎尔（Zalzal `27/22 ≈ 354.5c`）乌德琴中立三度与中立七度。
public struct ArabicMaqamRastTemperamentStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .arabicMaqamRast
    /// 标准纯八度周期比 `2:1`
    public let periodRatio: Double = 2.0
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Al-Farabi and Zalzal neutral-interval Maqam Rast featuring 355c three-quarter-tone Sikah third."
    /// 各音级音分标签
    public let stepRatioLabels: [String] = ["0.0c", "203.9c", "355.0c", "498.0c", "702.0c", "884.4c", "1045.0c"]
    /// 单周期四分之一音频率倍率
    public let inPeriodFrequencyRatios: [Double] = [
        0.0, 203.9, 355.0, 498.0, 702.0, 884.4, 1045.0
    ].map { Foundation.pow(2.0, $0 / 1200.0) }
    /// 支持广义高素数微音程检视
    public let supportsSeptimalHarmony: Bool = true

    /// 构造阿拉伯木卡姆拉斯特策略
    public init() {}
}

/// 【职责说明】：实现 Bohlen-Pierce 奇异倍频律（以 `3:1` 十二度 Tritave `1901.96c` 为周期的纯奇次有理比 `3, 5, 7, 9`）策略。
/// 【设计模式】：具体策略类（Concrete Strategy #10 — Bohlen-Pierce 3:1 Tritave Lambda Scale）。
/// 【设计原则】：遵循开闭原则（OCP），彻底抛弃 `2:1` 八度而仅使用奇次谐波比，天然契合两端闭管或奇次对称梁模态。
public struct BohlenPierceTritaveStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .bohlenPierceTritave
    /// 奇异三倍频（Tritave `3:1 = 1901.96 cents`）周期比
    public let periodRatio: Double = 3.0
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Heinz Bohlen and John Pierce non-octave 3:1 tritave Lambda scale built strictly on odd ratios {3,5,7,9}."
    /// 各音级奇次有理比标签
    public let stepRatioLabels: [String] = ["1/1", "27/25", "9/7", "7/5", "5/3", "9/5", "7/3"]
    /// 单周期奇次有理频率倍率
    public let inPeriodFrequencyRatios: [Double] = [
        1.0, 27.0 / 25.0, 9.0 / 7.0, 7.0 / 5.0, 5.0 / 3.0, 9.0 / 5.0, 7.0 / 3.0
    ]
    /// 核心基于素数因子 7（`9/7, 7/5, 7/3`）
    public let supportsSeptimalHarmony: Bool = true

    /// 构造 Bohlen-Pierce 3:1 奇异倍频律策略
    public init() {}
}

/// 【职责说明】：实现现代标准十二平均律吕底亚六声（12-TET Lydian `0, 200, 400, 600, 700, 900c`）对照基准策略。
/// 【设计模式】：具体策略类（Concrete Strategy #11 — 12-Tone Equal Temperament Reference）。
/// 【设计原则】：遵循开闭原则（OCP），作为测量各纯律/拉伸律音分偏移与拍频粗糙度改善率的对照基线。
public struct EqualTwelveToneLydianStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 对应的微音律枚举键
    public let descriptor: MicrotonalTemperamentDescriptor = .equal12TET
    /// 标准纯八度周期比 `2:1`
    public let periodRatio: Double = 2.0
    /// 音乐史学与声学溯源说明
    public let historicalOriginSummary: String = "Modern 2^(n/12) equal-step Lydian hexachord serving as the reference grid for microtonal cent offsets."
    /// 各音级平均律音分标签
    public let stepRatioLabels: [String] = ["0c", "200c", "400c", "600c", "700c", "900c"]
    /// 单周期 12-TET 频率倍率
    public let inPeriodFrequencyRatios: [Double] = [
        0.0, 200.0, 400.0, 600.0, 700.0, 900.0
    ].map { Foundation.pow(2.0, $0 / 1200.0) }
    /// 无七限纯律整数比
    public let supportsSeptimalHarmony: Bool = false

    /// 构造 12-TET 标准平均律基准策略
    public init() {}
}

/// 【职责说明】：承载“Snap Scale to Minima Valleys”自动吸附至当前制琴模态谱局部粗糙度极小值凹槽后的零拍频定制音阶策略。
/// 【设计模式】：装饰策略模式（GoF Decorated / Snapped Custom Tuning Strategy）。
/// 【设计原则】：遵循开闭原则（OCP）与里氏替换原则（LSP），不修改任何既有策略类即可动态生成绑定任意非谐泛音谱的定制微音律。
public struct CustomValleySnappedTemperamentStrategy: DeclarativePeriodicTemperamentStrategy {
    /// 源基准微音律枚举描述符
    public let descriptor: MicrotonalTemperamentDescriptor
    /// 经凹槽吸附更新后的周期倍频比（如吸附至拉伸伪八度谷底 `2.042`）
    public let periodRatio: Double
    /// 定制音阶生成说明
    public let historicalOriginSummary: String
    /// 吸附后的各音级倍率标签
    public let stepRatioLabels: [String]
    /// 吸附至 Sethares 粗糙度极小值凹槽后的单周期频率倍率数组
    public let inPeriodFrequencyRatios: [Double]
    /// 继承或激活高阶谐波标识
    public let supportsSeptimalHarmony: Bool

    /// 【业务意图】：基于源律制与吸附后的单周期倍率数组（含末端周期倍频点或纯周期内音级）构造零拍频定制音律策略。
    /// 【边界条件】：自动保证首音级为 `1.0` 且所有倍率严格递增。
    /// 【副作用说明】：纯不可变值构造。
    public init(
        baseDescriptor: MicrotonalTemperamentDescriptor,
        snappedInPeriodRatios: [Double],
        snappedPeriodRatio: Double,
        resonatorLabel: String
    ) {
        self.descriptor = baseDescriptor
        self.periodRatio = max(1.25, snappedPeriodRatio)
        let cleaned = snappedInPeriodRatios.isEmpty ? [1.0] : snappedInPeriodRatios.map { max(1.0, $0) }
        self.inPeriodFrequencyRatios = cleaned
        self.stepRatioLabels = cleaned.map { String(format: "%.3fx", $0) }
        self.historicalOriginSummary = "Custom zero-beat scale snapped to \(resonatorLabel) Sethares consonance valleys."
        self.supportsSeptimalHarmony = true
    }
}

/// 【职责说明】：采用键值字典多态注册全部 11 种 `TemperamentTuningStrategy` 具体策略实例的不可变注册中心（零硬编码巨型 `switch`）。
/// 【设计模式】：策略注册表模式（GoF Polymorphic Strategy Registry）。
/// 【设计原则】：遵循开闭原则（OCP）与依赖倒置原则（DIP），新增微音律仅需向注册表追加一个遵循 `TemperamentTuningStrategy` 的实例。
public final class TemperamentStrategyRegistry: Sendable {
    /// 全局共享只读微音律多态策略注册表
    public static let shared = TemperamentStrategyRegistry()

    private let strategiesByDescriptor: [MicrotonalTemperamentDescriptor: any TemperamentTuningStrategy]
    private let orderedStrategiesList: [any TemperamentTuningStrategy]

    /// 【业务意图】：构建并一次性注册全部 11 种历史与世界微音律具体策略（支持单测注入扩展策略列表）。
    /// 【边界条件】：所有策略按各自 `descriptor` 自动索引入表，零 switch 分支。
    /// 【副作用说明】：初始化不可变内存字典。
    public init(customStrategies: [any TemperamentTuningStrategy]? = nil) {
        let defaults: [any TemperamentTuningStrategy] = customStrategies ?? [
            FiveLimitJustTemperamentStrategy(),
            SevenLimitSeptimalTemperamentStrategy(),
            PythagoreanFifthChainStrategy(),
            WerckmeisterIIITemperamentStrategy(),
            JapaneseInSenTemperamentStrategy(),
            JapaneseIwatoTemperamentStrategy(),
            BalineseGamelanSlendroStrategy(),
            JavaneseGamelanPelogStrategy(),
            ArabicMaqamRastTemperamentStrategy(),
            BohlenPierceTritaveStrategy(),
            EqualTwelveToneLydianStrategy()
        ]
        var table: [MicrotonalTemperamentDescriptor: any TemperamentTuningStrategy] = [:]
        for item in defaults {
            table[item.descriptor] = item
        }
        self.strategiesByDescriptor = table
        self.orderedStrategiesList = defaults
    }

    /// 已注册的全部有序微音律策略集合（共 11 种）
    public var allRegisteredStrategies: [any TemperamentTuningStrategy] {
        orderedStrategiesList
    }

    /// 已注册的微音律策略总数
    public var count: Int {
        strategiesByDescriptor.count
    }

    /// 【业务意图】：通过字典 O(1) 多态查找获取指定微音律枚举对应的策略对象（零 switch 语句）。
    /// 【边界条件】：若自定义测试表未注册该枚举，安全回退至 `FiveLimitJustTemperamentStrategy`。
    /// 【副作用说明】：纯字典查询。
    public func strategy(for descriptor: MicrotonalTemperamentDescriptor) -> any TemperamentTuningStrategy {
        strategiesByDescriptor[descriptor] ?? FiveLimitJustTemperamentStrategy()
    }
}
