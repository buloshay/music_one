import Foundation

/// 【职责说明】：标识历史与跨文化微音律学专著所属的八大音乐史与律学传统分类枚举。
/// 【设计模式】：学术谱系分类枚举（Musicological Epoch & Tradition Classifier）。
/// 【设计原则】：遵循开闭原则（OCP），供 56 部律制典籍浏览器、五度音差螺旋仪与 Scala 导出器统一分面索引。
public enum MicrotonalTreatiseEpoch: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 中国先秦三分损益、汉代京房六十律、南北朝钱乐之三百六十律与明代朱载堉新法密率
    case chineseImperialLu = "Chinese Lu & Ming Equal Precision"
    /// 古希腊毕达哥拉斯、阿基塔斯、阿里斯托克塞诺斯与托勒密四音列（Tetrachord）
    case hellenisticTetrachord = "Hellenistic & Alexandrian Tetrachords"
    /// 阿拔斯王朝与近东乌德琴/玛卡姆/波斯达斯特加微音律传统
    case nearEasternMaqamAndDastgah = "Near-Eastern Maqam & Radif"
    /// 欧洲文艺复兴中庸全音律（1/4, 1/3, 2/7, 1/5, 1/6 音差）与 31-EDO 古大键琴
    case renaissanceMeantoneAndArchicembalo = "Renaissance Meantone & Archicembalo"
    /// 欧洲巴洛克不规则良律（Well-Temperaments：Werckmeister, Kirnberger, Vallotti, Young, Kellner, Rameau）
    case baroqueWellTemperament = "Baroque Circular Well-Temperaments"
    /// 东南亚甘美兰金属青铜组钟/键琴拉伸八度与拍频闪烁音律（Slendro, Pelog, Umbang-Isep, Thai 7-TET）
    case southeastAsianMetallophone = "Southeast Asian Bronze & Stretched Scales"
    /// 19–20 世纪高阶等分律与纯律钻石（53-EDO, 72-EDO, 96-EDO, Partch 43-Tone）
    case modernXenharmonicAndJust = "Modern Just & High-Resolution EDO"
    /// 非八度周期电子/频谱微音律（Bohlen-Pierce 3:1 Tritave, Wendy Carlos Alpha/Beta/Gamma, Stockhausen 5^(1/25)）
    case nonOctaveAndSpectral = "Non-Octave & Spectral Divisions"

    /// Identifiable 唯一标识键
    public var id: String { rawValue }
}

/// 【职责说明】：承载一部完整历史或现代微音律学专著（序号、年代、理论家、原典出处、精确音级集合、五度圈音差分配与拍频物理特征）的百科全书条目值对象。
/// 【设计模式】：不可变律学典籍元数据值对象（Historical Treatise Specification Value Object）。
/// 【设计原则】：遵循单一职责原则（SRP），同时保存无损 `ScalaDegreeSpecification` 数组与 12 五度链毕达哥拉斯/普通音差修正向量，拒绝硬编码有损近似表。
public struct HistoricalTuningTreatiseEntry: Equatable, Codable, Sendable, Identifiable {
    /// 唯一目录编号（`"T01"` ... `"T56"`）
    public let id: String
    /// 序号（1..56）
    public let catalogNumber: Int
    /// 英文规范律制名称
    public let englishTitle: String
    /// 历史理论家或民族传统署名
    public let theoristOrTradition: String
    /// 文献出版年份或历史纪元标注（如 `"1584"`, `"c. 140 CE"`, `"1691"`）
    public let historicalYearLabel: String
    /// 原始典籍拉丁/希腊/中文拼音/英文书名出处
    public let primaryTreatiseSource: String
    /// 所属律学谱系分类
    public let epoch: MicrotonalTreatiseEpoch
    /// 除隐式起始 `1/1 (0.0 cents)` 外的完整周期音级规格数组（支持 5 音、7 音、12 音、13 音、17 音、19 音、22 音、24 音、31 音、43 音、53 音、60 音等任意阶数！）
    public let scaleDegrees: [ScalaDegreeSpecification]
    /// 若该律制可投射至 12 音五度相生环（`C-G-D-A-E-B-F#-C#-G#-D#-Bb-F-C`），记录 12 个五度各自相对于纯五度 $3/2$ (`701.955001 cents`) 的微调偏移音分（12 个五度之和严格等于 `-23.460010` 毕达哥拉斯音差以闭合八度；非 12 音系统为 `nil`）
    public let twelveFifthDeviationsFromPureCents: [Double]?
    /// 核心声学与和声色彩学术解说（纯英文 UI 展示字符串）
    public let acousticCommentary: String

    /// 构造历史律学专著条目
    public init(
        catalogNumber: Int,
        englishTitle: String,
        theoristOrTradition: String,
        historicalYearLabel: String,
        primaryTreatiseSource: String,
        epoch: MicrotonalTreatiseEpoch,
        scaleDegrees: [ScalaDegreeSpecification],
        twelveFifthDeviationsFromPureCents: [Double]? = nil,
        acousticCommentary: String
    ) {
        self.id = String(format: "T%02d", catalogNumber)
        self.catalogNumber = catalogNumber
        self.englishTitle = englishTitle
        self.theoristOrTradition = theoristOrTradition
        self.historicalYearLabel = historicalYearLabel
        self.primaryTreatiseSource = primaryTreatiseSource
        self.epoch = epoch
        self.scaleDegrees = scaleDegrees
        self.twelveFifthDeviationsFromPureCents = twelveFifthDeviationsFromPureCents
        self.acousticCommentary = acousticCommentary
    }

    /// 每周期独立音级数
    public var degreeCount: Int {
        scaleDegrees.count
    }

    /// 形式重复周期音程（音分，八度系统约 `1200.0`，Bohlen-Pierce 为 `1901.955`，Carlos Alpha 为 `78.0 * 9 = 702` 等）
    public var equavePeriodCents: Double {
        scaleDegrees.last?.centsFromUnison ?? 1200.0
    }

    /// 一键导出为标准 Huygens-Fokker `ScalaScaleDocument`
    public func toScalaDocument() -> ScalaScaleDocument {
        ScalaScaleDocument(
            scaleDescription: "\(englishTitle) — \(theoristOrTradition) (\(historicalYearLabel))",
            headerComments: [
                "Catalog \(id): \(primaryTreatiseSource)",
                "Epoch: \(epoch.rawValue)",
                acousticCommentary
            ],
            degrees: scaleDegrees
        )
    }

    /// 计算在给定历史基准音高（如巴洛克 `A4 = 415.0 Hz`、凡尔赛宫廷 `392.0 Hz`、威尼斯管风琴 `466.0 Hz` 或现代 `440.0 Hz`）下，中央八度（C4..B4）12 个大三度与纯五度的精确物理拍频速率（Beats/sec Hz，供古乐调律师按耳听拍频校音！）
    public func computeCentralOctaveBeatRatesHz(referenceA4Hz: Double = 440.0) -> [(keyLabel: String, thirdBeatHz: Double, fifthBeatHz: Double)] {
        let safeA4 = min(max(referenceA4Hz.isFinite ? referenceA4Hz : 440.0, 220.0), 880.0)
        // 提取 12 个半音相对于 C (0.0 cents) 的音分表：若系统恰为 12 音则直接取 [0, d0..d10]，否则从音级中为每个 100*k 音分挑选最近音级
        let allCents = [0.0] + scaleDegrees.dropLast().map(\.centsFromUnison)
        var chromatic12Cents: [Double] = []
        chromatic12Cents.reserveCapacity(12)

        if allCents.count == 12 && abs(equavePeriodCents - 1200.0) < 35.0 {
            chromatic12Cents = allCents
        } else {
            for k in 0..<12 {
                let target = Double(k) * 100.0
                let best = allCents.min(by: { abs($0 - target) < abs($1 - target) }) ?? target
                chromatic12Cents.append(best)
            }
        }

        // 先根据第 9 个键 (A4) 的音分反推 C4 频率，确保 A4 严格锚定在 referenceA4Hz！
        let a4CentsAboveC4 = chromatic12Cents[9]
        let c4Hz = safeA4 * Foundation.pow(2.0, -a4CentsAboveC4 / 1200.0)
        let keyNames = ["C4", "C#4", "D4", "Eb4", "E4", "F4", "F#4", "G4", "Ab4", "A4", "Bb4", "B4"]

        var table: [(String, Double, Double)] = []
        table.reserveCapacity(12)

        for rootIdx in 0..<12 {
            let rootCents = chromatic12Cents[rootIdx]
            let thirdIdx = (rootIdx + 4) % 12
            let thirdCents = chromatic12Cents[thirdIdx] + (rootIdx + 4 >= 12 ? 1200.0 : 0.0)
            let fifthIdx = (rootIdx + 7) % 12
            let fifthCents = chromatic12Cents[fifthIdx] + (rootIdx + 7 >= 12 ? 1200.0 : 0.0)

            let fRoot = c4Hz * Foundation.pow(2.0, rootCents / 1200.0)
            let fThird = c4Hz * Foundation.pow(2.0, thirdCents / 1200.0)
            let fFifth = c4Hz * Foundation.pow(2.0, fifthCents / 1200.0)

            // 大三度拍频发生在根音第 5 泛音与三音第 4 泛音之间：|5 * f_root - 4 * f_third|
            let thirdBeat = abs(5.0 * fRoot - 4.0 * fThird)
            // 纯五度拍频发生在根音第 3 泛音与五音第 2 泛音之间：|3 * f_root - 2 * f_fifth|
            let fifthBeat = abs(3.0 * fRoot - 2.0 * fFifth)
            table.append((keyNames[rootIdx], thirdBeat, fifthBeat))
        }
        return table
    }
}

/// 【职责说明】：构建律学大典上半卷（`T01` 至 `T28`：中国先秦至明代律学、古希腊托勒密四音列、阿拔斯近东乌德琴律、欧洲文艺复兴各类中庸全音律与 Vicentino 31 音古大键琴）的精确数学注册表。
/// 【设计模式】：静态不可变百科注册表（Immutable Musicological Treatise Registry — Volume I）。
/// 【设计原则】：遵循单一职责原则（SRP），所有五度链与纯律分数均由精确数学生成函数闭式推导，彻底杜绝手工抄表笔误与重复样板行。
public enum AncientAndRenaissanceTuningTreatises {

    /// 毕达哥拉斯音差（Pythagorean Ditonic Comma $3^{12} / 2^{19} \approx 23.46001038$ 音分）
    public static let pythagoreanCommaCents: Double = 1200.0 * Foundation.log2(531441.0 / 524288.0)

    /// 普通大三度音差（Syntonic Didymus Comma $81 / 80 \approx 21.50628960$ 音分）
    public static let syntonicCommaCents: Double = 1200.0 * Foundation.log2(81.0 / 80.0)

    /// 纯五度音分常数 $1200 \cdot \log_2(3/2) \approx 701.95500087$
    public static let pureFifthCents: Double = 1200.0 * Foundation.log2(1.5)

    /// 由 11 个从 F4（或 Eb4）向升号推进的五度音差微调序列生成严格闭合八度的 12 音音阶与闭合 12 五度环（第 12 个狼五度自动吸收残余音差以保证八度严格 1200.0 cents！）
    public static func buildCircularTwelveToneFromFifthAdjustments(
        startFlatOffsetFromC: Int, // 例如标准中庸全音律从 Eb (-3) 连升 11 次到 G# (+8)，狼五度落在 G# - Eb！
        elevenFifthAdjustmentsCents: [Double]
    ) -> (degrees: [ScalaDegreeSpecification], closedTwelveFifthsCents: [Double]) {
        // 五度圈顺序索引 0:C, 1:G, 2:D, 3:A, 4:E, 5:B, 6:F#, 7:C#, 8:G#, 9:D#/Eb, 10:Bb, 11:F
        // 半音位置映射：fifthStep k -> pitchClass = ((k * 7) % 12 + 12) % 12
        var pitchClassCents = Array(repeating: 0.0, count: 12)
        var fifthDevByCircleIndex = Array(repeating: 0.0, count: 12)

        // 先从起点沿着 11 个指定五度累加未折算音分，再将 C (pitchClass == 0) 归零平移并折叠进 [0, 1200)
        var rawCentsByStep = Array(repeating: 0.0, count: 12)
        for i in 0..<11 {
            let adj = i < elevenFifthAdjustmentsCents.count ? elevenFifthAdjustmentsCents[i] : 0.0
            rawCentsByStep[i + 1] = rawCentsByStep[i] + pureFifthCents + adj

            let circleSlot = ((startFlatOffsetFromC + i) % 12 + 12) % 12
            fifthDevByCircleIndex[circleSlot] = adj
        }

        // 第 12 个闭合五度（狼五度或循环闭合五度）吸收全部残余毕达哥拉斯音差：sum(12 adjustments) == -pythagoreanCommaCents
        let sumEleven = elevenFifthAdjustmentsCents.prefix(11).reduce(0.0, +)
        let closingWolfAdjustment = -pythagoreanCommaCents - sumEleven
        let wolfSlot = ((startFlatOffsetFromC + 11) % 12 + 12) % 12
        fifthDevByCircleIndex[wolfSlot] = closingWolfAdjustment

        // 找到对应 C (fifthStep == 0) 在本次链条中的局部下标 `cLocalIdx = -startFlatOffsetFromC`
        let cLocalIdx = -startFlatOffsetFromC
        let cAnchorRaw = (0..<12).contains(cLocalIdx) ? rawCentsByStep[cLocalIdx] : 0.0

        for localIdx in 0..<12 {
            let fifthPos = startFlatOffsetFromC + localIdx
            let pc = ((fifthPos * 7) % 12 + 12) % 12
            var folded = (rawCentsByStep[localIdx] - cAnchorRaw).truncatingRemainder(dividingBy: 1200.0)
            if folded < -1.0e-9 { folded += 1200.0 }
            if abs(folded) < 1.0e-9 || abs(folded - 1200.0) < 1.0e-9 { folded = 0.0 }
            pitchClassCents[pc] = folded
        }

        let sortedNonZero = pitchClassCents.dropFirst().sorted()
        var specs: [ScalaDegreeSpecification] = sortedNonZero.map { .explicitCents($0) }
        specs.append(.rationalRatio(numerator: 2, denominator: 1))
        return (specs, fifthDevByCircleIndex)
    }

    /// 生成任意 $N$ 等分倍频程（$N$-EDO / $N$-ED3）音阶规格
    public static func buildEqualDivisionScale(divisions: Int, equaveNumerator: Int64 = 2, equaveDenominator: Int64 = 1) -> [ScalaDegreeSpecification] {
        let n = max(2, divisions)
        let periodCents = 1200.0 * Foundation.log2(Double(equaveNumerator) / Double(equaveDenominator))
        var out: [ScalaDegreeSpecification] = []
        out.reserveCapacity(n)
        for k in 1..<n {
            out.append(.explicitCents((Double(k) / Double(n)) * periodCents))
        }
        out.append(.rationalRatio(numerator: equaveNumerator, denominator: equaveDenominator))
        return out
    }

    /// 由古希腊上下两个同构或异构四音列（每个四音列 3 个比率乘积为 $4/3$，中间以 $9/8$ 全音分隔拼接至 $2/1$）生成完整七声八度音阶
    public static func buildGreekDiatonicFromTetrachord(
        lowerRatiosFromUnison: [(Int64, Int64)], // 3 个递增音级，第 3 个为 (4, 3)
        upperDisjunctBaseRatio: (Int64, Int64) = (3, 2)
    ) -> [ScalaDegreeSpecification] {
        var list: [ScalaDegreeSpecification] = []
        for r in lowerRatiosFromUnison {
            list.append(.rationalRatio(numerator: r.0, denominator: r.1))
        }
        for r in lowerRatiosFromUnison {
            let num = upperDisjunctBaseRatio.0 * r.0
            let den = upperDisjunctBaseRatio.1 * r.1
            let g = Int64(MusicXmlAndLilyPondScoreEngraver.gcd(Int(num), Int(den)))
            list.append(.rationalRatio(numerator: num / g, denominator: den / g))
        }
        return list
    }

    /// 上半卷全部 28 部古代、近东与欧洲文艺复兴微音律学专著目录（`T01 .. T28`）
    public static let treatisesT01ToT28: [HistoricalTuningTreatiseEntry] = {
        let sc = syntonicCommaCents
        let pc = pythagoreanCommaCents

        // 1. 中国先秦三分损益十二律（《管子·地员》/《吕氏春秋·音律》，公元前 239 年）：黄钟起损益 11 次不返黄钟，差仲吕-黄钟清 23.46c
        let sanfenSunyi = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: 0,
            elevenFifthAdjustmentsCents: Array(repeating: 0.0, count: 11)
        )

        // 2. 西汉京房六十律（前 45 年《汉书·律历志》）：从黄钟连生 59 次三分损益，第 53 律"色育"距黄钟仅差 3.615 音分（早于欧洲 Mercator/Holder 一千七百年发现 53 律准周期！）
        let jingFang60: [ScalaDegreeSpecification] = {
            var rawCents: [Double] = []
            rawCents.reserveCapacity(59)
            for k in 1..<60 {
                var c = (Double(k) * pureFifthCents).truncatingRemainder(dividingBy: 1200.0)
                if c < 0.0 { c += 1200.0 }
                rawCents.append(c)
            }
            rawCents.sort()
            return rawCents.map { .explicitCents($0) } + [.rationalRatio(numerator: 2, denominator: 1)]
        }()

        // 3. 明万历十二年朱载堉《律学新说》（1584 年，早于 Simon Stevin 与 Mersenne）：以珠算开二十四次方根 $2^{1/12}$ 算至二十五位有效数字！
        let zhuZaiyu1584Fifths = Array(repeating: -pc / 12.0, count: 12)

        // 4. 曾侯乙编钟（公元前 433 年随州出土）实测先秦琴瑟钟律混合纯律加三分损益十二音（宫-商 9/8, 宫-角 5/4 纯律角音，曾侯乙钟铭"角/曾"三度体系！）
        let zengHouYiHybrid12: [ScalaDegreeSpecification] = [
            .rationalRatio(numerator: 16, denominator: 15),
            .rationalRatio(numerator: 9, denominator: 8),
            .rationalRatio(numerator: 6, denominator: 5),
            .rationalRatio(numerator: 5, denominator: 4),
            .rationalRatio(numerator: 4, denominator: 3),
            .rationalRatio(numerator: 45, denominator: 32),
            .rationalRatio(numerator: 3, denominator: 2),
            .rationalRatio(numerator: 8, denominator: 5),
            .rationalRatio(numerator: 27, denominator: 16), // 三分损益羽音 + 纯律大三度并存
            .rationalRatio(numerator: 9, denominator: 5),
            .rationalRatio(numerator: 15, denominator: 8),
            .rationalRatio(numerator: 2, denominator: 1)
        ]

        // 文艺复兴经典中庸全音律五度链生成器（从 Eb 经 C 升至 G#，狼五度 G#-Eb）
        let quarterComma = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: -3,
            elevenFifthAdjustmentsCents: Array(repeating: -0.25 * sc, count: 11)
        )
        let thirdCommaSalinas = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: -3,
            elevenFifthAdjustmentsCents: Array(repeating: -(1.0 / 3.0) * sc, count: 11)
        )
        let twoSeventhZarlino = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: -3,
            elevenFifthAdjustmentsCents: Array(repeating: -(2.0 / 7.0) * sc, count: 11)
        )
        let fifthCommaVerheijen = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: -3,
            elevenFifthAdjustmentsCents: Array(repeating: -0.20 * sc, count: 11)
        )
        let sixthCommaSilbermann = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: -3,
            elevenFifthAdjustmentsCents: Array(repeating: -(1.0 / 6.0) * sc, count: 11)
        )
        let twoNinthRossi = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: -3,
            elevenFifthAdjustmentsCents: Array(repeating: -(2.0 / 9.0) * sc, count: 11)
        )
        let pythagoreanMedieval = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: -6, // Gb .. B，狼五度 B - Gb (Arnaut de Zwolle 1440 哥特管风琴甜蜜狼大三度！)
            elevenFifthAdjustmentsCents: Array(repeating: 0.0, count: 11)
        )
        let schlick1511 = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: -3,
            elevenFifthAdjustmentsCents: [-3.9, -4.4, -4.4, -4.4, -4.2, -3.6, -2.0, -1.6, -1.6, -2.0, -3.2]
        )
        let gramimateus1518 = buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: -2,
            // Henricus Grammateus (1518): 自然白键 F-C-G-D-A-E-B 纯正毕达哥拉斯，所有黑键精确平分大二度全音（欧几里得几何中项）！
            elevenFifthAdjustmentsCents: [-0.5 * pc, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -0.5 * pc, 0.0, 0.0, 0.0]
        )

        return [
            HistoricalTuningTreatiseEntry(
                catalogNumber: 1,
                englishTitle: "Sanfen Sunyi Twelve-Lu Spiral",
                theoristOrTradition: "Guanzi & Lushi Chunqiu",
                historicalYearLabel: "239 BCE",
                primaryTreatiseSource: "Lushi Chunqiu — Yinlu (Master Lu's Spring and Autumn Annals)",
                epoch: .chineseImperialLu,
                scaleDegrees: sanfenSunyi.degrees,
                twelveFifthDeviationsFromPureCents: sanfenSunyi.closedTwelveFifthsCents,
                acousticCommentary: "Eleven consecutive 3:2 / 4:3 bamboo pipe generations from Huangzhong; leaves the 23.46-cent Zhonglu-to-Huangzhong gap."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 2,
                englishTitle: "Jing Fang Sixty-Lu Microtonal Cycle",
                theoristOrTradition: "Jing Fang (Western Han)",
                historicalYearLabel: "45 BCE",
                primaryTreatiseSource: "Hanshu — Lulizhi (Book of Han Treatise on Pitch-Pipes)",
                epoch: .chineseImperialLu,
                scaleDegrees: jingFang60,
                acousticCommentary: "Extends 3:2 generation to 60 pitches; the 53rd pitch Seyu closes the octave within 3.615 cents (Mercator comma) 1,700 years before Europe."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 3,
                englishTitle: "Zeng Hou Yi Dual-Tone Bell Hybrid",
                theoristOrTradition: "Marquis Yi of Zeng Court Foundry",
                historicalYearLabel: "433 BCE",
                primaryTreatiseSource: "Suizhou 65-Bianzhong Inscriptions (Jue & Zeng Thirds)",
                epoch: .chineseImperialLu,
                scaleDegrees: zengHouYiHybrid12,
                acousticCommentary: "Combines 3:2 fifth pillars with pure 5:4 major and 6:5 minor thirds cast directly into almond-profile dual-tone bronze bells."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 4,
                englishTitle: "Xinfa Milu Equal Precision (12-TET)",
                theoristOrTradition: "Prince Zhu Zaiyu of Ming",
                historicalYearLabel: "1584",
                primaryTreatiseSource: "Luxue Xinshuo (A New Account of the Science of the Pitch-Pipes)",
                epoch: .chineseImperialLu,
                scaleDegrees: buildEqualDivisionScale(divisions: 12),
                twelveFifthDeviationsFromPureCents: zhuZaiyu1584Fifths,
                acousticCommentary: "First exact 25-digit abacus derivation of the twelfth root of two (2^(1/12)), eliminating the comma of Didymus and Pythagoras."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 5,
                englishTitle: "Pythagorean Ditonic Diatonic",
                theoristOrTradition: "Philolaus & Boethius",
                historicalYearLabel: "c. 420 BCE",
                primaryTreatiseSource: "De Institutione Musica (3-Limit 9:8 & 256:243 Limma)",
                epoch: .hellenisticTetrachord,
                scaleDegrees: buildGreekDiatonicFromTetrachord(lowerRatiosFromUnison: [(9, 8), (81, 64), (4, 3)]),
                acousticCommentary: "Pure 3:2 fifths and 9:8 major tones producing radiant fourths/fifths and sharp, restless 81:64 (+21.5c) ditone thirds."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 6,
                englishTitle: "Archytas Septimal Enharmonic",
                theoristOrTradition: "Archytas of Tarentum",
                historicalYearLabel: "c. 390 BCE",
                primaryTreatiseSource: "Ptolemy Harmonics Book I.13 (28:27 · 36:35 · 5:4)",
                epoch: .hellenisticTetrachord,
                scaleDegrees: buildGreekDiatonicFromTetrachord(lowerRatiosFromUnison: [(28, 27), (16, 15), (4, 3)]),
                acousticCommentary: "Introduces the 7-limit septimal subminor third (9:7) and 28:27 quarter-tone pyknon alongside pure 5:4 major intervals."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 7,
                englishTitle: "Ptolemy Intense Diatonic (Syntonon)",
                theoristOrTradition: "Claudius Ptolemy of Alexandria",
                historicalYearLabel: "c. 140 CE",
                primaryTreatiseSource: "Harmonika II.14 (10:9 · 9:8 · 16:15)",
                epoch: .hellenisticTetrachord,
                scaleDegrees: buildGreekDiatonicFromTetrachord(lowerRatiosFromUnison: [(9, 8), (5, 4), (4, 3)]),
                acousticCommentary: "Canonical 5-limit just intonation diatonic scale adopted fourteen centuries later by Zarlino as the Senario perfection."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 8,
                englishTitle: "Ptolemy Soft Septimal Diatonic",
                theoristOrTradition: "Claudius Ptolemy of Alexandria",
                historicalYearLabel: "c. 140 CE",
                primaryTreatiseSource: "Harmonika II.14 (21:20 · 10:9 · 8:7)",
                epoch: .hellenisticTetrachord,
                scaleDegrees: buildGreekDiatonicFromTetrachord(lowerRatiosFromUnison: [(8, 7), (7, 6), (4, 3)]),
                acousticCommentary: "Lush 7-limit tetrachord built from septimal supermajor seconds (8:7 = 231.2c) and subminor thirds (7:6 = 266.9c)."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 9,
                englishTitle: "Ptolemy Equable 11-Limit Diatonic",
                theoristOrTradition: "Claudius Ptolemy of Alexandria",
                historicalYearLabel: "c. 140 CE",
                primaryTreatiseSource: "Harmonika II.14 (12:11 · 11:10 · 10:9)",
                epoch: .hellenisticTetrachord,
                scaleDegrees: buildGreekDiatonicFromTetrachord(lowerRatiosFromUnison: [(10, 9), (11, 9), (4, 3)]),
                acousticCommentary: "Superparticular 12:11 * 11:10 * 10:9 = 4:3 neutral-third tetrachord foreshadowing Arabic Zalzalian oud fretting."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 10,
                englishTitle: "Didymus Chromatic & Enharmonic",
                theoristOrTradition: "Didymus the Musician",
                historicalYearLabel: "c. 63 CE",
                primaryTreatiseSource: "Porphyry Commentary on Ptolemy (32:31 · 31:30 · 5:4)",
                epoch: .hellenisticTetrachord,
                scaleDegrees: buildGreekDiatonicFromTetrachord(lowerRatiosFromUnison: [(32, 31), (16, 15), (4, 3)]),
                acousticCommentary: "Splits the 16:15 diatonic semitone into superparticular 31-limit diesis steps (32:31 and 31:30) beneath a pure 5:4 major third."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 11,
                englishTitle: "Eratosthenes Classical Chromatic",
                theoristOrTradition: "Eratosthenes of Cyrene",
                historicalYearLabel: "c. 220 BCE",
                primaryTreatiseSource: "Ptolemy Harmonika II.14 (20:19 · 19:18 · 6:5)",
                epoch: .hellenisticTetrachord,
                scaleDegrees: buildGreekDiatonicFromTetrachord(lowerRatiosFromUnison: [(20, 19), (10, 9), (4, 3)]),
                acousticCommentary: "Crowns a 19-limit superparticular chromatic pyknon with a pure 6:5 minor third span inside the 4:3 fourth."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 12,
                englishTitle: "Al-Farabi Khorasan Oud 17-Tone",
                theoristOrTradition: "Abu Nasr Al-Farabi",
                historicalYearLabel: "c. 930",
                primaryTreatiseSource: "Kitab al-Musiqi al-Kabir (Great Book of Music)",
                epoch: .nearEasternMaqamAndDastgah,
                scaleDegrees: [
                    .rationalRatio(numerator: 256, denominator: 243),
                    .rationalRatio(numerator: 18, denominator: 17),
                    .rationalRatio(numerator: 162, denominator: 149),
                    .rationalRatio(numerator: 9, denominator: 8),
                    .rationalRatio(numerator: 32, denominator: 27),
                    .rationalRatio(numerator: 27, denominator: 22), // Zalzal Wusta 27/22 (354.5c)!
                    .rationalRatio(numerator: 81, denominator: 64),
                    .rationalRatio(numerator: 4, denominator: 3),
                    .rationalRatio(numerator: 24, denominator: 17),
                    .rationalRatio(numerator: 1024, denominator: 729),
                    .rationalRatio(numerator: 3, denominator: 2),
                    .rationalRatio(numerator: 128, denominator: 81),
                    .rationalRatio(numerator: 81, denominator: 44),
                    .rationalRatio(numerator: 27, denominator: 16),
                    .rationalRatio(numerator: 16, denominator: 9),
                    .rationalRatio(numerator: 243, denominator: 128),
                    .rationalRatio(numerator: 2, denominator: 1)
                ],
                acousticCommentary: "Integrates Mansur Zalzal's 27:22 (354.5c) neutral third finger position with 18:17 Persian lute frets."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 13,
                englishTitle: "Safi al-Din 17-Tone Systematist Cycle",
                theoristOrTradition: "Safi al-Din al-Urmawi",
                historicalYearLabel: "1252",
                primaryTreatiseSource: "Kitab al-Adwar (Book of Musical Cycles, Baghdad)",
                epoch: .nearEasternMaqamAndDastgah,
                scaleDegrees: {
                    // 17 音三分损益向下扁五度链（limma-limma-comma L-L-C 全音分割）
                    var cents: [Double] = []
                    var cur = 0.0
                    for _ in 0..<16 {
                        cur -= pureFifthCents
                        while cur < 0.0 { cur += 1200.0 }
                        cents.append(cur)
                    }
                    cents.sort()
                    return cents.map { .explicitCents($0) } + [.rationalRatio(numerator: 2, denominator: 1)]
                }(),
                acousticCommentary: "Seventeen-step chain of pure fourths dividing each 9:8 whole tone into two 90.2c limmas and one 23.5c comma."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 14,
                englishTitle: "Ibn Sina (Avicenna) 13-Limit Neutral Oud",
                theoristOrTradition: "Ibn Sina (Avicenna)",
                historicalYearLabel: "c. 1025",
                primaryTreatiseSource: "Kitab al-Shifa — Jawami Ilm al-Musiqi",
                epoch: .nearEasternMaqamAndDastgah,
                scaleDegrees: buildGreekDiatonicFromTetrachord(lowerRatiosFromUnison: [(13, 12), (39, 32), (4, 3)]),
                acousticCommentary: "Replaces Zalzal's 27:22 with the remarkably smooth 13-limit 39:32 (342.5c) tridecimal neutral third."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 15,
                englishTitle: "Arnaut de Zwolle Gothic Wolf-Sweetened",
                theoristOrTradition: "Henri Arnaut de Zwolle",
                historicalYearLabel: "c. 1440",
                primaryTreatiseSource: "Bibliotheque Nationale MS Latin 7295 (Burgundian Clavichord)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: pythagoreanMedieval.degrees,
                twelveFifthDeviationsFromPureCents: pythagoreanMedieval.closedTwelveFifthsCents,
                acousticCommentary: "Places the B-Gb wolf so that D-F#, A-C#, E-G#, and B-Eb form four unexpectedly pure (-1.95c schisma) pseudo-just major thirds!"
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 16,
                englishTitle: "Ramos de Pareja 5-Limit Monochord",
                theoristOrTradition: "Bartolome Ramos de Pareja",
                historicalYearLabel: "1482",
                primaryTreatiseSource: "Musica Practica (Bologna)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: [
                    .rationalRatio(numerator: 16, denominator: 15),
                    .rationalRatio(numerator: 9, denominator: 8),
                    .rationalRatio(numerator: 6, denominator: 5),
                    .rationalRatio(numerator: 5, denominator: 4),
                    .rationalRatio(numerator: 4, denominator: 3),
                    .rationalRatio(numerator: 45, denominator: 32),
                    .rationalRatio(numerator: 3, denominator: 2),
                    .rationalRatio(numerator: 8, denominator: 5),
                    .rationalRatio(numerator: 5, denominator: 3),
                    .rationalRatio(numerator: 16, denominator: 9),
                    .rationalRatio(numerator: 15, denominator: 8),
                    .rationalRatio(numerator: 2, denominator: 1)
                ],
                acousticCommentary: "First European keyboard division breaking Boethian 3-limit orthodoxy in favor of playable 5:4 and 6:5 consonances."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 17,
                englishTitle: "Arnolt Schlick Organ Temperament",
                theoristOrTradition: "Arnolt Schlick",
                historicalYearLabel: "1511",
                primaryTreatiseSource: "Spiegel der Orgelmacher und Organisten (Heidelberg)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: schlick1511.degrees,
                twelveFifthDeviationsFromPureCents: schlick1511.closedTwelveFifthsCents,
                acousticCommentary: "Earliest circulating irregular organ temperament: sweetens F-A-C-E thirds while tempering G#-Eb gently enough to avoid a howling wolf."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 18,
                englishTitle: "Grammateus Euclidean Semitone Lute",
                theoristOrTradition: "Henricus Grammateus (Schreiber)",
                historicalYearLabel: "1518",
                primaryTreatiseSource: "Ayn new kunstlich Buech (Nuremberg)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: gramimateus1518.degrees,
                twelveFifthDeviationsFromPureCents: gramimateus1518.closedTwelveFifthsCents,
                acousticCommentary: "Keeps white keys in pure 3:2 Pythagorean tuning and bisects every 9:8 whole tone geometrically by sqrt(9/8) = 101.955 cents."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 19,
                englishTitle: "Pietro Aron 1/4-Comma Canonical Meantone",
                theoristOrTradition: "Pietro Aron",
                historicalYearLabel: "1523",
                primaryTreatiseSource: "Toscanello in Musica (Venice)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: quarterComma.degrees,
                twelveFifthDeviationsFromPureCents: quarterComma.closedTwelveFifthsCents,
                acousticCommentary: "Narrows eleven fifths by 1/4 syntonic comma (-5.377c to 696.578c) so eight major thirds lock to beatless 5:4 (386.314c) purity."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 20,
                englishTitle: "Zarlino 2/7-Comma Senario Meantone",
                theoristOrTradition: "Gioseffo Zarlino",
                historicalYearLabel: "1558",
                primaryTreatiseSource: "Le Istitutioni Harmoniche (Venice)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: twoSeventhZarlino.degrees,
                twelveFifthDeviationsFromPureCents: twoSeventhZarlino.closedTwelveFifthsCents,
                acousticCommentary: "Tempers fifths by -2/7 syntonic comma (-6.145c), making both chromatic (76.05c) and diatonic (117.1c) semitones super-vivid and minor thirds pure."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 21,
                englishTitle: "Francisco de Salinas 1/3-Comma Meantone",
                theoristOrTradition: "Francisco de Salinas",
                historicalYearLabel: "1577",
                primaryTreatiseSource: "De Musica Libri Septem (Salamanca)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: thirdCommaSalinas.degrees,
                twelveFifthDeviationsFromPureCents: thirdCommaSalinas.closedTwelveFifthsCents,
                acousticCommentary: "Narrows fifths by -1/3 syntonic comma (-7.169c) to render every usable minor third a beatless 6:5 (315.64c); embeds seamlessly in 19-EDO."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 22,
                englishTitle: "Verheijen & Rossi 1/5-Comma Meantone",
                theoristOrTradition: "Abraham Verheijen & Lemme Rossi",
                historicalYearLabel: "1600",
                primaryTreatiseSource: "Simon Stevin Van de Spiegheling der Singconst Correspondence",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: fifthCommaVerheijen.degrees,
                twelveFifthDeviationsFromPureCents: fifthCommaVerheijen.closedTwelveFifthsCents,
                acousticCommentary: "Balances fifths and major thirds with equal absolute error (-4.301c on fifths, +4.301c on major thirds); closes cleanly at 43-EDO."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 23,
                englishTitle: "Lemme Rossi 2/9-Comma Balanced Meantone",
                theoristOrTradition: "Lemme Rossi",
                historicalYearLabel: "1666",
                primaryTreatiseSource: "Sistema Musico, overo Musica Speculativa (Perugia)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: twoNinthRossi.degrees,
                twelveFifthDeviationsFromPureCents: twoNinthRossi.closedTwelveFifthsCents,
                acousticCommentary: "Equalizes perceived beat rates of fifths (-4.779c) and major thirds (+2.390c) in the central vocal register."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 24,
                englishTitle: "Gottfried Silbermann 1/6-Comma Organ Meantone",
                theoristOrTradition: "Gottfried Silbermann",
                historicalYearLabel: "1714",
                primaryTreatiseSource: "Freiberg Cathedral Great Organ Temperament Specification",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: sixthCommaSilbermann.degrees,
                twelveFifthDeviationsFromPureCents: sixthCommaSilbermann.closedTwelveFifthsCents,
                acousticCommentary: "Bright Saxon organ temperament (-3.584c fifths, +7.169c thirds) whose bold key contrasts famously challenged J. S. Bach."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 25,
                englishTitle: "Vincenzo Galilei 18:17 Lute Fretting",
                theoristOrTradition: "Vincenzo Galilei (father of Galileo)",
                historicalYearLabel: "1581",
                primaryTreatiseSource: "Dialogo della Musica Antica et della Moderna (Florence)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: (1...11).map { k in
                    .explicitCents(Double(k) * 1200.0 * Foundation.log2(18.0 / 17.0))
                } + [.rationalRatio(numerator: 2, denominator: 1)],
                acousticCommentary: "Practical Renaissance lute fretting placing each fret at 1/18 remaining string length (98.955c per fret, closing with a 111.5c top step)."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 26,
                englishTitle: "Guillaume Costeley 19-Tone Enharmonic Organ",
                theoristOrTradition: "Guillaume Costeley & Zarlino",
                historicalYearLabel: "1558",
                primaryTreatiseSource: "Seigneur Dieu ta pitie (Chanson for 19-Note Octave)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: buildEqualDivisionScale(divisions: 19),
                acousticCommentary: "Divides the octave into 19 equal steps of 63.158 cents, splitting every black key into distinct sharp and flat levers with near-pure 6:5 minor thirds."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 27,
                englishTitle: "Nicola Vicentino 31-EDO Archicembalo",
                theoristOrTradition: "Nicola Vicentino & Christiaan Huygens",
                historicalYearLabel: "1555",
                primaryTreatiseSource: "L'Antica Musica Ridotta alla Moderna Prattica (Rome)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: buildEqualDivisionScale(divisions: 31),
                acousticCommentary: "Closed 31-key-per-octave cycle of 1/4-comma meantone (38.710c diesis): beatless 387.1c major thirds AND near-pure 967.7c harmonic sevenths (7:4)!"
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 28,
                englishTitle: "Fabio Colonna Sambuca Lincea 50-Tone",
                theoristOrTradition: "Fabio Colonna",
                historicalYearLabel: "1618",
                primaryTreatiseSource: "La Sambuca Lincea, overo dell'Istromento Musico Perfetto (Naples)",
                epoch: .renaissanceMeantoneAndArchicembalo,
                scaleDegrees: buildEqualDivisionScale(divisions: 50),
                acousticCommentary: "Fifty-division enharmonic harpsichord (24.0c per step) approximating 2/7-comma Zarlino meantone across all transpositions without a wolf."
            )
        ]
    }()
}
