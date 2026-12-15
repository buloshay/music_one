import Foundation

/// 【职责说明】：标识中东与波斯古典音乐微音律传统体系（阿拉伯木卡姆 24-EDO/中性音、土耳其 53 霍尔德音差 Arel-Ezgi-Uzdilek 体系与波斯古典 Radif Dastgah 体系）。
/// 【设计模式】：中东与波斯律学流派枚举（Maqam / Makam / Dastgah Tradition）。
/// 【设计原则】：遵循开闭原则（OCP）与纯英文界面规范。
public enum MiddleEasternModalTradition: String, CaseIterable, Identifiable, Sendable {
    /// 阿拉伯木卡姆（中性三度约 350-355 音分，基于 Jins 音组串联）
    case arabicMaqam = "Arabic Maqam (Jins)"
    /// 土耳其古典木卡姆（精确 53-Holdrian-Comma 音差体系，1 hc = 22.6415 cents）
    case turkishMakam53Comma = "Turkish Makam (53-Comma)"
    /// 波斯古典 Dastgah 与 Avaz（Koron 微降与 Sori 微升体系）
    case persianDastgahRadif = "Persian Dastgah (Radif)"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述木卡姆旋律行进走向（Seyir：上行 Çıkıcı、下行 İnici 或先升后降中行 İnici-Çıkıcı）。
/// 【设计模式】：旋律行进拓扑枚举（Seyir Melodic Trajectory）。
/// 【设计原则】：保持纯值语义，供旋律曲线生成器与天文台可视化使用。
public enum MakamSeyirDirection: String, CaseIterable, Sendable {
    /// 上行（从主音 Karar 出发经属音 Güçlü 攀升至八度）
    case ascendingCikici = "Ascending (Cikici)"
    /// 下行（从高八度 Tiz Durak 俯冲回落至主音 Karar）
    case descendingInici = "Descending (Inici)"
    /// 双向中行（围绕属音 Güçlü 展开后归于主音）
    case bidirectionalIniciCikici = "Arch / Bidirectional"
}

/// 【职责说明】：描述单个中东/波斯传统木卡姆（Maqam / Makam / Dastgah）的完整 53-Holdrian-Comma 音程步进向量、下/上音组（Jins）名、主音/属音阶位与旋律走向。
/// 【设计模式】：不可变木卡姆律学档案值对象（Immutable Modal Archive Entry）。
/// 【设计原则】：严格确保所有 7 步 53-Comma 步进之和等于 53（精确闭合成 1200.0 音分八度）。
public struct MiddleEasternModalEntry: Identifiable, Sendable {
    /// 档案唯一编码（MQM-01 .. MQM-24）
    public let id: String
    /// 英文标准音译名
    public let modalTitle: String
    /// 所属律学传统流派
    public let tradition: MiddleEasternModalTradition
    /// 下音组（Lower Jins / Tetrachord）名称
    public let lowerJinsName: String
    /// 上音组（Upper Jins / Branch）名称
    public let upperJinsName: String
    /// 7 步 53-Holdrian-Comma 音程步进数组（严格求和 = 53，例如 Rast = [9, 8, 5, 9, 9, 8, 5]）
    public let holdrianCommaSteps7: [Int]
    /// 属音/主轴音阶位索引（Güçlü / Ghammaz，典型为 3=四度 或 4=五度）
    public let dominantDegreeIndex: Int
    /// 经典旋律行进方向 Seyir
    public let seyirDirection: MakamSeyirDirection
    /// 纯英文历史与情感色彩注解
    public let modalCharacterNote: String

    /// 构造单条木卡姆或达斯特加赫律学档案
    public init(
        id: String,
        modalTitle: String,
        tradition: MiddleEasternModalTradition,
        lowerJinsName: String,
        upperJinsName: String,
        holdrianCommaSteps7: [Int],
        dominantDegreeIndex: Int,
        seyirDirection: MakamSeyirDirection,
        modalCharacterNote: String
    ) {
        self.id = id
        self.modalTitle = modalTitle
        self.tradition = tradition
        self.lowerJinsName = lowerJinsName
        self.upperJinsName = upperJinsName
        self.holdrianCommaSteps7 = holdrianCommaSteps7
        self.dominantDegreeIndex = dominantDegreeIndex
        self.seyirDirection = seyirDirection
        self.modalCharacterNote = modalCharacterNote
    }
}

/// 【职责说明】：汇总单个木卡姆的 8 级音分表、相对 12-TET 偏差、中性二度/三度微音数量、53 音差闭合校验与 16 步确定性 Seyir 旋律音高轨迹。
/// 【设计模式】：木卡姆微音律求解快照（Immutable Maqam Microtonal Report）。
/// 【设计原则】：保持纯不可变结构，支持直接导出为 Scala `.scl` 文件或驱动物理合成器微调。
public struct MiddleEasternModalAnalysisReport: Sendable {
    /// 对应的木卡姆编号
    public let modalID: String
    /// 53-Comma 步进之和（合法闭合八度恒等于 53）
    public let commaSumTotal: Int
    /// 是否精确闭合为 53 霍尔德音差八度
    public let isClosed53CommaOctave: Bool
    /// 8 级累计音分值（0.0 .. 1200.0）
    public let scaleDegreesCents8: [Double]
    /// 相对最近 12-TET 半音的微音偏移数组（音分，展示 1/4 音与霍尔德音差色彩）
    public let microtonalDeviationsCents8: [Double]
    /// 相对参考主音（如 D4 = 293.665 Hz）的 8 级精确发声频率（Hz）
    public let speakingFrequenciesHz8: [Double]
    /// 中性微音级数量（相对 12-TET 偏移绝对值在 18..65 音分之间的音级数）
    public let neutralMicrotoneDegreeCount: Int
    /// 依据 Seyir 走向与属音 Güçlü 轴生成的 16 步传统旋律音阶索引轨迹（0..7）
    public let seyirContourDegrees16: [Int]

    /// 构造木卡姆微音律分析报告
    public init(
        modalID: String,
        commaSumTotal: Int,
        isClosed53CommaOctave: Bool,
        scaleDegreesCents8: [Double],
        microtonalDeviationsCents8: [Double],
        speakingFrequenciesHz8: [Double],
        neutralMicrotoneDegreeCount: Int,
        seyirContourDegrees16: [Int]
    ) {
        self.modalID = modalID
        self.commaSumTotal = commaSumTotal
        self.isClosed53CommaOctave = isClosed53CommaOctave
        self.scaleDegreesCents8 = scaleDegreesCents8
        self.microtonalDeviationsCents8 = microtonalDeviationsCents8
        self.speakingFrequenciesHz8 = speakingFrequenciesHz8
        self.neutralMicrotoneDegreeCount = neutralMicrotoneDegreeCount
        self.seyirContourDegrees16 = seyirContourDegrees16
    }
}

/// 【职责说明】：收录 24 套阿拉伯木卡姆（Maqam）、土耳其 53-Comma 古典木卡姆（Makam）与波斯古典 Dastgah/Avaz 权威档案，提供 53 霍尔德音差音分求解、中性音统计与 Seyir 旋律轨迹生成引擎。
/// 【设计模式】：中东与波斯微音律档案与求解门面（Middle Eastern & Persian Modal Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性数值求解规范。
public enum ArabicMaqamTurkishMakamAndPersianDastgahAtlas {
    /// 1 霍尔德音差（Holdrian Comma）精确音分值 = 1200 / 53 ≈ 22.641509434 cents
    public static let holdrianCommaCents: Double = 1200.0 / 53.0

    /// 24 套阿拉伯 Maqam、土耳其 53-Comma Makam 与波斯 Dastgah 档案全集（MQM-01 .. MQM-24）
    public static let all24MiddleEasternModes: [MiddleEasternModalEntry] = [
        MiddleEasternModalEntry(
            id: "MQM-01",
            modalTitle: "Maqam Rast",
            tradition: .arabicMaqam,
            lowerJinsName: "Jins Rast (5-note)",
            upperJinsName: "Jins Upper Rast",
            holdrianCommaSteps7: [9, 8, 5, 9, 9, 8, 5],
            dominantDegreeIndex: 4,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Foundation pillar of Arabic music featuring luminous 385-cent neutral third and seventh."
        ),
        MiddleEasternModalEntry(
            id: "MQM-02",
            modalTitle: "Maqam Bayati",
            tradition: .arabicMaqam,
            lowerJinsName: "Jins Bayati",
            upperJinsName: "Jins Nahawand",
            holdrianCommaSteps7: [7, 6, 9, 9, 4, 9, 9],
            dominantDegreeIndex: 3,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Soulful neutral second (158 cents) opening into tender minor-inflected upper tetrachord."
        ),
        MiddleEasternModalEntry(
            id: "MQM-03",
            modalTitle: "Maqam Hijaz",
            tradition: .arabicMaqam,
            lowerJinsName: "Jins Hijaz",
            upperJinsName: "Jins Nahawand",
            holdrianCommaSteps7: [5, 12, 5, 9, 4, 9, 9],
            dominantDegreeIndex: 3,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Iconic 12-comma (272-cent) augmented second framed by tight 5-comma leading steps."
        ),
        MiddleEasternModalEntry(
            id: "MQM-04",
            modalTitle: "Maqam Saba",
            tradition: .arabicMaqam,
            lowerJinsName: "Jins Saba",
            upperJinsName: "Jins Hijaz on 3rd",
            holdrianCommaSteps7: [7, 6, 5, 13, 4, 9, 9],
            dominantDegreeIndex: 2,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Deeply poignant diminished-fourth gravity anchored by overlapping Saba and Hijaz ajnas."
        ),
        MiddleEasternModalEntry(
            id: "MQM-05",
            modalTitle: "Maqam Nahawand",
            tradition: .arabicMaqam,
            lowerJinsName: "Jins Nahawand",
            upperJinsName: "Jins Hijaz",
            holdrianCommaSteps7: [9, 4, 9, 9, 5, 12, 5],
            dominantDegreeIndex: 4,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Lyrical harmonic-minor silhouette widely shared across Levant and Egyptian orchestral repertoire."
        ),
        MiddleEasternModalEntry(
            id: "MQM-06",
            modalTitle: "Maqam Kurd",
            tradition: .arabicMaqam,
            lowerJinsName: "Jins Kurd",
            upperJinsName: "Jins Nahawand",
            holdrianCommaSteps7: [4, 9, 9, 9, 4, 9, 9],
            dominantDegreeIndex: 3,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Phrygian-colored stepwise descent with crisp 4-comma (91-cent) limma second."
        ),
        MiddleEasternModalEntry(
            id: "MQM-07",
            modalTitle: "Maqam Sikah",
            tradition: .arabicMaqam,
            lowerJinsName: "Jins Sikah (3-note)",
            upperJinsName: "Jins Upper Rast",
            holdrianCommaSteps7: [7, 8, 9, 7, 8, 9, 5],
            dominantDegreeIndex: 2,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Rooted directly on a half-flat neutral tonic with asymmetrical three-note lower cell."
        ),
        MiddleEasternModalEntry(
            id: "MQM-08",
            modalTitle: "Maqam Huzam",
            tradition: .arabicMaqam,
            lowerJinsName: "Jins Sikah",
            upperJinsName: "Jins Hijaz on 3rd",
            holdrianCommaSteps7: [7, 8, 5, 12, 5, 9, 7],
            dominantDegreeIndex: 2,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Ecstatic bridal mode pairing Sikah neutral tonic with luminous Hijaz upper peak."
        ),
        MiddleEasternModalEntry(
            id: "MQM-09",
            modalTitle: "Maqam Ajam",
            tradition: .arabicMaqam,
            lowerJinsName: "Jins Ajam",
            upperJinsName: "Jins Upper Ajam",
            holdrianCommaSteps7: [9, 9, 4, 9, 9, 9, 4],
            dominantDegreeIndex: 4,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Bright Pythagorean major silhouette with pure 9-comma (204-cent) whole tones."
        ),
        MiddleEasternModalEntry(
            id: "MQM-10",
            modalTitle: "Makam Ussak",
            tradition: .turkishMakam53Comma,
            lowerJinsName: "Ussak Dortlusu (8-5-9)",
            upperJinsName: "Buselik Beslisi",
            holdrianCommaSteps7: [8, 5, 9, 9, 4, 9, 9],
            dominantDegreeIndex: 3,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Ottoman Mevlevi signature featuring 8-comma Kucuk Mucenneb (181 c) on Segah degree."
        ),
        MiddleEasternModalEntry(
            id: "MQM-11",
            modalTitle: "Makam Huseyni",
            tradition: .turkishMakam53Comma,
            lowerJinsName: "Huseyni Beslisi",
            upperJinsName: "Ussak Dortlusu",
            holdrianCommaSteps7: [8, 5, 9, 9, 8, 5, 9],
            dominantDegreeIndex: 4,
            seyirDirection: .bidirectionalIniciCikici,
            modalCharacterNote: "Symmetrical 53-comma pastoral makam hovering serenely around the fifth degree (Huseyni)."
        ),
        MiddleEasternModalEntry(
            id: "MQM-12",
            modalTitle: "Makam Hicazkar",
            tradition: .turkishMakam53Comma,
            lowerJinsName: "Hicaz Dortlusu",
            upperJinsName: "Hicaz Beslisi",
            holdrianCommaSteps7: [5, 12, 5, 9, 5, 12, 5],
            dominantDegreeIndex: 4,
            seyirDirection: .descendingInici,
            modalCharacterNote: "Regal descending Istanbul court makam with twin 12-comma augmented seconds."
        ),
        MiddleEasternModalEntry(
            id: "MQM-13",
            modalTitle: "Makam Nihavend",
            tradition: .turkishMakam53Comma,
            lowerJinsName: "Buselik Beslisi",
            upperJinsName: "Hicaz Dortlusu",
            holdrianCommaSteps7: [9, 4, 9, 9, 5, 12, 5],
            dominantDegreeIndex: 4,
            seyirDirection: .bidirectionalIniciCikici,
            modalCharacterNote: "Transposed Buselik on Rast pitch combining Baroque-like minor poise with Ottoman ornament."
        ),
        MiddleEasternModalEntry(
            id: "MQM-14",
            modalTitle: "Makam Segah",
            tradition: .turkishMakam53Comma,
            lowerJinsName: "Segah Dortlusu",
            upperJinsName: "Hicaz Dortlusu",
            holdrianCommaSteps7: [5, 9, 8, 9, 5, 12, 5],
            dominantDegreeIndex: 2,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Devotional Sufi makam opening with 5-comma Bakiye step from Segah to Cargah."
        ),
        MiddleEasternModalEntry(
            id: "MQM-15",
            modalTitle: "Makam Nikriz",
            tradition: .turkishMakam53Comma,
            lowerJinsName: "Nikriz Beslisi",
            upperJinsName: "Rast Dortlusu",
            holdrianCommaSteps7: [9, 5, 12, 5, 9, 8, 5],
            dominantDegreeIndex: 4,
            seyirDirection: .bidirectionalIniciCikici,
            modalCharacterNote: "Dramatic lower Nikriz pentachord (9-5-12-5) crowned by bright Rast tetrachord."
        ),
        MiddleEasternModalEntry(
            id: "MQM-16",
            modalTitle: "Makam Karcigar",
            tradition: .turkishMakam53Comma,
            lowerJinsName: "Ussak Dortlusu",
            upperJinsName: "Hicaz Beslisi",
            holdrianCommaSteps7: [8, 5, 9, 5, 12, 5, 9],
            dominantDegreeIndex: 3,
            seyirDirection: .bidirectionalIniciCikici,
            modalCharacterNote: "Intense synthesis uniting introspective Ussak lower fourth with fiery Hicaz fifth."
        ),
        MiddleEasternModalEntry(
            id: "MQM-17",
            modalTitle: "Dastgah-e Shur",
            tradition: .persianDastgahRadif,
            lowerJinsName: "Shur Tetrachord (Koron 2nd)",
            upperJinsName: "Shahnaz Upper Branch",
            holdrianCommaSteps7: [6, 7, 9, 9, 4, 9, 9],
            dominantDegreeIndex: 3,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Mother of the Persian Radif featuring tender Koron second (136 c) and contemplative Shahnaz peak."
        ),
        MiddleEasternModalEntry(
            id: "MQM-18",
            modalTitle: "Dastgah-e Mahur",
            tradition: .persianDastgahRadif,
            lowerJinsName: "Mahur Major Tetrachord",
            upperJinsName: "Delkash Modulatory Branch",
            holdrianCommaSteps7: [9, 9, 4, 9, 9, 9, 4],
            dominantDegreeIndex: 4,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Majestic Persian court Dastgah opening in pure major before visiting microtonal Delkash."
        ),
        MiddleEasternModalEntry(
            id: "MQM-19",
            modalTitle: "Dastgah-e Homayun",
            tradition: .persianDastgahRadif,
            lowerJinsName: "Homayun Koron-Augmented",
            upperJinsName: "Bidad Upper Tetrachord",
            holdrianCommaSteps7: [6, 11, 5, 9, 4, 9, 9],
            dominantDegreeIndex: 3,
            seyirDirection: .bidirectionalIniciCikici,
            modalCharacterNote: "Noble melancholic Iranian scale blending 6-comma Koron second with 11-comma expressive leap."
        ),
        MiddleEasternModalEntry(
            id: "MQM-20",
            modalTitle: "Dastgah-e Chahargah",
            tradition: .persianDastgahRadif,
            lowerJinsName: "Chahargah Lower Cell",
            upperJinsName: "Zabol & Mokhalef Branch",
            holdrianCommaSteps7: [6, 11, 5, 9, 6, 11, 5],
            dominantDegreeIndex: 4,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Heroic symmetrical Persian Dastgah famed for crystalline Koron-Sori martial rhythms."
        ),
        MiddleEasternModalEntry(
            id: "MQM-21",
            modalTitle: "Dastgah-e Segah (Persian)",
            tradition: .persianDastgahRadif,
            lowerJinsName: "Segah Neutral Triad",
            upperJinsName: "Mokhalef Peak",
            holdrianCommaSteps7: [7, 8, 9, 7, 8, 9, 5],
            dominantDegreeIndex: 2,
            seyirDirection: .ascendingCikici,
            modalCharacterNote: "Ethereal neutral-third modality spanning Zabol, Muye, and soaring Mokhalef climaxes."
        ),
        MiddleEasternModalEntry(
            id: "MQM-22",
            modalTitle: "Dastgah-e Nava",
            tradition: .persianDastgahRadif,
            lowerJinsName: "Nava Minor-Neutral",
            upperJinsName: "Nahoft Branch",
            holdrianCommaSteps7: [8, 5, 9, 9, 5, 8, 9],
            dominantDegreeIndex: 3,
            seyirDirection: .bidirectionalIniciCikici,
            modalCharacterNote: "Serene philosophical Persian Dastgah prized by master Setar improvisers for subtle phrasing."
        ),
        MiddleEasternModalEntry(
            id: "MQM-23",
            modalTitle: "Avaz-e Esfahan",
            tradition: .persianDastgahRadif,
            lowerJinsName: "Esfahan Minor-Leading",
            upperJinsName: "Oshshaq Branch",
            holdrianCommaSteps7: [9, 4, 9, 9, 6, 11, 5],
            dominantDegreeIndex: 3,
            seyirDirection: .bidirectionalIniciCikici,
            modalCharacterNote: "Poetic derivative of Homayun with luminous raised Koron-seventh leading into tonic."
        ),
        MiddleEasternModalEntry(
            id: "MQM-24",
            modalTitle: "Avaz-e Dashti",
            tradition: .persianDastgahRadif,
            lowerJinsName: "Dashti Floating Fifth",
            upperJinsName: "Gilaki Folk Peak",
            holdrianCommaSteps7: [6, 7, 9, 9, 6, 7, 9],
            dominantDegreeIndex: 4,
            seyirDirection: .descendingInici,
            modalCharacterNote: "Caspian highland lyric Avaz suspended on fluctuating fifth before sighing down to tonic."
        )
    ]

    /// 求解指定木卡姆/达斯特加赫的 8 级 53-Comma 音分表、相对 12-TET 微音偏移、发声频率与 16 步 Seyir 旋律音阶轨迹
    public static func analyzeModalEntry(
        entry: MiddleEasternModalEntry,
        tonicFrequencyHz: Double = 293.6648
    ) -> MiddleEasternModalAnalysisReport {
        let tonicHz = min(880.0, max(110.0, tonicFrequencyHz))
        let commaSum = entry.holdrianCommaSteps7.reduce(0, +)
        let isClosed = (commaSum == 53)

        var cents8: [Double] = [0.0]
        var devs8: [Double] = [0.0]
        var freqs8: [Double] = [tonicHz]
        var neutralCount = 0
        var accCommas = 0

        for step in entry.holdrianCommaSteps7 {
            accCommas += step
            let c = Double(accCommas) * holdrianCommaCents
            cents8.append(c)
            let nearest12Tet = (c / 100.0).rounded() * 100.0
            let dev = c - nearest12Tet
            devs8.append(dev)
            if abs(dev) >= 18.0 && abs(dev) <= 65.0 {
                neutralCount += 1
            }
            freqs8.append(tonicHz * pow(2.0, c / 1200.0))
        }

        // 依据传统 Seyir 方向与属音 Güçlü 轴编译 16 步特征旋律音级轨迹
        let dom = min(5, max(2, entry.dominantDegreeIndex))
        let contour16: [Int]
        switch entry.seyirDirection {
        case .ascendingCikici:
            contour16 = [0, 1, 2, dom, dom - 1, dom, dom + 1, dom + 2, 7, dom + 1, dom, 3, 2, 1, 2, 0]
        case .descendingInici:
            contour16 = [7, 6, 5, dom, 6, 7, 5, dom, dom - 1, dom, 3, 2, 3, 2, 1, 0]
        case .bidirectionalIniciCikici:
            contour16 = [dom, dom - 1, dom, dom + 1, 7, dom + 1, dom, 2, 3, dom, 3, 2, 1, 2, 1, 0]
        }

        return MiddleEasternModalAnalysisReport(
            modalID: entry.id,
            commaSumTotal: commaSum,
            isClosed53CommaOctave: isClosed,
            scaleDegreesCents8: cents8,
            microtonalDeviationsCents8: devs8,
            speakingFrequenciesHz8: freqs8,
            neutralMicrotoneDegreeCount: neutralCount,
            seyirContourDegrees16: contour16
        )
    }
}
