import Foundation

/// 【职责说明】：标识英式教堂编钟变奏鸣钟术（British Change-Ringing Campanology）经典置换法则（Method）的拓扑枚举。
/// 【设计模式】：置换群生成法则策略枚举（Symmetric Group $S_N$ Change-Ringing Method Enum）。
/// 【设计原则】：遵循开闭原则（OCP），每个法则均通过标准钟楼位置记号（Place Notation）定义对称群 $S_N$ 中的相邻对换复合元。
public enum CampanologyChangeMethod: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Plain Hunt：最纯粹奇偶全体对换交替（阶数 $2N$，无分岔躲闪 Dodge，构成编钟编织基础骨架）
    case plainHunt = "Plain Hunt"
    /// Plain Bob（6 钟 Minor / 8 钟 Major）：高音领头钟（Treble）回到 1 号位时 2 号位保持不动（12 Lead End），迫使后方工作钟执行一次 3-4/5-6 躲闪，延长不重复真循环！
    case plainBob = "Plain Bob"
    /// Grandsire（1650 年 Robert Roan）：1 号与 2 号双导向钟（Twin Hunt Bells）协同领航，奇偶错位三和弦感极强
    case grandsire = "Grandsire"
    /// Stedman Principle（1677 年 Fabian Stedman）：无固定纯狩猎钟的全对称三钟前厅快慢六步交换原理（Sixes Principle）
    case stedmanSixes = "Stedman Sixes"
    /// Cambridge Surprise Minor（6 钟高阶惊喜法则）：领头钟在内部位置频繁反向折返躲闪，轨迹如精密陀飞轮花边
    case cambridgeSurprise = "Cambridge Surprise"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：承载英式教堂编钟变奏鸣钟一轮完整演绎（Touch / Course）的所有排列行（Rows）、蓝线轨迹（Blue Line）、双射无重复真理性校验（Peal Truth Proof）与和声名行（Queens / Tittums / Whittingtons）审计报告。
/// 【设计模式】：对称群轨道与真理性证明值对象（Campanology Permutation Touch Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），严格遵守 17 世纪中央钟楼公会三大铁律：（1）每次变奏任意钟最多向左或向右移动 1 个位置 $\le 1$ step；（2）起始与终止皆为顺阶 `Rounds [1, 2, ..., N]`；（3）中间绝不出现任何两行完全相同的重复排列（Truth Criterion）！
public struct CampanologyPealTouchReport: Equatable, Codable, Sendable {
    /// 采用的鸣钟置换法则
    public let method: CampanologyChangeMethod
    /// 参与鸣钟的塔钟总数 $N$（`4 <= N <= 12`，如 6=Minor, 8=Major, 10=Royal, 12=Maximus）
    public let stageBellCount: Int
    /// 包含起始 `Rounds` 与结尾回归 `Rounds` 的全部有序排列矩阵（每行为 `1...N` 的一个排列）
    public let generatedRows: [[Int]]
    /// 1 号高音领航钟（Treble Red Line）在每一行中所处的 0-based 列坐标轨迹
    public let treblePathColumns: [Int]
    /// 2 号主工作钟（Working Bell Blue Line）在每一行中所处的 0-based 列坐标轨迹（供可视化绘制经典英式鸣钟蓝线图！）
    public let workingBell2BlueLineColumns: [Int]
    /// 是否严格满足相邻单步位移公理（对所有相邻两行，每口钟的位置变化 $|\Delta \text{pos}| \le 1$）
    public let obeysSingleStepDisplacementAxiom: Bool
    /// 是否严格满足不重复真理性公理（除首尾闭合 `Rounds` 外，中间所有排列行两两互异！）
    public let isMathematicallyTrueTouch: Bool
    /// 演绎途中自然涌现的著名音乐名行计数（如 `Queens` 奇偶分离 `[1,3,5,2,4,6]`、`Tittums` 平行四五度交替 `[1,4,2,5,3,6]`、`Backrounds` 逆阶 `[6,5,4,3,2,1]`）
    public let namedMusicalRowHits: [String]

    /// 构造英式编钟变奏演绎审计报告
    public init(
        method: CampanologyChangeMethod,
        stageBellCount: Int,
        generatedRows: [[Int]],
        treblePathColumns: [Int],
        workingBell2BlueLineColumns: [Int],
        obeysSingleStepDisplacementAxiom: Bool,
        isMathematicallyTrueTouch: Bool,
        namedMusicalRowHits: [String]
    ) {
        self.method = method
        self.stageBellCount = stageBellCount
        self.generatedRows = generatedRows
        self.treblePathColumns = treblePathColumns
        self.workingBell2BlueLineColumns = workingBell2BlueLineColumns
        self.obeysSingleStepDisplacementAxiom = obeysSingleStepDisplacementAxiom
        self.isMathematicallyTrueTouch = isMathematicallyTrueTouch
        self.namedMusicalRowHits = namedMusicalRowHits
    }
}

/// 【职责说明】：标识八种自相似分形林登麦耶重写文法（Musical Dolmayer / Lindenmayer L-System）的策略枚举，用于生成多尺度嵌套复合节奏与微音律旋律树。
/// 【设计模式】：形式文法重写策略枚举（Musical L-System Grammar Archetype）。
/// 【设计原则】：遵循开闭原则（OCP），涵盖斐波那契黄金词、Thue-Morse 抗周期公平序列、Cantor 三分休止分形与 Penrose 准晶节奏。
public enum MusicalLindenmayerArchetype: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Fibonacci Sturmian Word（`A -> AB, B -> A`：长短拍数比精确收敛于黄金比例 $\varphi = 1.618034$，永不周期重复却具备完美准晶局部对称！）
    case fibonacciQuasicrystal = "Fibonacci Golden Sturmian"
    /// Prouhet-Thue-Morse Fair Sequence（`A -> AB, B -> BA`：无立方重叠词 Cube-Free，消除任何机械强弱偏向）
    case thueMorseCubeFree = "Thue-Morse Cube-Free"
    /// Cantor Ternary Fractal Dust（`A -> ABA, B -> BBB`：在自相似时间尺度上雕刻 `MutedRubber` 静音分形空隙！）
    case cantorFractalRest = "Cantor Fractal Silence"
    /// Period-Doubling Feigenbaum Cascade（`A -> AB, B -> AA`：通向混沌倍周期分岔边缘的自相似律动）
    case feigenbaumPeriodDoubling = "Feigenbaum Period-Doubling"
    /// Rudin-Shapiro Flat-Spectrum Word（功率谱平坦接近白噪声的确定性二值代数序列，用于无共振扩散打击乐编排）
    case rudinShapiroFlatSpectrum = "Rudin-Shapiro Allpass Rhythm"
    /// Penrose Robinson Triangle Tiling（`A -> B, B -> AB, C -> AC` 三符号准晶长中短三档时值）
    case penroseTriadicTiling = "Penrose Triadic Quasicrystal"
    /// Dragon Curve Paperfolding（海格威龙形折纸左右转折映射为上下微音律级进）
    case dragonPaperfolding = "Heighway Dragon Paperfold"
    /// Kolakoski Self-Describing Run-Length（游程长度序列恰好等于其自身的著名自指分形 `1,2,2,1,1,2,1,2,2,1...`）
    case kolakoskiSelfRunLength = "Kolakoski Self-Describing"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：承载一维环形初等元胞自动机（Stephen Wolfram 1D Cyclic Elementary Cellular Automaton，规则号 `0..255` 如图灵完备 `Rule 110`、谢尔宾斯基分形 `Rule 90`、混沌随机数 `Rule 30`）演化生成的二维时空节奏矩阵。
/// 【设计模式】：离散动力系统时空网格值对象（1D Cellular Automaton Rhythm Grid DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），同时统计时空香农熵与时间周期吸引子长度供转子多边形实时步进读取。
public struct CellularRhythmAutomatonGrid: Equatable, Codable, Sendable {
    /// Wolfram 初等自动机 8 位规则编号（`0 .. 255`）
    public let wolframRuleNumber: UInt8
    /// 环形转子空间元胞宽度 $W$（对应多边形棱边数或微脉冲步数）
    public let spatialWidthCells: Int
    /// 演化的时间代数 $T$
    public let generationCount: Int
    /// 维度为 `generationCount × spatialWidthCells` 的布尔激活矩阵
    public let spacetimeGenerations: [[Bool]]
    /// 全时空网格的平均发声脉冲密度（`0.0 ... 1.0`）
    public let meanOnsetDensity: Double
    /// 二进制邻域三元组分布香农信息熵（比特 bits，`0.0 ... 3.0`，区分死寂 Class I、周期 Class II 与混沌/复杂 Class III/IV！）
    public let neighborhoodShannonEntropyBits: Double

    /// 构造一维环形元胞自动机时空节奏网格
    public init(
        wolframRuleNumber: UInt8,
        spatialWidthCells: Int,
        generationCount: Int,
        spacetimeGenerations: [[Bool]],
        meanOnsetDensity: Double,
        neighborhoodShannonEntropyBits: Double
    ) {
        self.wolframRuleNumber = wolframRuleNumber
        self.spatialWidthCells = spatialWidthCells
        self.generationCount = generationCount
        self.spacetimeGenerations = spacetimeGenerations
        self.meanOnsetDensity = meanOnsetDensity
        self.neighborhoodShannonEntropyBits = neighborhoodShannonEntropyBits
    }
}

/// 【职责说明】：实现英式教堂编钟对称群 $S_N$ Place-Notation 变奏编译器与真理性验证器、8 类分形 L-System 准晶节奏重写器以及 Wolfram 一维环形元胞自动机演化与熵分类的生成作曲引擎。
/// 【设计模式】：置换群编译器与形式文法/元胞自动机引擎（Group Permutation & Generative Automata Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），所有置换群复合与分形展开均具备确定性步数护栏与双射不变性自检。
public struct CampanologyChangeRingingAndAutomataEngine: Sendable {

    /// 构造无状态钟乐鸣钟学与分形自动机引擎
    public init() {}

    // MARK: - 1. 英式教堂编钟对称群 S_N 变奏编译器与真理性证明

    /// 将单个钟楼位置记号令牌（`nil` 代表 `'x'` 全员奇偶交叉配对 `(0<->1)(2<->3)...`；非空集合 `fixedPositions1Based` 代表指定 1-based 位置保持静止不动 Make Place，其余相邻空闲对两两交换！）作用于当前排列行 `row`
    public static func applyPlaceNotationStep(row: [Int], fixedPositions1Based: Set<Int>) -> [Int] {
        let n = row.count
        guard n >= 2 else { return row }
        var next = row
        var idx = 0
        while idx < n {
            let pos1Based = idx + 1
            if fixedPositions1Based.contains(pos1Based) {
                idx += 1
            } else if idx + 1 < n && !fixedPositions1Based.contains(idx + 2) {
                next.swapAt(idx, idx + 1)
                idx += 2
            } else {
                // 末尾落单位置自动原地保持（例如奇数钟 5 钟 Doubles 中 x 记号等价于第 5 位固定）
                idx += 1
            }
        }
        return next
    }

    /// 编译指定鸣钟法则在 $N$ 口钟（默认 `6` 钟 Minor 或 `8` 钟 Major）上的完整闭合真循环（Plain Course），输出蓝线轨迹、单步位移公理验证、无重复真理性证明与音乐名行命中表！
    public static func compileChangeRingingCourse(
        method: CampanologyChangeMethod,
        stageBellCount: Int = 6
    ) -> CampanologyPealTouchReport {
        let n = min(max(stageBellCount, 4), 12)
        let rounds = Array(1...n)

        // 构建一个完整 Lead 的 1-based 固定位置记号序列（空集 [] 代表 'x' 全体交叉）
        let leadNotation: [Set<Int>] = buildLeadPlaceNotation(method: method, stageN: n)

        var rows: [[Int]] = [rounds]
        var seenInteriorRows: Set<[Int]> = []
        var isTrue = true
        var current = rounds

        // 连续循环施加 Lead 直至自然闭合回到 Rounds（或达到安全护栏 720 行防止非法开环）
        let maxLeads = max(2, min(60, 720 / max(1, leadNotation.count)))
        outerLoop: for _ in 0..<maxLeads {
            for fixedSet in leadNotation {
                current = applyPlaceNotationStep(row: current, fixedPositions1Based: fixedSet)
                rows.append(current)
                if current == rounds {
                    break outerLoop
                }
                if !seenInteriorRows.insert(current).inserted {
                    isTrue = false
                }
            }
        }

        // 验证相邻单步位移公理（|pos_{t+1}(bell) - pos_t(bell)| <= 1）
        var singleStepValid = true
        for rIdx in 0..<(rows.count - 1) {
            let rA = rows[rIdx]
            let rB = rows[rIdx + 1]
            for (colA, bell) in rA.enumerated() {
                if let colB = rB.firstIndex(of: bell), abs(colB - colA) > 1 {
                    singleStepValid = false
                    break
                }
            }
            if !singleStepValid { break }
        }

        // 必须是回到 Rounds 且中间无重复才算完整闭合真循环（若截断未闭合或中间碰撞则标记 false）
        if rows.count < 3 || rows.last != rounds {
            isTrue = false
        }

        let trebleCols = rows.map { $0.firstIndex(of: 1) ?? 0 }
        let blueLine2Cols = rows.map { $0.firstIndex(of: 2) ?? 1 }

        // 识别经典英式钟乐和声名行：Queens（先全奇数再全偶数）、Backrounds（完全倒序）、Tittums（前后半段交错产生纯四五度列）
        let odds = stride(from: 1, through: n, by: 2).map { $0 }
        let evens = stride(from: 2, through: n, by: 2).map { $0 }
        let queensRow = odds + evens
        let backroundsRow = Array(rounds.reversed())
        let half = (n + 1) / 2
        var tittumsRow: [Int] = []
        for i in 0..<half {
            tittumsRow.append(i + 1)
            if i + 1 + half <= n {
                tittumsRow.append(i + 1 + half)
            }
        }

        var musicalHits: [String] = []
        for (idx, r) in rows.enumerated() {
            if r == queensRow {
                musicalHits.append("Row #\(idx): Queens (\(r.map(String.init).joined()))")
            } else if r == tittumsRow {
                musicalHits.append("Row #\(idx): Tittums (\(r.map(String.init).joined()))")
            } else if r == backroundsRow {
                musicalHits.append("Row #\(idx): Backrounds (\(r.map(String.init).joined()))")
            }
        }

        return CampanologyPealTouchReport(
            method: method,
            stageBellCount: n,
            generatedRows: rows,
            treblePathColumns: trebleCols,
            workingBell2BlueLineColumns: blueLine2Cols,
            obeysSingleStepDisplacementAxiom: singleStepValid,
            isMathematicallyTrueTouch: isTrue,
            namedMusicalRowHits: musicalHits
        )
    }

    private static func buildLeadPlaceNotation(method: CampanologyChangeMethod, stageN n: Int) -> [Set<Int>] {
        let isEven = (n % 2 == 0)
        let crossStep: Set<Int> = isEven ? [] : [n]
        let outerMake: Set<Int> = isEven ? [1, n] : [1]

        switch method {
        case .plainHunt:
            // x . 1N 交替 N 次（偶数阶 2N 步恰好闭合回到 Rounds！）
            return [crossStep, outerMake]

        case .plainBob:
            // 标准 Plain Bob 2N 步单 Lead：[x, 1N, x, 1N, ..., x, 12]！最后一步 1-2 位固定（12 Lead End）而非 1N，令 2..N 工作钟完成 (N-1) 阶循环，总长 2N*(N-1) 严格不重复真循环（如 6 钟 Minor = 60 行，8 钟 Major = 112 行）！
            var seq: [Set<Int>] = []
            for step in 0..<n {
                seq.append(crossStep)
                if step == n - 1 {
                    seq.append(isEven ? [1, 2] : [1, 2, n])
                } else {
                    seq.append(outerMake)
                }
            }
            return seq

        case .grandsire:
            // Grandsire 双狩猎钟法则：首步第 3 位固定 [3] 令后方躲闪，中间交替 [1, N] 与 []，共 2N 步/Lead
            var seq: [Set<Int>] = [isEven ? [3, n] : [3]]
            for step in 0..<(n - 1) {
                seq.append(outerMake)
                if step < n - 2 {
                    seq.append(crossStep)
                }
            }
            seq.append(outerMake)
            return seq

        case .stedmanSixes:
            // Fabian Stedman 前三钟六步对称核心（3.1.N.3.1.3 接 N.1.3.1.3.N 共 12 步对称块）
            let p3: Set<Int> = isEven ? [3, n] : [3]
            let p1: Set<Int> = outerMake
            let pN: Set<Int> = isEven ? [1, n] : [n]
            return [p3, p1, pN, p3, p1, p3, pN, p1, p3, p1, p3, pN]

        case .cambridgeSurprise:
            // Cambridge Surprise Minor (n=6 标准记号: x-36-x-14-x-12-x-36-x-14-x-56 回文展开 + 12 Lead End，泛化适配任意 n >= 6)
            if n == 6 {
                let halfLead: [Set<Int>] = [
                    [], [3, 6], [], [1, 4], [], [1, 2],
                    [], [3, 6], [], [1, 4], [], [5, 6]
                ]
                var full = halfLead
                for idx in stride(from: halfLead.count - 2, through: 0, by: -1) {
                    full.append(halfLead[idx])
                }
                full.append([1, 2]) // 24 changes per lead × 5 leads = 120 true changes!
                return full
            } else {
                // 其他阶数泛化内部 1-4 / 3-N 惊喜折返对称 Lead
                let midDodge: Set<Int> = isEven ? [1, 4] : [1, 4, n]
                return [crossStep, outerMake, crossStep, midDodge, crossStep, outerMake, crossStep, isEven ? [1, 2] : [1, 2, n]]
            }
        }
    }

    // MARK: - 2. 八类分形 Lindenmayer L-System 准晶节奏与微音律步进重写器

    /// 对指定的音乐 L-System 分形文法执行 `iterations` 代确定性并行重写，输出符号串、时值权重序列（可直接映射为非等角多边形棱边弧长！）与微音律音级游走序列
    public static func expandMusicalLSystem(
        archetype: MusicalLindenmayerArchetype,
        iterations: Int = 5,
        maxSymbolCap: Int = 256
    ) -> (expandedWord: String, durationRatios: [Double], pitchDegreeWalk: [Int]) {
        let gens = min(max(iterations, 1), 9)
        let cap = min(max(maxSymbolCap, 8), 1024)

        let word: String
        switch archetype {
        case .fibonacciQuasicrystal:
            word = rewriteGrammar(axiom: "A", generations: gens, cap: cap) { ch in
                ch == "A" ? "AB" : "A"
            }
        case .thueMorseCubeFree:
            word = rewriteGrammar(axiom: "A", generations: gens, cap: cap) { ch in
                ch == "A" ? "AB" : "BA"
            }
        case .cantorFractalRest:
            word = rewriteGrammar(axiom: "A", generations: min(gens, 4), cap: cap) { ch in
                ch == "A" ? "ABA" : "BBB"
            }
        case .feigenbaumPeriodDoubling:
            word = rewriteGrammar(axiom: "A", generations: gens, cap: cap) { ch in
                ch == "A" ? "AB" : "AA"
            }
        case .rudinShapiroFlatSpectrum:
            // 四状态双字母投射态射：0->01, 1->02, 2->31, 3->32，投射 {0,1}->'A', {2,3}->'B'
            let rawStates = rewriteGrammar(axiom: "0", generations: gens, cap: cap) { ch in
                switch ch {
                case "0": return "01"
                case "1": return "02"
                case "2": return "31"
                default:  return "32"
                }
            }
            word = String(rawStates.map { ($0 == "0" || $0 == "1") ? Character("A") : Character("B") })

        case .penroseTriadicTiling:
            word = rewriteGrammar(axiom: "B", generations: gens, cap: cap) { ch in
                switch ch {
                case "A": return "B"
                case "B": return "AB"
                default:  return "AC"
                }
            }

        case .dragonPaperfolding:
            // 折纸展开序列：每一代在上一代两侧夹入交替 R / L 折痕 -> F_{n+1} = F_n + "A" + reverseInvert(F_n)
            var seq: [Character] = ["A"]
            for _ in 1..<gens where seq.count < cap {
                let revInv: [Character] = seq.reversed().map { $0 == "A" ? "B" : "A" }
                seq = Array((seq + ["A"] + revInv).prefix(cap))
            }
            word = String(seq)

        case .kolakoskiSelfRunLength:
            // Kolakoski 游程自指序列：用 1->'A' (短), 2->'B' (长) 生成精确前 cap 位
            var kol: [Int] = [1, 2, 2]
            var readIdx = 2
            while kol.count < cap {
                let runLen = kol[readIdx]
                let symbolToWrite = ((readIdx % 2) == 0) ? 1 : 2
                for _ in 0..<runLen where kol.count < cap {
                    kol.append(symbolToWrite)
                }
                readIdx += 1
            }
            word = String(kol.map { $0 == 1 ? Character("A") : Character("B") })
        }

        var durations: [Double] = []
        var walk: [Int] = []
        durations.reserveCapacity(word.count)
        walk.reserveCapacity(word.count)
        var currentDegree = 0

        for ch in word {
            switch ch {
            case "A":
                durations.append(1.61803398875) // 黄金长拍或发声脉冲
                currentDegree += 1
                walk.append(currentDegree)
            case "B":
                // 在 Cantor 分形中 'B' 代表静音休止（负时值标记或 1.0 短拍），统一给正时值 1.0 并令音高回落二度
                durations.append(1.0)
                currentDegree -= (archetype == .cantorFractalRest ? 0 : 1)
                walk.append(currentDegree)
            default:
                durations.append(2.61803398875)
                currentDegree += 2
                walk.append(currentDegree)
            }
        }

        return (word, durations, walk)
    }

    private static func rewriteGrammar(
        axiom: String,
        generations: Int,
        cap: Int,
        rule: (Character) -> String
    ) -> String {
        var current = axiom
        for _ in 0..<generations {
            var next = ""
            next.reserveCapacity(min(cap, current.count * 2))
            for ch in current {
                next.append(rule(ch))
                if next.count >= cap { break }
            }
            current = String(next.prefix(cap))
            if current.count >= cap { break }
        }
        return current
    }

    // MARK: - 3. Stephen Wolfram 一维环形初等元胞自动机 (Rules 0..255) 演化与香农熵

    /// 在周期边界（环形转子腔体）上运行 Wolfram 一维初等元胞自动机（如 `Rule 30` 混沌切分、`Rule 90` 谢尔宾斯基对称分形、`Rule 110` 局部滑翔机律动），并计算 3-bit 邻域香农信息熵
    public static func evolveWolfram1DCellularRhythm(
        ruleNumber: UInt8,
        spatialWidthCells: Int = 16,
        generationCount: Int = 24,
        initialSeedOnsets: [Int]? = nil
    ) -> CellularRhythmAutomatonGrid {
        let w = min(max(spatialWidthCells, 4), 128)
        let gens = min(max(generationCount, 2), 128)

        var row = Array(repeating: false, count: w)
        if let seeds = initialSeedOnsets, !seeds.isEmpty {
            for s in seeds where s >= 0 && s < w {
                row[s] = true
            }
        } else {
            row[w / 2] = true // 经典单中心元胞脉冲种子
        }

        var grid: [[Bool]] = []
        grid.reserveCapacity(gens)
        var neighborhoodCounts = Array(repeating: 0, count: 8)
        var totalActive = 0

        for _ in 0..<gens {
            grid.append(row)
            var nextRow = Array(repeating: false, count: w)

            for x in 0..<w {
                if row[x] { totalActive += 1 }
                let left = row[(x - 1 + w) % w] ? 1 : 0
                let center = row[x] ? 1 : 0
                let right = row[(x + 1) % w] ? 1 : 0
                let pattern3 = (left << 2) | (center << 1) | right
                neighborhoodCounts[pattern3] += 1

                let bitAlive = ((Int(ruleNumber) >> pattern3) & 1) == 1
                nextRow[x] = bitAlive
            }
            row = nextRow
        }

        let totalCells = Double(w * gens)
        let density = Double(totalActive) / max(1.0, totalCells)

        var entropy = 0.0
        for count in neighborhoodCounts where count > 0 {
            let p = Double(count) / totalCells
            entropy -= p * Foundation.log2(p)
        }

        return CellularRhythmAutomatonGrid(
            wolframRuleNumber: ruleNumber,
            spatialWidthCells: w,
            generationCount: gens,
            spacetimeGenerations: grid,
            meanOnsetDensity: density,
            neighborhoodShannonEntropyBits: entropy
        )
    }
}
