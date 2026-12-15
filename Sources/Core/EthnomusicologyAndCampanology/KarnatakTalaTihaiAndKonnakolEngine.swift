import Foundation

/// 【职责说明】：标识南印度古典卡纳塔克音乐（Karnatak Sangita）苏拉迪七大塔拉体系（*Suladi Sapta Tala*）的七种母体节拍结构枚举。
/// 【设计模式】：民族节拍代数语法枚举（Suladi Sapta Tala Grammar Enum）。
/// 【设计原则】：遵循开闭原则（OCP），每个枚举通过代数串精确编码 *Laghu* (`I`, 可变拍数 $J$)、*Drutam* (`O`, 固定 2 拍) 与 *Anudrutam* (`U`, 固定 1 拍) 肢体击拍组件序列。
public enum KarnatakSuladiTalaFamily: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Dhruva Tala (`I O I I` -> 总拍数 $3J + 2$)
    case dhruva = "Dhruva"
    /// Matya Tala (`I O I` -> 总拍数 $2J + 2$)
    case matya = "Matya"
    /// Rupaka Tala (`O I` -> 总拍数 $J + 2$)
    case rupaka = "Rupaka"
    /// Jhampa Tala (`I U O` -> 总拍数 $J + 3$)
    case jhampa = "Jhampa"
    /// Triputa Tala (`I O O` -> 总拍数 $J + 4$，Chatusra $J=4$ 即 8 拍 *Adi Tala*)
    case triputa = "Triputa"
    /// Ata Tala (`I I O O` -> 总拍数 $2J + 4$)
    case ata = "Ata"
    /// Eka Tala (`I` -> 总拍数 $J$)
    case eka = "Eka"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 【职责说明】：区分 *Laghu*、*Drutam* 与 *Anudrutam* 三类传统 *Anga* 手势节段符号的枚举。
    /// 【设计模式】：语法终结符枚举（Anga Gesture Terminal Symbol）。
    /// 【设计原则】：遵循单一职责原则（SRP）。
    public enum AngaGestureUnit: String, Codable, Sendable {
        /// Laghu (`I`)：1 次掌击加 $J - 1$ 次小指起计指
        case laghuI = "I"
        /// Drutam (`O`)：1 次掌击加 1 次翻掌挥手（恒为 2 *Aksharas*）
        case drutamO = "O"
        /// Anudrutam (`U`)：单次掌击（恒为 1 *Akshara*）
        case anudrutamU = "U"
    }

    /// 该母体塔拉的有序 *Anga* 组件列表
    public var angaSequence: [AngaGestureUnit] {
        switch self {
        case .dhruva:  return [.laghuI, .drutamO, .laghuI, .laghuI]
        case .matya:   return [.laghuI, .drutamO, .laghuI]
        case .rupaka:  return [.drutamO, .laghuI]
        case .jhampa:  return [.laghuI, .anudrutamU, .drutamO]
        case .triputa: return [.laghuI, .drutamO, .drutamO]
        case .ata:     return [.laghuI, .laghuI, .drutamO, .drutamO]
        case .eka:     return [.laghuI]
        }
    }

    /// 符号串签名（如 `"I O O"`）
    public var angaSignature: String {
        angaSequence.map(\.rawValue).joined(separator: " ")
    }
}

/// 【职责说明】：标识卡纳塔克律学中的五种神圣细分基数（*Pancha Jati / Pancha Nadai-Gati*：`3, 4, 5, 7, 9`）。
/// 【设计模式】：五元数论基数枚举（Karnatak Five-Radix Subdivision Enum）。
/// 【设计原则】：遵循单一职责原则（SRP），通过 `7 Talas × 5 Jatis × 5 Gatis` 精确张成完整的 `175` 种古典卡纳塔克节奏矩阵。
public enum KarnatakPanchaJatiRadix: Int, Codable, CaseIterable, Sendable, Identifiable {
    /// Tisra（3 单元：`Ta Ki Ta`）
    case tisra3 = 3
    /// Chatusra（4 单元：`Ta Ka Di Mi`）
    case chatusra4 = 4
    /// Khanda（5 单元：`Ta Ka Ta Ki Ta`）
    case khanda5 = 5
    /// Misra（7 单元：`Ta Ki Ta Ta Ka Di Mi`）
    case misra7 = 7
    /// Sankirna（9 单元：`Ta Ka Di Mi Ta Ka Ta Ki Ta`）
    case sankirna9 = 9

    /// Identifiable 唯一整数基数键
    public var id: Int { rawValue }

    /// 梵文/泰米尔古典学术术语名称
    public var sanskritName: String {
        switch self {
        case .tisra3: return "Tisra (3)"
        case .chatusra4: return "Chatusra (4)"
        case .khanda5: return "Khanda (5)"
        case .misra7: return "Misra (7)"
        case .sankirna9: return "Sankirna (9)"
        }
    }

    /// 该基数对应的标准南印度口传打击乐音节组（*Konnakol / Solkattu*）
    public var canonicalKonnakolSyllables: [String] {
        switch self {
        case .tisra3:
            return ["Ta", "Ki", "Ta"]
        case .chatusra4:
            return ["Ta", "Ka", "Di", "Mi"]
        case .khanda5:
            return ["Ta", "Ka", "Ta", "Ki", "Ta"]
        case .misra7:
            return ["Ta", "Ki", "Ta", "Ta", "Ka", "Di", "Mi"]
        case .sankirna9:
            return ["Ta", "Ka", "Di", "Mi", "Ta", "Ka", "Ta", "Ki", "Ta"]
        }
    }
}

/// 【职责说明】：描述 175 种苏拉迪塔拉矩阵中某一个具体 `(Tala, Jati, Gati)` 单元的完整手势拍点图、总拍数（*Aksharas*）与总微脉冲数（*Matras*）。
/// 【设计模式】：卡纳塔克塔拉周期编译值对象（Compiled Karnatak Tala Cycle DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式标注每一次掌击、计指与翻掌挥手重音供转子棱边强弱映射。
public struct CompiledKarnatakTalaCell: Equatable, Codable, Sendable, Identifiable {
    /// 【职责说明】：单拍（Akshara）上的卡纳塔克传统手势（*Kriya*）类型枚举。
    /// 【设计模式】：手势动作标签枚举（Kriya Hand Gesture Tag）。
    /// 【设计原则】：遵循单一职责原则（SRP）。
    public enum KriyaAction: String, Codable, Sendable {
        /// Sam 周期起始主掌击
        case samPrimaryClap = "Sam Clap"
        /// 次级 Anga 起始掌击
        case angaClap = "Clap"
        /// Laghu 小指起计指
        case fingerCount = "Finger"
        /// Drutam 翻掌空挥（Visarjita）
        case waveVisarjita = "Wave"
    }

    /// 唯一矩阵键（如 `"Triputa-4-5"`）
    public let id: String
    /// 母体塔拉族
    public let family: KarnatakSuladiTalaFamily
    /// Laghu 拍数基数（Jati）
    public let jati: KarnatakPanchaJatiRadix
    /// 每拍细分微脉冲基数（Nadai / Gati）
    public let gati: KarnatakPanchaJatiRadix
    /// 面向演奏家的传统复合命名
    public let classicalDisplayName: String
    /// 一整轮包含的宏观手势拍数（*Aksharas*）
    public let totalAksharaBeats: Int
    /// 一整轮包含的微观高速脉冲总数（*Matras*）
    public let totalSubdivisionMatras: Int
    /// 长度为 `totalAksharaBeats` 的逐拍手势动作序列
    public let kriyaTimeline: [KriyaAction]
    /// 各 *Anga* 分段起始的微脉冲偏移索引数组
    public let angaAccentMatraOffsets: [Int]

    /// 构造编译后的 175 矩阵单元
    public init(
        family: KarnatakSuladiTalaFamily,
        jati: KarnatakPanchaJatiRadix,
        gati: KarnatakPanchaJatiRadix,
        classicalDisplayName: String,
        totalAksharaBeats: Int,
        totalSubdivisionMatras: Int,
        kriyaTimeline: [KriyaAction],
        angaAccentMatraOffsets: [Int]
    ) {
        self.id = "\(family.rawValue)-\(jati.rawValue)-\(gati.rawValue)"
        self.family = family
        self.jati = jati
        self.gati = gati
        self.classicalDisplayName = classicalDisplayName
        self.totalAksharaBeats = totalAksharaBeats
        self.totalSubdivisionMatras = totalSubdivisionMatras
        self.kriyaTimeline = kriyaTimeline
        self.angaAccentMatraOffsets = angaAccentMatraOffsets
    }
}

/// 【职责说明】：承载丢番图三次收束终止式（*Tihai / Mora*：$3P + 2G = M_{\text{avail}} + 1$）的精确解算方案。
/// 【设计模式】：丢番图节奏收束解值对象（Diophantine Tihai Cadence Solution DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），完整给出乐句长度 $P$、静默间隙 $G$、起奏脉冲偏移、是否为无缝 *Bedam Tihai* ($G=0$) 及全套 *Konnakol* 朗诵谱。
public struct DiophantineTihaiSolution: Equatable, Codable, Sendable, Identifiable {
    /// 唯一方案标识键
    public let id: String
    /// 跨越的总微脉冲预算
    public let availableMatrasBeforeSam: Int
    /// 单遍母题句长度 $P$
    public let phraseLengthMatrasP: Int
    /// 两遍之间的连接休止间隙长度 $G$
    public let gapLengthMatrasG: Int
    /// 三遍母题各自的起始微脉冲坐标 `[0, P + G, 2*(P + G)]`
    public let statementStartOffsets: [Int]
    /// 第三遍最后一个音节落槌的精确微脉冲坐标（恒等于 `availableMatrasBeforeSam`）
    public let finalThamResolutionOffset: Int
    /// 是否为零间隙无缝 *Bedam Tihai*
    public var isBedamGapless: Bool { gapLengthMatrasG == 0 }
    /// 生成的完整口传打击乐 *Konnakol* 音节序列
    public let konnakolRecitationTokens: [String]

    /// 构造丢番图 Tihai 收束解
    public init(
        availableMatrasBeforeSam: Int,
        phraseLengthMatrasP: Int,
        gapLengthMatrasG: Int,
        statementStartOffsets: [Int],
        finalThamResolutionOffset: Int,
        konnakolRecitationTokens: [String]
    ) {
        self.id = "TIHAI-M\(availableMatrasBeforeSam)-P\(phraseLengthMatrasP)-G\(gapLengthMatrasG)"
        self.availableMatrasBeforeSam = availableMatrasBeforeSam
        self.phraseLengthMatrasP = phraseLengthMatrasP
        self.gapLengthMatrasG = gapLengthMatrasG
        self.statementStartOffsets = statementStartOffsets
        self.finalThamResolutionOffset = finalThamResolutionOffset
        self.konnakolRecitationTokens = konnakolRecitationTokens
    }
}

/// 【职责说明】：标识卡纳塔克古典器乐与打击乐独奏（*Tani Avartanam*）中的五种几何伸缩句法轮廓（*Shad-Yati*）。
/// 【设计模式】：几何句法变形策略枚举（Karnatak Yati Geometric Contour Strategy）。
/// 【设计原则】：遵循开闭原则（OCP），支持算术级数收缩、扩张、沙漏与桶形对称节奏序列生成。
public enum KarnatakYatiContourKind: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Sama Yati：等宽管道形
    case samaUniform = "Sama (Uniform Pipe)"
    /// Gopuchha Yati：牛尾渐缩形
    case gopuchhaCowsTail = "Gopuchha (Cow's Tail Taper)"
    /// Srotovaha Yati：江河入海渐阔形
    case srotovahaRiverWidening = "Srotovaha (Widening River)"
    /// Damaru Yati：湿婆沙漏鼓形
    case damaruHourglass = "Damaru (Shiva Hourglass)"
    /// Mridanga Yati：双面木桶鼓腹形
    case mridangaBarrel = "Mridanga (Barrel Swell)"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：完整实现南印度卡纳塔克 `7 × 5 × 5 = 175` 种苏拉迪塔拉矩阵生成、丢番图 *Bedam / Damdar Tihai* 精确到 *Sam* 收束方程求解、*Shad-Yati* 几何伸缩句法以及 *Konnakol* 音节谱编译的计算民族律动引擎。
/// 【设计模式】：数论节拍编译器与丢番图方程求解器（Diophantine Cadence & Tala Matrix Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），严格通过整数同余算术保证所有 *Tihai* 第三遍末音 100% 精确命中目标 *Sam* 零拍差。
public struct KarnatakTalaTihaiAndKonnakolEngine: Sendable {

    /// 构造无状态卡纳塔克塔拉与 Tihai 求解引擎
    public init() {}

    /// 编译单个 `(family, jati, gati)` 组合的完整手势拍点与微脉冲矩阵单元
    public static func compileTalaCell(
        family: KarnatakSuladiTalaFamily,
        jati: KarnatakPanchaJatiRadix = .chatusra4,
        gati: KarnatakPanchaJatiRadix = .chatusra4
    ) -> CompiledKarnatakTalaCell {
        var kriyas: [CompiledKarnatakTalaCell.KriyaAction] = []
        var angaMatraOffsets: [Int] = []
        var runningAksharas = 0

        for (angaIdx, anga) in family.angaSequence.enumerated() {
            angaMatraOffsets.append(runningAksharas * gati.rawValue)
            let firstClap: CompiledKarnatakTalaCell.KriyaAction = (angaIdx == 0) ? .samPrimaryClap : .angaClap

            switch anga {
            case .laghuI:
                kriyas.append(firstClap)
                for _ in 1..<jati.rawValue {
                    kriyas.append(.fingerCount)
                }
                runningAksharas += jati.rawValue
            case .drutamO:
                kriyas.append(firstClap)
                kriyas.append(.waveVisarjita)
                runningAksharas += 2
            case .anudrutamU:
                kriyas.append(firstClap)
                runningAksharas += 1
            }
        }

        let isAdiTala = (family == .triputa && jati == .chatusra4)
        let baseName = isAdiTala
            ? "Adi Tala (Chatusra Triputa)"
            : "\(jati.sanskritName) Jati \(family.rawValue) Tala"
        let fullName = "\(baseName) · \(gati.sanskritName) Nadai"

        return CompiledKarnatakTalaCell(
            family: family,
            jati: jati,
            gati: gati,
            classicalDisplayName: fullName,
            totalAksharaBeats: runningAksharas,
            totalSubdivisionMatras: runningAksharas * gati.rawValue,
            kriyaTimeline: kriyas,
            angaAccentMatraOffsets: angaMatraOffsets
        )
    }

    /// 枚举全部 `7 × 5 × 5 = 175` 个古典卡纳塔克苏拉迪塔拉矩阵单元
    public static func enumerateAll175SuladiTalaCells() -> [CompiledKarnatakTalaCell] {
        var all: [CompiledKarnatakTalaCell] = []
        all.reserveCapacity(175)
        for fam in KarnatakSuladiTalaFamily.allCases {
            for jat in KarnatakPanchaJatiRadix.allCases {
                for gat in KarnatakPanchaJatiRadix.allCases {
                    all.append(compileTalaCell(family: fam, jati: jat, gati: gat))
                }
            }
        }
        return all
    }

    /// 精确求解所有满足 $3P + 2G = M_{\text{avail}} + 1$ 的正整数丢番图 *Tihai* 收束方案
    public static func solveDiophantineTihaiCadences(
        cycleMatras: Int,
        eduppuStartMatra: Int = 0,
        cyclesToSpan: Int = 1,
        minimumPhraseMatras: Int = 3
    ) -> [DiophantineTihaiSolution] {
        let safeCycle = min(max(cycleMatras, 4), 512)
        let safeStart = min(max(eduppuStartMatra, 0), safeCycle - 1)
        let spans = min(max(cyclesToSpan, 1), 4)
        let availableM = (spans * safeCycle) - safeStart
        let targetRhs = availableM + 1
        let minP = max(2, minimumPhraseMatras)

        var solutions: [DiophantineTihaiSolution] = []
        let maxGap = max(0, (targetRhs - 3 * minP) / 2)

        for g in 0...maxGap {
            let rem = targetRhs - 2 * g
            guard rem > 0, (rem % 3) == 0 else { continue }
            let p = rem / 3
            guard p >= minP else { continue }

            let phraseTokens = buildKonnakolPhrase(ofLength: p)
            let gapTokens: [String] = (0..<g).map { idx in idx == 0 ? "[—]" : "·" }

            var fullRecitation: [String] = []
            fullRecitation.reserveCapacity(targetRhs)
            fullRecitation.append(contentsOf: phraseTokens)
            fullRecitation.append(contentsOf: gapTokens)
            fullRecitation.append(contentsOf: phraseTokens)
            fullRecitation.append(contentsOf: gapTokens)
            var thirdPass = phraseTokens
            if !thirdPass.isEmpty {
                thirdPass[thirdPass.count - 1] = "THAM!"
            }
            fullRecitation.append(contentsOf: thirdPass)

            let starts = [0, p + g, 2 * (p + g)]
            let finalOffset = 3 * p + 2 * g - 1

            solutions.append(
                DiophantineTihaiSolution(
                    availableMatrasBeforeSam: availableM,
                    phraseLengthMatrasP: p,
                    gapLengthMatrasG: g,
                    statementStartOffsets: starts,
                    finalThamResolutionOffset: finalOffset,
                    konnakolRecitationTokens: fullRecitation
                )
            )
        }

        return solutions
    }

    /// 将一个正整数微脉冲词长度 $L$ 唯一分解为地道南印度 *Konnakol* 音节数组，末尾以重音 `"Tham"` 收尾
    public static func buildKonnakolPhrase(ofLength length: Int) -> [String] {
        let n = max(1, length)
        if n == 1 { return ["Tham"] }
        if n == 2 { return ["Ta", "Tham"] }
        if n == 3 { return ["Ta", "Ki", "Tham"] }
        if n == 4 { return ["Ta", "Ka", "Di", "Tham"] }
        if n == 5 { return ["Ta", "Di", "Gi", "Na", "Tham"] }

        var remaining = n - 5
        var prefix: [String] = []
        while remaining >= 4 {
            if remaining == 6 {
                prefix.append(contentsOf: ["Ta", "Ki", "Ta", "Ta", "Ki", "Ta"])
                remaining = 0
            } else {
                prefix.append(contentsOf: ["Ta", "Ka", "Di", "Mi"])
                remaining -= 4
            }
        }
        if remaining == 3 {
            prefix.append(contentsOf: ["Ta", "Ki", "Ta"])
        } else if remaining == 2 {
            prefix.append(contentsOf: ["Ta", "Ka"])
        } else if remaining == 1 {
            prefix.append("Ta")
        }
        prefix.append(contentsOf: ["Ta", "Di", "Gi", "Na", "Tham"])
        return prefix
    }

    /// 按指定的卡纳塔克 *Yati* 几何轮廓生成分段长度序列及串联后的完整 *Konnakol* 音节流
    public static func generateYatiContourPhrase(
        contour: KarnatakYatiContourKind,
        anchorLength: Int = 7,
        stepDelta: Int = 2,
        stageCount: Int = 5
    ) -> (segmentLengths: [Int], totalMatras: Int, konnakolStream: [String]) {
        let base = min(max(anchorLength, 3), 17)
        let delta = min(max(stepDelta, 1), 4)
        let stages = min(max(stageCount, 3), 9)
        let half = stages / 2

        let lengths: [Int]
        switch contour {
        case .samaUniform:
            lengths = Array(repeating: base, count: stages)
        case .gopuchhaCowsTail:
            lengths = (0..<stages).map { i in max(1, base + (stages - 1 - i) * delta - (stages / 2) * delta) }
        case .srotovahaRiverWidening:
            lengths = (0..<stages).map { i in max(1, base + i * delta - (stages / 2) * delta) }
        case .damaruHourglass:
            lengths = (0..<stages).map { i in
                let distFromWaist = abs(i - half)
                return max(1, max(1, base - half * delta) + distFromWaist * delta)
            }
        case .mridangaBarrel:
            lengths = (0..<stages).map { i in
                let distFromCenter = abs(i - half)
                return max(1, base - distFromCenter * delta)
            }
        }

        var stream: [String] = []
        for len in lengths {
            stream.append(contentsOf: buildKonnakolPhrase(ofLength: len))
        }
        return (lengths, lengths.reduce(0, +), stream)
    }
}
