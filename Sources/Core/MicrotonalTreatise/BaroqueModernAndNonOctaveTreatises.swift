import Foundation

/// 【职责说明】：承载五度相生环音差闭合审计与调性色彩对比度（Key-Color Contrast Variance）的计量快照值对象。
/// 【设计模式】：律制声学计量快照（Circular Temperament Metrology Snapshot）。
/// 【设计原则】：遵循单一职责原则（SRP），定量区分均等无色差平均律、带狼五度的中庸律与一调一色的巴洛克循环良律。
public struct CircularCommaAuditReport: Equatable, Sendable {
    /// 目标律制目录 ID（`"T01".."T56"`）
    public let treatiseID: String
    /// 12 个五度的音差修正代数总和（闭合八度系统理论恒等于 `-23.460010` 音分）
    public let totalFifthCommaSumCents: Double
    /// 最窄五度与最宽五度之间的极差跨度（狼五度检测指标：12-TET 为 `0.0c`，1/4-comma 中庸律高达 `41.1c`，Vallotti 仅 `3.9c`）
    public let fifthSpreadRangeCents: Double
    /// 12 个大调主三和弦大三度偏离纯律 $5/4$ (`386.314c`) 的绝对音分偏差数组（顺序 `C, G, D, A, E, B, F#, C#, Ab, Eb, Bb, F`）
    public let twelveMajorThirdErrorsFromJustCents: [Double]
    /// 12 个大调色彩变化标准差（Key-Color Contrast Index，音分：`0.0` 代表全调同质无色彩变化，`3..9c` 代表理想巴洛克调性性格对比）
    public let keyColorContrastStdDevCents: Double
    /// 是否可无狼音走遍全部 24 个大小调（判定准则：所有 12 个五度绝对偏差 `<= 14.0` 音分）
    public let isFullyCirculatingWithoutWolf: Bool

    /// 构造五度音差循环审计报告
    public init(
        treatiseID: String,
        totalFifthCommaSumCents: Double,
        fifthSpreadRangeCents: Double,
        twelveMajorThirdErrorsFromJustCents: [Double],
        keyColorContrastStdDevCents: Double,
        isFullyCirculatingWithoutWolf: Bool
    ) {
        self.treatiseID = treatiseID
        self.totalFifthCommaSumCents = totalFifthCommaSumCents
        self.fifthSpreadRangeCents = fifthSpreadRangeCents
        self.twelveMajorThirdErrorsFromJustCents = twelveMajorThirdErrorsFromJustCents
        self.keyColorContrastStdDevCents = keyColorContrastStdDevCents
        self.isFullyCirculatingWithoutWolf = isFullyCirculatingWithoutWolf
    }
}

/// 【职责说明】：构建律学大典下半卷（`T29` 至 `T56`：欧洲巴洛克不规则良律、东南亚甘美兰拍频拉伸音律、近东 53-EDO 玛卡姆/波斯达斯特加、现代 Harry Partch 43 音纯律及 Bohlen-Pierce / Wendy Carlos / Stockhausen 非八度频谱律）并提供全 56 部大典统一检索与音差审计注册表。
/// 【设计模式】：静态不可变百科注册表与策略查询外观（Immutable Musicological Treatise Registry — Volume II & Unified Facade）。
/// 【设计原则】：遵循开闭原则（OCP）与 DRY 原则，复用上半卷闭式五度环生成器精确推导巴洛克各家音差分配。
public enum BaroqueModernAndNonOctaveTreatises {

    /// 由从 C4 起顺时针五度环（`C-G, G-D, D-A, A-E, E-B, B-F#, F#-C#, C#-G#, G#-Eb, Eb-Bb, Bb-F` 前 11 个五度，第 12 个 `F-C` 自动闭合八度）构建巴洛克循环良律
    private static func baroqueWell(elevenFifthsFromC: [Double]) -> (degrees: [ScalaDegreeSpecification], closedTwelveFifthsCents: [Double]) {
        AncientAndRenaissanceTuningTreatises.buildCircularTwelveToneFromFifthAdjustments(
            startFlatOffsetFromC: 0,
            elevenFifthAdjustmentsCents: elevenFifthsFromC
        )
    }

    /// 下半卷全部 28 部巴洛克、东南亚、近东现代与非八度微音律专著目录（`T29 .. T56`）
    public static let treatisesT29ToT56: [HistoricalTuningTreatiseEntry] = {
        let pc = AncientAndRenaissanceTuningTreatises.pythagoreanCommaCents
        let sc = AncientAndRenaissanceTuningTreatises.syntonicCommaCents

        // T29: Andreas Werckmeister III (1691 Musicalische Temperatur) — C-G, G-D, D-A 和 B-F# 各缩窄 1/4 毕氏音差，其余 8 个纯五度！
        let werckIII = baroqueWell(elevenFifthsFromC: [
            -0.25 * pc, -0.25 * pc, -0.25 * pc, 0.0, 0.0, -0.25 * pc, 0.0, 0.0, 0.0, 0.0, 0.0
        ])
        // T30: Andreas Werckmeister IV (1691) — 交替 -1/3 pc 与 +1/3 pc 的七声音阶强烈性格律
        let werckIV = baroqueWell(elevenFifthsFromC: [
            -pc / 3.0, 0.0, -pc / 3.0, 0.0, -pc / 3.0, 0.0, -pc / 3.0, pc / 3.0, -pc / 3.0, 0.0, pc / 3.0
        ])
        // T31: Andreas Werckmeister V (1691) — D-A, A-E, F#-C#, C#-G#, F-C (闭合端) 各缩窄 1/4 pc（这里前 11 个放 4 个 -1/4 pc 则 F-C=0，把第 4 个放在 G#-Eb）
        let werckV = baroqueWell(elevenFifthsFromC: [
            0.0, 0.0, -0.25 * pc, -0.25 * pc, 0.0, 0.0, -0.25 * pc, -0.25 * pc, 0.0, 0.0, 0.0
        ])
        // T32: Johann Philipp Kirnberger II (1771 Die Kunst des reinen Satzes) — C-E 纯律 5/4 (D-A 与 A-E 各分担 -1/2 普通音差)，F#-C# 吸收微小残余 Schisma (-1.954c)
        let schisma = pc - sc // 1.95372c
        let kirnII = baroqueWell(elevenFifthsFromC: [
            0.0, 0.0, -0.5 * sc, -0.5 * sc, 0.0, 0.0, -schisma, 0.0, 0.0, 0.0, 0.0
        ])
        // T33: Johann Philipp Kirnberger III (1779) — C-G-D-A-E 四个白键五度均摊 1/4 普通音差（保留纯正 5:4 C-E 大三度！），F#-C# 吸收 -1.954c Schisma
        let kirnIII = baroqueWell(elevenFifthsFromC: [
            -0.25 * sc, -0.25 * sc, -0.25 * sc, -0.25 * sc, 0.0, 0.0, -schisma, 0.0, 0.0, 0.0, 0.0
        ])
        // T34: Francesco Antonio Vallotti (1754 Padua) — F-C-G-D-A-E-B 六个自然白键五度各缩窄 1/6 毕氏音差（前 5 个为 C-G..E-B，第 6 个由闭合五度 F-C 自动承担！），六个黑键五度完全纯净！
        let vallotti = baroqueWell(elevenFifthsFromC: [
            -pc / 6.0, -pc / 6.0, -pc / 6.0, -pc / 6.0, -pc / 6.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0
        ])
        // T35: Thomas Young II (1800 Royal Society Philosophical Transactions) — 将 6 个 -1/6 毕氏音差顺移一格至 C-G-D-A-E-B-F#，使降号调与升号调对称渐进
        let youngII = baroqueWell(elevenFifthsFromC: [
            -pc / 6.0, -pc / 6.0, -pc / 6.0, -pc / 6.0, -pc / 6.0, -pc / 6.0, 0.0, 0.0, 0.0, 0.0, 0.0
        ])
        // T36: Herbert Anton Kellner (1977) J.S. Bach Wohltemperierte Clavier Reconstruction — C-G, G-D, D-A, A-E 与 B-F# 五个五度各缩窄 1/5 毕氏音差！
        let kellnerBach = baroqueWell(elevenFifthsFromC: [
            -0.20 * pc, -0.20 * pc, -0.20 * pc, -0.20 * pc, 0.0, -0.20 * pc, 0.0, 0.0, 0.0, 0.0, 0.0
        ])
        // T37: Bradley Lehman (2005) Bach WTC Title-Page Scroll Loops — 5 个 -1/6 pc + 3 个 -1/12 pc 渐缓弧线
        let lehmanBach = baroqueWell(elevenFifthsFromC: [
            -pc / 6.0, -pc / 6.0, -pc / 6.0, -pc / 6.0, -pc / 6.0, 0.0, -pc / 12.0, -pc / 12.0, -pc / 12.0, 0.0, 0.0
        ])
        // T38: Johann Georg Neidhardt "Fur eine grosse Stadt" (1724 Konigsberg) — 精细三档 (-1/6, -1/12, 0) 城市大教堂交响良律
        let neidhardtCity = baroqueWell(elevenFifthsFromC: [
            -pc / 6.0, -pc / 6.0, -pc / 6.0, -pc / 6.0, -pc / 12.0, -pc / 12.0, 0.0, 0.0, -pc / 12.0, -pc / 12.0, 0.0
        ])
        // T39: Jean-Philippe Rameau (1726 Nouveau Systeme de Musique Theorique) — 法式羽管键琴渐宽三度（偏远黑键放宽微许五度以消除狼音）
        let rameau1726 = baroqueWell(elevenFifthsFromC: [
            -0.25 * sc, -0.25 * sc, -0.25 * sc, -0.25 * sc, -0.25 * sc, -0.25 * sc, -0.15 * sc, 0.12 * sc, 0.25 * sc, 0.25 * sc, -0.12 * sc
        ])
        // T40: Lambert Chaumont / Ordinaire Tempérament Français (1695)
        let frenchOrdinaire = baroqueWell(elevenFifthsFromC: [
            -0.25 * sc, -0.25 * sc, -0.25 * sc, -0.25 * sc, -0.22 * sc, -0.16 * sc, 0.08 * sc, 0.15 * sc, 0.10 * sc, -0.05 * sc, -0.10 * sc
        ])

        // T48: Harry Partch 43-Tone 11-Limit Monophony (1949 Genesis of a Music) — 完整 43 音精确有理数序列！
        let partch43Ratios: [(Int64, Int64)] = [
            (81, 80), (33, 32), (21, 20), (16, 15), (12, 11), (11, 10), (10, 9), (9, 8), (8, 7), (7, 6),
            (32, 27), (6, 5), (11, 9), (5, 4), (14, 11), (9, 7), (21, 16), (4, 3), (27, 20), (11, 8),
            (7, 5), (10, 7), (16, 11), (40, 27), (3, 2), (32, 21), (14, 9), (11, 7), (8, 5), (18, 11),
            (5, 3), (27, 16), (12, 7), (7, 4), (16, 9), (9, 5), (20, 11), (11, 6), (15, 8), (40, 21),
            (64, 33), (160, 81), (2, 1)
        ]

        // T52: Heinz Bohlen & John R. Pierce Just 7-Limit 3:1 Tritave Scale (1972) — 仅使用奇次谐波 3, 5, 7, 9 跨越 3/1 (1901.955c)
        let bohlenPierceJust: [ScalaDegreeSpecification] = [
            (27, 25), (25, 21), (9, 7), (7, 5), (75, 49), (5, 3),
            (9, 5), (49, 25), (15, 7), (7, 3), (63, 25), (25, 9), (3, 1)
        ].map { .rationalRatio(numerator: $0.0, denominator: $0.1) }

        return [
            HistoricalTuningTreatiseEntry(
                catalogNumber: 29,
                englishTitle: "Werckmeister III Correct Temperament",
                theoristOrTradition: "Andreas Werckmeister",
                historicalYearLabel: "1691",
                primaryTreatiseSource: "Musicalische Temperatur (Quedlinburg, No. III)",
                epoch: .baroqueWellTemperament,
                scaleDegrees: werckIII.degrees,
                twelveFifthDeviationsFromPureCents: werckIII.closedTwelveFifthsCents,
                acousticCommentary: "Tempers only four fifths (C-G, G-D, D-A, B-F#) by -1/4 Pythagorean comma, gifting C/F major bright rest and F#/C# fiery expressive tension."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 30,
                englishTitle: "Werckmeister IV Septenary Temperament",
                theoristOrTradition: "Andreas Werckmeister",
                historicalYearLabel: "1691",
                primaryTreatiseSource: "Musicalische Temperatur (No. IV, 1/3-Comma Division)",
                epoch: .baroqueWellTemperament,
                scaleDegrees: werckIV.degrees,
                twelveFifthDeviationsFromPureCents: werckIV.closedTwelveFifthsCents,
                acousticCommentary: "Alternates -1/3 comma narrowed fifths with two widened (+1/3 comma) enharmonic fifths for dramatic German baroque organ rhetoric."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 31,
                englishTitle: "Werckmeister V Quarter-Comma Circular",
                theoristOrTradition: "Andreas Werckmeister",
                historicalYearLabel: "1691",
                primaryTreatiseSource: "Musicalische Temperatur (No. V)",
                epoch: .baroqueWellTemperament,
                scaleDegrees: werckV.degrees,
                twelveFifthDeviationsFromPureCents: werckV.closedTwelveFifthsCents,
                acousticCommentary: "Leaves C-G-D completely pure while tempering D-A-E and F#-C#-G#, yielding smoother modulation into sharp keys than No. III."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 32,
                englishTitle: "Kirnberger II Pure-C-Triad Well-Temperament",
                theoristOrTradition: "Johann Philipp Kirnberger",
                historicalYearLabel: "1771",
                primaryTreatiseSource: "Die Kunst des reinen Satzes in der Musik (Berlin)",
                epoch: .baroqueWellTemperament,
                scaleDegrees: kirnII.degrees,
                twelveFifthDeviationsFromPureCents: kirnII.closedTwelveFifthsCents,
                acousticCommentary: "Splits the entire syntonic comma across only D-A and A-E (-10.75c each), preserving a 100% pure 4:5:6 C-E-G triad and maximally stark key contrasts."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 33,
                englishTitle: "Kirnberger III Prinz von Preussen",
                theoristOrTradition: "Johann Philipp Kirnberger",
                historicalYearLabel: "1779",
                primaryTreatiseSource: "Letter to Johann Nikolaus Forkel (Gottingen)",
                epoch: .baroqueWellTemperament,
                scaleDegrees: kirnIII.degrees,
                twelveFifthDeviationsFromPureCents: kirnIII.closedTwelveFifthsCents,
                acousticCommentary: "Spreads the syntonic comma across four meantone fifths (C-G-D-A-E at -5.38c), wedding a beatless 5:4 C-E third with Mozart-era fluidity."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 34,
                englishTitle: "Vallotti Six-Sixth Diatonic Circular",
                theoristOrTradition: "Francesco Antonio Vallotti",
                historicalYearLabel: "1754",
                primaryTreatiseSource: "Della Scienza Teorica e Pratica della Moderna Musica (Padua)",
                epoch: .baroqueWellTemperament,
                scaleDegrees: vallotti.degrees,
                twelveFifthDeviationsFromPureCents: vallotti.closedTwelveFifthsCents,
                acousticCommentary: "Gold-standard Italian/English baroque continuo tuning: six diatonic fifths F-C-G-D-A-E-B narrowed by -1/6 comma, six chromatic fifths pure."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 35,
                englishTitle: "Thomas Young II Royal Society Circular",
                theoristOrTradition: "Dr. Thomas Young (Polymath of Double-Slit)",
                historicalYearLabel: "1800",
                primaryTreatiseSource: "Outlines of Experiments and Inquiries Respecting Sound and Light",
                epoch: .baroqueWellTemperament,
                scaleDegrees: youngII.degrees,
                twelveFifthDeviationsFromPureCents: youngII.closedTwelveFifthsCents,
                acousticCommentary: "Rotates Vallotti's six -1/6 comma fifths onto C-G-D-A-E-B-F# so key roughness grows smoothly with the number of sharps OR flats."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 36,
                englishTitle: "Kellner J.S. Bach Seal Well-Temperament",
                theoristOrTradition: "Herbert Anton Kellner",
                historicalYearLabel: "1977",
                primaryTreatiseSource: "Wie stimmte Bach seine Cembalo? (Five 1/5-Comma Fifths)",
                epoch: .baroqueWellTemperament,
                scaleDegrees: kellnerBach.degrees,
                twelveFifthDeviationsFromPureCents: kellnerBach.closedTwelveFifthsCents,
                acousticCommentary: "Narrows five fifths (C-G-D-A-E and B-F#) by -1/5 Pythagorean comma so C major's 390.2c third beats at exactly the same Hz rate as its C-G fifth!"
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 37,
                englishTitle: "Lehman 1722 WTC Scroll-Loop Temperament",
                theoristOrTradition: "Bradley Lehman",
                historicalYearLabel: "2005",
                primaryTreatiseSource: "Early Music XXXIII/1 — Bach's Extraordinary Temperament",
                epoch: .baroqueWellTemperament,
                scaleDegrees: lehmanBach.degrees,
                twelveFifthDeviationsFromPureCents: lehmanBach.closedTwelveFifthsCents,
                acousticCommentary: "Decoded from the calligraphic loops atop Bach's 1722 Das Wohltemperirte Clavier autograph: five -1/6pc, three pure, and three -1/12pc fifths."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 38,
                englishTitle: "Neidhardt Grosse Stadt Cathedral Well",
                theoristOrTradition: "Johann Georg Neidhardt",
                historicalYearLabel: "1724",
                primaryTreatiseSource: "Sectio Canonis Harmonici (Konigsberg — For a Large City)",
                epoch: .baroqueWellTemperament,
                scaleDegrees: neidhardtCity.degrees,
                twelveFifthDeviationsFromPureCents: neidhardtCity.closedTwelveFifthsCents,
                acousticCommentary: "Subtle 1/6- and 1/12-comma gradation praised by J.S. Bach's circle for permitting brass/woodwind ensemble works alongside solo organ."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 39,
                englishTitle: "Rameau Tempérament Ordinaire Modified",
                theoristOrTradition: "Jean-Philippe Rameau",
                historicalYearLabel: "1726",
                primaryTreatiseSource: "Nouveau Systeme de Musique Theorique (Paris)",
                epoch: .baroqueWellTemperament,
                scaleDegrees: rameau1726.degrees,
                twelveFifthDeviationsFromPureCents: rameau1726.closedTwelveFifthsCents,
                acousticCommentary: "French clavecin temperament pairing sweet meantone naturals with slightly widened (> 702c) black-key fifths for electric enharmonic modulations."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 40,
                englishTitle: "Chaumont French Clavecin Ordinaire",
                theoristOrTradition: "Lambert Chaumont & d'Anglebert",
                historicalYearLabel: "1695",
                primaryTreatiseSource: "Pieces d'Orgue sur les 8 Tons — Methode d'accorder le Clavecin",
                epoch: .baroqueWellTemperament,
                scaleDegrees: frenchOrdinaire.degrees,
                twelveFifthDeviationsFromPureCents: frenchOrdinaire.closedTwelveFifthsCents,
                acousticCommentary: "Pungent Louis XIV harpsichord temperament giving Eb and Ab major a poignant dark bite beloved in Couperin's Tombeaux."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 41,
                englishTitle: "Surakarta Kraton Gamelan Slendro Embem",
                theoristOrTradition: "Central Javanese Royal Court Foundry",
                historicalYearLabel: "c. 1780",
                primaryTreatiseSource: "Jaap Kunst Music in Java — Stretched Bronze Pentatonic",
                epoch: .southeastAsianMetallophone,
                scaleDegrees: [238.5, 481.0, 724.5, 966.0, 1213.5].map { .explicitCents($0) },
                acousticCommentary: "Five-tone bronze metallophone scale with a 1213.5c pseudo-octave stretched to match the inharmonic overtones of thick cast sarons and bonangs."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 42,
                englishTitle: "Yogyakarta Gamelan Pelog Heptatonic",
                theoristOrTradition: "Central Javanese Kraton",
                historicalYearLabel: "c. 1755",
                primaryTreatiseSource: "Laras Pelog Seven-Tone Asymmetric Bronze Scale",
                epoch: .southeastAsianMetallophone,
                scaleDegrees: [122.0, 268.0, 542.0, 678.0, 794.0, 956.0, 1210.0].map { .explicitCents($0) },
                acousticCommentary: "Dramatic contrast of narrow ~120c steps and wide ~274c gaps supporting Pathet Nem, Lima, and Barang modal subsets."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 43,
                englishTitle: "Balinese Gong Kebyar Umbang-Isep Shimmer",
                theoristOrTradition: "North Bali Buleleng Pande Gongsmiths",
                historicalYearLabel: "1915",
                primaryTreatiseSource: "Tenzer Balinese Music — Paired 7 Hz Ombak Beat Detuning",
                epoch: .southeastAsianMetallophone,
                scaleDegrees: [
                    152.0, 174.0, // Selisir Ding/Dong paired Umbang (low) & Isep (high)
                    388.0, 404.0,
                    694.0, 706.0,
                    838.0, 848.0,
                    1208.0
                ].map { .explicitCents($0) },
                acousticCommentary: "Encodes paired low (Pengumbang) and high (Pengisep) metallophones in one 9-degree register to lock a constant 6-8 Hz acoustic wave (Ombak)."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 44,
                englishTitle: "Siamese Ranat Ek 7-Tone Equidistant",
                theoristOrTradition: "Royal Thai Piphat Tradition (Alexander Ellis)",
                historicalYearLabel: "1885",
                primaryTreatiseSource: "On the Musical Scales of Various Nations (7-TET Xylophone)",
                epoch: .southeastAsianMetallophone,
                scaleDegrees: AncientAndRenaissanceTuningTreatises.buildEqualDivisionScale(divisions: 7),
                acousticCommentary: "Seven equal steps of 171.429 cents allowing instant modal transposition across all keys on hardwood ranat ek and gong circles."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 45,
                englishTitle: "Turkish Arel-Ezgi-Uzdilek 53-Holderian Makam",
                theoristOrTradition: "Rauf Yekta, H. S. Arel & Suphi Ezgi",
                historicalYearLabel: "1933",
                primaryTreatiseSource: "Nazari ve Ameli Turk Musikisi (53 Holderian Commas)",
                epoch: .nearEasternMaqamAndDastgah,
                scaleDegrees: AncientAndRenaissanceTuningTreatises.buildEqualDivisionScale(divisions: 53),
                acousticCommentary: "Divides the octave into 53 Holderian commas (22.642c): whole tone = 9 commas (Tanini), Mujannab = 8 or 5 commas, Bakiye = 4 commas."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 46,
                englishTitle: "Persian Radif 22-Tone Vaziri/Farhat Dastgah",
                theoristOrTradition: "Hormoz Farhat & Dariush Talai",
                historicalYearLabel: "1965",
                primaryTreatiseSource: "The Dastgah Concept in Persian Music (Tar & Setar Fretting)",
                epoch: .nearEasternMaqamAndDastgah,
                scaleDegrees: [
                    90.0, 134.0, 180.0, 204.0, 294.0, 338.0, 384.0, 408.0, 498.0, 588.0, 632.0,
                    702.0, 792.0, 836.0, 882.0, 906.0, 996.0, 1040.0, 1086.0, 1110.0, 1155.0, 1200.0
                ].map { .explicitCents($0) },
                acousticCommentary: "Captures the flexible Koron (~60-70c lowered) and Sori (~135c neutral) intervals defining Shur, Segah, Chahargah, and Homayun."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 47,
                englishTitle: "Indian 22-Shruti Bharata Natyashastra",
                theoristOrTradition: "Bharata Muni & Sarngadeva",
                historicalYearLabel: "c. 200 BCE",
                primaryTreatiseSource: "Natyashastra Ch. 28 (Two-Vina Sarana-Chatushtayi Experiment)",
                epoch: .modernXenharmonicAndJust,
                scaleDegrees: [
                    (256, 243), (16, 15), (10, 9), (9, 8), (32, 27), (6, 5), (5, 4), (81, 64),
                    (4, 3), (27, 20), (45, 32), (729, 512), (3, 2), (128, 81), (8, 5), (5, 3),
                    (27, 16), (16, 9), (9, 5), (15, 8), (243, 128), (2, 1)
                ].map { .rationalRatio(numerator: $0.0, denominator: $0.1) },
                acousticCommentary: "Twenty-two 5-limit Pramana-Shruti micro-intervals distinguishing 22-comma Gandhara/Nishada nuances across Hindustani & Karnatak Ragas."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 48,
                englishTitle: "Harry Partch 43-Tone 11-Limit Monophony",
                theoristOrTradition: "Harry Partch",
                historicalYearLabel: "1949",
                primaryTreatiseSource: "Genesis of a Music (11-Limit Otonality & Utonality Diamond)",
                epoch: .modernXenharmonicAndJust,
                scaleDegrees: partch43Ratios.map { .rationalRatio(numerator: $0.0, denominator: $0.1) },
                acousticCommentary: "Symmetric 43-note 11-limit lattice built for Cloud-Chamber Bowls, Diamond Marimba, and Chromelodeon with steps down to 14.4 cents."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 49,
                englishTitle: "Alois Haba & Ivan Wyschnegradsky 24-EDO",
                theoristOrTradition: "Alois Haba & Mikhail Matyushin",
                historicalYearLabel: "1920",
                primaryTreatiseSource: "Neue Harmonielehre des diatonischen, chromatischen, Vierteltonsystems",
                epoch: .modernXenharmonicAndJust,
                scaleDegrees: AncientAndRenaissanceTuningTreatises.buildEqualDivisionScale(divisions: 24),
                acousticCommentary: "Quarter-tone equal division (50.0c steps) unlocking 11-limit neutral triads (350c) and double-piano ultrachromatic counterpoint."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 50,
                englishTitle: "Ezra Sims & Joe Maneri 72-EDO",
                theoristOrTradition: "Ezra Sims, James Tenney & Joe Maneri",
                historicalYearLabel: "1978",
                primaryTreatiseSource: "Boston Microtonal Society Twelfth-Tone Notation (16.667c)",
                epoch: .modernXenharmonicAndJust,
                scaleDegrees: AncientAndRenaissanceTuningTreatises.buildEqualDivisionScale(divisions: 72),
                acousticCommentary: "Twelfth-tone grid approximating every 11-limit and 13-limit just harmonic (3, 5, 7, 11, 13) within 2.5 cents while extending 12-TET."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 51,
                englishTitle: "Julian Carrillo Sonido 13 (96-EDO)",
                theoristOrTradition: "Julian Carrillo",
                historicalYearLabel: "1895",
                primaryTreatiseSource: "Sonido 13 — Sixteenth-Tone Metamorphosis Harps (Mexico City)",
                epoch: .modernXenharmonicAndJust,
                scaleDegrees: AncientAndRenaissanceTuningTreatises.buildEqualDivisionScale(divisions: 96),
                acousticCommentary: "Sixteenth-tone resolution (12.50c per step) designed for Carrillo's microtonal zithers and 96-key metamorphosis pianos."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 52,
                englishTitle: "Bohlen-Pierce Just 3:1 Odd-Harmonic Tritave",
                theoristOrTradition: "Heinz Bohlen, Kees van Prooijen & John Pierce",
                historicalYearLabel: "1972",
                primaryTreatiseSource: "13 Tonstufen in der Duodezime (Acustica 39, 3:5:7 Consonance)",
                epoch: .nonOctaveAndSpectral,
                scaleDegrees: bohlenPierceJust,
                acousticCommentary: "Replaces the 2:1 octave with the 3:1 tritave (1901.955c) and 4:5:6 triads with 3:5:7 odd-harmonic consonances ideal for stopped clarinet/marimba bars!"
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 53,
                englishTitle: "Bohlen-Pierce 13-EDT Equal Tritave",
                theoristOrTradition: "Max Mathews & John R. Pierce (CCRMA)",
                historicalYearLabel: "1984",
                primaryTreatiseSource: "JASA 75 — Harmony Perception with a 3^(k/13) Non-Octave Scale",
                epoch: .nonOctaveAndSpectral,
                scaleDegrees: AncientAndRenaissanceTuningTreatises.buildEqualDivisionScale(
                    divisions: 13,
                    equaveNumerator: 3,
                    equaveDenominator: 1
                ),
                acousticCommentary: "Thirteen equal steps of 146.304 cents per 3:1 tritave (3^(k/13)), matching 3:5:7 ratios within 3.5 cents across full cyclical modulation."
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 54,
                englishTitle: "Wendy Carlos Alpha Non-Octave (78.0c)",
                theoristOrTradition: "Wendy Carlos",
                historicalYearLabel: "1986",
                primaryTreatiseSource: "Beauty in the Beast — Non-Octave Just-Triad Optimization",
                epoch: .nonOctaveAndSpectral,
                scaleDegrees: (1...15).map { .explicitCents(Double($0) * 77.965) },
                acousticCommentary: "Abandons the 2:1 octave to lock 5:4 (5 steps = 389.8c), 6:5 (4 steps = 311.9c), and 3:2 (9 steps = 701.7c) simultaneously with glassy purity!"
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 55,
                englishTitle: "Wendy Carlos Beta Septimal Non-Octave (63.8c)",
                theoristOrTradition: "Wendy Carlos",
                historicalYearLabel: "1986",
                primaryTreatiseSource: "Computer Music Journal 11/1 — Tuning at the Crossroads",
                epoch: .nonOctaveAndSpectral,
                scaleDegrees: (1...19).map { .explicitCents(Double($0) * 63.833) },
                acousticCommentary: "Uniform 63.833-cent grid nailing 5:4 (6 steps = 383.0c), 3:2 (11 steps = 702.2c), AND the elusive harmonic seventh 7:4 (15 steps = 957.5c)!"
            ),
            HistoricalTuningTreatiseEntry(
                catalogNumber: 56,
                englishTitle: "Stockhausen Studie II 5^(1/25) Spectral Scale",
                theoristOrTradition: "Karlheinz Stockhausen (WDR Cologne)",
                historicalYearLabel: "1954",
                primaryTreatiseSource: "Partitur Studie II — 25th Root of Five Electronic Mixture Scale",
                epoch: .nonOctaveAndSpectral,
                scaleDegrees: AncientAndRenaissanceTuningTreatises.buildEqualDivisionScale(
                    divisions: 25,
                    equaveNumerator: 5,
                    equaveDenominator: 1
                ),
                acousticCommentary: "Divides the 5:1 two-octave-plus-third compound tenth (2786.314c) into 25 equal steps of 111.453 cents so five-step mixtures never fuse into octaves."
            )
        ]
    }()

    /// 全卷合并的 56 部古今中外微音律学典籍权威总表（`T01 .. T56`）
    public static let all56Treatises: [HistoricalTuningTreatiseEntry] =
        AncientAndRenaissanceTuningTreatises.treatisesT01ToT28 + treatisesT29ToT56

    /// 按目录 ID（如 `"T04"` 或 `"T34"`）或 1-based 序号快速查询专著条目
    public static func treatise(withID id: String) -> HistoricalTuningTreatiseEntry? {
        all56Treatises.first { $0.id == id }
    }

    /// 按谱系分类过滤专著条目
    public static func treatises(inEpoch epoch: MicrotonalTreatiseEpoch) -> [HistoricalTuningTreatiseEntry] {
        all56Treatises.filter { $0.epoch == epoch }
    }

    /// 对任意包含 12 五度音差向量的历史律制执行五度音差闭合、狼五度跨度与 12 大调三度调性色彩方差（Key-Color Variance）定量审计
    public static func auditCircularCommaAndKeyColors(for entry: HistoricalTuningTreatiseEntry) -> CircularCommaAuditReport {
        let pureThird = 1200.0 * Foundation.log2(1.25) // 386.313714c
        let pureFifth = AncientAndRenaissanceTuningTreatises.pureFifthCents
        let pc = AncientAndRenaissanceTuningTreatises.pythagoreanCommaCents

        let fifthDevs = entry.twelveFifthDeviationsFromPureCents ?? Array(repeating: -pc / 12.0, count: 12)
        let paddedFifths: [Double] = (0..<12).map { i in i < fifthDevs.count ? fifthDevs[i] : 0.0 }

        let commaSum = paddedFifths.reduce(0.0, +)
        let minFifth = paddedFifths.min() ?? 0.0
        let maxFifth = paddedFifths.max() ?? 0.0
        let spread = maxFifth - minFifth
        let isCirculating = paddedFifths.allSatisfy { abs($0) <= 14.0 }

        // 按五度圈顺序 k = 0..11 (C, G, D, A, E, B, F#, C#, Ab, Eb, Bb, F)：
        // 每个大调的主大三度跨越连续 4 个五度减去两个八度：
        // Cents(Major 3rd at k) = 4 * pureFifth - 2400 + sum_{m=0..3} fifthDev[(k + m) % 12]
        // 注意 4 * pureFifth - 2400 = 407.820003c (毕氏大三度 81/64) = pureThird + syntonicComma (21.506290c)！
        var thirdErrors: [Double] = []
        thirdErrors.reserveCapacity(12)

        for k in 0..<12 {
            var fourFifthAdj = 0.0
            for m in 0..<4 {
                fourFifthAdj += paddedFifths[(k + m) % 12]
            }
            let realizedThirdCents = (4.0 * pureFifth - 2400.0) + fourFifthAdj
            thirdErrors.append(realizedThirdCents - pureThird)
        }

        let meanErr = thirdErrors.reduce(0.0, +) / 12.0
        let variance = thirdErrors.reduce(0.0) { acc, v in
            let d = v - meanErr
            return acc + d * d
        } / 12.0

        return CircularCommaAuditReport(
            treatiseID: entry.id,
            totalFifthCommaSumCents: commaSum,
            fifthSpreadRangeCents: spread,
            twelveMajorThirdErrorsFromJustCents: thirdErrors,
            keyColorContrastStdDevCents: Foundation.sqrt(variance),
            isFullyCirculatingWithoutWolf: isCirculating
        )
    }
}
