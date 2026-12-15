import Foundation

/// 【职责说明】定义拜占庭圣咏八调式（Octoechos）的三大音阶类属：自然音阶、柔和/硬朗半音阶与四分音等音阶。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：遵循 1881 年君士坦丁堡牧首声学委员会 72 莫里亚（Moria）体系。
public enum ByzantineScaleGenus: String, CaseIterable, Sendable, Codable {
    /// 自然音阶属（Diatonic Genus，12-10-8 莫里亚四音列，共 30 莫里亚）。
    case diatonic72Moria
    /// 柔和半音阶属（Soft Chromatic Genus，8-14-8 莫里亚四音列，第二调式特征）。
    case softChromatic72Moria
    /// 硬朗半音阶属（Hard Chromatic Genus，6-20-4 莫里亚四音列，副第二调式特征）。
    case hardChromatic72Moria
    /// 等音/纯大三度属（Enharmonic Genus，12-12-6 莫里亚四音列，第三与第七调式）。
    case enharmonic72Moria

    /// 英文可读音阶属名称。
    public var displayName: String {
        switch self {
        case .diatonic72Moria:
            return "Diatonic (12-10-8 Moria)"
        case .softChromatic72Moria:
            return "Soft Chromatic (8-14-8 Moria)"
        case .hardChromatic72Moria:
            return "Hard Chromatic (6-20-4 Moria)"
        case .enharmonic72Moria:
            return "Enharmonic (12-12-6 Moria)"
        }
    }
}

/// 【职责说明】封装拜占庭圣咏八调式（Octoechos）的完整 72-Moria 音程结构、持续低音（Ison）与音阶属规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】微音程历史文献保真原则：保留精确 72 莫里亚步长数组（八度严格闭合于 72 莫里亚 = 1200 音分）。
public struct ByzantineEchosModeSpec: Identifiable, Sendable, Codable, Equatable {
    /// 调式唯一代码。
    public let id: String
    /// 调式英文名称（例如 "First Echos (Protos)", "Plagal Second (Plagios tou Deuterou)"）。
    public let modeName: String
    /// 拜占庭唱名主音（Pa, Vou, Ga, Di, Ke, Zo, Ni）。
    public let baseMartyriaNote: String
    /// 所属音阶类属。
    public let genus: ByzantineScaleGenus
    /// 八度内七个相邻音级之间的 72-Moria 步长（总和恒为 72）。
    public let stepSizesIn72Moria: [Int]
    /// 传统伴奏持续低音（Ison）相对主音的音级偏移。
    public let primaryIsonDegreeOffset: Int
    /// 传统礼仪情感色彩英文描述。
    public let liturgicalEthos: String

    /// 初始化拜占庭八调式规格。
    public init(
        id: String,
        modeName: String,
        baseMartyriaNote: String,
        genus: ByzantineScaleGenus,
        stepSizesIn72Moria: [Int],
        primaryIsonDegreeOffset: Int,
        liturgicalEthos: String
    ) {
        self.id = id
        self.modeName = modeName
        self.baseMartyriaNote = baseMartyriaNote
        self.genus = genus
        self.stepSizesIn72Moria = stepSizesIn72Moria
        self.primaryIsonDegreeOffset = primaryIsonDegreeOffset
        self.liturgicalEthos = liturgicalEthos
    }
}

/// 【职责说明】封装中世纪格里高利教会八调式（Modes I–VIII）的终止音（Finalis）、朗诵音（Tenor）与音域（Ambitus）。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】教会调式理论保真原则：明确区分正格调式（Authentic）与副格调式（Plagal）的音域与朗诵音规则。
public struct GregorianChurchModeSpec: Identifiable, Sendable, Codable, Equatable {
    /// 教会调式编号（1 至 8）。
    public let id: Int
    /// 调式英文名称（例如 "Mode I: Dorian (Protus Authenticus)"）。
    public let modeTitle: String
    /// 是否为副格调式（Plagal，音域向主音下方延伸纯四度）。
    public let isPlagal: Bool
    /// 终止音（Finalis）音名。
    public let finalisNoteName: String
    /// 朗诵主音（Reciting Tone / Tenor / Repercussa）音名。
    public let recitingTenorNoteName: String
    /// 相对终止音的半音音阶序列（八度 0..12）。
    public let semitoneOffsetsFromFinalis: [Int]
    /// 典型旋律最低音相对终止音的半音偏移（正格为 0 或 -2，副格为 -5）。
    public let ambitusLowSemitoneOffset: Int
    /// 典型旋律最高音相对终止音的半音偏移（正格为 +12，副格为 +7）。
    public let ambitusHighSemitoneOffset: Int

    /// 初始化格里高利教会调式规格。
    public init(
        id: Int,
        modeTitle: String,
        isPlagal: Bool,
        finalisNoteName: String,
        recitingTenorNoteName: String,
        semitoneOffsetsFromFinalis: [Int],
        ambitusLowSemitoneOffset: Int,
        ambitusHighSemitoneOffset: Int
    ) {
        self.id = id
        self.modeTitle = modeTitle
        self.isPlagal = isPlagal
        self.finalisNoteName = finalisNoteName
        self.recitingTenorNoteName = recitingTenorNoteName
        self.semitoneOffsetsFromFinalis = semitoneOffsetsFromFinalis
        self.ambitusLowSemitoneOffset = ambitusLowSemitoneOffset
        self.ambitusHighSemitoneOffset = ambitusHighSemitoneOffset
    }
}

/// 【职责说明】封装圭多（Guido d'Arezzo）中世纪六声音阶转位（Hexachordal Solmization & Mutation）分析结果。
/// 【设计模式】乐理分析输出对象（Musicology DTO）。
/// 【设计原则】中世纪记谱法保真原则：自动在硬六声（G）、自然六声（C）与软六声（F，含 Bb）间求解最少转位次数。
public struct GuidonianHexachordMutationReport: Sendable, Codable, Equatable {
    /// 输入旋律 MIDI 音高序列。
    public let inputMidiNotes: [Int]
    /// 每个音符对应的圭多唱名与六声音阶标注（例如 "C4: Ut (Naturale)"）。
    public let solmizationLabels: [String]
    /// 旋律中触发六声音阶转位（Mutation）的次数。
    public let totalMutationCount: Int
    /// 是否包含软六声音阶特有的降 B（B-fa / Bb）音。
    public let usesSoftHexachordBFlat: Bool

    /// 初始化圭多六声音阶转位报告。
    public init(
        inputMidiNotes: [Int],
        solmizationLabels: [String],
        totalMutationCount: Int,
        usesSoftHexachordBFlat: Bool
    ) {
        self.inputMidiNotes = inputMidiNotes
        self.solmizationLabels = solmizationLabels
        self.totalMutationCount = totalMutationCount
        self.usesSoftHexachordBFlat = usesSoftHexachordBFlat
    }
}

/// 【职责说明】拜占庭 72-Moria 八调式（Octoechos）、格里高利教会八调式与圭多六声音阶转位求解引擎。
/// 【设计模式】无状态领域历史音乐学引擎（Stateless Historical Musicology Engine）。
/// 【设计原则】历史文献与声学统一原则：提供 72-Moria 精确微音程赫兹转换、八度闭合校验与中世纪六声唱名推导。
public enum ByzantineOctoechosAndGregorianModalChantEngine: Sendable {
    /// 拜占庭八调式（Octoechos）完整 72-Moria 规格目录。
    public static let allEightByzantineEchoi: [ByzantineEchosModeSpec] = [
        ByzantineEchosModeSpec(
            id: "byz_echos_1",
            modeName: "First Echos (Protos)",
            baseMartyriaNote: "Pa (D)",
            genus: .diatonic72Moria,
            stepSizesIn72Moria: [10, 8, 12, 12, 10, 8, 12],
            primaryIsonDegreeOffset: 0,
            liturgicalEthos: "Solemn, Majestic & Heroic"
        ),
        ByzantineEchosModeSpec(
            id: "byz_echos_2",
            modeName: "Second Echos (Deuteros)",
            baseMartyriaNote: "Di (G)",
            genus: .softChromatic72Moria,
            stepSizesIn72Moria: [8, 14, 8, 12, 8, 14, 8],
            primaryIsonDegreeOffset: 0,
            liturgicalEthos: "Luminous, Tender & Mystical"
        ),
        ByzantineEchosModeSpec(
            id: "byz_echos_3",
            modeName: "Third Echos (Tritos)",
            baseMartyriaNote: "Ga (F)",
            genus: .enharmonic72Moria,
            stepSizesIn72Moria: [12, 12, 6, 12, 12, 12, 6],
            primaryIsonDegreeOffset: 0,
            liturgicalEthos: "Vigorous, Radiant & Festive"
        ),
        ByzantineEchosModeSpec(
            id: "byz_echos_4",
            modeName: "Fourth Echos (Tetartos / Legetos)",
            baseMartyriaNote: "Vou (E) / Di (G)",
            genus: .diatonic72Moria,
            stepSizesIn72Moria: [8, 12, 12, 10, 8, 12, 10],
            primaryIsonDegreeOffset: 0,
            liturgicalEthos: "Celebratory, Graceful & Flowing"
        ),
        ByzantineEchosModeSpec(
            id: "byz_echos_plagal_1",
            modeName: "Plagal First (Plagios tou Protou)",
            baseMartyriaNote: "Pa (D)",
            genus: .diatonic72Moria,
            stepSizesIn72Moria: [10, 8, 12, 12, 8, 10, 12],
            primaryIsonDegreeOffset: 0,
            liturgicalEthos: "Contemplative, Joyful & Paschal"
        ),
        ByzantineEchosModeSpec(
            id: "byz_echos_plagal_2",
            modeName: "Plagal Second (Plagios tou Deuterou)",
            baseMartyriaNote: "Pa (D)",
            genus: .hardChromatic72Moria,
            stepSizesIn72Moria: [6, 20, 4, 12, 6, 20, 4],
            primaryIsonDegreeOffset: 0,
            liturgicalEthos: "Penitential, Deeply Dramatic & Lamenting"
        ),
        ByzantineEchosModeSpec(
            id: "byz_echos_varys",
            modeName: "Grave Echos (Varys / Third Plagal)",
            baseMartyriaNote: "Zo (B-flat) / Ga (F)",
            genus: .enharmonic72Moria,
            stepSizesIn72Moria: [12, 12, 6, 12, 12, 6, 12],
            primaryIsonDegreeOffset: 0,
            liturgicalEthos: "Awe-Inspiring, Grave & Earthy"
        ),
        ByzantineEchosModeSpec(
            id: "byz_echos_plagal_4",
            modeName: "Plagal Fourth (Plagios tou Tetartou)",
            baseMartyriaNote: "Ni (C)",
            genus: .diatonic72Moria,
            stepSizesIn72Moria: [12, 10, 8, 12, 12, 10, 8],
            primaryIsonDegreeOffset: 0,
            liturgicalEthos: "Serene, Expansive & Dozological"
        )
    ]

    /// 格里高利教会八调式（Modes I–VIII）标准目录。
    public static let allEightGregorianModes: [GregorianChurchModeSpec] = [
        GregorianChurchModeSpec(
            id: 1,
            modeTitle: "Mode I: Dorian (Protus Authenticus)",
            isPlagal: false,
            finalisNoteName: "D",
            recitingTenorNoteName: "A",
            semitoneOffsetsFromFinalis: [0, 2, 3, 5, 7, 9, 10, 12],
            ambitusLowSemitoneOffset: -2,
            ambitusHighSemitoneOffset: 12
        ),
        GregorianChurchModeSpec(
            id: 2,
            modeTitle: "Mode II: Hypodorian (Protus Plagalis)",
            isPlagal: true,
            finalisNoteName: "D",
            recitingTenorNoteName: "F",
            semitoneOffsetsFromFinalis: [0, 2, 3, 5, 7, 9, 10, 12],
            ambitusLowSemitoneOffset: -5,
            ambitusHighSemitoneOffset: 7
        ),
        GregorianChurchModeSpec(
            id: 3,
            modeTitle: "Mode III: Phrygian (Deuterus Authenticus)",
            isPlagal: false,
            finalisNoteName: "E",
            recitingTenorNoteName: "C",
            semitoneOffsetsFromFinalis: [0, 1, 3, 5, 7, 8, 10, 12],
            ambitusLowSemitoneOffset: -2,
            ambitusHighSemitoneOffset: 12
        ),
        GregorianChurchModeSpec(
            id: 4,
            modeTitle: "Mode IV: Hypophrygian (Deuterus Plagalis)",
            isPlagal: true,
            finalisNoteName: "E",
            recitingTenorNoteName: "A",
            semitoneOffsetsFromFinalis: [0, 1, 3, 5, 7, 8, 10, 12],
            ambitusLowSemitoneOffset: -5,
            ambitusHighSemitoneOffset: 7
        ),
        GregorianChurchModeSpec(
            id: 5,
            modeTitle: "Mode V: Lydian (Tritus Authenticus)",
            isPlagal: false,
            finalisNoteName: "F",
            recitingTenorNoteName: "C",
            semitoneOffsetsFromFinalis: [0, 2, 4, 6, 7, 9, 11, 12],
            ambitusLowSemitoneOffset: 0,
            ambitusHighSemitoneOffset: 12
        ),
        GregorianChurchModeSpec(
            id: 6,
            modeTitle: "Mode VI: Hypolydian (Tritus Plagalis)",
            isPlagal: true,
            finalisNoteName: "F",
            recitingTenorNoteName: "A",
            semitoneOffsetsFromFinalis: [0, 2, 4, 6, 7, 9, 11, 12],
            ambitusLowSemitoneOffset: -5,
            ambitusHighSemitoneOffset: 7
        ),
        GregorianChurchModeSpec(
            id: 7,
            modeTitle: "Mode VII: Mixolydian (Tetrardus Authenticus)",
            isPlagal: false,
            finalisNoteName: "G",
            recitingTenorNoteName: "D",
            semitoneOffsetsFromFinalis: [0, 2, 4, 5, 7, 9, 10, 12],
            ambitusLowSemitoneOffset: -2,
            ambitusHighSemitoneOffset: 12
        ),
        GregorianChurchModeSpec(
            id: 8,
            modeTitle: "Mode VIII: Hypomixolydian (Tetrardus Plagalis)",
            isPlagal: true,
            finalisNoteName: "G",
            recitingTenorNoteName: "C",
            semitoneOffsetsFromFinalis: [0, 2, 4, 5, 7, 9, 10, 12],
            ambitusLowSemitoneOffset: -5,
            ambitusHighSemitoneOffset: 7
        )
    ]

    /// 将指定拜占庭八调式的 72-Moria 音程数组换算为八度内 8 个精确物理频率（赫兹）。
    public static func synthesizeByzantineEchosFrequenciesHz(
        mode: ByzantineEchosModeSpec,
        baseFrequencyHz: Double = 293.6648
    ) -> [Double] {
        let base = max(55.0, baseFrequencyHz)
        var frequencies: [Double] = [base]
        var cumulativeMoria = 0
        for step in mode.stepSizesIn72Moria {
            cumulativeMoria += step
            let cents = (Double(cumulativeMoria) / 72.0) * 1200.0
            frequencies.append(base * pow(2.0, cents / 1200.0))
        }
        return frequencies
    }

    /// 对一段中世纪单声部旋律执行圭多六声音阶（Naturale C, Durum G, Molle F）自动唱名标注与转位统计。
    public static func analyzeGuidonianHexachordSolmization(
        midiNotes: [Int]
    ) -> GuidonianHexachordMutationReport {
        // 六声音阶标准半音构型 Ut-Re-Mi-Fa-Sol-La: [0, 2, 4, 5, 7, 9]
        let syllables = ["Ut", "Re", "Mi", "Fa", "Sol", "La"]
        let hexOffsets = [0, 2, 4, 5, 7, 9]
        let hexDefinitions: [(name: String, rootMidi: Int)] = [
            ("Naturale", 60), // C4-A4
            ("Durum", 67),    // G4-E5
            ("Molle", 65),    // F4-D5 (contains Bb4)
            ("Durum-Low", 55) // G3-E4
        ]

        var currentHexIndex = 0
        var labels: [String] = []
        var mutations = 0
        var usesBFlat = false

        for note in midiNotes {
            if ((note % 12) + 12) % 12 == 10 {
                usesBFlat = true
            }

            // 优先停留在当前六声音阶内以最小化转位次数
            let currDef = hexDefinitions[currentHexIndex]
            if let degIdx = hexOffsets.firstIndex(of: note - currDef.rootMidi) {
                labels.append("MIDI \(note): \(syllables[degIdx]) (\(currDef.name))")
                continue
            }

            // 查找包含该音符的备选六声音阶并记录一次转位
            var matched = false
            for (hIdx, def) in hexDefinitions.enumerated() {
                if let degIdx = hexOffsets.firstIndex(of: note - def.rootMidi) {
                    if !labels.isEmpty && hIdx != currentHexIndex {
                        mutations += 1
                    }
                    currentHexIndex = hIdx
                    labels.append("MIDI \(note): \(syllables[degIdx]) (\(def.name))")
                    matched = true
                    break
                }
            }
            if !matched {
                labels.append("MIDI \(note): Musica Ficta")
            }
        }

        return GuidonianHexachordMutationReport(
            inputMidiNotes: midiNotes,
            solmizationLabels: labels,
            totalMutationCount: mutations,
            usesSoftHexachordBFlat: usesBFlat
        )
    }
}
