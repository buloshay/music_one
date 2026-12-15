import Foundation

/// 【职责说明】：标识世界历史拨弦乐器琴马与共鸣箱结构类型（传统固定木马、西非科拉双排桥马、印度西塔琴抛物线 Jawari 掠射马、日本三味线 Sawari 擦弦槽与鲁特琴低张力面板直连马）。
/// 【设计模式】：拨弦琴马耦合拓扑枚举（Plucked String Bridge Topology）。
/// 【设计原则】：遵循开闭原则（OCP）与纯英文界面规范。
public enum PluckedStringBridgeTopology: String, CaseIterable, Identifiable, Sendable {
    /// 鲁特琴/乌德琴低张力粘贴式木质直连琴马
    case gluedSpruceLuteBridge = "Glued Spruce Lute Bridge"
    /// 西塔琴/维纳琴宽弧面 Jawari 掠射琴马（激发高频非线性泛音涌现）
    case parabolicJawariGrazingBridge = "Parabolic Jawari Grazing Bridge"
    /// 日本三味线/琵琶上山口 Sawari 轻触擦弦槽
    case sawariNutBuzzingSlot = "Sawari Nut Buzzing Slot"
    /// 西非科拉琴（Kora）21 弦双排直立葫芦琴马（同时激发面内与面外极化波）
    case koraBilateralCalabashBridge = "Kora Bilateral Calabash Bridge"
    /// 音乐会踏板竖琴/古筝高张力单向立柱琴马
    case concertHarpSoundboardRib = "Concert Harp Soundboard Rib"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：标识历史拨弦琴弦材质（羊肠弦、蚕丝弦、尼龙碳氟弦、磷青铜缠弦与高碳钢丝），提供线密度与弯曲模量基准。
/// 【设计模式】：拨弦材料物理策略枚举（Plucked String Material Strategy）。
/// 【设计原则】：遵循单一职责原则（SRP），将材料粘弹性阻尼与琴弦物理模型解耦。
public enum PluckedStringMaterialKind: String, CaseIterable, Identifiable, Sendable {
    /// 文艺复兴与巴洛克羊肠弦（高内耗温润衰变、极低非谐度）
    case twistedGut = "Twisted Sheep Gut"
    /// 东亚古筝/古琴/三味线加捻桑蚕丝弦
    case braidedSilk = "Braided Mulberry Silk"
    /// 现代竖琴/科拉/古典吉他尼龙与碳氟单丝
    case nylonFluorocarbon = "Nylon / Fluorocarbon"
    /// 西塔琴/布祖基琴高碳细钢丝
    case thinSpringSteel = "Thin Spring Steel"
    /// 磷青铜缠丝低音弦
    case phosphorBronzeWound = "Phosphor Bronze Wound"

    /// 唯一稳定标识符
    public var id: String { rawValue }

    /// 材料密度（kg/m^3）
    public var densityKgPerM3: Double {
        switch self {
        case .twistedGut: return 1320.0
        case .braidedSilk: return 1350.0
        case .nylonFluorocarbon: return 1150.0
        case .thinSpringSteel: return 7850.0
        case .phosphorBronzeWound: return 8800.0
        }
    }

    /// 弯曲杨氏模量（GPa）
    public var youngsModulusGPa: Double {
        switch self {
        case .twistedGut: return 4.8
        case .braidedSilk: return 7.5
        case .nylonFluorocarbon: return 3.4
        case .thinSpringSteel: return 205.0
        case .phosphorBronzeWound: return 112.0
        }
    }

    /// 材料高频内耗损耗因子 tan(delta)
    public var viscoelasticLossFactor: Double {
        switch self {
        case .twistedGut: return 0.0042
        case .braidedSilk: return 0.0054
        case .nylonFluorocarbon: return 0.0036
        case .thinSpringSteel: return 0.0005
        case .phosphorBronzeWound: return 0.0011
        }
    }
}

/// 【职责说明】：描述单件世界历史拨弦乐器的完整声学几何档案（弦数、有效弦长、基音、琴弦材质、琴马拓扑与掠射曲率参数）。
/// 【设计模式】：不可变历史拨弦乐器档案值对象（Immutable Plucked Organology Entry）。
/// 【设计原则】：遵循值类型不可变性原则与纯英文工程术语规范。
public struct HistoricalPluckedInstrumentEntry: Identifiable, Sendable {
    /// 档案唯一编码（PLK-01 .. PLK-20）
    public let id: String
    /// 乐器英文历史名号
    public let instrumentTitle: String
    /// 地域文化与历史时期
    public let regionAndEra: String
    /// 琴马与共鸣箱结构拓扑
    public let bridgeTopology: PluckedStringBridgeTopology
    /// 主旋律弦材质
    public let stringMaterial: PluckedStringMaterialKind
    /// 总琴弦数（含共鸣弦与低音复弦）
    public let totalStringCount: Int
    /// 主奏弦有效弦长（mm）
    public let scaleLengthMm: Double
    /// 主奏弦标称直径（mm）
    public let nominalStringDiameterMm: Double
    /// 标称参考基频（Hz）
    public let referenceFundamentalHz: Double
    /// Jawari / Sawari 非线性掠射耦合系数（0.0 = 理想清晰硬桥，1.0 = 强烈西塔/三味线擦弦）
    public let grazingBridgeIntensity: Double
    /// 纯英文声学特征简评
    public let organologyNote: String

    /// 构造单件世界历史拨弦乐器档案
    public init(
        id: String,
        instrumentTitle: String,
        regionAndEra: String,
        bridgeTopology: PluckedStringBridgeTopology,
        stringMaterial: PluckedStringMaterialKind,
        totalStringCount: Int,
        scaleLengthMm: Double,
        nominalStringDiameterMm: Double,
        referenceFundamentalHz: Double,
        grazingBridgeIntensity: Double,
        organologyNote: String
    ) {
        self.id = id
        self.instrumentTitle = instrumentTitle
        self.regionAndEra = regionAndEra
        self.bridgeTopology = bridgeTopology
        self.stringMaterial = stringMaterial
        self.totalStringCount = totalStringCount
        self.scaleLengthMm = scaleLengthMm
        self.nominalStringDiameterMm = nominalStringDiameterMm
        self.referenceFundamentalHz = referenceFundamentalHz
        self.grazingBridgeIntensity = grazingBridgeIntensity
        self.organologyNote = organologyNote
    }
}

/// 【职责说明】：汇总拨弦乐器的弦张力、非谐系数 B、双极化（垂直与水平）衰减双斜率、Jawari/Sawari 掠射频谱质心增幅与前 12 阶泛音能量包络。
/// 【设计模式】：拨弦声学求解只读快照（Plucked Organology Physics Report）。
/// 【设计原则】：保持纯值语义，供天文台展示与单元测试验证。
public struct PluckedOrganologyPhysicsReport: Sendable {
    /// 对应的拨弦乐器编号
    public let instrumentID: String
    /// 主弦静张力（N）
    public let stringTensionNewtons: Double
    /// 弯曲刚度非谐系数 B
    public let inharmonicityB: Double
    /// 垂直极化初段快衰减时间常数 T60（秒）
    public let verticalPolarizationT60Sec: Double
    /// 水平极化尾音慢衰减时间常数 T60（秒，形成竖琴与鲁特琴双斜率延音）
    public let horizontalPolarizationT60Sec: Double
    /// Jawari / Sawari 掠射琴马激发的高频泛音质心提升量（Hz）
    public let grazingCentroidLiftHz: Double
    /// 掠射周期包络调制深度（0..1，产生西塔琴与三味线特有的呼吸颤光）
    public let grazingEnvelopeShimmerDepth: Double
    /// 前 12 阶归一化泛音包络
    public let partialEnvelope12: [Double]

    /// 构造拨弦乐器物理求解报告
    public init(
        instrumentID: String,
        stringTensionNewtons: Double,
        inharmonicityB: Double,
        verticalPolarizationT60Sec: Double,
        horizontalPolarizationT60Sec: Double,
        grazingCentroidLiftHz: Double,
        grazingEnvelopeShimmerDepth: Double,
        partialEnvelope12: [Double]
    ) {
        self.instrumentID = instrumentID
        self.stringTensionNewtons = stringTensionNewtons
        self.inharmonicityB = inharmonicityB
        self.verticalPolarizationT60Sec = verticalPolarizationT60Sec
        self.horizontalPolarizationT60Sec = horizontalPolarizationT60Sec
        self.grazingCentroidLiftHz = grazingCentroidLiftHz
        self.grazingEnvelopeShimmerDepth = grazingEnvelopeShimmerDepth
        self.partialEnvelope12 = partialEnvelope12
    }
}

/// 【职责说明】：收录 20 件世界历史拨弦乐器完整计量档案（鲁特琴、西塔琴、科拉琴、古筝、三味线、琵琶、乌德琴、竖琴等），并提供双极化衰减、非谐度与 Jawari/Sawari 掠射频谱增强求解器。
/// 【设计模式】：世界拨弦乐器学档案与声学求解门面（World Plucked Organology Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性数值求解规范。
public enum HistoricalHarpLuteAndSitarOrganologyAtlas {
    /// 20 件世界历史拨弦乐器完整计量档案（PLK-01 .. PLK-20）
    public static let all20PluckedInstruments: [HistoricalPluckedInstrumentEntry] = [
        HistoricalPluckedInstrumentEntry(
            id: "PLK-01",
            instrumentTitle: "Venetian 8-Course Renaissance Lute",
            regionAndEra: "Hans Frei, Bologna c. 1550",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .twistedGut,
            totalStringCount: 15,
            scaleLengthMm: 600.0,
            nominalStringDiameterMm: 0.44,
            referenceFundamentalHz: 392.0,
            grazingBridgeIntensity: 0.04,
            organologyNote: "Ultra-thin spruce belly with rose carving yielding immediate feathery gut bloom."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-02",
            instrumentTitle: "Roman 14-Course Chitarrone Theorbo",
            regionAndEra: "Matteo Sellas, Venice 1638",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .twistedGut,
            totalStringCount: 14,
            scaleLengthMm: 860.0,
            nominalStringDiameterMm: 0.62,
            referenceFundamentalHz: 220.0,
            grazingBridgeIntensity: 0.05,
            organologyNote: "Extended neck diapason bass courses anchor Italian Baroque opera continuo."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-03",
            instrumentTitle: "Double-Action Concert Pedal Harp",
            regionAndEra: "Sebastien Erard, London 1810",
            bridgeTopology: .concertHarpSoundboardRib,
            stringMaterial: .twistedGut,
            totalStringCount: 47,
            scaleLengthMm: 780.0,
            nominalStringDiameterMm: 0.92,
            referenceFundamentalHz: 261.6256,
            grazingBridgeIntensity: 0.02,
            organologyNote: "High-tension perpendicular string-to-soundboard angle generates prominent two-stage decay."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-04",
            instrumentTitle: "Welsh Baroque Triple Harp",
            regionAndEra: "John Richards, Llanrwst 1765",
            bridgeTopology: .concertHarpSoundboardRib,
            stringMaterial: .twistedGut,
            totalStringCount: 98,
            scaleLengthMm: 720.0,
            nominalStringDiameterMm: 0.78,
            referenceFundamentalHz: 293.665,
            grazingBridgeIntensity: 0.03,
            organologyNote: "Three parallel string ranks provide chromatic access and rich sympathetic unison resonance."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-05",
            instrumentTitle: "Mandinka 21-String Kora Bridge-Harp",
            regionAndEra: "Senegambia & Mali Griot Tradition",
            bridgeTopology: .koraBilateralCalabashBridge,
            stringMaterial: .nylonFluorocarbon,
            totalStringCount: 21,
            scaleLengthMm: 640.0,
            nominalStringDiameterMm: 0.72,
            referenceFundamentalHz: 246.94,
            grazingBridgeIntensity: 0.14,
            organologyNote: "Notched upright bridge on cowhide calabash excites coupled dual-plane polystream rhythms."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-06",
            instrumentTitle: "Kharaj-Pancham Concert Sitar",
            regionAndEra: "Rikhi Ram, New Delhi 1962",
            bridgeTopology: .parabolicJawariGrazingBridge,
            stringMaterial: .thinSpringSteel,
            totalStringCount: 20,
            scaleLengthMm: 890.0,
            nominalStringDiameterMm: 0.28,
            referenceFundamentalHz: 146.832,
            grazingBridgeIntensity: 0.92,
            organologyNote: "Carved bone Jawari arc continuously modulates effective string length into vocal formants."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-07",
            instrumentTitle: "Dhrupad Rudra Veena (Bin)",
            regionAndEra: "North Indian Mughal Court Tradition",
            bridgeTopology: .parabolicJawariGrazingBridge,
            stringMaterial: .thinSpringSteel,
            totalStringCount: 7,
            scaleLengthMm: 1020.0,
            nominalStringDiameterMm: 0.36,
            referenceFundamentalHz: 110.0,
            grazingBridgeIntensity: 0.88,
            organologyNote: "Twin large tumbas and wide curved bridge sustain hypnotic low-register meend glides."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-08",
            instrumentTitle: "Tsugaru Futozao Shamisen",
            regionAndEra: "Aomori Prefecture, Japan 1890",
            bridgeTopology: .sawariNutBuzzingSlot,
            stringMaterial: .braidedSilk,
            totalStringCount: 3,
            scaleLengthMm: 790.0,
            nominalStringDiameterMm: 0.85,
            referenceFundamentalHz: 146.832,
            grazingBridgeIntensity: 0.86,
            organologyNote: "Adjustable Azuma-Sawari ridge beneath lowest silk string creates fierce percussive drone buzz."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-09",
            instrumentTitle: "Ikuta-Ryu 13-String Concert Koto",
            regionAndEra: "Kyoto Court Paulownia Tradition",
            bridgeTopology: .concertHarpSoundboardRib,
            stringMaterial: .braidedSilk,
            totalStringCount: 13,
            scaleLengthMm: 1460.0,
            nominalStringDiameterMm: 1.05,
            referenceFundamentalHz: 195.998,
            grazingBridgeIntensity: 0.16,
            organologyNote: "Hollow paulownia longboard with movable ji bridges enabling deep left-hand oshide pitch bends."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-10",
            instrumentTitle: "Tang-Dynasty 4-String Pear Pipa",
            regionAndEra: "Suzhou & Jiangnan Luthiery",
            bridgeTopology: .sawariNutBuzzingSlot,
            stringMaterial: .braidedSilk,
            totalStringCount: 4,
            scaleLengthMm: 720.0,
            nominalStringDiameterMm: 0.65,
            referenceFundamentalHz: 220.0,
            grazingBridgeIntensity: 0.42,
            organologyNote: "High bamboo frets allow dramatic lateral string-twisting percussive whip transients."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-11",
            instrumentTitle: "Baghdad 11-String Arabic Oud",
            regionAndEra: "Munir Bashir / Iraqi School",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .nylonFluorocarbon,
            totalStringCount: 11,
            scaleLengthMm: 615.0,
            nominalStringDiameterMm: 0.68,
            referenceFundamentalHz: 196.0,
            grazingBridgeIntensity: 0.06,
            organologyNote: "Fretless floating-bridge vaulted walnut bowl delivering fluid quarter-tone Maqam inflections."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-12",
            instrumentTitle: "Persian Mulberry Tar (Double-Bowl)",
            regionAndEra: "Yahya Workshop, Isfahan 1912",
            bridgeTopology: .koraBilateralCalabashBridge,
            stringMaterial: .thinSpringSteel,
            totalStringCount: 6,
            scaleLengthMm: 670.0,
            nominalStringDiameterMm: 0.22,
            referenceFundamentalHz: 261.6256,
            grazingBridgeIntensity: 0.34,
            organologyNote: "Figure-eight lambskin membrane transmits crisp plectrum transients with rapid metallic shimmer."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-13",
            instrumentTitle: "Persian Sufi 4-String Setar",
            regionAndEra: "Tehran Classical Radif Tradition",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .thinSpringSteel,
            totalStringCount: 4,
            scaleLengthMm: 655.0,
            nominalStringDiameterMm: 0.20,
            referenceFundamentalHz: 261.6256,
            grazingBridgeIntensity: 0.26,
            organologyNote: "Delicate fingernail-plucked mulberry wood soundboard with intimate silvery harmonic clarity."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-14",
            instrumentTitle: "Anatolian Long-Neck Baglama Saz",
            regionAndEra: "Central Anatolian Ashik Tradition",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .thinSpringSteel,
            totalStringCount: 7,
            scaleLengthMm: 815.0,
            nominalStringDiameterMm: 0.24,
            referenceFundamentalHz: 196.0,
            grazingBridgeIntensity: 0.28,
            organologyNote: "Movable gut-tied frets support 53-comma Turkish Makam microtonal komas."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-15",
            instrumentTitle: "Piraeus 8-String Tetrachordo Bouzouki",
            regionAndEra: "Athens Rebetiko Tradition 1955",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .thinSpringSteel,
            totalStringCount: 8,
            scaleLengthMm: 675.0,
            nominalStringDiameterMm: 0.28,
            referenceFundamentalHz: 293.665,
            grazingBridgeIntensity: 0.18,
            organologyNote: "Paired steel courses and deep staved bowl generate piercing tremolando projection."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-16",
            instrumentTitle: "Prima 3-String Triangular Balalaika",
            regionAndEra: "Vasily Andreyev Reform, St. Petersburg 1888",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .nylonFluorocarbon,
            totalStringCount: 3,
            scaleLengthMm: 435.0,
            nominalStringDiameterMm: 0.58,
            referenceFundamentalHz: 440.0,
            grazingBridgeIntensity: 0.08,
            organologyNote: "Triangular spruce top yields focused bright midrange punch for rapid strumming."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-17",
            instrumentTitle: "Andean 10-String Armadillo Charango",
            regionAndEra: "Potosi & Altiplano Highland Tradition",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .nylonFluorocarbon,
            totalStringCount: 10,
            scaleLengthMm: 370.0,
            nominalStringDiameterMm: 0.52,
            referenceFundamentalHz: 659.255,
            grazingBridgeIntensity: 0.10,
            organologyNote: "Re-entrant five double courses create sparkling high-register rhythmic shimmer."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-18",
            instrumentTitle: "Parisian 5-Course Baroque Guitar",
            regionAndEra: "Rene Voboam, Paris 1641",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .twistedGut,
            totalStringCount: 9,
            scaleLengthMm: 665.0,
            nominalStringDiameterMm: 0.48,
            referenceFundamentalHz: 329.628,
            grazingBridgeIntensity: 0.07,
            organologyNote: "Re-entrant campanella tuning lets adjacent open gut strings ring like tiny bronze bells."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-19",
            instrumentTitle: "Brescian Wire-Strung Renaissance Cittern",
            regionAndEra: "Girolamo Virchi, Brescia 1574",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .phosphorBronzeWound,
            totalStringCount: 10,
            scaleLengthMm: 455.0,
            nominalStringDiameterMm: 0.30,
            referenceFundamentalHz: 329.628,
            grazingBridgeIntensity: 0.15,
            organologyNote: "Flat tapered back and brass/bronze wire courses deliver crisp plectrum chime."
        ),
        HistoricalPluckedInstrumentEntry(
            id: "PLK-20",
            instrumentTitle: "Concert Archlute (Liuto Attiorbato)",
            regionAndEra: "Magnus Tieffenbrucker, Venice 1612",
            bridgeTopology: .gluedSpruceLuteBridge,
            stringMaterial: .twistedGut,
            totalStringCount: 24,
            scaleLengthMm: 665.0,
            nominalStringDiameterMm: 0.46,
            referenceFundamentalHz: 392.0,
            grazingBridgeIntensity: 0.05,
            organologyNote: "Combines treble Renaissance lute agility with extended bass neck for Handel oratorios."
        )
    ]

    /// 求解指定拨弦乐器的弦张力、非谐度 B、垂直/水平双极化衰减时间及 Jawari/Sawari 掠射高频泛音增强
    public static func analyzePluckedOrganology(
        entry: HistoricalPluckedInstrumentEntry,
        overrideGrazingIntensity: Double? = nil
    ) -> PluckedOrganologyPhysicsReport {
        let grazing = min(1.0, max(0.0, overrideGrazingIntensity ?? entry.grazingBridgeIntensity))
        let lenM = max(0.25, entry.scaleLengthMm * 1e-3)
        let diaM = max(0.00016, entry.nominalStringDiameterMm * 1e-3)
        let areaM2 = Double.pi * (diaM * 0.5) * (diaM * 0.5)
        let mu = entry.stringMaterial.densityKgPerM3 * areaM2

        let cWave = 2.0 * entry.referenceFundamentalHz * lenM
        let tensionN = mu * cWave * cWave
        let youngsPa = entry.stringMaterial.youngsModulusGPa * 1e9
        let inharmB = (pow(Double.pi, 3.0) * youngsPa * pow(diaM, 4.0)) / max(1e-9, 64.0 * tensionN * lenM * lenM)

        // 双极化衰减：垂直面板方向声辐射强故衰减快，平行面板方向声阻大故形成持久尾音
        let baseLoss = entry.stringMaterial.viscoelasticLossFactor
        let bridgeRadFactor: Double
        switch entry.bridgeTopology {
        case .gluedSpruceLuteBridge: bridgeRadFactor = 1.15
        case .parabolicJawariGrazingBridge: bridgeRadFactor = 0.78
        case .sawariNutBuzzingSlot: bridgeRadFactor = 1.05
        case .koraBilateralCalabashBridge: bridgeRadFactor = 1.28
        case .concertHarpSoundboardRib: bridgeRadFactor = 0.92
        }

        let verticalT60 = max(0.45, min(6.5, (0.011 / max(0.0008, baseLoss * bridgeRadFactor + 0.0022))))
        let horizontalT60 = verticalT60 * (1.85 + 0.45 * (1.0 - grazing))

        // Jawari / Sawari 抛物线掠射琴马在弦振幅较大时周期性缩短弦长，向第 4..10 阶谐波泵浦高频亮泽能量
        let centroidLiftHz = grazing * (680.0 + 1.45 * entry.referenceFundamentalHz)
        let shimmerDepth = min(0.92, grazing * 0.85)

        var env12: [Double] = []
        env12.reserveCapacity(12)
        for n in 1...12 {
            let nf = Double(n)
            let baseHarm = 1.0 / pow(nf, 1.35)
            // 掠射谐波在 n = 5..8 形成典型西塔琴/三味线泛音共振峰包络
            let formantBell = exp(-0.18 * pow(nf - 6.2, 2.0))
            let amp = baseHarm + grazing * 0.72 * formantBell
            env12.append(amp)
        }
        let maxEnv = max(1e-6, env12.max() ?? 1.0)
        env12 = env12.map { $0 / maxEnv }

        return PluckedOrganologyPhysicsReport(
            instrumentID: entry.id,
            stringTensionNewtons: tensionN,
            inharmonicityB: inharmB,
            verticalPolarizationT60Sec: verticalT60,
            horizontalPolarizationT60Sec: horizontalT60,
            grazingCentroidLiftHz: centroidLiftHz,
            grazingEnvelopeShimmerDepth: shimmerDepth,
            partialEnvelope12: env12
        )
    }
}
