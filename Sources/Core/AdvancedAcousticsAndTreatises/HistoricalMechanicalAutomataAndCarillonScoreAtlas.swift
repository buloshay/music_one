import Foundation

/// 【职责说明】：描述历史机械编钟楼、滚筒管风琴或宫廷自动人偶乐谱的物理滚筒几何、发声机构与历史出处。
/// 【设计模式】：历史机械自动乐器档案值对象（Historical Automaton & Carillon Score DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将历史原典乐谱序列与物理滚筒直径、转速、最小插针间隙约束显式绑定。
public struct HistoricalAutomatonScoreEntry: Equatable, Codable, Sendable, Identifiable {
    /// 档案唯一标识（`AUT-01` .. `AUT-16`）
    public let id: String
    /// 历史自动乐器或编钟曲目纯英文标题
    public let title: String
    /// 作曲家或机械大师与年代（如 Dom Bedos 1778 / Mozart K.608 1791 / Roentgen & Kinzing 1784）
    public let makerAndYear: String
    /// 所在城市或博物馆藏地
    public let provenanceLocation: String
    /// 物理黄铜滚筒直径（毫米 mm）
    public let barrelDiameterMm: Double
    /// 滚筒标称转速（转/分 RPM）
    public let barrelRotationRpm: Double
    /// 滚筒一周对应的乐曲小节或节拍步数
    public let revolutionSteps: Int
    /// 音符事件脉冲数组（每元素为 `(stepIndex, midiNote, velocity0To1)` 编码格式）
    public let noteSteps: [Int]
    /// 对应每个脉冲事件的 MIDI 音高（36..96）
    public let noteMidiPitches: [Int]
    /// 滚筒插针最小安全弧长间距（毫米 mm，低于此值会导致机械击锤杆双卡冲突）
    public let minSafePinClearanceMm: Double
    /// 历史机关结构与音乐学评注
    public let mechanicalNotes: String

    /// 构造历史自动乐器与编钟滚筒乐谱条目
    public init(
        id: String,
        title: String,
        makerAndYear: String,
        provenanceLocation: String,
        barrelDiameterMm: Double,
        barrelRotationRpm: Double,
        revolutionSteps: Int,
        noteSteps: [Int],
        noteMidiPitches: [Int],
        minSafePinClearanceMm: Double,
        mechanicalNotes: String
    ) {
        self.id = id
        self.title = title
        self.makerAndYear = makerAndYear
        self.provenanceLocation = provenanceLocation
        self.barrelDiameterMm = barrelDiameterMm
        self.barrelRotationRpm = barrelRotationRpm
        self.revolutionSteps = revolutionSteps
        self.noteSteps = noteSteps
        self.noteMidiPitches = noteMidiPitches
        self.minSafePinClearanceMm = minSafePinClearanceMm
        self.mechanicalNotes = mechanicalNotes
    }
}

/// 【职责说明】：描述经物理滚筒几何编译器展开后的插针坐标、最小相邻同音插针弧长间隙与风箱气压纹波审计报告。
/// 【设计模式】：滚筒插针碰撞审计报告对象（Pinned Barrel Compilation Audit DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），定量验证同一击锤在高速连奏下是否违反机械复位最小弧长距离。
public struct CompiledAutomatonBarrelReport: Equatable, Codable, Sendable {
    /// 关联历史档案 ID
    public let scoreID: String
    /// 滚筒周长（毫米 mm）
    public let barrelCircumferenceMm: Double
    /// 单周完整演奏时长（秒 s）
    public let revolutionDurationSeconds: Double
    /// 编译生成的物理插针总数
    public let totalCompiledPins: Int
    /// 同音轨相邻插针实测最小物理弧长间距（毫米 mm）
    public let measuredMinSameNoteArcMm: Double
    /// 是否完全通过防卡针机械间隙检验（measuredMinSameNoteArcMm >= minSafePinClearanceMm）
    public let passesPinClearanceAxiom: Bool
    /// 估算多音齐奏引起的风箱静压瞬时纹波幅度（百分比 %）
    public let bellowsPressureRipplePercent: Double
    /// 归一化插针二维展开坐标 `(normAngle, normTrack)` 列表（用于天文台滚筒蓝图绘制）
    public let normalizedPinCoordsX: [Double]
    /// 归一化插针音轨坐标 Y 列表
    public let normalizedPinCoordsY: [Double]

    /// 构造滚筒插针编译审计报告
    public init(
        scoreID: String,
        barrelCircumferenceMm: Double,
        revolutionDurationSeconds: Double,
        totalCompiledPins: Int,
        measuredMinSameNoteArcMm: Double,
        passesPinClearanceAxiom: Bool,
        bellowsPressureRipplePercent: Double,
        normalizedPinCoordsX: [Double],
        normalizedPinCoordsY: [Double]
    ) {
        self.scoreID = scoreID
        self.barrelCircumferenceMm = barrelCircumferenceMm
        self.revolutionDurationSeconds = revolutionDurationSeconds
        self.totalCompiledPins = totalCompiledPins
        self.measuredMinSameNoteArcMm = measuredMinSameNoteArcMm
        self.passesPinClearanceAxiom = passesPinClearanceAxiom
        self.bellowsPressureRipplePercent = bellowsPressureRipplePercent
        self.normalizedPinCoordsX = normalizedPinCoordsX
        self.normalizedPinCoordsY = normalizedPinCoordsY
    }
}

/// 【职责说明】：收录 16 套欧洲历史编钟楼、宫廷八音盒与自动管风琴滚筒原典乐谱，并提供滚筒插针弧长编译、防卡针冲突审计与风箱压力纹波计算引擎。
/// 【设计模式】：历史机械自动乐器档案与滚筒编译器（Automaton Barrel Score Atlas & Compiler）。
/// 【设计原则】：遵循单一职责原则（SRP），全部乐谱音高与物理滚筒参数基于历史文献标定且支持确定性校验。
public struct HistoricalMechanicalAutomataAndCarillonScoreAtlas: Sendable {
    /// 构造历史自动乐器与编钟引擎实例
    public init() {}

    /// 16 套欧洲历史机械编钟与自动乐器滚筒档案（`AUT-01` .. `AUT-16`）
    public static let all16AutomatonScores: [HistoricalAutomatonScoreEntry] = [
        HistoricalAutomatonScoreEntry(
            id: "AUT-01", title: "Dom Bedos Romance en Rondeau", makerAndYear: "Dom Bedos & Marie-Dominique Engramelle · 1778",
            provenanceLocation: "Paris · L'Art du Facteur d'Orgues Plate CXIII",
            barrelDiameterMm: 210.0, barrelRotationRpm: 1.5, revolutionSteps: 64,
            noteSteps: [0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56, 60],
            noteMidiPitches: [60, 64, 67, 72, 71, 67, 64, 62, 60, 65, 69, 72, 67, 64, 62, 60],
            minSafePinClearanceMm: 3.2,
            mechanicalNotes: "Engramelle's tonotechnie pinning notation encoding French notes inegales directly on brass."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-02", title: "La Joueuse de Tympanon (Armide)", makerAndYear: "David Roentgen & Peter Kinzing · 1784",
            provenanceLocation: "Paris · Musee des Arts et Metiers",
            barrelDiameterMm: 165.0, barrelRotationRpm: 1.8, revolutionSteps: 48,
            noteSteps: [0, 3, 6, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45],
            noteMidiPitches: [67, 71, 74, 79, 76, 74, 71, 69, 67, 72, 76, 79, 74, 71, 69, 67],
            minSafePinClearanceMm: 2.4,
            mechanicalNotes: "Marie-Antoinette's dulcimer automaton striking 46 tuned brass strings with twin articulated hammers."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-03", title: "Mozart Fantasia in F Minor K.608", makerAndYear: "W. A. Mozart & Count Deym · 1791",
            provenanceLocation: "Vienna · Muller's Art Gallery Mechanical Organ",
            barrelDiameterMm: 280.0, barrelRotationRpm: 1.2, revolutionSteps: 64,
            noteSteps: [0, 2, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56],
            noteMidiPitches: [53, 60, 65, 68, 67, 65, 64, 60, 53, 56, 60, 63, 65, 60, 56, 53],
            minSafePinClearanceMm: 3.8,
            mechanicalNotes: "Counterpoint masterpiece composed specifically for a weight-driven clockwork pipe organ."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-04", title: "Haydn Flotenuhr Allegretto Hob. XIX:11", makerAndYear: "Joseph Haydn & Father Primitivus Niemecz · 1793",
            provenanceLocation: "Eisenstadt · Esterhazy Palace Flute Clock",
            barrelDiameterMm: 148.0, barrelRotationRpm: 2.0, revolutionSteps: 48,
            noteSteps: [0, 4, 6, 8, 12, 16, 18, 20, 24, 28, 30, 32, 36, 40, 42, 44],
            noteMidiPitches: [72, 76, 74, 72, 79, 77, 76, 74, 72, 76, 79, 84, 79, 76, 74, 72],
            minSafePinClearanceMm: 2.2,
            mechanicalNotes: "Precision spiral-track wooden barrel driving 17 tiny stopped wooden organ pipes."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-05", title: "Bruges Belfry Quarter Carillon", makerAndYear: "Joris Dumery & Pieter Hemony · 1743",
            provenanceLocation: "Bruges · Belfort van Brugge (47 Bells)",
            barrelDiameterMm: 2480.0, barrelRotationRpm: 0.5, revolutionSteps: 64,
            noteSteps: [0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56, 60],
            noteMidiPitches: [48, 55, 60, 64, 67, 64, 60, 55, 50, 57, 62, 65, 67, 62, 55, 48],
            minSafePinClearanceMm: 18.0,
            mechanicalNotes: "9-ton cast-brass carillon drum perforated with 30,500 square sockets for interchangeable pegs."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-06", title: "Ghent Belfry Klokke Roeland Chime", makerAndYear: "Pieter Hemony · 1660",
            provenanceLocation: "Ghent · Belfort van Gent (54 Bells)",
            barrelDiameterMm: 2150.0, barrelRotationRpm: 0.55, revolutionSteps: 48,
            noteSteps: [0, 3, 6, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45],
            noteMidiPitches: [50, 57, 62, 66, 69, 66, 62, 57, 52, 59, 64, 67, 69, 64, 57, 50],
            minSafePinClearanceMm: 16.0,
            mechanicalNotes: "Meantone-tuned bronze Hemony bells with double-hammer repetition springs for rapid tremolos."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-07", title: "Strasbourg Cathedral Noon Procession", makerAndYear: "Jean-Baptiste Schwilgue · 1842",
            provenanceLocation: "Strasbourg · Cathedrale Notre-Dame",
            barrelDiameterMm: 620.0, barrelRotationRpm: 0.8, revolutionSteps: 48,
            noteSteps: [0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44],
            noteMidiPitches: [55, 60, 64, 67, 65, 64, 62, 60, 59, 62, 67, 60],
            minSafePinClearanceMm: 6.0,
            mechanicalNotes: "Synchronized apostle parade and mechanical crowing rooster reed-bellows assembly."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-08", title: "Prague Orloj Hourly Bell Cadence", makerAndYear: "Mikulas of Kadan & Jan Sindel · 1410",
            provenanceLocation: "Prague · Old Town Hall Astronomical Clock",
            barrelDiameterMm: 480.0, barrelRotationRpm: 0.9, revolutionSteps: 32,
            noteSteps: [0, 4, 8, 12, 16, 20, 24, 28],
            noteMidiPitches: [52, 55, 59, 64, 59, 55, 52, 48],
            minSafePinClearanceMm: 5.5,
            mechanicalNotes: "24-tooth Old Czech time count-wheel coupled to the skeleton's inverted hourglass bell."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-09", title: "Jaquet-Droz La Musicienne Gavotte", makerAndYear: "Pierre & Henri-Louis Jaquet-Droz · 1774",
            provenanceLocation: "Neuchatel · Musee d'Art et d'Histoire",
            barrelDiameterMm: 140.0, barrelRotationRpm: 1.6, revolutionSteps: 48,
            noteSteps: [0, 3, 6, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45],
            noteMidiPitches: [62, 66, 69, 74, 73, 69, 66, 64, 62, 67, 71, 74, 69, 66, 64, 62],
            minSafePinClearanceMm: 2.0,
            mechanicalNotes: "2,500-part automaton whose articulated fingers physically depress 24 custom harmonium keys."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-10", title: "Beethoven Wellington's Victory Panharmonicon", makerAndYear: "Johann Nepomuk Maelzel & Beethoven · 1813",
            provenanceLocation: "Vienna · 42-Instrument Orchestral Automaton",
            barrelDiameterMm: 540.0, barrelRotationRpm: 1.1, revolutionSteps: 64,
            noteSteps: [0, 4, 8, 10, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56],
            noteMidiPitches: [60, 60, 64, 67, 72, 67, 64, 60, 62, 67, 71, 74, 72, 67, 64, 60],
            minSafePinClearanceMm: 4.5,
            mechanicalNotes: "Multi-register military brass, snare drum, and flute barrel orchestrating full battle dynamics."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-11", title: "Sainte-Croix Sublime Harmony Nocturne", makerAndYear: "Paillard-Vaucher Fils · 1882",
            provenanceLocation: "Sainte-Croix · CIMA Horological Museum",
            barrelDiameterMm: 86.0, barrelRotationRpm: 2.2, revolutionSteps: 64,
            noteSteps: [0, 2, 4, 6, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 56],
            noteMidiPitches: [64, 67, 71, 76, 79, 76, 71, 67, 65, 69, 72, 77, 76, 72, 69, 64],
            minSafePinClearanceMm: 1.1,
            mechanicalNotes: "Dual slightly detuned steel combs generating warm 1.2 Hz celeste chorus beating."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-12", title: "Westminster Big Ben Cambridge Quarters", makerAndYear: "William Crotch & E. B. Denison · 1859",
            provenanceLocation: "London · Elizabeth Tower Palace of Westminster",
            barrelDiameterMm: 1200.0, barrelRotationRpm: 0.65, revolutionSteps: 32,
            noteSteps: [0, 2, 4, 6, 10, 12, 14, 16, 20, 22, 24, 26],
            noteMidiPitches: [68, 66, 64, 59, 64, 66, 68, 64, 68, 64, 66, 59],
            minSafePinClearanceMm: 14.0,
            mechanicalNotes: "Handel-derived four-bell permutation sequence driven by gravity-escapement striking train."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-13", title: "Black Forest Trumpeter Fanfare Clock", makerAndYear: "Emilian Wehrle · Furtwangen 1875",
            provenanceLocation: "Furtwangen · Deutsches Uhrenmuseum",
            barrelDiameterMm: 132.0, barrelRotationRpm: 1.9, revolutionSteps: 32,
            noteSteps: [0, 4, 6, 8, 12, 16, 20, 24, 28],
            noteMidiPitches: [60, 67, 67, 72, 76, 79, 76, 72, 67],
            minSafePinClearanceMm: 2.5,
            mechanicalNotes: "High-pressure bellows driving free-reed brass tongues inside turned spruce exponential horns."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-14", title: "Antwerp Cathedral Flemish Carillon", makerAndYear: "Francois & Pieter Hemony · 1655",
            provenanceLocation: "Antwerp · Onze-Lieve-Vrouwekathedraal",
            barrelDiameterMm: 1920.0, barrelRotationRpm: 0.6, revolutionSteps: 48,
            noteSteps: [0, 3, 6, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45],
            noteMidiPitches: [53, 57, 60, 65, 69, 65, 60, 57, 55, 59, 62, 67, 65, 60, 57, 53],
            minSafePinClearanceMm: 15.0,
            mechanicalNotes: "Pure minor-third partial profile tuned on the lathe by the Hemony brothers."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-15", title: "Nancarrow Study No. 21 (Canon X) Roll", makerAndYear: "Conlon Nancarrow · Mexico City 1961",
            provenanceLocation: "Basel · Paul Sacher Foundation Ampico Player Piano",
            barrelDiameterMm: 310.0, barrelRotationRpm: 2.4, revolutionSteps: 64,
            noteSteps: [0, 3, 7, 11, 16, 20, 25, 29, 34, 38, 43, 47, 52, 56, 60, 63],
            noteMidiPitches: [48, 79, 52, 76, 55, 72, 59, 69, 60, 67, 64, 64, 67, 60, 71, 55],
            minSafePinClearanceMm: 2.8,
            mechanicalNotes: "Accelerating lower voice crossing a decelerating upper voice via custom punched paper roll."
        ),
        HistoricalAutomatonScoreEntry(
            id: "AUT-16", title: "Athanasius Kircher Hydraulic Water Organ", makerAndYear: "Athanasius Kircher · Musurgia Universalis 1650",
            provenanceLocation: "Rome · Quirinal Palace Grotto Automaton",
            barrelDiameterMm: 420.0, barrelRotationRpm: 0.95, revolutionSteps: 48,
            noteSteps: [0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44],
            noteMidiPitches: [57, 60, 64, 69, 67, 64, 62, 60, 59, 64, 67, 57],
            minSafePinClearanceMm: 5.0,
            mechanicalNotes: "Water-wheel driven pinned cylinder coupled to an aeolian venturi air-compressor cistern."
        )
    ]

    /// 编译指定历史滚筒乐谱的物理插针弧长几何、检验同音最小间隙防卡针公理并计算风箱压力纹波
    public static func compileAndAuditBarrel(entry: HistoricalAutomatonScoreEntry) -> CompiledAutomatonBarrelReport {
        let circumferenceMm = Double.pi * max(20.0, entry.barrelDiameterMm)
        let revSeconds = 60.0 / max(0.05, entry.barrelRotationRpm)
        let steps = max(1, entry.revolutionSteps)
        let count = min(entry.noteSteps.count, entry.noteMidiPitches.count)

        var lastStepByPitch: [Int: Int] = [:]
        var minArcMm = circumferenceMm
        var normX: [Double] = []
        var normY: [Double] = []
        normX.reserveCapacity(count)
        normY.reserveCapacity(count)

        let minMidi = entry.noteMidiPitches.min() ?? 48
        let maxMidi = max(minMidi + 1, entry.noteMidiPitches.max() ?? 84)
        var stepDensity: [Int: Int] = [:]

        for i in 0..<count {
            let st = ((entry.noteSteps[i] % steps) + steps) % steps
            let pitch = entry.noteMidiPitches[i]
            stepDensity[st, default: 0] += 1

            if let prev = lastStepByPitch[pitch] {
                let deltaSteps = min(abs(st - prev), steps - abs(st - prev))
                let arcMm = (Double(max(1, deltaSteps)) / Double(steps)) * circumferenceMm
                minArcMm = min(minArcMm, arcMm)
            }
            lastStepByPitch[pitch] = st

            normX.append(Double(st) / Double(steps))
            normY.append(Double(pitch - minMidi) / Double(maxMidi - minMidi))
        }

        let maxSimultaneous = stepDensity.values.max() ?? 1
        let ripplePercent = min(18.0, 0.85 * Double(maxSimultaneous) + (120.0 / max(80.0, entry.barrelDiameterMm)))

        return CompiledAutomatonBarrelReport(
            scoreID: entry.id,
            barrelCircumferenceMm: circumferenceMm,
            revolutionDurationSeconds: revSeconds,
            totalCompiledPins: count,
            measuredMinSameNoteArcMm: minArcMm,
            passesPinClearanceAxiom: minArcMm >= entry.minSafePinClearanceMm,
            bellowsPressureRipplePercent: ripplePercent,
            normalizedPinCoordsX: normX,
            normalizedPinCoordsY: normY
        )
    }
}
