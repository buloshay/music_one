import Foundation

/// 【职责说明】：标识印度斯坦古典音乐十大巴特坎德母音阶（10 Bhatkhande Thaats），作为 24 支拉格（Raga）的音阶分类纲领。
/// 【设计模式】：北印度拉格母音阶分类枚举（Bhatkhande Thaat Enumeration）。
/// 【设计原则】：遵循开闭原则（OCP）与纯英文界面规范。
public enum HindustaniBhatkhandeThaat: String, CaseIterable, Identifiable, Sendable {
    /// 毕拉瓦尔（自然大调原型）
    case bilawal = "Bilawal"
    /// 卡利扬（利底亚增四度 Tivra Ma 原型）
    case kalyan = "Kalyan"
    /// 卡玛吉（混合利底亚降七度原型）
    case khamaj = "Khamaj"
    /// 拜拉夫（降二度、降六度黎明神圣音阶）
    case bhairav = "Bhairav"
    /// 普尔维（降二、增四、降六黄昏沉思音阶）
    case purvi = "Purvi"
    /// 马尔瓦（降二、增四、自然六无五度黄昏音阶）
    case marwa = "Marwa"
    /// 卡菲（多利亚降三、降七民间与夜曲音阶）
    case kafi = "Kafi"
    /// 阿萨瓦里（自然小调原型）
    case asavari = "Asavari"
    /// 拜拉维（弗里吉亚全降音阶，终曲之母）
    case bhairavi = "Bhairavi"
    /// 托迪（降二、降三、增四、降六晨间高贵音阶）
    case todi = "Todi"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：标识北印度拉格对应的 24 小时八更时辰（Prahar Time-of-Day Cycle），建立声学调式与昼夜节律的对应关系。
/// 【设计模式】：昼夜时辰枚举策略（Prahar Circadian Watch）。
/// 【设计原则】：保持纯值语义，支持按当前时刻推荐拉格。
public enum HindustaniPraharWatch: String, CaseIterable, Identifiable, Sendable {
    /// 黎明破晓（04:00-07:00）
    case dawnSandhiprakash = "Dawn (04:00-07:00)"
    /// 上午晨光（07:00-10:00）
    case morningPratah = "Morning (07:00-10:00)"
    /// 正午烈日（10:00-13:00）
    case lateMorningMadhyahna = "Late Morning (10:00-13:00)"
    /// 午后沉静（13:00-16:00）
    case afternoonAparahna = "Afternoon (13:00-16:00)"
    /// 黄昏薄暮（16:00-19:00）
    case duskSandhiprakash = "Dusk (16:00-19:00)"
    /// 初夜华灯（19:00-22:00）
    case eveningPurvaRatri = "Evening (19:00-22:00)"
    /// 深夜静谧（22:00-01:00）
    case midnightNisheeth = "Midnight (22:00-01:00)"
    /// 凌晨幽冥（01:00-04:00）
    case preDawnAparaRatri = "Pre-Dawn (01:00-04:00)"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述单支北印度古典拉格（Raga）的 22-Shruti 精确微音律索引、上下行音阶（Aroha/Avaroha）不对称结构、主音/副主音（Vadi/Samvadi）与时辰属性。
/// 【设计模式】：不可变拉格档案值对象（Immutable Hindustani Raga Entry）。
/// 【设计原则】：严格遵循 22-Shruti 索引边界（0..21），确保每次纯律频率求值精确无越界。
public struct HindustaniRagaArchiveEntry: Identifiable, Sendable {
    /// 档案唯一编码（RAG-01 .. RAG-24）
    public let id: String
    /// 拉格英文标准名
    public let ragaName: String
    /// 所属巴特坎德母音阶 Thaat
    public let thaat: HindustaniBhatkhandeThaat
    /// 传统演奏时辰 Prahar
    public let prahar: HindustaniPraharWatch
    /// 上行音阶（Aroha）22-Shruti 索引数组（0=Sa .. 21=Tivra Ni）
    public let arohaShrutiIndices: [Int]
    /// 下行音阶（Avaroha）22-Shruti 索引数组（含 22=高八度 Sa）
    public let avarohaShrutiIndices: [Int]
    /// 瓦迪主轴音（Vadi）在 22-Shruti 中的索引
    public let vadiShrutiIndex: Int
    /// 萨姆瓦迪副轴音（Samvadi）在 22-Shruti 中的索引
    public let samvadiShrutiIndex: Int
    /// 纯英文情感（Rasa）与声学特征简评
    public let rasaDescription: String

    /// 构造单支北印度古典拉格计量档案
    public init(
        id: String,
        ragaName: String,
        thaat: HindustaniBhatkhandeThaat,
        prahar: HindustaniPraharWatch,
        arohaShrutiIndices: [Int],
        avarohaShrutiIndices: [Int],
        vadiShrutiIndex: Int,
        samvadiShrutiIndex: Int,
        rasaDescription: String
    ) {
        self.id = id
        self.ragaName = ragaName
        self.thaat = thaat
        self.prahar = prahar
        self.arohaShrutiIndices = arohaShrutiIndices
        self.avarohaShrutiIndices = avarohaShrutiIndices
        self.vadiShrutiIndex = vadiShrutiIndex
        self.samvadiShrutiIndex = samvadiShrutiIndex
        self.rasaDescription = rasaDescription
    }
}

/// 【职责说明】：描述单套北印度古典塔拉（Hindustani Tala）的拍数（Matras）、小节划分（Vibhag）、重拍（Tali）与空拍（Khali）拓扑及塔布拉鼓语（Theka Bols）。
/// 【设计模式】：北印度塔拉节奏循环值对象（Hindustani Tala Cycle Entry）。
/// 【设计原则】：保持纯不可变值语义，确保 Vibhag 划分之和严格等于总拍数 Matras。
public struct HindustaniTalaCycleEntry: Identifiable, Sendable {
    /// 塔拉唯一编码（HTL-01 .. HTL-12）
    public let id: String
    /// 塔拉英文标准名（如 "Teentaal (16)", "Rupak (7)"）
    public let talaName: String
    /// 循环总拍数 Matras
    public let totalMatras: Int
    /// Vibhag 小节拍数划分（例如 Teentaal = [4, 4, 4, 4]，Jhaptaal = [2, 3, 2, 3]）
    public let vibhagPartition: [Int]
    /// Tali 拍手重拍起始拍号（1-based，Sam 恒为 1，Rupak 例外以 Khali 开篇）
    public let taliBeatNumbers1Based: [Int]
    /// Khali 挥手空拍起始拍号（1-based）
    public let khaliBeatNumbers1Based: [Int]
    /// 经典塔布拉鼓语 Theka Bols 数组
    public let thekaBols: [String]

    /// 构造北印度塔拉循环档案
    public init(
        id: String,
        talaName: String,
        totalMatras: Int,
        vibhagPartition: [Int],
        taliBeatNumbers1Based: [Int],
        khaliBeatNumbers1Based: [Int],
        thekaBols: [String]
    ) {
        self.id = id
        self.talaName = talaName
        self.totalMatras = totalMatras
        self.vibhagPartition = vibhagPartition
        self.taliBeatNumbers1Based = taliBeatNumbers1Based
        self.khaliBeatNumbers1Based = khaliBeatNumbers1Based
        self.thekaBols = thekaBols
    }
}

/// 【职责说明】：汇总指定拉格在 22-Shruti 纯律系统下的精确音分表、Vadi/Samvadi 五度/四度协和跨度及上下行对称性诊断。
/// 【设计模式】：拉格微音律求解只读快照（Immutable Raga Shruti Report）。
/// 【设计原则】：遵循单一职责原则（SRP），将 22-Shruti 映射与声学协和度验证统一打包输出。
public struct HindustaniRagaShrutiReport: Sendable {
    /// 对应的拉格编号
    public let ragaID: String
    /// 上行音阶（Aroha）精确 22-Shruti 音分数组
    public let arohaCents: [Double]
    /// 下行音阶（Avaroha）精确 22-Shruti 音分数组
    public let avarohaCents: [Double]
    /// 上行音阶相对 Sa 基准频率的精确 Hz 数组
    public let arohaFrequenciesHz: [Double]
    /// Vadi 与 Samvadi 之间的精确纯律音程（音分，传统严格接近纯四度 498 c 或纯五度 702 c）
    public let vadiSamvadiAxisCents: Double
    /// 上下行音阶是否为非对称 Vakra/Audav-Sampurna 结构
    public let hasAsymmetricArohaAvaroha: Bool
    /// 上行音数（Audav=5, Shadav=6, Sampurna=7）英文分类标签
    public let jatiClassificationLabel: String

    /// 构造拉格 22-Shruti 分析报告
    public init(
        ragaID: String,
        arohaCents: [Double],
        avarohaCents: [Double],
        arohaFrequenciesHz: [Double],
        vadiSamvadiAxisCents: Double,
        hasAsymmetricArohaAvaroha: Bool,
        jatiClassificationLabel: String
    ) {
        self.ragaID = ragaID
        self.arohaCents = arohaCents
        self.avarohaCents = avarohaCents
        self.arohaFrequenciesHz = arohaFrequenciesHz
        self.vadiSamvadiAxisCents = vadiSamvadiAxisCents
        self.hasAsymmetricArohaAvaroha = hasAsymmetricArohaAvaroha
        self.jatiClassificationLabel = jatiClassificationLabel
    }
}

/// 【职责说明】：收录经典 22-Shruti 纯律比值表、24 支北印度古典拉格（覆盖全部 10 大 Thaat）与 12 套古典塔拉鼓语循环，提供 22-Shruti 频率求解与 Tala 重音矩阵编译引擎。
/// 【设计模式】：北印度拉格与塔拉求解门面（Hindustani Raga & Tala Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性数值求解规范。
public enum RagaThaatAndHindustaniTalaEngine {
    /// 经典 22-Shruti 精确纯律比值表（索引 0..21，含 22=高八度 2/1）
    public static let twentyTwoShrutiRatios: [(name: String, num: Double, den: Double)] = [
        ("Sa (Shadja)", 1, 1),
        ("r1 (Ati-Komal Re)", 256, 243),
        ("r2 (Komal Re)", 16, 15),
        ("R1 (Shuddha Re Low)", 10, 9),
        ("R2 (Shuddha Re High)", 9, 8),
        ("g1 (Ati-Komal Ga)", 32, 27),
        ("g2 (Komal Ga)", 6, 5),
        ("G1 (Shuddha Ga)", 5, 4),
        ("G2 (Tivra Ga)", 81, 64),
        ("m1 (Shuddha Ma)", 4, 3),
        ("m2 (Tivra-Shuddha Ma)", 27, 20),
        ("M1 (Tivra Ma)", 45, 32),
        ("M2 (Tivratara Ma)", 729, 512),
        ("Pa (Pancham)", 3, 2),
        ("d1 (Ati-Komal Dha)", 128, 81),
        ("d2 (Komal Dha)", 8, 5),
        ("D1 (Shuddha Dha Low)", 5, 3),
        ("D2 (Shuddha Dha High)", 27, 16),
        ("n1 (Ati-Komal Ni)", 16, 9),
        ("n2 (Komal Ni)", 9, 5),
        ("N1 (Shuddha Ni)", 15, 8),
        ("N2 (Tivra Ni)", 243, 128)
    ]

    /// 24 支北印度古典拉格档案全集（RAG-01 .. RAG-24，横跨全部 10 大 Bhatkhande Thaat）
    public static let all24HindustaniRagas: [HindustaniRagaArchiveEntry] = [
        HindustaniRagaArchiveEntry(
            id: "RAG-01", ragaName: "Raga Yaman", thaat: .kalyan, prahar: .eveningPurvaRatri,
            arohaShrutiIndices: [0, 4, 8, 12, 13, 17, 21], avarohaShrutiIndices: [22, 21, 17, 13, 12, 8, 4, 0],
            vadiShrutiIndex: 8, samvadiShrutiIndex: 21,
            rasaDescription: "Serene evening sovereign built on luminous Tivra Ma (729/512) and radiant Ga-Ni axis."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-02", ragaName: "Raga Bhairav", thaat: .bhairav, prahar: .dawnSandhiprakash,
            arohaShrutiIndices: [0, 1, 7, 9, 13, 14, 20], avarohaShrutiIndices: [22, 20, 14, 13, 9, 7, 1, 0],
            vadiShrutiIndex: 14, samvadiShrutiIndex: 1,
            rasaDescription: "Majestic dawn raga with slow oscillating Andolan on ultra-flat Ati-Komal Re and Dha."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-03", ragaName: "Raga Bhairavi", thaat: .bhairavi, prahar: .morningPratah,
            arohaShrutiIndices: [0, 2, 6, 9, 13, 15, 19], avarohaShrutiIndices: [22, 19, 15, 13, 9, 6, 2, 0],
            vadiShrutiIndex: 9, samvadiShrutiIndex: 0,
            rasaDescription: "Compassionate devotional finale raga embracing all four Komal flat degrees."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-04", ragaName: "Raga Miyan ki Todi", thaat: .todi, prahar: .lateMorningMadhyahna,
            arohaShrutiIndices: [0, 1, 5, 12, 13, 14, 21], avarohaShrutiIndices: [22, 21, 14, 13, 12, 5, 1, 0],
            vadiShrutiIndex: 14, samvadiShrutiIndex: 5,
            rasaDescription: "Intense late-morning pathos contrasting Ati-Komal Re/Ga with piercing sharp Ma."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-05", ragaName: "Raga Darbari Kanada", thaat: .asavari, prahar: .midnightNisheeth,
            arohaShrutiIndices: [0, 4, 5, 9, 13, 14, 18], avarohaShrutiIndices: [22, 18, 14, 13, 9, 5, 4, 0],
            vadiShrutiIndex: 4, samvadiShrutiIndex: 13,
            rasaDescription: "Tansen's grave midnight imperial court raga defined by deep slow vibrato on Ati-Komal Ga."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-06", ragaName: "Raga Malkauns", thaat: .bhairavi, prahar: .midnightNisheeth,
            arohaShrutiIndices: [0, 6, 9, 15, 19], avarohaShrutiIndices: [22, 19, 15, 9, 6, 0],
            vadiShrutiIndex: 9, samvadiShrutiIndex: 0,
            rasaDescription: "Hypnotic pentatonic midnight raga omitting Re and Pa to cultivate serene gravitas."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-07", ragaName: "Raga Bageshri", thaat: .kafi, prahar: .midnightNisheeth,
            arohaShrutiIndices: [0, 6, 9, 16, 18], avarohaShrutiIndices: [22, 18, 16, 13, 9, 6, 4, 0],
            vadiShrutiIndex: 9, samvadiShrutiIndex: 0,
            rasaDescription: "Longing romantic night raga ascending pentatonically before revealing Pa and Re in descent."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-08", ragaName: "Raga Marwa", thaat: .marwa, prahar: .duskSandhiprakash,
            arohaShrutiIndices: [0, 1, 7, 11, 16, 20], avarohaShrutiIndices: [22, 20, 16, 11, 7, 1, 0],
            vadiShrutiIndex: 1, samvadiShrutiIndex: 16,
            rasaDescription: "Restless twilight hexatonic raga omitting Pa and hovering perpetually above Sa."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-09", ragaName: "Raga Purvi", thaat: .purvi, prahar: .duskSandhiprakash,
            arohaShrutiIndices: [0, 1, 7, 11, 13, 14, 20], avarohaShrutiIndices: [22, 20, 14, 13, 11, 9, 7, 1, 0],
            vadiShrutiIndex: 7, samvadiShrutiIndex: 20,
            rasaDescription: "Deep sunset contemplation utilizing both sharp and natural fourths in descent."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-10", ragaName: "Raga Bihag", thaat: .bilawal, prahar: .eveningPurvaRatri,
            arohaShrutiIndices: [0, 7, 9, 13, 20], avarohaShrutiIndices: [22, 20, 16, 13, 11, 7, 9, 7, 4, 0],
            vadiShrutiIndex: 7, samvadiShrutiIndex: 20,
            rasaDescription: "Graceful night raga pairing bright pentatonic ascent with subtle chromatic Tivra Ma turn."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-11", ragaName: "Raga Desh", thaat: .khamaj, prahar: .eveningPurvaRatri,
            arohaShrutiIndices: [0, 4, 9, 13, 20], avarohaShrutiIndices: [22, 18, 16, 13, 9, 7, 4, 0],
            vadiShrutiIndex: 4, samvadiShrutiIndex: 13,
            rasaDescription: "Monsoon-scented lyrical raga ascending with Shuddha Ni and descending with Komal Ni."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-12", ragaName: "Raga Bhupali", thaat: .kalyan, prahar: .eveningPurvaRatri,
            arohaShrutiIndices: [0, 4, 7, 13, 17], avarohaShrutiIndices: [22, 17, 13, 7, 4, 0],
            vadiShrutiIndex: 7, samvadiShrutiIndex: 17,
            rasaDescription: "Pure major pentatonic serenity omitting Ma and Ni for crystalline consonant clarity."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-13", ragaName: "Raga Durga", thaat: .bilawal, prahar: .eveningPurvaRatri,
            arohaShrutiIndices: [0, 4, 9, 13, 16], avarohaShrutiIndices: [22, 16, 13, 9, 4, 0],
            vadiShrutiIndex: 9, samvadiShrutiIndex: 0,
            rasaDescription: "Heroic fourth-centered pentatonic raga omitting both Ga and Ni."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-14", ragaName: "Raga Hamsadhwani", thaat: .bilawal, prahar: .eveningPurvaRatri,
            arohaShrutiIndices: [0, 4, 7, 13, 20], avarohaShrutiIndices: [22, 20, 13, 7, 4, 0],
            vadiShrutiIndex: 4, samvadiShrutiIndex: 13,
            rasaDescription: "Auspicious joyous pentatonic bridge shared between Karnatak and Hindustani concerts."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-15", ragaName: "Raga Shivaranjani", thaat: .kafi, prahar: .midnightNisheeth,
            arohaShrutiIndices: [0, 4, 6, 13, 16], avarohaShrutiIndices: [22, 16, 13, 6, 4, 0],
            vadiShrutiIndex: 13, samvadiShrutiIndex: 0,
            rasaDescription: "Wistful minor pentatonic silhouette replacing Bhupali's major third with Komal Ga."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-16", ragaName: "Raga Miyan ki Malhar", thaat: .kafi, prahar: .midnightNisheeth,
            arohaShrutiIndices: [0, 4, 9, 13, 16, 18, 20], avarohaShrutiIndices: [22, 18, 13, 9, 5, 9, 4, 0],
            vadiShrutiIndex: 9, samvadiShrutiIndex: 0,
            rasaDescription: "Thunderous monsoon raga using both Nishads and dramatic oscillating Komal Ga glides."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-17", ragaName: "Raga Lalit", thaat: .purvi, prahar: .preDawnAparaRatri,
            arohaShrutiIndices: [0, 1, 7, 9, 11, 14, 20], avarohaShrutiIndices: [22, 20, 14, 11, 9, 7, 1, 0],
            vadiShrutiIndex: 9, samvadiShrutiIndex: 0,
            rasaDescription: "Mystical pre-dawn raga omitting Pa to juxtapose consecutive Shuddha Ma and Tivra Ma."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-18", ragaName: "Raga Madhuvanti", thaat: .todi, prahar: .afternoonAparahna,
            arohaShrutiIndices: [0, 6, 11, 13, 20], avarohaShrutiIndices: [22, 20, 16, 13, 11, 6, 4, 0],
            vadiShrutiIndex: 13, samvadiShrutiIndex: 0,
            rasaDescription: "Honeyed late-afternoon raga contrasting Komal Ga with luminous sharp Ma and natural Ni."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-19", ragaName: "Raga Multani", thaat: .todi, prahar: .afternoonAparahna,
            arohaShrutiIndices: [0, 5, 12, 13, 21], avarohaShrutiIndices: [22, 21, 14, 13, 12, 5, 1, 0],
            vadiShrutiIndex: 13, samvadiShrutiIndex: 0,
            rasaDescription: "Yearning afternoon raga leaping directly from Sa to Komal Ga and sharp Tivra Ma."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-20", ragaName: "Raga Shree", thaat: .purvi, prahar: .duskSandhiprakash,
            arohaShrutiIndices: [0, 1, 11, 13, 20], avarohaShrutiIndices: [22, 20, 14, 13, 11, 7, 1, 0],
            vadiShrutiIndex: 1, samvadiShrutiIndex: 13,
            rasaDescription: "Solemn archaic twilight raga defined by dramatic Re-to-Pa direct microtonal slides."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-21", ragaName: "Raga Bhimpalasi", thaat: .kafi, prahar: .afternoonAparahna,
            arohaShrutiIndices: [0, 6, 9, 13, 18], avarohaShrutiIndices: [22, 18, 16, 13, 9, 6, 4, 0],
            vadiShrutiIndex: 9, samvadiShrutiIndex: 0,
            rasaDescription: "Tender sunlit afternoon raga ascending via pentatonic backbone and descending heptatonically."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-22", ragaName: "Raga Jaunpuri", thaat: .asavari, prahar: .lateMorningMadhyahna,
            arohaShrutiIndices: [0, 4, 9, 13, 15, 18], avarohaShrutiIndices: [22, 18, 15, 13, 9, 6, 4, 0],
            vadiShrutiIndex: 15, samvadiShrutiIndex: 6,
            rasaDescription: "Noble late-morning raga skipping Ga in ascent to spotlight Komal Dha prominence."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-23", ragaName: "Raga Alhaiya Bilawal", thaat: .bilawal, prahar: .morningPratah,
            arohaShrutiIndices: [0, 4, 7, 13, 16, 20], avarohaShrutiIndices: [22, 20, 16, 18, 16, 13, 9, 7, 4, 0],
            vadiShrutiIndex: 16, samvadiShrutiIndex: 7,
            rasaDescription: "Radiant morning major raga graced by a delicate touch of Komal Ni in descending phrases."
        ),
        HindustaniRagaArchiveEntry(
            id: "RAG-24", ragaName: "Raga Khamaj", thaat: .khamaj, prahar: .eveningPurvaRatri,
            arohaShrutiIndices: [0, 7, 9, 13, 16, 20], avarohaShrutiIndices: [22, 18, 16, 13, 9, 7, 4, 0],
            vadiShrutiIndex: 7, samvadiShrutiIndex: 20,
            rasaDescription: "Playful romantic light-classical raga pairing Shuddha Ni ascent with Komal Ni descent."
        )
    ]

    /// 12 套北印度古典塔拉（Hindustani Talas）循环全集（HTL-01 .. HTL-12）
    public static let all12HindustaniTalas: [HindustaniTalaCycleEntry] = [
        HindustaniTalaCycleEntry(
            id: "HTL-01", talaName: "Teentaal (16 Matras)", totalMatras: 16,
            vibhagPartition: [4, 4, 4, 4], taliBeatNumbers1Based: [1, 5, 13], khaliBeatNumbers1Based: [9],
            thekaBols: ["Dha", "Dhin", "Dhin", "Dha", "Dha", "Dhin", "Dhin", "Dha", "Dha", "Tin", "Tin", "Ta", "Ta", "Dhin", "Dhin", "Dha"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-02", talaName: "Ektaal (12 Matras)", totalMatras: 12,
            vibhagPartition: [2, 2, 2, 2, 2, 2], taliBeatNumbers1Based: [1, 5, 9, 11], khaliBeatNumbers1Based: [3, 7],
            thekaBols: ["Dhin", "Dhin", "Dhage", "Tirakita", "Tu", "Na", "Kat", "Ta", "Dhage", "Tirakita", "Dhin", "Na"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-03", talaName: "Jhaptaal (10 Matras)", totalMatras: 10,
            vibhagPartition: [2, 3, 2, 3], taliBeatNumbers1Based: [1, 3, 8], khaliBeatNumbers1Based: [6],
            thekaBols: ["Dhi", "Na", "Dhi", "Dhi", "Na", "Ti", "Na", "Dhi", "Dhi", "Na"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-04", talaName: "Rupak Taal (7 Matras)", totalMatras: 7,
            vibhagPartition: [3, 2, 2], taliBeatNumbers1Based: [4, 6], khaliBeatNumbers1Based: [1],
            thekaBols: ["Tin", "Tin", "Na", "Dhin", "Na", "Dhin", "Na"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-05", talaName: "Dadra Taal (6 Matras)", totalMatras: 6,
            vibhagPartition: [3, 3], taliBeatNumbers1Based: [1], khaliBeatNumbers1Based: [4],
            thekaBols: ["Dha", "Dhi", "Na", "Dha", "Ti", "Na"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-06", talaName: "Keherwa Taal (8 Matras)", totalMatras: 8,
            vibhagPartition: [4, 4], taliBeatNumbers1Based: [1], khaliBeatNumbers1Based: [5],
            thekaBols: ["Dha", "Ge", "Na", "Ti", "Na", "Ka", "Dhi", "Na"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-07", talaName: "Dhamar Taal (14 Matras)", totalMatras: 14,
            vibhagPartition: [5, 2, 3, 4], taliBeatNumbers1Based: [1, 6, 11], khaliBeatNumbers1Based: [8],
            thekaBols: ["Ka", "Dhi", "Ta", "Dhi", "Ta", "Dha", "-", "Ga", "Ti", "Ta", "Ti", "Ta", "Ta", "-"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-08", talaName: "Deepchandi Taal (14 Matras)", totalMatras: 14,
            vibhagPartition: [3, 4, 3, 4], taliBeatNumbers1Based: [1, 4, 11], khaliBeatNumbers1Based: [8],
            thekaBols: ["Dha", "Dhin", "-", "Dha", "Dha", "Dhin", "-", "Ta", "Tin", "-", "Dha", "Dha", "Dhin", "-"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-09", talaName: "Ada Chautaal (14 Matras)", totalMatras: 14,
            vibhagPartition: [2, 2, 2, 2, 2, 2, 2], taliBeatNumbers1Based: [1, 3, 7, 11], khaliBeatNumbers1Based: [5, 9, 13],
            thekaBols: ["Dhin", "Tirakita", "Dhi", "Na", "Tu", "Na", "Kat", "Ta", "Tirakita", "Dhi", "Na", "Dhi", "Dhi", "Na"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-10", talaName: "Jhumra Taal (14 Matras)", totalMatras: 14,
            vibhagPartition: [3, 4, 3, 4], taliBeatNumbers1Based: [1, 4, 11], khaliBeatNumbers1Based: [8],
            thekaBols: ["Dhin", "Dha", "Tirakita", "Dhin", "Dhin", "Dhage", "Tirakita", "Tin", "Ta", "Tirakita", "Dhin", "Dhin", "Dhage", "Tirakita"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-11", talaName: "Tilwada Taal (16 Matras)", totalMatras: 16,
            vibhagPartition: [4, 4, 4, 4], taliBeatNumbers1Based: [1, 5, 13], khaliBeatNumbers1Based: [9],
            thekaBols: ["Dha", "Tirakita", "Dhin", "Dhin", "Dha", "Dha", "Tin", "Tin", "Ta", "Tirakita", "Dhin", "Dhin", "Dha", "Dha", "Dhin", "Dhin"]
        ),
        HindustaniTalaCycleEntry(
            id: "HTL-12", talaName: "Pancham Sawari (15 Matras)", totalMatras: 15,
            vibhagPartition: [3, 4, 4, 4], taliBeatNumbers1Based: [1, 4, 12], khaliBeatNumbers1Based: [8],
            thekaBols: ["Dhi", "Na", "Dhi", "Dhi", "Kat", "Dhi", "Dhi", "Na", "Dhi", "Na", "Ti", "Na", "Tirakita", "Tu", "Na"]
        )
    ]

    /// 将 22-Shruti 索引（0..22，22 表示高八度 Sa）换算为精确纯律音分
    public static func centsForShrutiIndex(_ index: Int) -> Double {
        if index >= 22 {
            return 1200.0
        }
        let safeIdx = min(21, max(0, index))
        let item = twentyTwoShrutiRatios[safeIdx]
        return 1200.0 * log2(item.num / item.den)
    }

    /// 求解指定拉格在 22-Shruti 纯律系统下的上下行音分、Hz 频率、Vadi/Samvadi 五度/四度轴距与 Jati 音数分类
    public static func analyzeRagaShrutiProfile(
        entry: HindustaniRagaArchiveEntry,
        tonicSaHz: Double = 261.6256
    ) -> HindustaniRagaShrutiReport {
        let sa = min(520.0, max(110.0, tonicSaHz))
        let arohaC = entry.arohaShrutiIndices.map(centsForShrutiIndex)
        let avarohaC = entry.avarohaShrutiIndices.map(centsForShrutiIndex)
        let arohaHz = arohaC.map { sa * pow(2.0, $0 / 1200.0) }

        let vadiC = centsForShrutiIndex(entry.vadiShrutiIndex)
        let samvadiC = centsForShrutiIndex(entry.samvadiShrutiIndex)
        var rawAxis = abs(samvadiC - vadiC)
        if rawAxis > 600.0 {
            rawAxis = 1200.0 - rawAxis
        }
        let axisCents = 1200.0 - rawAxis > 750.0 ? rawAxis : (1200.0 - rawAxis)

        let arohaSet = Set(entry.arohaShrutiIndices)
        let avarohaSet = Set(entry.avarohaShrutiIndices.filter { $0 < 22 })
        let asymmetric = (arohaSet != avarohaSet)

        func jatiWord(_ count: Int) -> String {
            switch count {
            case 5: return "Audav"
            case 6: return "Shadav"
            default: return "Sampurna"
            }
        }
        let jatiLabel = "\(jatiWord(arohaSet.count))-\(jatiWord(avarohaSet.count))"

        return HindustaniRagaShrutiReport(
            ragaID: entry.id,
            arohaCents: arohaC,
            avarohaCents: avarohaC,
            arohaFrequenciesHz: arohaHz,
            vadiSamvadiAxisCents: axisCents,
            hasAsymmetricArohaAvaroha: asymmetric,
            jatiClassificationLabel: jatiLabel
        )
    }
}
