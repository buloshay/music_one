import Foundation

/// 历史键盘击弦与拨弦机械构型枚举。
/// 【职责说明】区分切线古钢琴、羽管键琴拨片、克里斯托福里早期击弦机、维也纳式轻击弦机与艾拉尔双重擒纵现代钢琴机芯。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】单一职责原则（SRP），将不同历史时期的键盘传动比与复奏上限分类封装。
public enum KeyboardActionMechanismType: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 切线古钢琴（Clavichord Tangent，直接顶弦并兼作有效弦长分割点，支持 Bebung 揉弦）。
    case clavichordTangent = "CLAVICHORD_TANGENT"
    /// 法式羽管键琴顶杆拨片（Harpsichord Jack & Crow Quill/Delrin Plectrum，几乎无力度变化）。
    case harpsichordJackQuill = "HARPSICHORD_JACK"
    /// 巴托洛梅奥·克里斯托福里 1700 早期击弦机（带简单擒纵顶杆与薄羊皮空心纸槌）。
    case cristoforiEarlyHammer = "CRISTOFORI_1700"
    /// 维也纳式反装轻击弦机（Prellzungenmechanik，莫扎特时代，键程浅、起音清脆）。
    case viennesePrellzungen = "VIENNESE_PRELLZUNGEN"
    /// 塞巴斯蒂安·艾拉尔 1821 双重擒纵复奏机（Double Escapement，现代音乐会三角琴标准，支持 14 次/秒快速同音连奏）。
    case erardDoubleEscapement = "ERARD_DOUBLE_ESCAPEMENT"

    /// 返回用户界面可读英文机械构型名称。
    public var displayName: String {
        switch self {
        case .clavichordTangent: return "Clavichord Tangent (Bebung)"
        case .harpsichordJackQuill: return "Harpsichord Jack & Quill"
        case .cristoforiEarlyHammer: return "Cristofori 1700 Action"
        case .viennesePrellzungen: return "Viennese Prellzungenmechanik"
        case .erardDoubleEscapement: return "Erard Double-Escapement Grand"
        }
    }

    /// 返回该机械构型可稳定达到的每秒最高单键同音连奏频率（次/秒）。
    public var maxRepetitionRateHz: Double {
        switch self {
        case .clavichordTangent: return 11.0
        case .harpsichordJackQuill: return 12.5
        case .cristoforiEarlyHammer: return 5.5
        case .viennesePrellzungen: return 9.5
        case .erardDoubleEscapement: return 14.5
        }
    }
}

/// 历史键盘乐器物理规格结构体。
/// 【职责说明】记录经典历史钢琴与古键盘的年代、制琴师、键域、机械构型、单弦张力、琴槌/拨片刚度指数及非谐度特征。
/// 【设计模式】不可变值对象（Immutable Value Object）。
/// 【设计原则】开闭原则（OCP），可随时向历史编目追加更多博物馆馆藏乐器。
public struct HistoricalKeyboardActionSpec: Sendable, Equatable, Hashable, Identifiable {
    /// 乐器唯一标识符。
    public let id: String
    /// 英文可读名称。
    public let title: String
    /// 制作年份。
    public let yearBuilt: Int
    /// 制琴大师或工坊名称。
    public let makerName: String
    /// 键盘击弦或拨弦构型。
    public let actionType: KeyboardActionMechanismType
    /// 琴键总数（如 61 键或 88 键）。
    public let keyCount: Int
    /// 中央 C（C4）处单根琴弦张力（牛顿 N）。
    public let middleCStringTensionNewtons: Double
    /// 琴槌毡非线弹性功率指数 $p$（$F = K \delta^p$，现代压制羊毛毡典型 2.4–3.2；羊皮槌约 1.8–2.1）。
    public let hammerFeltStiffnessExponent: Double
    /// 典型键程深度（毫米）。
    public let keyDipMillimeters: Double

    /// 初始化历史键盘乐器规格。
    public init(
        id: String,
        title: String,
        yearBuilt: Int,
        makerName: String,
        actionType: KeyboardActionMechanismType,
        keyCount: Int,
        middleCStringTensionNewtons: Double,
        hammerFeltStiffnessExponent: Double,
        keyDipMillimeters: Double
    ) {
        self.id = id
        self.title = title
        self.yearBuilt = yearBuilt
        self.makerName = makerName
        self.actionType = actionType
        self.keyCount = keyCount
        self.middleCStringTensionNewtons = middleCStringTensionNewtons
        self.hammerFeltStiffnessExponent = hammerFeltStiffnessExponent
        self.keyDipMillimeters = keyDipMillimeters
    }
}

/// 琴槌-琴弦非线性赫兹碰撞与钢琴非谐度评估报告结构体。
/// 【职责说明】报告给定击键速度下琴槌峰值接触力、接触时长（ms）、高频谱滚降截止频率及琴弦刚度非谐系数 $B$。
/// 【设计模式】数据传输对象（DTO）。
/// 【设计原则】单一职责原则（SRP），将碰撞瞬态力学与钢丝弯曲刚度色散分别量化。
public struct HammerStringCollisionAudit: Sendable, Equatable {
    /// 琴槌撞击琴弦瞬时速度（米/秒）。
    public let hammerImpactVelocityMps: Double
    /// 琴槌羊毛毡最大压缩变形量（毫米）。
    public let maxFeltCompressionMm: Double
    /// 峰值击弦法向接触力（牛顿 N）。
    public let peakContactForceNewtons: Double
    /// 琴槌与琴弦的接触持续时间（毫秒，决定高频泛音截断）。
    public let contactDurationMs: Double
    /// 由有限接触时长决定的高频 -6 dB 谱截止频率（Hz）。
    public let spectralBrightnessCutoffHz: Double
    /// 钢琴钢丝弯曲刚度非谐系数 $B$（$f_n = n f_0 \sqrt{1 + B n^2}$）。
    public let stringInharmonicityB: Double

    /// 初始化琴槌碰撞与非谐度评估报告。
    public init(
        hammerImpactVelocityMps: Double,
        maxFeltCompressionMm: Double,
        peakContactForceNewtons: Double,
        contactDurationMs: Double,
        spectralBrightnessCutoffHz: Double,
        stringInharmonicityB: Double
    ) {
        self.hammerImpactVelocityMps = hammerImpactVelocityMps
        self.maxFeltCompressionMm = maxFeltCompressionMm
        self.peakContactForceNewtons = peakContactForceNewtons
        self.contactDurationMs = contactDurationMs
        self.spectralBrightnessCutoffHz = spectralBrightnessCutoffHz
        self.stringInharmonicityB = stringInharmonicityB
    }
}

/// 历史键盘乐器图谱、琴槌赫兹碰撞力学与琴弦非谐度引擎。
/// 【职责说明】编目 10 件 1624–1920 年代表性历史古键盘与音乐会钢琴，实现 Hunt-Crossley / 赫兹幂律琴槌接触时长解算、击键力度-音色亮度非线性映射以及钢丝琴弦 Fletcher 非谐系数 $B$ 与 Railsback 拉伸调律曲线计算。
/// 【设计模式】无状态纯函数乐器物理引擎（Stateless Organology Mechanics Solver）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），无共享可变状态。
public enum HistoricalPianosHarpsichordsAndKeyboardActionMechanicsAtlas: Sendable {
    /// 10 件历史键盘与钢琴发展史核心馆藏标本。
    public static let landmarkKeyboards: [HistoricalKeyboardActionSpec] = [
        HistoricalKeyboardActionSpec(
            id: "ruckers_1624_harpsichord",
            title: "Ioannes Ruckers Double-Manual Harpsichord",
            yearBuilt: 1624,
            makerName: "Ioannes Ruckers (Antwerp)",
            actionType: .harpsichordJackQuill,
            keyCount: 54,
            middleCStringTensionNewtons: 52.0,
            hammerFeltStiffnessExponent: 1.4,
            keyDipMillimeters: 5.5
        ),
        HistoricalKeyboardActionSpec(
            id: "cristofori_1720_fortepiano",
            title: "Bartolomeo Cristofori Gravicembalo col Piano e Forte",
            yearBuilt: 1720,
            makerName: "Bartolomeo Cristofori (Florence)",
            actionType: .cristoforiEarlyHammer,
            keyCount: 54,
            middleCStringTensionNewtons: 68.0,
            hammerFeltStiffnessExponent: 1.85,
            keyDipMillimeters: 6.5
        ),
        HistoricalKeyboardActionSpec(
            id: "taskin_1769_harpsichord",
            title: "Pascal Taskin French Double-Manual Harpsichord",
            yearBuilt: 1769,
            makerName: "Pascal Taskin (Paris)",
            actionType: .harpsichordJackQuill,
            keyCount: 61,
            middleCStringTensionNewtons: 58.0,
            hammerFeltStiffnessExponent: 1.5,
            keyDipMillimeters: 6.0
        ),
        HistoricalKeyboardActionSpec(
            id: "hass_1763_clavichord",
            title: "Hieronymus Albrecht Hass Unfretted Clavichord",
            yearBuilt: 1763,
            makerName: "H. A. Hass (Hamburg)",
            actionType: .clavichordTangent,
            keyCount: 61,
            middleCStringTensionNewtons: 44.0,
            hammerFeltStiffnessExponent: 1.2,
            keyDipMillimeters: 4.5
        ),
        HistoricalKeyboardActionSpec(
            id: "walter_1795_fortepiano",
            title: "Anton Walter Viennese Fortepiano (Mozart Model)",
            yearBuilt: 1795,
            makerName: "Anton Walter (Vienna)",
            actionType: .viennesePrellzungen,
            keyCount: 61,
            middleCStringTensionNewtons: 115.0,
            hammerFeltStiffnessExponent: 2.05,
            keyDipMillimeters: 6.8
        ),
        HistoricalKeyboardActionSpec(
            id: "graf_1826_fortepiano",
            title: "Conrad Graf Viennese Concert Fortepiano (Beethoven)",
            yearBuilt: 1826,
            makerName: "Conrad Graf (Vienna)",
            actionType: .viennesePrellzungen,
            keyCount: 78,
            middleCStringTensionNewtons: 190.0,
            hammerFeltStiffnessExponent: 2.25,
            keyDipMillimeters: 7.8
        ),
        HistoricalKeyboardActionSpec(
            id: "pleyel_1843_grand",
            title: "Ignace Pleyel Romantic Grand (Chopin Model)",
            yearBuilt: 1843,
            makerName: "Pleyel & Cie (Paris)",
            actionType: .erardDoubleEscapement,
            keyCount: 82,
            middleCStringTensionNewtons: 380.0,
            hammerFeltStiffnessExponent: 2.55,
            keyDipMillimeters: 9.0
        ),
        HistoricalKeyboardActionSpec(
            id: "erard_1851_concert",
            title: "Sébastien Érard Exhibition Grand (Liszt Model)",
            yearBuilt: 1851,
            makerName: "Érard (Paris / London)",
            actionType: .erardDoubleEscapement,
            keyCount: 85,
            middleCStringTensionNewtons: 540.0,
            hammerFeltStiffnessExponent: 2.70,
            keyDipMillimeters: 9.6
        ),
        HistoricalKeyboardActionSpec(
            id: "steinway_d_1884",
            title: "Steinway & Sons Model D-274 Concert Grand",
            yearBuilt: 1884,
            makerName: "Steinway & Sons (New York)",
            actionType: .erardDoubleEscapement,
            keyCount: 88,
            middleCStringTensionNewtons: 745.0,
            hammerFeltStiffnessExponent: 2.95,
            keyDipMillimeters: 10.2
        ),
        HistoricalKeyboardActionSpec(
            id: "bosendorfer_290_imperial",
            title: "Bösendorfer 290 Imperial (97-Key Sub-Bass)",
            yearBuilt: 1909,
            makerName: "L. Bösendorfer (Vienna)",
            actionType: .erardDoubleEscapement,
            keyCount: 97,
            middleCStringTensionNewtons: 760.0,
            hammerFeltStiffnessExponent: 2.85,
            keyDipMillimeters: 10.0
        )
    ]

    /// 计算琴槌撞击琴弦的非线性赫兹压缩力学、接触时长、高频亮度截止及钢丝琴弦非谐系数 $B$。
    /// - Parameters:
    ///   - keyboard: 历史键盘乐器规格。
    ///   - keyVelocityNormalized: 演奏者击键归一化力度（0.05 = ppp ... 1.0 = fff）。
    ///   - stringLengthMeters: 目标音琴弦有效振动长度（米，中央 C 约 0.62 m）。
    ///   - stringDiameterMm: 琴弦钢丝直径（毫米，中央 C 约 1.02 mm）。
    /// - Returns: `HammerStringCollisionAudit` 碰撞力学与声学亮度报告。
    public static func evaluateHammerStringCollision(
        keyboard: HistoricalKeyboardActionSpec,
        keyVelocityNormalized: Double,
        stringLengthMeters: Double = 0.62,
        stringDiameterMm: Double = 1.02
    ) -> HammerStringCollisionAudit {
        let velNorm = max(0.05, min(1.0, keyVelocityNormalized))
        // 典型钢琴琴槌撞击速度范围为 0.25 m/s (ppp) 至 4.6 m/s (fff)
        let vImpact = 0.25 + 4.35 * pow(velNorm, 1.35)
        let hammerMassKg = keyboard.actionType == .erardDoubleEscapement ? 0.0085 : 0.0042
        let p = max(1.2, keyboard.hammerFeltStiffnessExponent)
        // 羊毛毡等效刚度系数 K (N / m^p)
        let feltStiffnessK = 4.5e9 * pow(0.001, p - 2.5)

        // 动能 0.5 * m * v^2 = K / (p + 1) * delta_max^(p + 1)
        let kineticEnergy = 0.5 * hammerMassKg * vImpact * vImpact
        let maxCompressionMeters = pow(((p + 1.0) * kineticEnergy) / max(1.0, feltStiffnessK), 1.0 / (p + 1.0))
        let peakForceN = feltStiffnessK * pow(maxCompressionMeters, p)

        // 赫兹接触时长近似 tau_c ≈ 2.94 * delta_max / v_impact（越用力打击，非线性毡越硬，接触越短，音色越亮）
        let contactSeconds = max(0.0006, min(0.0065, 2.94 * maxCompressionMeters / vImpact))
        let brightnessCutoffHz = 0.72 / contactSeconds

        // Fletcher 钢丝琴弦非谐系数：B = (pi^3 * E * d^4) / (64 * T * L^2)
        let steelYoungsModulus = 205.0e9
        let dMeters = max(0.25, stringDiameterMm) * 1e-3
        let lengthM = max(0.05, stringLengthMeters)
        let tensionN = max(25.0, keyboard.middleCStringTensionNewtons)
        let inharmonicityB = (pow(Double.pi, 3.0) * steelYoungsModulus * pow(dMeters, 4.0))
            / (64.0 * tensionN * lengthM * lengthM)

        return HammerStringCollisionAudit(
            hammerImpactVelocityMps: vImpact,
            maxFeltCompressionMm: maxCompressionMeters * 1000.0,
            peakContactForceNewtons: peakForceN,
            contactDurationMs: contactSeconds * 1000.0,
            spectralBrightnessCutoffHz: brightnessCutoffHz,
            stringInharmonicityB: inharmonicityB
        )
    }

    /// 估算现代 88 键音乐会钢琴在指定 MIDI 音符处的 Railsback 拉伸调律曲线偏差（音分，相对纯 12-TET）。
    /// - Parameter midiNoteNumber: 钢琴 MIDI 音符编号（A0 = 21 ... C8 = 108）。
    /// - Returns: 相对理论 12-TET 的经典 Railsback 拉伸音分偏移（低音区负值，高音区正值，最高约 +30 cents）。
    public static func railsbackStretchDeviationCents(midiNoteNumber: Int) -> Double {
        let clamped = Double(max(21, min(108, midiNoteNumber)))
        // 以 A4 (69) 为 0 cents 锚点，按三次非对称多项式逼近经典实测 Railsback 曲线
        let x = (clamped - 60.0) / 36.0 // C4 = 0, C7 = +1, C1 = -1
        if x >= 0.0 {
            return 2.4 * x + 15.5 * x * x * x
        } else {
            return 3.2 * x + 19.0 * x * x * x
        }
    }
}
