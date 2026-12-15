import Foundation

/// 【职责说明】：标识微音律乐谱雕版引擎在 W3C MusicXML 4.0 与 GNU LilyPond 2.24 中支持的八分音/四分音/矢状变音记号枚举。
/// 【设计模式】：记谱变音符号策略描述符（Microtonal Accidental Engraving Descriptor）。
/// 【设计原则】：遵循单一职责原则（SRP），将连续半音偏差（`-1.5 ... +1.5` semitones）确定性量化为标准学术微音律变音记号。
public enum MicrotonalEngravingAccidental: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 重降号（-200 cents）
    case flatFlat = "flat-flat"
    /// 四分之三降号（-150 cents）
    case threeQuartersFlat = "three-quarters-flat"
    /// 标准降号（-100 cents）
    case flat = "flat"
    /// 四分之一降号 / 倒降号（-50 cents）
    case quarterFlat = "quarter-flat"
    /// 七限微分下偏箭头降号（约 -27..-33 cents，Septimal Subminor）
    case arrowDownNatural = "natural-down"
    /// 本位还原号（0 cents）
    case natural = "natural"
    /// 五限/七限上偏微升箭头号（约 +21..+33 cents）
    case arrowUpNatural = "natural-up"
    /// 四分之一升号（+50 cents）
    case quarterSharp = "quarter-sharp"
    /// 标准升号（+100 cents）
    case sharp = "sharp"
    /// 四分之三升号（+150 cents）
    case threeQuartersSharp = "three-quarters-sharp"
    /// 重升号（+200 cents）
    case doubleSharp = "double-sharp"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 对应的 W3C MusicXML 4.0 `<accidental>` 标准元素文本
    public var musicXmlElementValue: String {
        switch self {
        case .arrowDownNatural:
            return "natural-down"
        case .arrowUpNatural:
            return "natural-up"
        default:
            return rawValue
        }
    }

    /// 对应的 GNU LilyPond 2.24 荷兰语微音律后缀（如 `c`, `cih` [+1/4], `cis` [+1/2], `cisih` [+3/4], `ces` [-1/2], `ceh` [-1/4]）
    public var lilyPondDutchPitchSuffix: String {
        switch self {
        case .flatFlat: return "eses"
        case .threeQuartersFlat: return "eseh"
        case .flat: return "es"
        case .quarterFlat, .arrowDownNatural: return "eh"
        case .natural: return ""
        case .quarterSharp, .arrowUpNatural: return "ih"
        case .sharp: return "is"
        case .threeQuartersSharp: return "isih"
        case .doubleSharp: return "isis"
        }
    }

    /// 根据相对于自然音级（C, D, E, F, G, A, B）的半音浮点偏移量（`-2.0 ... +2.0`）自动解析最贴合的微音律记谱变音记号
    public static func nearest(forSemitoneAlteration alterSemitones: Double) -> MicrotonalEngravingAccidental {
        let cents = alterSemitones * 100.0
        if cents <= -175.0 { return .flatFlat }
        if cents <= -125.0 { return .threeQuartersFlat }
        if cents <= -75.0  { return .flat }
        if cents <= -38.0  { return .quarterFlat }
        if cents <= -14.0  { return .arrowDownNatural }
        if cents < 14.0    { return .natural }
        if cents < 38.0    { return .arrowUpNatural }
        if cents < 75.0    { return .quarterSharp }
        if cents < 125.0   { return .sharp }
        if cents < 175.0   { return .threeQuartersSharp }
        return .doubleSharp
    }
}

/// 【职责说明】：描述单个转子声部在单个小节内的有理数复合连音线脉冲序列（如 `5:4` 五连音、`7:4` 七连音或欧几里得异形休止结构）。
/// 【设计模式】：多声部复合律动记谱数据模型（Polyrhythmic Rotor Staff Voice Spec）。
/// 【设计原则】：遵循单一职责原则（SRP），显式承载转子索引、实际分割步数 `actualNotes`、基准时值分母 `normalNotes` 及各脉冲的精确物理频率（Hz）。
public struct EngravedRotorTupletVoice: Equatable, Codable, Sendable, Identifiable {
    /// 【职责说明】：描述单个连音脉冲步的发声状态、精确频率与静音橡皮休止边属性的值对象。
    /// 【设计模式】：不可变记谱脉冲值对象（Immutable Tuplet Pulse Step DTO）。
    /// 【设计原则】：遵循单一职责原则（SRP），显式区分发声敲击与 `MutedRubber` 静音休止符。
    public struct PulseStep: Equatable, Codable, Sendable {
        /// 是否发声（`false` 代表撞击 `MutedRubber` 静音休止边，雕版为精确时值休止符 `<rest/>` 或 LilyPond `r`！）
        public let isSounding: Bool
        /// 发声时的精确微音律物理频率（Hz）
        public let frequencyHz: Double
        /// 归一化动力学力度（`0.0 ... 1.0`，映射为 `pp` .. `ff` 强弱记号与重音记号）
        public let normalizedVelocity: Double
        /// 可选边索引标签（如 `"E0"`, `"E2 [Muted]"`）
        public let edgeAnnotation: String

        /// 构造单个脉冲记谱步
        public init(
            isSounding: Bool,
            frequencyHz: Double,
            normalizedVelocity: Double = 0.78,
            edgeAnnotation: String = ""
        ) {
            self.isSounding = isSounding
            self.frequencyHz = max(16.0, frequencyHz.isFinite ? frequencyHz : 261.625565)
            self.normalizedVelocity = min(max(normalizedVelocity.isFinite ? normalizedVelocity : 0.78, 0.0), 1.0)
            self.edgeAnnotation = edgeAnnotation
        }
    }

    /// 唯一声部标识键
    public let id: UUID
    /// 转子编号（0..4，对应 Rotor I .. Rotor V）
    public let rotorIndex: Int
    /// 乐谱声部英文名称（如 `"Rotor I — Brass Pentagon (5:4)"`）
    public let staffTitle: String
    /// 该小节内均匀细分的总脉冲数 $P$（即连音分子 `actual-notes`，如 `3`, `5`, `7`, `9`, `11`）
    public let actualTupletNotes: Int
    /// 对应标准四四拍或拍号分母的等效常规音符数 $Q$（即连音分母 `normal-notes`，如在 `4/4` 拍下 5 个脉冲跨 4 拍记作 `5:4` 四分音符连音）
    public let normalReferenceNotes: Int
    /// 长度为 `actualTupletNotes` 的脉冲事件数组
    public let steps: [PulseStep]

    /// 构造转子复合连音声部记谱描述
    public init(
        id: UUID = UUID(),
        rotorIndex: Int,
        staffTitle: String,
        actualTupletNotes: Int,
        normalReferenceNotes: Int = 4,
        steps: [PulseStep]
    ) {
        self.id = id
        self.rotorIndex = min(max(rotorIndex, 0), 4)
        self.staffTitle = staffTitle
        let clampedActual = min(max(actualTupletNotes, 1), 32)
        self.actualTupletNotes = clampedActual
        self.normalReferenceNotes = min(max(normalReferenceNotes, 1), 32)
        if steps.count == clampedActual {
            self.steps = steps
        } else if steps.count > clampedActual {
            self.steps = Array(steps.prefix(clampedActual))
        } else {
            let padCount = clampedActual - steps.count
            let padding = Array(repeating: PulseStep(isSounding: false, frequencyHz: 261.625565), count: padCount)
            self.steps = steps + padding
        }
    }
}

/// 【职责说明】：承载由物理频率（Hz）解算出的五线谱自然音名（`C..B`）、八度组号、浮点半音 `<alter>` 与微音律音分文字批注。
/// 【设计模式】：音高拼写转换值对象（Spelled Microtonal Pitch DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），统一供 MusicXML `<pitch>` 与 LilyPond 音高记号生成器复用，消除双引擎拼写分歧。
public struct SpelledMicrotonalPitch: Equatable, Sendable {
    /// 七声自然音级大写字母（`"C"`, `"D"`, `"E"`, `"F"`, `"G"`, `"A"`, `"B"`）
    public let diatonicStep: String
    /// 国际科学音高八度编号（中央 C `261.63 Hz` 为 `4`）
    public let scientificOctave: Int
    /// 相对该自然白键本位音的连续浮点半音偏移（MusicXML `<alter>`，如纯律大三度 `5/4` 相对 E4 为 `-0.136863` 半音！）
    public let floatingSemitoneAlter: Double
    /// 匹配的微音律雕版变音记号
    public let accidental: MicrotonalEngravingAccidental
    /// 相对十二平均律最近半音的精确音分微差批注（如 `"-13.7c"` 或 `"+48.7c"`）
    public let centOffsetBadge: String
    /// 生成的 GNU LilyPond 2.24 完整音符音高令牌（含微音律荷兰语词尾与 `'` / `,` 八度撇号，如 `eeh'` 或 `fis''`）
    public let lilyPondPitchToken: String

    /// 构造完整微音律记谱音高拼写结果
    public init(
        diatonicStep: String,
        scientificOctave: Int,
        floatingSemitoneAlter: Double,
        accidental: MicrotonalEngravingAccidental,
        centOffsetBadge: String,
        lilyPondPitchToken: String
    ) {
        self.diatonicStep = diatonicStep
        self.scientificOctave = scientificOctave
        self.floatingSemitoneAlter = floatingSemitoneAlter
        self.accidental = accidental
        self.centOffsetBadge = centOffsetBadge
        self.lilyPondPitchToken = lilyPondPitchToken
    }
}

/// 【职责说明】：汇总 W3C MusicXML 4.0、GNU LilyPond 2.24 与带速度/拍号/标记元事件的标准 Format-1 MIDI 二进制字节流的联合导出包裹。
/// 【设计模式】：多格式乐谱雕版交付物值对象（Engraved Score Export Bundle）。
/// 【设计原则】：遵循接口隔离原则（ISP），一次性返回 XML 文档、LilyPond 排版脚本与 SMF Format-1 字节流及公倍数分辨率诊断。
public struct EngravedScoreArtifactBundle: Equatable, Sendable {
    /// 作品英文标题
    public let workTitle: String
    /// 所有活跃连音分母的最小公倍数精确 MusicXML `<divisions>` 四分音符时值细分数（彻底根除有理连音舍入漂移！）
    public let exactQuarterDivisionsLcm: Int
    /// 完整合法的 W3C MusicXML 4.0 `<score-partwise version="4.0">` UTF-8 源码
    public let musicXml40Source: String
    /// 完整合法的 GNU LilyPond 2.24 (`\version "2.24.0"`) 多声部复合律动排版脚本
    public let lilyPond224Source: String
    /// 含 Conductor 速度/拍号/棱边 Cue 标记轨与多转子通道音轨的标准 MIDI Format-1 二进制数据
    public let format1SmfBytes: Data

    /// 构造乐谱雕版三合一导出包裹
    public init(
        workTitle: String,
        exactQuarterDivisionsLcm: Int,
        musicXml40Source: String,
        lilyPond224Source: String,
        format1SmfBytes: Data
    ) {
        self.workTitle = workTitle
        self.exactQuarterDivisionsLcm = exactQuarterDivisionsLcm
        self.musicXml40Source = musicXml40Source
        self.lilyPond224Source = lilyPond224Source
        self.format1SmfBytes = format1SmfBytes
    }
}

/// 【职责说明】：将 PolyBox 的任意多转子复合律动比（`3:2` 至 `13:8`）、`MutedRubber` 休止棱边及 56 种微音律精确频率无损编译为 W3C MusicXML 4.0、GNU LilyPond 2.24 与 Format-1 SMF 乐谱的核心雕版引擎。
/// 【设计模式】：编译器后端与多目标代码生成器（Multi-Target Musical Score Compiler）。
/// 【设计原则】：遵循单一职责原则（SRP）与数学精确性原则，通过连音最小公倍数 `LCM` 计算 `<divisions>` 确保任意跨质数复合节奏小节总时值严格守恒零舍入误差。
public struct MusicXmlAndLilyPondScoreEngraver: Sendable {

    /// 七个自然白键在八度内的十二平均律半音锚点（C=0, D=2, E=4, F=5, G=7, A=9, B=11）
    private static let diatonicTable: [(step: String, semitone: Int)] = [
        ("C", 0), ("D", 2), ("E", 4), ("F", 5), ("G", 7), ("A", 9), ("B", 11)
    ]

    /// 十二半音默认自然音级索引映射（0:C, 1:C#, 2:D, 3:Eb, 4:E, 5:F, 6:F#, 7:G, 8:Ab, 9:A, 10:Bb, 11:B）
    private static let chromaticToDiatonicIndex: [Int] = [0, 0, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6]

    /// 构造无状态乐谱雕版编译器
    public init() {}

    // MARK: - 1. 数论 LCM 时值网格与微音律音高拼写

    /// 计算两个正整数的最大公约数
    public static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let t = x % y
            x = y
            y = t
        }
        return max(1, x)
    }

    /// 计算两个正整数的最小公倍数（带溢出上限保护）
    public static func lcm(_ a: Int, _ b: Int) -> Int {
        let safeA = max(1, a)
        let safeB = max(1, b)
        let g = gcd(safeA, safeB)
        let prod = (safeA / g) * safeB
        return min(prod, 96_7680)
    }

    /// 为一组并发转子连音声部计算零舍入误差的 MusicXML `<divisions>`（每四分音符 tick 数，保证每个转子的单步时值均为精确整数！）
    public static func computeExactQuarterDivisions(
        voices: [EngravedRotorTupletVoice],
        beatsPerMeasure: Int = 4
    ) -> Int {
        var baseDiv = 24 // 至少涵盖 2, 3, 4, 6, 8 常规时值
        let safeBeats = max(1, beatsPerMeasure)
        for v in voices {
            // 小节总 tick = beatsPerMeasure * divisions 必须能被 v.actualTupletNotes 整除
            let neededFactor = v.actualTupletNotes / gcd(v.actualTupletNotes, safeBeats)
            baseDiv = lcm(baseDiv, neededFactor * 4)
        }
        return baseDiv
    }

    /// 将任意物理频率（Hz）拼写为带精确浮点 `<alter>`、微音律变音号与 LilyPond 荷兰语词尾的五线谱音高
    public static func spellFrequencyHz(_ frequencyHz: Double, concertA4Hz: Double = 440.0) -> SpelledMicrotonalPitch {
        let safeA4 = (concertA4Hz.isFinite && concertA4Hz > 100.0) ? concertA4Hz : 440.0
        let safeHz = (frequencyHz.isFinite && frequencyHz > 12.0) ? frequencyHz : 261.6255653
        let contMidi = min(max(69.0 + 12.0 * Foundation.log2(safeHz / safeA4), 12.0), 120.0)

        let nearestMidi = Int(contMidi.rounded())
        let octave = (nearestMidi / 12) - 1
        let pitchClass12 = ((nearestMidi % 12) + 12) % 12
        let diatonicIdx = chromaticToDiatonicIndex[pitchClass12]
        let chosen = diatonicTable[diatonicIdx]

        // 该自然白键本位音对应的精确十二平均律 MIDI 编号
        let naturalMidi = Double((octave + 1) * 12 + chosen.semitone)
        let floatingAlter = contMidi - naturalMidi
        let accidental = MicrotonalEngravingAccidental.nearest(forSemitoneAlteration: floatingAlter)

        let centsFrom12TetNearest = (contMidi - Double(nearestMidi)) * 100.0
        let badge = String(format: "%+.1fc", centsFrom12TetNearest)

        // LilyPond 绝对音高语法：c（小字组 C3, octave=3）无撇号；c' 为中央 C4 (octave=4)；c, 为大字组 C2 (octave=2)
        let baseLilyLetter = chosen.step.lowercased()
        let suffix = accidental.lilyPondDutchPitchSuffix
        // 注意：荷兰语中 e + es -> ees（标准），a + es -> aes（均完全被 LilyPond 2.24 原生支持！）
        let octaveDeltaFromC3 = octave - 3
        let octaveMarks: String
        if octaveDeltaFromC3 > 0 {
            octaveMarks = String(repeating: "'", count: octaveDeltaFromC3)
        } else if octaveDeltaFromC3 < 0 {
            octaveMarks = String(repeating: ",", count: abs(octaveDeltaFromC3))
        } else {
            octaveMarks = ""
        }

        let lilyToken = "\(baseLilyLetter)\(suffix)\(octaveMarks)"
        return SpelledMicrotonalPitch(
            diatonicStep: chosen.step,
            scientificOctave: octave,
            floatingSemitoneAlter: floatingAlter,
            accidental: accidental,
            centOffsetBadge: badge,
            lilyPondPitchToken: lilyToken
        )
    }

    // MARK: - 2. W3C MusicXML 4.0 Partwise 完整多声部微音律复合连音编译器

    /// 将多转子复合律动配置编译为符合 W3C MusicXML 4.0 规范的 `<score-partwise version="4.0">` 文档
    public static func compileMusicXml40(
        workTitle: String,
        temperamentTitle: String,
        tempoBpm: Double,
        timeSignatureBeats: Int = 4,
        timeSignatureBeatType: Int = 4,
        measureRepeatCount: Int = 2,
        voices: [EngravedRotorTupletVoice]
    ) -> String {
        let safeTitle = xmlEscaped(workTitle.isEmpty ? "PolyBox Horological Polyrhythm Etude" : workTitle)
        let safeTuning = xmlEscaped(temperamentTitle)
        let clampedBpm = min(max(tempoBpm.isFinite ? tempoBpm : 96.0, 20.0), 320.0)
        let beats = min(max(timeSignatureBeats, 1), 16)
        let beatType = [2, 4, 8, 16].contains(timeSignatureBeatType) ? timeSignatureBeatType : 4
        let measures = min(max(measureRepeatCount, 1), 16)

        let activeVoices = voices.isEmpty
            ? [defaultFallbackVoice()]
            : voices

        let divisions = computeExactQuarterDivisions(voices: activeVoices, beatsPerMeasure: beats)
        // 小节总时值 tick 数 = beats * divisions * (4 / beatType)
        let measureTotalTicks = (beats * divisions * 4) / beatType

        var xml: [String] = [
            "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"no\"?>",
            "<!DOCTYPE score-partwise PUBLIC \"-//Recordare//DTD MusicXML 4.0 Partwise//EN\" \"http://www.musicxml.org/dtds/partwise.dtd\">",
            "<score-partwise version=\"4.0\">",
            "  <work>",
            "    <work-title>\(safeTitle)</work-title>",
            "  </work>",
            "  <identification>",
            "    <creator type=\"composer\">PolyBox Horological Acoustics Engine</creator>",
            "    <encoding>",
            "      <software>PolyBox Flagship Microtonal Score Engraver 1.0</software>",
            "      <supports element=\"accidental\" type=\"yes\"/>",
            "    </encoding>",
            "    <miscellaneous>",
            "      <miscellaneous-field name=\"temperament\">\(safeTuning)</miscellaneous-field>",
            "    </miscellaneous>",
            "  </identification>",
            "  <part-list>"
        ]

        for voice in activeVoices {
            let partID = "P\(voice.rotorIndex + 1)"
            xml.append("    <score-part id=\"\(partID)\">")
            xml.append("      <part-name>\(xmlEscaped(voice.staffTitle))</part-name>")
            xml.append("      <part-abbreviation>R\(voice.rotorIndex + 1)</part-abbreviation>")
            xml.append("    </score-part>")
        }
        xml.append("  </part-list>")

        for (vOffset, voice) in activeVoices.enumerated() {
            let partID = "P\(voice.rotorIndex + 1)"
            xml.append("  <part id=\"\(partID)\">")

            let actual = voice.actualTupletNotes
            let stepDurationTicks = max(1, measureTotalTicks / actual)
            let noteTypeTag = musicXmlNoteTypeString(forActualCount: actual, beatsInMeasure: beats)

            for mIdx in 1...measures {
                xml.append("    <measure number=\"\(mIdx)\">")
                if mIdx == 1 {
                    let useBassClef = averageFrequencyHz(of: voice) < 220.0
                    let clefSign = useBassClef ? "F" : "G"
                    let clefLine = useBassClef ? 4 : 2
                    xml.append("      <attributes>")
                    xml.append("        <divisions>\(divisions)</divisions>")
                    xml.append("        <key><fifths>0</fifths></key>")
                    xml.append("        <time><beats>\(beats)</beats><beat-type>\(beatType)</beat-type></time>")
                    xml.append("        <clef><sign>\(clefSign)</sign><line>\(clefLine)</line></clef>")
                    xml.append("      </attributes>")

                    if vOffset == 0 {
                        xml.append("      <direction placement=\"above\">")
                        xml.append("        <direction-type>")
                        xml.append("          <metronome>")
                        xml.append("            <beat-unit>quarter</beat-unit>")
                        xml.append("            <per-minute>\(String(format: "%.1f", clampedBpm))</per-minute>")
                        xml.append("          </metronome>")
                        xml.append("        </direction-type>")
                        xml.append("        <direction-type>")
                        xml.append("          <words>Tuning: \(safeTuning)</words>")
                        xml.append("        </direction-type>")
                        xml.append("        <sound tempo=\"\(String(format: "%.2f", clampedBpm))\"/>")
                        xml.append("      </direction>")
                    }
                }

                let isIrrationalTuplet = (voice.actualTupletNotes != voice.normalReferenceNotes)
                for (sIdx, step) in voice.steps.enumerated() {
                    xml.append("      <note>")
                    if step.isSounding {
                        let spelled = spellFrequencyHz(step.frequencyHz)
                        xml.append("        <pitch>")
                        xml.append("          <step>\(spelled.diatonicStep)</step>")
                        xml.append("          <alter>\(String(format: "%.6f", spelled.floatingSemitoneAlter))</alter>")
                        xml.append("          <octave>\(spelled.scientificOctave)</octave>")
                        xml.append("        </pitch>")
                        xml.append("        <duration>\(stepDurationTicks)</duration>")
                        xml.append("        <type>\(noteTypeTag)</type>")
                        if spelled.accidental != .natural {
                            xml.append("        <accidental>\(spelled.accidental.musicXmlElementValue)</accidental>")
                        }
                    } else {
                        // MutedRubber 静音橡皮棱边严格雕版为等时值休止符！
                        xml.append("        <rest/>")
                        xml.append("        <duration>\(stepDurationTicks)</duration>")
                        xml.append("        <type>\(noteTypeTag)</type>")
                    }

                    if isIrrationalTuplet {
                        xml.append("        <time-modification>")
                        xml.append("          <actual-notes>\(voice.actualTupletNotes)</actual-notes>")
                        xml.append("          <normal-notes>\(voice.normalReferenceNotes)</normal-notes>")
                        xml.append("        </time-modification>")
                    }

                    let needTupletStart = isIrrationalTuplet && (sIdx == 0)
                    let needTupletStop = isIrrationalTuplet && (sIdx == voice.steps.count - 1)
                    let needAccent = step.isSounding && (sIdx == 0 || step.normalizedVelocity >= 0.88)

                    if needTupletStart || needTupletStop || needAccent {
                        xml.append("        <notations>")
                        if needTupletStart {
                            xml.append("          <tuplet type=\"start\" bracket=\"yes\" show-number=\"both\"/>")
                        }
                        if needTupletStop {
                            xml.append("          <tuplet type=\"stop\"/>")
                        }
                        if needAccent {
                            xml.append("          <articulations><accent/></articulations>")
                        }
                        xml.append("        </notations>")
                    }

                    if step.isSounding {
                        let spelled = spellFrequencyHz(step.frequencyHz)
                        let hzLabel = String(format: "%.1fHz (%@)", step.frequencyHz, spelled.centOffsetBadge)
                        xml.append("        <lyric number=\"1\"><text>\(xmlEscaped(hzLabel))</text></lyric>")
                    } else if !step.edgeAnnotation.isEmpty {
                        xml.append("        <lyric number=\"1\"><text>\(xmlEscaped(step.edgeAnnotation))</text></lyric>")
                    }

                    xml.append("      </note>")
                }

                xml.append("    </measure>")
            }
            xml.append("  </part>")
        }

        xml.append("</score-partwise>")
        return xml.joined(separator: "\n") + "\n"
    }

    // MARK: - 3. GNU LilyPond 2.24 多谱表微音律连音排版编译器

    /// 编译生成可直接喂给 GNU LilyPond 2.24 渲染矢量 PDF 出版级总谱的 `.ly` 脚本
    public static func compileLilyPond224(
        workTitle: String,
        temperamentTitle: String,
        tempoBpm: Double,
        timeSignatureBeats: Int = 4,
        timeSignatureBeatType: Int = 4,
        measureRepeatCount: Int = 2,
        voices: [EngravedRotorTupletVoice]
    ) -> String {
        let safeTitle = lilyEscaped(workTitle.isEmpty ? "PolyBox Horological Polyrhythm Etude" : workTitle)
        let safeSub = lilyEscaped("Microtonal System: \(temperamentTitle)")
        let bpmInt = Int(min(max(tempoBpm.isFinite ? tempoBpm : 96.0, 20.0), 320.0).rounded())
        let beats = min(max(timeSignatureBeats, 1), 16)
        let beatType = [2, 4, 8, 16].contains(timeSignatureBeatType) ? timeSignatureBeatType : 4
        let measures = min(max(measureRepeatCount, 1), 16)
        let activeVoices = voices.isEmpty ? [defaultFallbackVoice()] : voices

        var ly: [String] = [
            "\\version \"2.24.0\"",
            "\\language \"nederlands\"",
            "",
            "\\header {",
            "  title = \"\(safeTitle)\"",
            "  subtitle = \"\(safeSub)\"",
            "  composer = \"PolyBox Horological Acoustics Workstation\"",
            "  tagline = \"Engraved deterministically with quarter-tone & rational tuplet precision\"",
            "}",
            "",
            "\\score {",
            "  <<",
            "    \\new StaffGroup <<"
        ]

        for voice in activeVoices {
            let clefName = averageFrequencyHz(of: voice) < 220.0 ? "bass" : "treble"
            let durNum = lilyPondBaseDurationNumber(forActualCount: voice.actualTupletNotes, beatsInMeasure: beats, beatType: beatType)
            let isTuplet = (voice.actualTupletNotes != voice.normalReferenceNotes)

            ly.append("      \\new Staff \\with {")
            ly.append("        instrumentName = \"\(lilyEscaped(voice.staffTitle))\"")
            ly.append("        shortInstrumentName = \"R\(voice.rotorIndex + 1)\"")
            ly.append("      } {")
            ly.append("        \\clef \"\(clefName)\"")
            ly.append("        \\time \(beats)/\(beatType)")
            if voice.rotorIndex == activeVoices.first?.rotorIndex {
                ly.append("        \\tempo 4 = \(bpmInt)")
            }

            var barTokens: [String] = []
            for (idx, step) in voice.steps.enumerated() {
                let durStr = (idx == 0) ? "\(durNum)" : ""
                if step.isSounding {
                    let spelled = spellFrequencyHz(step.frequencyHz)
                    let accent = (idx == 0 || step.normalizedVelocity >= 0.88) ? "->" : ""
                    barTokens.append("\(spelled.lilyPondPitchToken)\(durStr)\(accent)")
                } else {
                    barTokens.append("r\(durStr)")
                }
            }
            let joinedNotes = barTokens.joined(separator: " ")

            for m in 1...measures {
                if isTuplet {
                    ly.append("        \\tuplet \(voice.actualTupletNotes)/\(voice.normalReferenceNotes) { \(joinedNotes) } | % Bar \(m)")
                } else {
                    ly.append("        \(joinedNotes) | % Bar \(m)")
                }
            }
            ly.append("      }")
        }

        ly.append("    >>")
        ly.append("  >>")
        ly.append("  \\layout {")
        ly.append("    \\context {")
        ly.append("      \\Score")
        ly.append("      proportionalNotationDuration = #(ly:make-moment 1/16)")
        ly.append("    }")
        ly.append("  }")
        ly.append("  \\midi { }")
        ly.append("}")
        return ly.joined(separator: "\n") + "\n"
    }

    // MARK: - 4. Standard MIDI File (SMF Format-1) 多轨微音律二进制导出器

    /// 将多转子复合连音声部无损编译为标准 Format-1 多轨 `.mid` 二进制数据（含 Conductor Track 0 速度/拍号元事件及各转子独立通道弯音微音律轨）
    public static func compileStandardMidiFormat1(
        workTitle: String,
        tempoBpm: Double,
        timeSignatureBeats: Int = 4,
        timeSignatureBeatType: Int = 4,
        measureRepeatCount: Int = 2,
        voices: [EngravedRotorTupletVoice]
    ) -> Data {
        let activeVoices = voices.isEmpty ? [defaultFallbackVoice()] : voices
        let clampedBpm = min(max(tempoBpm.isFinite ? tempoBpm : 96.0, 20.0), 320.0)
        let beats = min(max(timeSignatureBeats, 1), 16)
        let beatType = [2, 4, 8, 16].contains(timeSignatureBeatType) ? timeSignatureBeatType : 4
        let measures = min(max(measureRepeatCount, 1), 16)

        // PPQN 固定取 960 ticks/quarter（或 LCM 对齐至 <= 9600）确保多连音亚毫秒对齐
        let ppqn = min(9600, lcm(960, computeExactQuarterDivisions(voices: activeVoices, beatsPerMeasure: beats)))
        let measureTicks = (beats * ppqn * 4) / beatType

        // 构建 Track 0: Conductor Tempo, Time Signature & Title Meta Track
        var conductorPayload = Data()
        // Delta 0: Track Name (FF 03)
        let titleBytes = Array((workTitle.isEmpty ? "PolyBox Score" : workTitle).utf8.prefix(64))
        conductorPayload.append(contentsOf: encodeMidiVlq(0))
        conductorPayload.append(contentsOf: [0xFF, 0x03])
        conductorPayload.append(contentsOf: encodeMidiVlq(titleBytes.count))
        conductorPayload.append(contentsOf: titleBytes)

        // Delta 0: Time Signature (FF 58 04 nn dd cc bb)
        let denomPow2: UInt8
        switch beatType {
        case 2: denomPow2 = 1
        case 8: denomPow2 = 3
        case 16: denomPow2 = 4
        default: denomPow2 = 2
        }
        conductorPayload.append(contentsOf: [0x00, 0xFF, 0x58, 0x04, UInt8(beats), denomPow2, 24, 8])

        // Delta 0: Set Tempo (FF 51 03 tt tt tt microseconds per quarter note)
        let microsPerQuarter = UInt32(min(max((60_000_000.0 / clampedBpm).rounded(), 100_000.0), 6_000_000.0))
        conductorPayload.append(contentsOf: [
            0x00, 0xFF, 0x51, 0x03,
            UInt8((microsPerQuarter >> 16) & 0xFF),
            UInt8((microsPerQuarter >> 8) & 0xFF),
            UInt8(microsPerQuarter & 0xFF)
        ])

        // End of Track (FF 2F 00) at total score end
        let totalScoreTicks = measureTicks * measures
        conductorPayload.append(contentsOf: encodeMidiVlq(totalScoreTicks))
        conductorPayload.append(contentsOf: [0xFF, 0x2F, 0x00])

        var tracks: [Data] = [wrapMTrkChunk(conductorPayload)]

        // 构建每个转子的独立 MIDI 音轨（通道 = rotorIndex % 15，避开 GM 打击乐通道 9！）
        for voice in activeVoices {
            var trk = Data()
            let rawCh = voice.rotorIndex % 15
            let midiCh = UInt8(rawCh >= 9 ? rawCh + 1 : rawCh)

            // 音轨名称元事件
            let staffBytes = Array(voice.staffTitle.utf8.prefix(48))
            trk.append(contentsOf: [0x00, 0xFF, 0x03])
            trk.append(contentsOf: encodeMidiVlq(staffBytes.count))
            trk.append(contentsOf: staffBytes)

            // 声明弯音灵敏度 RPN 00 00 = ±2 半音以便单通道精确回放微音律偏移
            let cc: UInt8 = 0xB0 | midiCh
            trk.append(contentsOf: [
                0x00, cc, 101, 0x00,
                0x00, cc, 100, 0x00,
                0x00, cc, 6,   0x02,
                0x00, cc, 38,  0x00
            ])

            let stepTicks = max(2, measureTicks / voice.actualTupletNotes)
            let gateTicks = max(1, (stepTicks * 4) / 5)
            var pendingRestDelta = 0

            for _ in 0..<measures {
                for step in voice.steps {
                    if step.isSounding {
                        let contMidi = Midi2UmpAndMtsMicrotonalCodec.continuousMidiPitch(forFrequencyHz: step.frequencyHz)
                        let baseNote = min(max(Int(contMidi.rounded()), 0), 127)
                        let deltaSemi = min(max((contMidi - Double(baseNote)) / 2.0, -1.0), 1.0)
                        let bend14 = UInt16(min(max(8192 + Int((deltaSemi * 8191.0).rounded()), 0), 16383))
                        let vel7 = UInt8(min(max(Int((step.normalizedVelocity * 127.0).rounded()), 1), 127))

                        // 先在积累休止时间点发出 Pitch Bend，再零延迟发出 Note On，持续 gateTicks 后发出 Note Off
                        trk.append(contentsOf: encodeMidiVlq(pendingRestDelta))
                        trk.append(contentsOf: [0xE0 | midiCh, UInt8(bend14 & 0x7F), UInt8((bend14 >> 7) & 0x7F)])

                        trk.append(contentsOf: [0x00, 0x90 | midiCh, UInt8(baseNote), vel7])
                        trk.append(contentsOf: encodeMidiVlq(gateTicks))
                        trk.append(contentsOf: [0x80 | midiCh, UInt8(baseNote), 0x40])

                        pendingRestDelta = stepTicks - gateTicks
                    } else {
                        // MutedRubber 棱边绝不发射任何 Note On 字节，仅累加精确时值间隔！
                        pendingRestDelta += stepTicks
                    }
                }
            }

            trk.append(contentsOf: encodeMidiVlq(pendingRestDelta))
            trk.append(contentsOf: [0xFF, 0x2F, 0x00])
            tracks.append(wrapMTrkChunk(trk))
        }

        // 组装 MThd 文件头（14 字节：`MThd` + length `6` + format `1` + ntrks + division ppqn）
        var smf = Data()
        smf.append(contentsOf: [0x4D, 0x54, 0x68, 0x64, 0x00, 0x00, 0x00, 0x06, 0x00, 0x01])
        let nTracks = UInt16(tracks.count)
        smf.append(contentsOf: [UInt8((nTracks >> 8) & 0xFF), UInt8(nTracks & 0xFF)])
        let div16 = UInt16(min(ppqn, 32767))
        smf.append(contentsOf: [UInt8((div16 >> 8) & 0xFF), UInt8(div16 & 0xFF)])

        for t in tracks {
            smf.append(t)
        }
        return smf
    }

    /// 一键联合编译 MusicXML 4.0、GNU LilyPond 2.24 与 Format-1 SMF 三大交付物包裹
    public static func engraveCompleteScoreBundle(
        workTitle: String,
        temperamentTitle: String,
        tempoBpm: Double,
        timeSignatureBeats: Int = 4,
        timeSignatureBeatType: Int = 4,
        measureRepeatCount: Int = 2,
        voices: [EngravedRotorTupletVoice]
    ) -> EngravedScoreArtifactBundle {
        let divisions = computeExactQuarterDivisions(voices: voices, beatsPerMeasure: timeSignatureBeats)
        let xml = compileMusicXml40(
            workTitle: workTitle,
            temperamentTitle: temperamentTitle,
            tempoBpm: tempoBpm,
            timeSignatureBeats: timeSignatureBeats,
            timeSignatureBeatType: timeSignatureBeatType,
            measureRepeatCount: measureRepeatCount,
            voices: voices
        )
        let ly = compileLilyPond224(
            workTitle: workTitle,
            temperamentTitle: temperamentTitle,
            tempoBpm: tempoBpm,
            timeSignatureBeats: timeSignatureBeats,
            timeSignatureBeatType: timeSignatureBeatType,
            measureRepeatCount: measureRepeatCount,
            voices: voices
        )
        let smf = compileStandardMidiFormat1(
            workTitle: workTitle,
            tempoBpm: tempoBpm,
            timeSignatureBeats: timeSignatureBeats,
            timeSignatureBeatType: timeSignatureBeatType,
            measureRepeatCount: measureRepeatCount,
            voices: voices
        )
        return EngravedScoreArtifactBundle(
            workTitle: workTitle,
            exactQuarterDivisionsLcm: divisions,
            musicXml40Source: xml,
            lilyPond224Source: ly,
            format1SmfBytes: smf
        )
    }

    // MARK: - Private Helpers

    private static func encodeMidiVlq(_ value: Int) -> [UInt8] {
        var v = max(0, value)
        var buffer: [UInt8] = [UInt8(v & 0x7F)]
        v >>= 7
        while v > 0 {
            buffer.append(UInt8((v & 0x7F) | 0x80))
            v >>= 7
        }
        return buffer.reversed()
    }

    private static func wrapMTrkChunk(_ payload: Data) -> Data {
        var out = Data([0x4D, 0x54, 0x72, 0x6B]) // "MTrk"
        let len = UInt32(payload.count)
        out.append(contentsOf: [
            UInt8((len >> 24) & 0xFF),
            UInt8((len >> 16) & 0xFF),
            UInt8((len >> 8) & 0xFF),
            UInt8(len & 0xFF)
        ])
        out.append(payload)
        return out
    }

    private static func averageFrequencyHz(of voice: EngravedRotorTupletVoice) -> Double {
        let sounding = voice.steps.filter(\.isSounding)
        guard !sounding.isEmpty else { return 261.63 }
        return sounding.reduce(0.0) { $0 + $1.frequencyHz } / Double(sounding.count)
    }

    private static func musicXmlNoteTypeString(forActualCount actual: Int, beatsInMeasure: Int) -> String {
        let ratio = Double(actual) / Double(max(1, beatsInMeasure))
        if ratio <= 0.6 { return "half" }
        if ratio < 1.8  { return "quarter" }
        if ratio < 3.6  { return "eighth" }
        if ratio < 7.2  { return "16th" }
        return "32nd"
    }

    private static func lilyPondBaseDurationNumber(forActualCount actual: Int, beatsInMeasure: Int, beatType: Int) -> Int {
        let ratio = Double(actual) / Double(max(1, beatsInMeasure))
        if ratio <= 0.6 { return max(1, beatType / 2) }
        if ratio < 1.8  { return beatType }
        if ratio < 3.6  { return beatType * 2 }
        if ratio < 7.2  { return beatType * 4 }
        return beatType * 8
    }

    private static func xmlEscaped(_ raw: String) -> String {
        raw
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&apos;")
    }

    private static func lilyEscaped(_ raw: String) -> String {
        raw
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }

    private static func defaultFallbackVoice() -> EngravedRotorTupletVoice {
        EngravedRotorTupletVoice(
            rotorIndex: 0,
            staffTitle: "Rotor I — Reference Pentagon (5:4)",
            actualTupletNotes: 5,
            normalReferenceNotes: 4,
            steps: [
                .init(isSounding: true, frequencyHz: 261.625565, normalizedVelocity: 0.92, edgeAnnotation: "1/1"),
                .init(isSounding: true, frequencyHz: 327.031956, normalizedVelocity: 0.76, edgeAnnotation: "5/4"),
                .init(isSounding: false, frequencyHz: 392.438348, normalizedVelocity: 0.0, edgeAnnotation: "Muted"),
                .init(isSounding: true, frequencyHz: 392.438348, normalizedVelocity: 0.81, edgeAnnotation: "3/2"),
                .init(isSounding: true, frequencyHz: 457.844739, normalizedVelocity: 0.74, edgeAnnotation: "7/4")
            ]
        )
    }
}
