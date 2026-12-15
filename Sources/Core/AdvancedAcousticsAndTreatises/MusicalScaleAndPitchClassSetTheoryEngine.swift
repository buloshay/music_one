import Foundation

/// 【职责说明】：描述三和弦调性品质（大三和弦与小三和弦），用于新里曼变换群（P/L/R/S/N/H）与 Tonnetz 声部进行路径求解。
/// 【设计模式】：新里曼和弦品质值枚举（Neo-Riemannian Triad Mode）。
/// 【设计原则】：遵循开闭原则（OCP）与纯英文界面规范。
public enum NeoRiemannianTriadQuality: String, CaseIterable, Hashable, Sendable {
    /// 大三和弦（根音 +4 +7）
    case major = "Major"
    /// 小三和弦（根音 +3 +7）
    case minor = "Minor"
}

/// 【职责说明】：描述新里曼群论（David Lewin / Richard Cohn）中的六种标准保共同音三和弦变换算子（P、L、R、S、N、H）。
/// 【设计模式】：变换群算子枚举策略（Neo-Riemannian Group Operator）。
/// 【设计原则】：保持纯数学不可变语义，所有算子均满足对合性（两次连续作用恒等于单位元）。
public enum NeoRiemannianOperator: String, CaseIterable, Identifiable, Sendable {
    /// P（Parallel 同主音变换）：C Major <-> C Minor（移动三音 1 半音）
    case parallelP = "P"
    /// L（Leading-Tone Exchange 导音交换）：C Major <-> E Minor（移动根音/五音 1 半音）
    case leadingToneL = "L"
    /// R（Relative 关系大小调变换）：C Major <-> A Minor（移动五音/根音 2 半音）
    case relativeR = "R"
    /// S（Slide 滑移变换 = LPR）：C Major <-> C# Minor（保留三音，外声部反向半音滑移）
    case slideS = "S"
    /// N（Nebenverwandt 邻近关系 = RLP）：C Major <-> F Minor
    case nebenverwandtN = "N"
    /// H（Hexatonic Pole 六音极点 = LPL）：C Major <-> Ab Minor（零共同音但总声部进行仅 3 半音）
    case hexatonicPoleH = "H"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：表示 24 个标准大小三和弦之一（12 根音 × 2 品质），支持新里曼变换运算与半音音级展开。
/// 【设计模式】：不可变三和弦群元素值对象（Triad Group Element）。
/// 【设计原则】：遵循值类型不可变性与群论封闭性。
public struct NeoRiemannianTriad: Hashable, Sendable {
    /// 根音音级（0=C, 1=C#, ..., 11=B）
    public let rootPitchClass: Int
    /// 大三或小三品质
    public let quality: NeoRiemannianTriadQuality

    /// 构造规范化的三和弦节点
    public init(rootPitchClass: Int, quality: NeoRiemannianTriadQuality) {
        self.rootPitchClass = ((rootPitchClass % 12) + 12) % 12
        self.quality = quality
    }

    /// 展开为 3 个半音音级数组（0..11）
    public var pitchClasses: [Int] {
        let third = (rootPitchClass + (quality == .major ? 4 : 3)) % 12
        let fifth = (rootPitchClass + 7) % 12
        return [rootPitchClass, third, fifth]
    }

    /// 英文可读和弦标记（例如 "C Maj", "Ab Min"）
    public var displayName: String {
        let names = ["C", "Db", "D", "Eb", "E", "F", "Gb", "G", "Ab", "A", "Bb", "B"]
        let suffix = (quality == .major) ? "Maj" : "Min"
        return "\(names[rootPitchClass]) \(suffix)"
    }
}

/// 【职责说明】：描述 Allen Forte 音级集合理论（Pitch-Class Set Theory）的完整群论分析报告，包含规范序、素形式（Prime Form）、6 维音程类向量（ICV）与对称阶次。
/// 【设计模式】：音级集合分析只读快照（Immutable Forte Pitch-Class Set Report）。
/// 【设计原则】：保持纯数学确定性结构，支持 Z 关系对检测与跨集合补集对照。
public struct FortePitchClassSetReport: Sendable {
    /// 规范化去重后的输入音级集合（升序 0..11）
    public let normalizedPitchClasses: [Int]
    /// 集合势（Cardinality，包含的不同音级数目 0..12）
    public let cardinality: Int
    /// 紧凑规范序（Normal Order）
    public let normalOrder: [Int]
    /// 二面体群 D_12（移调 + 倒影）下的唯一素形式（Prime Form）
    public let primeForm: [Int]
    /// 6 维音程类向量 `<ic1, ic2, ic3, ic4, ic5, ic6>`
    public let intervalClassVector6: [Int]
    /// 匹配到的 Allen Forte 经典集合编号（例如 "4-Z15", "6-35", "7-35"）
    public let matchedForteCatalogName: String
    /// 移调对称阶次（1..12，表示保持集合不变的移调操作数）
    public let transpositionalSymmetryDegree: Int
    /// 倒影对称阶次（0..12，表示保持集合不变的倒影操作数）
    public let inversionalSymmetryDegree: Int
    /// 6 维 ICV 格式化字符串（例如 "<1,1,1,1,1,1>"）
    public let icvFormatted: String

    /// 构造 Forte 音级集合分析报告
    public init(
        normalizedPitchClasses: [Int],
        cardinality: Int,
        normalOrder: [Int],
        primeForm: [Int],
        intervalClassVector6: [Int],
        matchedForteCatalogName: String,
        transpositionalSymmetryDegree: Int,
        inversionalSymmetryDegree: Int,
        icvFormatted: String
    ) {
        self.normalizedPitchClasses = normalizedPitchClasses
        self.cardinality = cardinality
        self.normalOrder = normalOrder
        self.primeForm = primeForm
        self.intervalClassVector6 = intervalClassVector6
        self.matchedForteCatalogName = matchedForteCatalogName
        self.transpositionalSymmetryDegree = transpositionalSymmetryDegree
        self.inversionalSymmetryDegree = inversionalSymmetryDegree
        self.icvFormatted = icvFormatted
    }
}

/// 【职责说明】：描述历史代表性 Forte 音级集合字典条目（含编号、英文名、素形式与 Z 关系配对提示）。
/// 【设计模式】：静态字典条目值对象（Curated Forte Set Entry）。
/// 【设计原则】：遵循值类型不可变性与纯英文术语规范。
public struct CuratedForteSetEntry: Identifiable, Sendable {
    /// Forte 标准编号（如 "3-11", "4-Z15", "7-35"）
    public let id: String
    /// 英文音乐理论通称（如 "Major/Minor Triad", "All-Interval Tetrachord A"）
    public let commonTitle: String
    /// 唯一素形式数组
    public let primeForm: [Int]
    /// 若存在 Z 关系搭档则记录其 Forte 编号（如 "4-Z29"），否则为 "None"
    public let zMateForteID: String

    /// 构造经典 Forte 集合条目
    public init(id: String, commonTitle: String, primeForm: [Int], zMateForteID: String = "None") {
        self.id = id
        self.commonTitle = commonTitle
        self.primeForm = primeForm
        self.zMateForteID = zMateForteID
    }
}

/// 【职责说明】：表示解析或导出后的完整 Scala `.scl` 音阶档案，包含描述标题、音级数、纯音分数组与验证状态。
/// 【设计模式】：微音律交换格式领域模型（Scala .scl Document Model）。
/// 【设计原则】：遵循单一职责原则（SRP），严格校验注释、比例分数 `p/q` 与浮点数音分格式。
public struct ParsedScalaScaleDocument: Sendable {
    /// 音阶描述行（Scala `.scl` 第一条非注释行）
    public let description: String
    /// 声明的周期音级总数
    public let declaredNoteCount: Int
    /// 完整音级音分数组（以 0.0 起点包含至周期终点，例如 1200.0）
    public let scaleDegreesCents: [Double]
    /// 音阶周期跨度（音分，通常为 1200.0 八度，亦可为 Bohlen-Pierce 1901.955）
    public let equavePeriodCents: Double
    /// 是否通过语法与单调递增校验
    public let isValidDocument: Bool
    /// 校验诊断消息（纯英文）
    public let validationMessage: String

    /// 构造解析后的 Scala `.scl` 文档模型
    public init(
        description: String,
        declaredNoteCount: Int,
        scaleDegreesCents: [Double],
        equavePeriodCents: Double,
        isValidDocument: Bool,
        validationMessage: String
    ) {
        self.description = description
        self.declaredNoteCount = declaredNoteCount
        self.scaleDegreesCents = scaleDegreesCents
        self.equavePeriodCents = equavePeriodCents
        self.isValidDocument = isValidDocument
        self.validationMessage = validationMessage
    }
}

/// 【职责说明】：提供 Allen Forte 音级集合理论完整二面体群求解器（规范序、素形式、ICV、Z 关系对与 36 经典集合辞典）、新里曼 Tonnetz 变换群与最短声部路径 BFS 求解器，以及标准 Scala `.scl` / `.kbm` 解析与导出引擎。
/// 【设计模式】：集合论、变换群与微音律格式求解门面（Pitch-Class Set, Neo-Riemannian & Scala Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性求解规范，零隐式全局状态。
public enum MusicalScaleAndPitchClassSetTheoryEngine {
    /// 36 组音乐史上最具代表性的 Allen Forte 音级集合辞典（涵盖三音至九音集合与全部经典 Z 关系对）
    public static let curated36ForteCatalog: [CuratedForteSetEntry] = [
        CuratedForteSetEntry(id: "3-1", commonTitle: "Chromatic Trichord", primeForm: [0, 1, 2]),
        CuratedForteSetEntry(id: "3-2", commonTitle: "Phrygian Trichord", primeForm: [0, 1, 3]),
        CuratedForteSetEntry(id: "3-3", commonTitle: "Major-Minor Trichord", primeForm: [0, 1, 4]),
        CuratedForteSetEntry(id: "3-4", commonTitle: "Incomplete Major Seventh", primeForm: [0, 1, 5]),
        CuratedForteSetEntry(id: "3-5", commonTitle: "Viennese Fourth-Tritone Trichord", primeForm: [0, 1, 6]),
        CuratedForteSetEntry(id: "3-6", commonTitle: "Whole-Tone Trichord", primeForm: [0, 2, 4]),
        CuratedForteSetEntry(id: "3-7", commonTitle: "Incomplete Minor Seventh", primeForm: [0, 2, 5]),
        CuratedForteSetEntry(id: "3-8", commonTitle: "Italian Augmented Sixth", primeForm: [0, 2, 6]),
        CuratedForteSetEntry(id: "3-9", commonTitle: "Quartal / Suspended Trichord", primeForm: [0, 2, 7]),
        CuratedForteSetEntry(id: "3-10", commonTitle: "Diminished Triad", primeForm: [0, 3, 6]),
        CuratedForteSetEntry(id: "3-11", commonTitle: "Major / Minor Triad", primeForm: [0, 3, 7]),
        CuratedForteSetEntry(id: "3-12", commonTitle: "Augmented Triad", primeForm: [0, 4, 8]),
        CuratedForteSetEntry(id: "4-1", commonTitle: "B-A-C-H Chromatic Tetrachord", primeForm: [0, 1, 2, 3]),
        CuratedForteSetEntry(id: "4-9", commonTitle: "Bartok Z-Cell (Two Tritones)", primeForm: [0, 1, 6, 7]),
        CuratedForteSetEntry(id: "4-Z15", commonTitle: "All-Interval Tetrachord A", primeForm: [0, 1, 4, 6], zMateForteID: "4-Z29"),
        CuratedForteSetEntry(id: "4-19", commonTitle: "Minor-Major Seventh Chord", primeForm: [0, 1, 4, 8]),
        CuratedForteSetEntry(id: "4-20", commonTitle: "Major Seventh Chord", primeForm: [0, 1, 5, 8]),
        CuratedForteSetEntry(id: "4-23", commonTitle: "Quartal Tetrachord", primeForm: [0, 2, 5, 7]),
        CuratedForteSetEntry(id: "4-25", commonTitle: "French Augmented Sixth", primeForm: [0, 2, 6, 8]),
        CuratedForteSetEntry(id: "4-26", commonTitle: "Minor Seventh Chord", primeForm: [0, 3, 5, 8]),
        CuratedForteSetEntry(id: "4-27", commonTitle: "Half-Diminished / Dominant Seventh", primeForm: [0, 2, 5, 8]),
        CuratedForteSetEntry(id: "4-28", commonTitle: "Fully Diminished Seventh", primeForm: [0, 3, 6, 9]),
        CuratedForteSetEntry(id: "4-Z29", commonTitle: "All-Interval Tetrachord B", primeForm: [0, 1, 3, 7], zMateForteID: "4-Z15"),
        CuratedForteSetEntry(id: "5-Z12", commonTitle: "Z-Related Pentachord A", primeForm: [0, 1, 3, 5, 6], zMateForteID: "5-Z36"),
        CuratedForteSetEntry(id: "5-22", commonTitle: "Pelog-Like Pentachord", primeForm: [0, 1, 4, 7, 8]),
        CuratedForteSetEntry(id: "5-32", commonTitle: "Kleindeutsch / Major-Minor Pentachord", primeForm: [0, 1, 4, 6, 9]),
        CuratedForteSetEntry(id: "5-34", commonTitle: "Dominant Ninth Chord", primeForm: [0, 2, 4, 6, 9]),
        CuratedForteSetEntry(id: "5-35", commonTitle: "Anhemitonic Pentatonic Scale", primeForm: [0, 2, 4, 7, 9]),
        CuratedForteSetEntry(id: "5-Z36", commonTitle: "Z-Related Pentachord B", primeForm: [0, 1, 2, 4, 7], zMateForteID: "5-Z12"),
        CuratedForteSetEntry(id: "6-20", commonTitle: "Hexatonic Augmented Scale", primeForm: [0, 1, 4, 5, 8, 9]),
        CuratedForteSetEntry(id: "6-32", commonTitle: "Guidonian Diatonic Hexachord", primeForm: [0, 2, 4, 5, 7, 9]),
        CuratedForteSetEntry(id: "6-34", commonTitle: "Scriabin Mystic Chord", primeForm: [0, 1, 3, 5, 7, 9]),
        CuratedForteSetEntry(id: "6-35", commonTitle: "Whole-Tone Hexachord (Messiaen 1)", primeForm: [0, 2, 4, 6, 8, 10]),
        CuratedForteSetEntry(id: "7-32", commonTitle: "Harmonic Minor / Major Scale", primeForm: [0, 1, 3, 4, 6, 8, 9]),
        CuratedForteSetEntry(id: "7-34", commonTitle: "Acoustic / Melodic Minor Scale", primeForm: [0, 1, 3, 4, 6, 8, 10]),
        CuratedForteSetEntry(id: "7-35", commonTitle: "Diatonic Major Scale", primeForm: [0, 1, 3, 5, 6, 8, 10]),
        CuratedForteSetEntry(id: "8-28", commonTitle: "Octatonic Diminished Scale (Messiaen 2)", primeForm: [0, 1, 3, 4, 6, 7, 9, 10])
    ]

    /// 计算给定半音集合（任意整数数组）的规范序（Normal Order）、素形式（Prime Form）、6 维音程类向量（ICV）与二面体对称阶次
    public static func analyzeFortePitchClassSet(_ rawPitchClasses: [Int]) -> FortePitchClassSetReport {
        let uniqueSorted = Array(Set(rawPitchClasses.map { (($0 % 12) + 12) % 12 })).sorted()
        let n = uniqueSorted.count
        guard n > 0 else {
            return FortePitchClassSetReport(
                normalizedPitchClasses: [],
                cardinality: 0,
                normalOrder: [],
                primeForm: [],
                intervalClassVector6: [0, 0, 0, 0, 0, 0],
                matchedForteCatalogName: "0-1 (Empty Set)",
                transpositionalSymmetryDegree: 12,
                inversionalSymmetryDegree: 12,
                icvFormatted: "<0,0,0,0,0,0>"
            )
        }

        // 计算紧凑规范序（Normal Order）：枚举所有循环旋转并按 Forte 最紧凑左打包规则比较
        let normalOrd = computeNormalOrder(sortedUnique: uniqueSorted)
        let transposedNormal = transposeToZero(normalOrd)

        // 计算倒影集合 (-x mod 12) 的规范序并取字典序更紧凑者作为素形式（Prime Form）
        let invertedSorted = Array(Set(uniqueSorted.map { (12 - $0) % 12 })).sorted()
        let invertedNormal = transposeToZero(computeNormalOrder(sortedUnique: invertedSorted))
        let prime = isMoreCompactLeftPacked(invertedNormal, than: transposedNormal)
            ? invertedNormal
            : transposedNormal

        // 计算 6 维音程类向量 <ic1..ic6>
        var icv = [Int](repeating: 0, count: 6)
        for i in 0..<n {
            for j in (i + 1)..<n {
                let rawDiff = abs(uniqueSorted[j] - uniqueSorted[i])
                let ic = min(rawDiff, 12 - rawDiff)
                if ic >= 1 && ic <= 6 {
                    icv[ic - 1] += 1
                }
            }
        }

        // 计算移调对称阶次与倒影对称阶次
        let baseSet = Set(uniqueSorted)
        var tSym = 0
        var iSym = 0
        for shift in 0..<12 {
            let shifted = Set(uniqueSorted.map { ($0 + shift) % 12 })
            if shifted == baseSet { tSym += 1 }
            let invShifted = Set(uniqueSorted.map { ((12 - $0) + shift) % 12 })
            if invShifted == baseSet { iSym += 1 }
        }

        // 在 36 经典 Forte 辞典中查找精确匹配
        let catalogMatch: String
        if let hit = curated36ForteCatalog.first(where: { $0.primeForm == prime }) {
            let zSuffix = hit.zMateForteID == "None" ? "" : " (Z-Mate: \(hit.zMateForteID))"
            catalogMatch = "\(hit.id) · \(hit.commonTitle)\(zSuffix)"
        } else {
            catalogMatch = "\(n)-Class \(prime.map(String.init).joined(separator: ","))"
        }

        let icvText = "<\(icv.map(String.init).joined(separator: ","))>"
        return FortePitchClassSetReport(
            normalizedPitchClasses: uniqueSorted,
            cardinality: n,
            normalOrder: normalOrd,
            primeForm: prime,
            intervalClassVector6: icv,
            matchedForteCatalogName: catalogMatch,
            transpositionalSymmetryDegree: tSym,
            inversionalSymmetryDegree: iSym,
            icvFormatted: icvText
        )
    }

    /// 判定两个音级集合是否构成 Allen Forte Z 关系对（素形式不同但 6 维音程类向量 ICV 完全相同）
    public static func areZRelatedSets(_ setA: [Int], _ setB: [Int]) -> Bool {
        let repA = analyzeFortePitchClassSet(setA)
        let repB = analyzeFortePitchClassSet(setB)
        return repA.cardinality == repB.cardinality
            && repA.intervalClassVector6 == repB.intervalClassVector6
            && repA.primeForm != repB.primeForm
    }

    /// 对给定三和弦施加单个新里曼算子（P / L / R / S / N / H）
    public static func applyNeoRiemannianOperator(
        _ op: NeoRiemannianOperator,
        to triad: NeoRiemannianTriad
    ) -> NeoRiemannianTriad {
        let r = triad.rootPitchClass
        let isMaj = (triad.quality == .major)
        switch op {
        case .parallelP:
            return NeoRiemannianTriad(rootPitchClass: r, quality: isMaj ? .minor : .major)
        case .leadingToneL:
            return NeoRiemannianTriad(rootPitchClass: isMaj ? (r + 4) : (r + 8), quality: isMaj ? .minor : .major)
        case .relativeR:
            return NeoRiemannianTriad(rootPitchClass: isMaj ? (r + 9) : (r + 3), quality: isMaj ? .minor : .major)
        case .slideS:
            return NeoRiemannianTriad(rootPitchClass: isMaj ? (r + 1) : (r + 11), quality: isMaj ? .minor : .major)
        case .nebenverwandtN:
            return NeoRiemannianTriad(rootPitchClass: isMaj ? (r + 5) : (r + 7), quality: isMaj ? .minor : .major)
        case .hexatonicPoleH:
            return NeoRiemannianTriad(rootPitchClass: isMaj ? (r + 8) : (r + 4), quality: isMaj ? .minor : .major)
        }
    }

    /// 在 24 三和弦 Tonnetz 凯莱图上执行广度优先搜索（BFS），求解从源三和弦到目标三和弦的最短 PLR 变换链
    public static func findShortestPlrPath(
        from source: NeoRiemannianTriad,
        to target: NeoRiemannianTriad
    ) -> (operators: [NeoRiemannianOperator], visitedTriads: [NeoRiemannianTriad]) {
        if source == target {
            return ([], [source])
        }
        let generators: [NeoRiemannianOperator] = [.parallelP, .leadingToneL, .relativeR]
        var queue: [(triad: NeoRiemannianTriad, ops: [NeoRiemannianOperator], path: [NeoRiemannianTriad])] = [
            (source, [], [source])
        ]
        var visited: Set<NeoRiemannianTriad> = [source]
        var head = 0

        while head < queue.count {
            let curr = queue[head]
            head += 1
            for op in generators {
                let next = applyNeoRiemannianOperator(op, to: curr.triad)
                if visited.contains(next) { continue }
                let nextOps = curr.ops + [op]
                let nextPath = curr.path + [next]
                if next == target {
                    return (nextOps, nextPath)
                }
                visited.insert(next)
                queue.append((next, nextOps, nextPath))
            }
        }
        return ([], [source])
    }

    /// 解析标准 Scala `.scl` 微音律文本（支持 `!` 注释、纯整数分数 `p/q` 与小数音分），并校验单调性
    public static func parseScalaSclText(_ rawText: String) -> ParsedScalaScaleDocument {
        let nonCommentLines = rawText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.hasPrefix("!") }

        guard nonCommentLines.count >= 2 else {
            return ParsedScalaScaleDocument(
                description: "Invalid Scala File",
                declaredNoteCount: 0,
                scaleDegreesCents: [0.0],
                equavePeriodCents: 1200.0,
                isValidDocument: false,
                validationMessage: "Missing required description or note-count line."
            )
        }

        let description = nonCommentLines[0].isEmpty ? "Untitled Scala Scale" : nonCommentLines[0]
        let countLine = nonCommentLines[1].split(separator: " ").first.map(String.init) ?? ""
        guard let declaredCount = Int(countLine), declaredCount >= 1, declaredCount <= 128 else {
            return ParsedScalaScaleDocument(
                description: description,
                declaredNoteCount: 0,
                scaleDegreesCents: [0.0],
                equavePeriodCents: 1200.0,
                isValidDocument: false,
                validationMessage: "Invalid note count declaration in line 2."
            )
        }

        var degrees: [Double] = [0.0]
        degrees.reserveCapacity(declaredCount + 1)
        let pitchLines = nonCommentLines.dropFirst(2).filter { !$0.isEmpty }

        for line in pitchLines.prefix(declaredCount) {
            let token = line.split(whereSeparator: { $0 == " " || $0 == "\t" }).first.map(String.init) ?? ""
            if token.contains(".") {
                if let centsVal = Double(token), centsVal > 0.0 {
                    degrees.append(centsVal)
                } else {
                    return ParsedScalaScaleDocument(
                        description: description,
                        declaredNoteCount: declaredCount,
                        scaleDegreesCents: degrees,
                        equavePeriodCents: 1200.0,
                        isValidDocument: false,
                        validationMessage: "Malformed cent value token: \(token)"
                    )
                }
            } else if token.contains("/") {
                let parts = token.split(separator: "/")
                if parts.count == 2,
                   let num = Double(parts[0]),
                   let den = Double(parts[1]),
                   num > 0.0,
                   den > 0.0 {
                    degrees.append(1200.0 * log2(num / den))
                } else {
                    return ParsedScalaScaleDocument(
                        description: description,
                        declaredNoteCount: declaredCount,
                        scaleDegreesCents: degrees,
                        equavePeriodCents: 1200.0,
                        isValidDocument: false,
                        validationMessage: "Malformed ratio token: \(token)"
                    )
                }
            } else if let intRatio = Double(token), intRatio > 0.0 {
                degrees.append(1200.0 * log2(intRatio))
            } else {
                return ParsedScalaScaleDocument(
                    description: description,
                    declaredNoteCount: declaredCount,
                    scaleDegreesCents: degrees,
                    equavePeriodCents: 1200.0,
                    isValidDocument: false,
                    validationMessage: "Unrecognized Scala pitch token: \(token)"
                )
            }
        }

        let hasExactCount = (degrees.count == declaredCount + 1)
        var isMonotonic = true
        for i in 1..<degrees.count {
            if degrees[i] <= degrees[i - 1] {
                isMonotonic = false
                break
            }
        }
        let equave = degrees.last ?? 1200.0
        let valid = hasExactCount && isMonotonic
        let msg = valid
            ? "Parsed \(declaredCount)-degree Scala tuning (Equave \(String(format: "%.2f", equave)) c)."
            : "Count mismatch or non-monotonic pitch order."

        return ParsedScalaScaleDocument(
            description: description,
            declaredNoteCount: declaredCount,
            scaleDegreesCents: degrees,
            equavePeriodCents: equave,
            isValidDocument: valid,
            validationMessage: msg
        )
    }

    /// 将任意音分音阶序列化为标准 Scala `.scl` 与 `.kbm` 交换文本
    public static func exportScalaSclAndKbm(
        scaleName: String,
        degreesExcludingUnisonCents: [Double],
        referenceMidiNote: Int = 69,
        referenceFrequencyHz: Double = 440.0
    ) -> (sclText: String, kbmText: String) {
        let sortedCents = degreesExcludingUnisonCents.filter { $0 > 0.0 }.sorted()
        let count = sortedCents.count
        var sclLines: [String] = [
            "! \(scaleName).scl",
            "! Generated by PolyBox Scientific Observatory",
            scaleName,
            " \(count)",
            "!"
        ]
        for c in sortedCents {
            sclLines.append(String(format: " %.6f", c))
        }

        let safeMidi = min(127, max(0, referenceMidiNote))
        var kbmLines: [String] = [
            "! \(scaleName).kbm",
            "! PolyBox Keyboard Mapping",
            "\(count)",
            "0",
            "127",
            "60",
            "\(safeMidi)",
            String(format: "%.6f", referenceFrequencyHz),
            "\(count)"
        ]
        for idx in 0..<count {
            kbmLines.append("\(idx)")
        }
        return (sclLines.joined(separator: "\n"), kbmLines.joined(separator: "\n"))
    }

    // MARK: - Private Group-Theory Helpers

    private static func computeNormalOrder(sortedUnique: [Int]) -> [Int] {
        let n = sortedUnique.count
        if n <= 1 { return sortedUnique }
        var rotations: [[Int]] = []
        rotations.reserveCapacity(n)
        for start in 0..<n {
            var rot: [Int] = []
            rot.reserveCapacity(n)
            for k in 0..<n {
                rot.append(sortedUnique[(start + k) % n])
            }
            rotations.append(rot)
        }
        var best = rotations[0]
        for candidate in rotations.dropFirst() {
            if isMoreCompactLeftPacked(transposeToZero(candidate), than: transposeToZero(best)) {
                best = candidate
            }
        }
        return best
    }

    private static func transposeToZero(_ ordered: [Int]) -> [Int] {
        guard let first = ordered.first else { return [] }
        return ordered.map { (($0 - first) % 12 + 12) % 12 }
    }

    private static func isMoreCompactLeftPacked(_ lhs: [Int], than rhs: [Int]) -> Bool {
        guard lhs.count == rhs.count, !lhs.isEmpty else { return false }
        // Forte 左打包准则：从最末元素向前依次比较外跨度，跨度更小者更紧凑
        for idx in stride(from: lhs.count - 1, through: 1, by: -1) {
            if lhs[idx] != rhs[idx] {
                return lhs[idx] < rhs[idx]
            }
        }
        return false
    }
}
