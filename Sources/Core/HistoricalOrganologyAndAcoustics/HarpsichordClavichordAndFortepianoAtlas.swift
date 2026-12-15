import Foundation

/// 【职责说明】：标识历史键盘乐器击弦/拨弦机械家族（佛兰德斯与法式羽管键琴、德式击弦古钢琴、早期维也纳与英式古钢琴及现代双擒纵音乐会三角钢琴）。
/// 【设计模式】：历史键盘机械家族枚举（Historical Keyboard Action Family）。
/// 【设计原则】：遵循开闭原则（OCP）与纯英文界面规范。
public enum HistoricalKeyboardActionFamily: String, CaseIterable, Identifiable, Sendable {
    /// 羽管键琴（鸟羽或德林树脂拨片拨弦，无触键力度但有音栓耦合）
    case pluckedHarpsichord = "Plucked Harpsichord"
    /// 击弦古钢琴（黄铜切音片直接顶弦，支持 Bebung 揉弦微音高调制）
    case tangentClavichord = "Tangent Clavichord"
    /// 维也纳式轻型跳脱擒纵古钢琴（Prellmechanik，鹿皮小槌快速回弹）
    case vienneseFortepiano = "Viennese Fortepiano"
    /// 英式/早期意大利顶杆式古钢琴（Cristofori / Broadwood 重型击弦机）
    case englishGrandFortepiano = "English Grand Fortepiano"
    /// 现代埃拉尔双擒纵铸铁板交叉弦音乐会三角钢琴
    case modernDoubleEscapementGrand = "Modern Double-Escapement Grand"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：标识历史键盘琴弦冶金材料（锻铁丝、黄铜丝、红铜丝与现代高碳弹簧钢丝），提供密度、杨氏模量与抗拉断强度计量。
/// 【设计模式】：琴弦冶金物理属性策略枚举（Historical String Metallurgy）。
/// 【设计原则】：遵循单一职责原则（SRP），将材料力学常数与琴弦张力求解器分离。
public enum HistoricalStringMetallurgy: String, CaseIterable, Identifiable, Sendable {
    /// 17-18 世纪软锻铁丝（典型抗拉强度 950 MPa，音色清澈银亮）
    case wroughtIronHistorical = "Historical Wrought Iron"
    /// 德式/佛兰德斯黄铜丝（密度高、声速低，适合短弦长低音区）
    case yellowBrassWire = "Yellow Brass Wire"
    /// 低音区红铜丝（极低弹性模量与柔和温暖泛音）
    case redBrassLowBass = "Red Brass Bass Wire"
    /// 现代 Roslau 高碳磷化钢琴钢丝（抗拉强度 2650 MPa）
    case modernHighCarbonSteel = "Modern High-Carbon Steel"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 材料体积密度（kg/m^3）
    public var densityKgPerM3: Double {
        switch self {
        case .wroughtIronHistorical: return 7820.0
        case .yellowBrassWire: return 8480.0
        case .redBrassLowBass: return 8720.0
        case .modernHighCarbonSteel: return 7850.0
        }
    }

    /// 杨氏弹性模量（GPa）
    public var youngsModulusGPa: Double {
        switch self {
        case .wroughtIronHistorical: return 196.0
        case .yellowBrassWire: return 105.0
        case .redBrassLowBass: return 114.0
        case .modernHighCarbonSteel: return 210.0
        }
    }

    /// 工程抗拉断裂极限强度（MPa）
    public var tensileBreakingStressMPa: Double {
        switch self {
        case .wroughtIronHistorical: return 960.0
        case .yellowBrassWire: return 720.0
        case .redBrassLowBass: return 610.0
        case .modernHighCarbonSteel: return 2650.0
        }
    }
}

/// 【职责说明】：描述单台历史键盘乐器博物馆档案的完整弦长缩放（c2 基准弦长）、音域、拨/击弦点比例、音槌质量、参考音高与声学特征。
/// 【设计模式】：不可变历史键盘档案值对象（Immutable Historical Keyboard Entry）。
/// 【设计原则】：遵循值类型不可变性与国际单位制计量原则。
public struct HistoricalKeyboardArchiveEntry: Identifiable, Sendable {
    /// 档案唯一编码（KBD-01 .. KBD-20）
    public let id: String
    /// 乐器英文历史名号
    public let instrumentTitle: String
    /// 制琴大师、城市与制作年份
    public let makerPlaceYear: String
    /// 所属键盘机械家族
    public let actionFamily: HistoricalKeyboardActionFamily
    /// 主音区琴弦冶金材料
    public let primaryWire: HistoricalStringMetallurgy
    /// 中央高音 C5（c2，约 523 Hz）有效弦长（mm，羽管键琴典型 330..365 mm，现代钢琴 390 mm）
    public let c2StringLengthMm: Double
    /// 中央高音 C5 琴弦直径（mm，典型 0.24..0.95 mm）
    public let c2StringDiameterMm: Double
    /// 拨弦点或击弦点距岳山归一化位置 beta（0.08..0.28）
    public let excitationPointBeta: Double
    /// 击弦槌有效等效质量（克；羽管键琴记为 0.4 g 拨片等效阻抗）
    public let hammerEquivalentMassGrams: Double
    /// 历史基准音高 A4（Hz，例如凡尔赛 392 Hz、巴洛克 415 Hz、维也纳 430 Hz、现代 440 Hz）
    public let referencePitchA4Hz: Double
    /// 键数跨度（如 56 键、61 键、88 键、97 键）
    public let keyCount: Int
    /// 纯英文声学与演奏特性注解
    public let historicalAcousticsNote: String

    /// 构造单台历史键盘乐器计量档案
    public init(
        id: String,
        instrumentTitle: String,
        makerPlaceYear: String,
        actionFamily: HistoricalKeyboardActionFamily,
        primaryWire: HistoricalStringMetallurgy,
        c2StringLengthMm: Double,
        c2StringDiameterMm: Double,
        excitationPointBeta: Double,
        hammerEquivalentMassGrams: Double,
        referencePitchA4Hz: Double,
        keyCount: Int,
        historicalAcousticsNote: String
    ) {
        self.id = id
        self.instrumentTitle = instrumentTitle
        self.makerPlaceYear = makerPlaceYear
        self.actionFamily = actionFamily
        self.primaryWire = primaryWire
        self.c2StringLengthMm = c2StringLengthMm
        self.c2StringDiameterMm = c2StringDiameterMm
        self.excitationPointBeta = excitationPointBeta
        self.hammerEquivalentMassGrams = hammerEquivalentMassGrams
        self.referencePitchA4Hz = referencePitchA4Hz
        self.keyCount = keyCount
        self.historicalAcousticsNote = historicalAcousticsNote
    }
}

/// 【职责说明】：汇总历史键盘琴弦张力、断裂应力安全裕度、Fletcher 弯曲刚度非谐系数 B、拨弦/击弦位置梳状谐波包络及击弦古钢琴 Bebung 揉弦音高偏移报告。
/// 【设计模式】：历史键盘物理求解只读快照（Historical Keyboard Physics Report）。
/// 【设计原则】：保持纯值语义，将琴弦张力安全审计与谐波频谱统一封装。
public struct HistoricalKeyboardPhysicsReport: Sendable {
    /// 对应的历史键盘档案编号
    public let instrumentID: String
    /// 目标求值音高频率（Hz）
    public let targetFrequencyHz: Double
    /// 单根琴弦静张力（牛顿，N）
    public let stringTensionNewtons: Double
    /// 琴弦轴向拉应力（MPa）
    public let axialStressMPa: Double
    /// 相对材料抗拉断裂极限的安全系数（理想 1.15 .. 1.80，< 1.0 表示有断弦风险）
    public let breakingStressSafetyFactor: Double
    /// 弯曲刚度非谐系数 B（决定八度拉伸程度）
    public let inharmonicityCoefficientB: Double
    /// 第 8 阶泛音相对理想整数倍频的非谐拉伸量（音分）
    public let eighthPartialStretchCents: Double
    /// 击弦古钢琴 Bebung 按压增力引起的最高揉弦微升音分（其他键盘为 0.0）
    public let clavichordBebungMaxBendCents: Double
    /// 前 16 阶谐波受拨弦/击弦点 beta 调制后的归一化幅值包络
    public let harmonicCombEnvelope16: [Double]
    /// 声学光谱重心（Hz）
    public let spectralCentroidHz: Double

    /// 构造历史键盘物理声学求解报告
    public init(
        instrumentID: String,
        targetFrequencyHz: Double,
        stringTensionNewtons: Double,
        axialStressMPa: Double,
        breakingStressSafetyFactor: Double,
        inharmonicityCoefficientB: Double,
        eighthPartialStretchCents: Double,
        clavichordBebungMaxBendCents: Double,
        harmonicCombEnvelope16: [Double],
        spectralCentroidHz: Double
    ) {
        self.instrumentID = instrumentID
        self.targetFrequencyHz = targetFrequencyHz
        self.stringTensionNewtons = stringTensionNewtons
        self.axialStressMPa = axialStressMPa
        self.breakingStressSafetyFactor = breakingStressSafetyFactor
        self.inharmonicityCoefficientB = inharmonicityCoefficientB
        self.eighthPartialStretchCents = eighthPartialStretchCents
        self.clavichordBebungMaxBendCents = clavichordBebungMaxBendCents
        self.harmonicCombEnvelope16 = harmonicCombEnvelope16
        self.spectralCentroidHz = spectralCentroidHz
    }
}

/// 【职责说明】：收录 20 台西方音乐史标志性羽管键琴、击弦古钢琴、维也纳/英式古钢琴与音乐会三角钢琴档案，并提供琴弦张力断裂安全系数、非谐度 B、拨弦点梳状谱与 Bebung 揉弦求解引擎。
/// 【设计模式】：历史键盘声学档案与物理求解门面（Historical Keyboard Organology Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性数值求解规范。
public enum HarpsichordClavichordAndFortepianoAtlas {
    /// 20 台历史键盘博物馆计量档案全集（KBD-01 .. KBD-20）
    public static let all20HistoricalKeyboards: [HistoricalKeyboardArchiveEntry] = [
        HistoricalKeyboardArchiveEntry(
            id: "KBD-01",
            instrumentTitle: "Antwerp Single-Manual Transposer",
            makerPlaceYear: "Ioannes Ruckers, Antwerp 1624",
            actionFamily: .pluckedHarpsichord,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 356.0,
            c2StringDiameterMm: 0.28,
            excitationPointBeta: 0.24,
            hammerEquivalentMassGrams: 0.4,
            referencePitchA4Hz: 415.0,
            keyCount: 45,
            historicalAcousticsNote: "Short-scaled Flemish iron stringing with thick spruce soundboard yielding warm vocal fundamentals."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-02",
            instrumentTitle: "Grand Ravalement Double-Manual",
            makerPlaceYear: "Pascal Taskin, Paris 1769",
            actionFamily: .pluckedHarpsichord,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 352.0,
            c2StringDiameterMm: 0.27,
            excitationPointBeta: 0.19,
            hammerEquivalentMassGrams: 0.4,
            referencePitchA4Hz: 392.0,
            keyCount: 61,
            historicalAcousticsNote: "French peau de buffle soft leather register paired with silvery 8-foot and 4-foot brass choir."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-03",
            instrumentTitle: "Versailles Court Double",
            makerPlaceYear: "Francois-Etienne Blanchet, Paris 1746",
            actionFamily: .pluckedHarpsichord,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 354.0,
            c2StringDiameterMm: 0.27,
            excitationPointBeta: 0.21,
            hammerEquivalentMassGrams: 0.4,
            referencePitchA4Hz: 392.0,
            keyCount: 61,
            historicalAcousticsNote: "Low French chamber pitch A=392 Hz creates lush low-tension resonance and singing sustain."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-04",
            instrumentTitle: "Brandenburg Concert Double",
            makerPlaceYear: "Michael Mietke, Berlin 1705",
            actionFamily: .pluckedHarpsichord,
            primaryWire: .yellowBrassWire,
            c2StringLengthMm: 325.0,
            c2StringDiameterMm: 0.30,
            excitationPointBeta: 0.16,
            hammerEquivalentMassGrams: 0.4,
            referencePitchA4Hz: 415.0,
            keyCount: 58,
            historicalAcousticsNote: "Brass-scaled Thuringian-Prussian instrument inspiring J.S. Bach's Fifth Brandenburg Concerto cadenza."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-05",
            instrumentTitle: "Italian Cypress Inner-Outer",
            makerPlaceYear: "Giovanni Battista Giusti, Lucca 1681",
            actionFamily: .pluckedHarpsichord,
            primaryWire: .yellowBrassWire,
            c2StringLengthMm: 292.0,
            c2StringDiameterMm: 0.31,
            excitationPointBeta: 0.14,
            hammerEquivalentMassGrams: 0.4,
            referencePitchA4Hz: 440.0,
            keyCount: 50,
            historicalAcousticsNote: "Ultra-light cypress case and close plucking point deliver explosive percussive continuo attack."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-06",
            instrumentTitle: "Hamburg 16-Foot Triple-Manual",
            makerPlaceYear: "Hieronymus Albrecht Hass, Hamburg 1740",
            actionFamily: .pluckedHarpsichord,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 364.0,
            c2StringDiameterMm: 0.29,
            excitationPointBeta: 0.18,
            hammerEquivalentMassGrams: 0.4,
            referencePitchA4Hz: 415.0,
            keyCount: 63,
            historicalAcousticsNote: "Monumental North German disposition featuring 16-foot, two 8-foot, 4-foot, and 2-foot choirs."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-07",
            instrumentTitle: "Unfretted Empfindsamkeit Clavichord",
            makerPlaceYear: "Christian Gottlob Hubert, Ansbach 1772",
            actionFamily: .tangentClavichord,
            primaryWire: .yellowBrassWire,
            c2StringLengthMm: 278.0,
            c2StringDiameterMm: 0.29,
            excitationPointBeta: 0.11,
            hammerEquivalentMassGrams: 1.2,
            referencePitchA4Hz: 415.0,
            keyCount: 56,
            historicalAcousticsNote: "Direct brass tangent contact permits expressive Bebung pitch vibrato up to 24 cents."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-08",
            instrumentTitle: "Hamburg Large Unfretted Clavichord",
            makerPlaceYear: "Johann Adolf Hass, Hamburg 1767",
            actionFamily: .tangentClavichord,
            primaryWire: .yellowBrassWire,
            c2StringLengthMm: 288.0,
            c2StringDiameterMm: 0.31,
            excitationPointBeta: 0.12,
            hammerEquivalentMassGrams: 1.4,
            referencePitchA4Hz: 415.0,
            keyCount: 61,
            historicalAcousticsNote: "C.P.E. Bach's preferred intimate solo instrument with 4-foot octave strings in the bass."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-09",
            instrumentTitle: "Swedish Long-Scale Clavichord",
            makerPlaceYear: "Pehr Lindholm, Stockholm 1794",
            actionFamily: .tangentClavichord,
            primaryWire: .redBrassLowBass,
            c2StringLengthMm: 304.0,
            c2StringDiameterMm: 0.33,
            excitationPointBeta: 0.13,
            hammerEquivalentMassGrams: 1.5,
            referencePitchA4Hz: 428.0,
            keyCount: 66,
            historicalAcousticsNote: "Extended diagonal soundboard yielding unusually generous dynamic range for a clavichord."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-10",
            instrumentTitle: "Medici Gravicembalo col Piano e Forte",
            makerPlaceYear: "Bartolomeo Cristofori, Florence 1720",
            actionFamily: .englishGrandFortepiano,
            primaryWire: .yellowBrassWire,
            c2StringLengthMm: 298.0,
            c2StringDiameterMm: 0.38,
            excitationPointBeta: 0.13,
            hammerEquivalentMassGrams: 2.2,
            referencePitchA4Hz: 415.0,
            keyCount: 54,
            historicalAcousticsNote: "Hollow rolled-parchment hammers and original escapement hopper inventing dynamic piano acoustics."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-11",
            instrumentTitle: "Sanssouci Royal Fortepiano",
            makerPlaceYear: "Gottfried Silbermann, Freiberg 1746",
            actionFamily: .englishGrandFortepiano,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 326.0,
            c2StringDiameterMm: 0.42,
            excitationPointBeta: 0.125,
            hammerEquivalentMassGrams: 2.8,
            referencePitchA4Hz: 415.0,
            keyCount: 61,
            historicalAcousticsNote: "Refined Cristofori action praised by J.S. Bach during his 1747 Musical Offering visit to Potsdam."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-12",
            instrumentTitle: "Augsburg Prellzungenmechanik Grand",
            makerPlaceYear: "Johann Andreas Stein, Augsburg 1784",
            actionFamily: .vienneseFortepiano,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 318.0,
            c2StringDiameterMm: 0.44,
            excitationPointBeta: 0.12,
            hammerEquivalentMassGrams: 1.9,
            referencePitchA4Hz: 430.0,
            keyCount: 61,
            historicalAcousticsNote: "Featherweight hollow pearwood hammers with crisp spring-pawl escapement adored by Mozart."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-13",
            instrumentTitle: "Vienna Concert Fortepiano",
            makerPlaceYear: "Anton Walter, Vienna 1795",
            actionFamily: .vienneseFortepiano,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 324.0,
            c2StringDiameterMm: 0.46,
            excitationPointBeta: 0.118,
            hammerEquivalentMassGrams: 2.6,
            referencePitchA4Hz: 430.0,
            keyCount: 61,
            historicalAcousticsNote: "Added backcheck and heavier deer-leather hammers delivering dramatic Viennese forte contrast."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-14",
            instrumentTitle: "Beethoven 6-Octave Grand",
            makerPlaceYear: "John Broadwood & Sons, London 1817",
            actionFamily: .englishGrandFortepiano,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 342.0,
            c2StringDiameterMm: 0.56,
            excitationPointBeta: 0.122,
            hammerEquivalentMassGrams: 4.8,
            referencePitchA4Hz: 433.0,
            keyCount: 73,
            historicalAcousticsNote: "Triple-strung English grand action with split damper pedal offering deep orchestral sonority."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-15",
            instrumentTitle: "Romantic Viennese 6.5-Octave Grand",
            makerPlaceYear: "Conrad Graf, Vienna 1826",
            actionFamily: .vienneseFortepiano,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 336.0,
            c2StringDiameterMm: 0.54,
            excitationPointBeta: 0.12,
            hammerEquivalentMassGrams: 4.1,
            referencePitchA4Hz: 435.0,
            keyCount: 78,
            historicalAcousticsNote: "Multi-layered leather hammers with moderator and una corda pedals favored by Clara Schumann."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-16",
            instrumentTitle: "Parisian Salon Straight-Strung Grand",
            makerPlaceYear: "Ignace Pleyel, Paris 1845",
            actionFamily: .englishGrandFortepiano,
            primaryWire: .wroughtIronHistorical,
            c2StringLengthMm: 350.0,
            c2StringDiameterMm: 0.64,
            excitationPointBeta: 0.125,
            hammerEquivalentMassGrams: 5.5,
            referencePitchA4Hz: 435.0,
            keyCount: 82,
            historicalAcousticsNote: "Chopin's intimate Parisian salon grand with luminous parallel-strung register transparency."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-17",
            instrumentTitle: "Double-Escapement Concert Grand",
            makerPlaceYear: "Sebastien Erard, Paris 1838",
            actionFamily: .modernDoubleEscapementGrand,
            primaryWire: .modernHighCarbonSteel,
            c2StringLengthMm: 365.0,
            c2StringDiameterMm: 0.78,
            excitationPointBeta: 0.125,
            hammerEquivalentMassGrams: 6.8,
            referencePitchA4Hz: 435.0,
            keyCount: 85,
            historicalAcousticsNote: "Pioneering repetition lever action enabling rapid Lisztian repeated notes without full key release."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-18",
            instrumentTitle: "Centennial Overstrung Concert D",
            makerPlaceYear: "Steinway & Sons, New York 1884",
            actionFamily: .modernDoubleEscapementGrand,
            primaryWire: .modernHighCarbonSteel,
            c2StringLengthMm: 388.0,
            c2StringDiameterMm: 0.92,
            excitationPointBeta: 0.125,
            hammerEquivalentMassGrams: 8.6,
            referencePitchA4Hz: 440.0,
            keyCount: 88,
            historicalAcousticsNote: "One-piece cast-iron cupola plate, fan-shaped overstringing, and duplex scale aliquot shimmer."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-19",
            instrumentTitle: "Model 290 Imperial 97-Key Grand",
            makerPlaceYear: "Bosendorfer, Vienna 1909",
            actionFamily: .modernDoubleEscapementGrand,
            primaryWire: .modernHighCarbonSteel,
            c2StringLengthMm: 392.0,
            c2StringDiameterMm: 0.94,
            excitationPointBeta: 0.126,
            hammerEquivalentMassGrams: 8.9,
            referencePitchA4Hz: 442.0,
            keyCount: 97,
            historicalAcousticsNote: "Spruce-rimmed acoustic case and sub-contra C0 extra keys enriching sympathetic bass aura."
        ),
        HistoricalKeyboardArchiveEntry(
            id: "KBD-20",
            instrumentTitle: "Modern Symphonic F308 Concert Grand",
            makerPlaceYear: "Fazioli, Sacile 2004",
            actionFamily: .modernDoubleEscapementGrand,
            primaryWire: .modernHighCarbonSteel,
            c2StringLengthMm: 398.0,
            c2StringDiameterMm: 0.95,
            excitationPointBeta: 0.124,
            hammerEquivalentMassGrams: 8.4,
            referencePitchA4Hz: 442.0,
            keyCount: 88,
            historicalAcousticsNote: "Val di Fiemme red spruce soundboard and 3.08 m length minimizing low-register inharmonicity."
        )
    ]

    /// 求解指定历史键盘在 C5（c2）或目标八度偏移下的琴弦张力、断弦安全系数、弯曲非谐度 B、拨弦点梳状谐波谱与击弦古钢琴 Bebung 揉弦偏移
    public static func analyzeKeyboardStringPhysics(
        entry: HistoricalKeyboardArchiveEntry,
        pitchShiftSemitones: Double = 0.0,
        bebungFingerForceNewtons: Double = 1.8
    ) -> HistoricalKeyboardPhysicsReport {
        // 以 c2（比 A4 高 3 半音）为基准并施加用户移调
        let c2NominalHz = entry.referencePitchA4Hz * pow(2.0, 3.0 / 12.0)
        let targetHz = c2NominalHz * pow(2.0, pitchShiftSemitones / 12.0)

        let lengthM = max(0.15, entry.c2StringLengthMm * 1e-3)
        let diameterM = max(0.00018, entry.c2StringDiameterMm * 1e-3)
        let radiusM = diameterM * 0.5
        let areaM2 = Double.pi * radiusM * radiusM
        let rho = entry.primaryWire.densityKgPerM3
        let linearDensityMu = rho * areaM2

        // 弦波速 c = 2 * f * L，张力 T = mu * c^2 = 4 * mu * f^2 * L^2
        let waveSpeed = 2.0 * targetHz * lengthM
        let tensionN = linearDensityMu * waveSpeed * waveSpeed
        let stressPa = tensionN / max(1e-12, areaM2)
        let stressMPa = stressPa * 1e-6
        let safetyFactor = entry.primaryWire.tensileBreakingStressMPa / max(1.0, stressMPa)

        // Fletcher 弯曲刚度非谐系数 B = (pi^3 * E * d^4) / (64 * T * L^2)
        let youngsPa = entry.primaryWire.youngsModulusGPa * 1e9
        let d4 = pow(diameterM, 4.0)
        let coeffB = (pow(Double.pi, 3.0) * youngsPa * d4) / max(1e-9, 64.0 * tensionN * lengthM * lengthM)

        // 第 8 阶泛音相对理想 8*f0 的音分拉伸量
        let stretchRatio8 = sqrt(1.0 + coeffB * 64.0)
        let stretchCents8 = 1200.0 * log2(max(1.0, stretchRatio8))

        // 击弦古钢琴（Clavichord）切音片按压增力导致的弦张力升高与 Bebung 揉弦音分
        let bebungCents: Double
        if entry.actionFamily == .tangentClavichord {
            let forceClamped = min(6.0, max(0.0, bebungFingerForceNewtons))
            // 垂直按压弦产生微挠度 y，张力增量 dT/T ≈ (F / (2*T))^2 * (E*A / T) 简化近似
            let slope = forceClamped / max(5.0, 2.0 * tensionN)
            let deltaTRatio = min(0.06, slope * slope * 18.0)
            bebungCents = 1200.0 * log2(sqrt(1.0 + deltaTRatio))
        } else {
            bebungCents = 0.0
        }

        // 计算前 16 阶谐波受拨弦/击弦点 beta 调制的梳状包络（sin(n * pi * beta) / n^p）
        let beta = min(0.45, max(0.05, entry.excitationPointBeta))
        let rolloffExponent: Double
        switch entry.actionFamily {
        case .pluckedHarpsichord: rolloffExponent = 1.15
        case .tangentClavichord: rolloffExponent = 1.25
        case .vienneseFortepiano: rolloffExponent = 1.55
        case .englishGrandFortepiano: rolloffExponent = 1.72
        case .modernDoubleEscapementGrand: rolloffExponent = 1.85
        }

        var env16: [Double] = []
        env16.reserveCapacity(16)
        var weightedFreqSum = 0.0
        var weightSum = 0.0

        for n in 1...16 {
            let nf = Double(n)
            let comb = abs(sin(nf * Double.pi * beta))
            let amp = comb / pow(nf, rolloffExponent)
            env16.append(amp)
        }
        let maxAmp = max(1e-6, env16.max() ?? 1.0)
        env16 = env16.map { $0 / maxAmp }

        for n in 1...16 {
            let nf = Double(n)
            let fn = targetHz * nf * sqrt(1.0 + coeffB * nf * nf)
            weightedFreqSum += fn * env16[n - 1]
            weightSum += env16[n - 1]
        }
        let centroidHz = weightedFreqSum / max(1e-6, weightSum)

        return HistoricalKeyboardPhysicsReport(
            instrumentID: entry.id,
            targetFrequencyHz: targetHz,
            stringTensionNewtons: tensionN,
            axialStressMPa: stressMPa,
            breakingStressSafetyFactor: safetyFactor,
            inharmonicityCoefficientB: coeffB,
            eighthPartialStretchCents: stretchCents8,
            clavichordBebungMaxBendCents: bebungCents,
            harmonicCombEnvelope16: env16,
            spectralCentroidHz: centroidHz
        )
    }
}
