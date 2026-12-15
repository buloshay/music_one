import Foundation

/// 【职责说明】：描述 Erv Wilson 对称矩（Moment of Symmetry, MOS）生成音阶树的单个有效两步长阶数节点（如五声音阶 `5 = 2L + 3s`、自然七声 `7 = 5L + 2s`、十七音阿拉伯 `17 = 12L + 5s`）。
/// 【设计模式】：数论生成音阶节点值对象（Erv Wilson MOS Horogram Node DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），严格保证音阶内所有相邻二度仅含大步长 $L$ 与小步长 $s$ 两种非零尺寸且 $\gcd(n_L, n_s) = 1$（真原始 MOS）。
public struct WilsonMosScaleNode: Equatable, Codable, Sendable, Identifiable {
    /// 节点唯一字符串标识（如 `"MOS-7-5L2s"`）
    public let id: String
    /// 该阶 MOS 音阶每周期总音数 $N = n_L + n_s$
    public let noteCount: Int
    /// 大步长 $L$ 的出现次数 $n_L$
    public let largeStepCount: Int
    /// 小步长 $s$ 的出现次数 $n_s$
    public let smallStepCount: Int
    /// 大步长尺寸（音分 cents）
    public let largeStepSizeCents: Double
    /// 小步长尺寸（音分 cents）
    public let smallStepSizeCents: Double
    /// 步长比 $L / s$
    public let stepSizeRatioLOverS: Double
    /// 是否严格满足 John Clough & Gerald Myhill 性质（每个非零音程级恰好具有两种物理音分跨度）
    public let satisfiesMyhillProperty: Bool
    /// 周期内升序排列的各音级音分列表（含起始 `0.0` 但不含顶部 `periodCents`）
    public let sortedPitchClassesCents: [Double]

    /// 构造 Erv Wilson MOS 音阶树节点
    public init(
        noteCount: Int,
        largeStepCount: Int,
        smallStepCount: Int,
        largeStepSizeCents: Double,
        smallStepSizeCents: Double,
        stepSizeRatioLOverS: Double,
        satisfiesMyhillProperty: Bool,
        sortedPitchClassesCents: [Double]
    ) {
        self.id = "MOS-\(noteCount)-\(largeStepCount)L\(smallStepCount)s"
        self.noteCount = noteCount
        self.largeStepCount = largeStepCount
        self.smallStepCount = smallStepCount
        self.largeStepSizeCents = largeStepSizeCents
        self.smallStepSizeCents = smallStepSizeCents
        self.stepSizeRatioLOverS = stepSizeRatioLOverS
        self.satisfiesMyhillProperty = satisfiesMyhillProperty
        self.sortedPitchClassesCents = sortedPitchClassesCents
    }

    /// 紧凑 MOS 签名公式（如 `"5L + 2s (7-MOS)"`）
    public var mosSignatureFormula: String {
        "\(largeStepCount)L + \(smallStepCount)s (\(noteCount)-MOS)"
    }
}

/// 【职责说明】：描述 Erv Wilson 组合乘积集（Combination Product Set, CPS：Hexany $\binom{4}{2}$、Dekany $\binom{5}{2}$、Pentadekany $\binom{6}{2}$、Eikosany $\binom{6}{3}$）的高维多胞体顶点、共享谐波棱边与三维投影图。
/// 【设计模式】：组合多胞体谐波图模型值对象（CPS Polytope Graph Model）。
/// 【设计原则】：遵循单一职责原则（SRP），显式记录每个顶点由哪些素因子组合相乘生成，以便在无中心主音对称多面体上直接提取 Otonal 与 Utonal 三和弦面。
public struct WilsonCpsPolytopeGraph: Equatable, Codable, Sendable {
    /// 【职责说明】：描述 CPS 多胞体的单个组合谐波顶点及其三维 Schlegel 透视投影坐标。
    /// 【设计模式】：图顶点值对象（Polytope Vertex DTO）。
    /// 【设计原则】：遵循值语义与并发安全（Sendable）。
    public struct Vertex: Equatable, Codable, Sendable, Identifiable {
        /// 顶点索引（`0 ..< C(n, k)`）
        public let index: Int
        /// 参与相乘的原始种子谐波因子下标子集（长度为 $k$）
        public let factorIndices: [Int]
        /// 种子因子表达式标签（如 `"1×5"`, `"3×7"`）
        public let factorProductLabel: String
        /// 未折算的原始乘积数值
        public let rawHarmonicProduct: Double
        /// 相对于第 0 顶点归一化并折叠进 `[0, 1200)` 八度内的精确音分
        public let octaveReducedCents: Double
        /// 归一化三维多胞体空间坐标 $(x, y, z) \in [-1, 1]^3$（Hexany 严格构成正八面体 6 顶点）
        public let position3D: [Double]

        /// Identifiable 协议唯一顶点键
        public var id: Int { index }

        /// 构造 CPS 多胞体谐波顶点
        public init(
            index: Int,
            factorIndices: [Int],
            factorProductLabel: String,
            rawHarmonicProduct: Double,
            octaveReducedCents: Double,
            position3D: [Double]
        ) {
            self.index = index
            self.factorIndices = factorIndices
            self.factorProductLabel = factorProductLabel
            self.rawHarmonicProduct = rawHarmonicProduct
            self.octaveReducedCents = octaveReducedCents
            self.position3D = position3D
        }
    }

    /// 【职责说明】：连接两个恰共享 $k - 1$ 个公共种子因子的 CPS 多胞体顶点的谐波共度棱边。
    /// 【设计模式】：无向带权图棱边值对象（Harmonic Adjacency Edge DTO）。
    /// 【设计原则】：遵循单一职责原则（SRP），每条边精确对应两个不同种子因子之间的纯正比率 $f_a : f_b$。
    public struct HarmonicEdge: Equatable, Codable, Sendable, Identifiable {
        /// 唯一棱边字符串键（如 `"E-0-3"`）
        public let id: String
        /// 起点顶点索引
        public let fromVertex: Int
        /// 终点顶点索引
        public let toVertex: Int
        /// 两端点折叠八度后的最小音分间距
        public let intervalSpanCents: Double

        /// 构造谐波邻接边
        public init(fromVertex: Int, toVertex: Int, intervalSpanCents: Double) {
            self.id = "E-\(fromVertex)-\(toVertex)"
            self.fromVertex = fromVertex
            self.toVertex = toVertex
            self.intervalSpanCents = intervalSpanCents
        }
    }

    /// 多胞体学术名称（如 `"Hexany C(4,2) Octahedron"` 或 `"Dekany C(5,2) 4-Simplex"`）
    public let polytopeName: String
    /// 输入的 $n$ 个互素种子谐波因子（如 `[1, 3, 5, 7]` 或 `[1, 3, 5, 7, 11]`）
    public let seedFactors: [Int]
    /// 每次选取的相乘因子个数 $k$
    public let combinationOrderK: Int
    /// 全部 $\binom{n}{k}$ 个多胞体谐波顶点
    public let vertices: [Vertex]
    /// 全部谐波共因子邻接棱边
    public let edges: [HarmonicEdge]
    /// 提取出的全部正纯律（Otonal）与倒影负纯律（Utonal）谐波三和弦顶点三元组列表
    public let harmonicTriadFaces: [[Int]]

    /// 构造完整 CPS 多胞体谐波图
    public init(
        polytopeName: String,
        seedFactors: [Int],
        combinationOrderK: Int,
        vertices: [Vertex],
        edges: [HarmonicEdge],
        harmonicTriadFaces: [[Int]]
    ) {
        self.polytopeName = polytopeName
        self.seedFactors = seedFactors
        self.combinationOrderK = combinationOrderK
        self.vertices = vertices
        self.edges = edges
        self.harmonicTriadFaces = harmonicTriadFaces
    }

    /// 将当前多胞体按八度内音分升序去重导出为标准 `ScalaScaleDocument`
    public func toScalaDocument() -> ScalaScaleDocument {
        let sortedCents = vertices
            .map(\.octaveReducedCents)
            .filter { $0 > 0.05 && $0 < 1199.95 }
            .sorted()

        var dedup: [Double] = []
        for c in sortedCents {
            if let last = dedup.last, abs(c - last) < 0.05 { continue }
            dedup.append(c)
        }
        let specs: [ScalaDegreeSpecification] = dedup.map { .explicitCents($0) } + [.rationalRatio(numerator: 2, denominator: 1)]
        return ScalaScaleDocument(
            scaleDescription: "\(polytopeName) — Factors \(seedFactors)",
            headerComments: ["Erv Wilson Combination Product Set C(\(seedFactors.count), \(combinationOrderK))"],
            degrees: specs
        )
    }
}

/// 【职责说明】：承载 Harry Partch $p$-Limit 奇次身份音调钻石（Tonality Diamond）二维对称有理数矩阵（横轴 Otonalities 泛音列，纵轴 Utonalities 次泛音列，主对角线恒为 `1/1`）。
/// 【设计模式】：对称谐波格点矩阵值对象（Partch Tonality Diamond Matrix DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），无损保存约分后的八度归一化有理分子分母 `[1, 2)`。
public struct PartchTonalityDiamond: Equatable, Codable, Sendable {
    /// 【职责说明】：音调钻石矩阵中的单个约分八度内有理数格点。
    /// 【设计模式】：二维矩阵单元格值对象（Diamond Lattice Cell DTO）。
    /// 【设计原则】：遵循值语义与并发安全（Sendable）。
    public struct Cell: Equatable, Codable, Sendable, Identifiable {
        /// 行索引（对应分母 Utonality 奇因子）
        public let rowIndex: Int
        /// 列索引（对应分子 Otonality 奇因子）
        public let colIndex: Int
        /// 八度折叠至 `[1, 2)` 区间并互素约分后的分子
        public let numerator: Int64
        /// 八度折叠至 `[1, 2)` 区间并互素约分后的分母
        public let denominator: Int64
        /// 精确音分值（`[0.0, 1200.0)`）
        public let cents: Double

        /// Identifiable 协议唯一单元格键
        public var id: String { "\(rowIndex)-\(colIndex)" }

        /// 分数格式化标签（如 `"5/4"` 或 `"11/8"`）
        public var ratioLabel: String { "\(numerator)/\(denominator)" }

        /// 构造钻石格点
        public init(rowIndex: Int, colIndex: Int, numerator: Int64, denominator: Int64, cents: Double) {
            self.rowIndex = rowIndex
            self.colIndex = colIndex
            self.numerator = numerator
            self.denominator = denominator
            self.cents = cents
        }
    }

    /// 奇次谐波素数/奇数上限（如 `5`, `7`, `9`, `11`, `13`, `15`）
    public let oddLimit: Int
    /// 参与构造钻石轴线的奇数身份序列（如 11-Limit 为 `[1, 3, 5, 7, 9, 11]`）
    public let oddIdentities: [Int64]
    /// 维度为 $M \times M$ 的行优先钻石单元格矩阵
    public let cells: [Cell]
    /// 去重升序排列后的完整钻石微音律有理音级列表
    public let uniqueSortedRatios: [(numerator: Int64, denominator: Int64, cents: Double)]

    /// 构造 Harry Partch 音调钻石
    public init(
        oddLimit: Int,
        oddIdentities: [Int64],
        cells: [Cell],
        uniqueSortedRatios: [(numerator: Int64, denominator: Int64, cents: Double)]
    ) {
        self.oddLimit = oddLimit
        self.oddIdentities = oddIdentities
        self.cells = cells
        self.uniqueSortedRatios = uniqueSortedRatios
    }

    /// 判断两个音调钻石是否等价
    public static func == (lhs: PartchTonalityDiamond, rhs: PartchTonalityDiamond) -> Bool {
        lhs.oddLimit == rhs.oddLimit && lhs.oddIdentities == rhs.oddIdentities && lhs.cells == rhs.cells
    }

    /// 私有 Codable 键枚举
    private enum CodingKeys: String, CodingKey {
        case oddLimit, oddIdentities, cells
    }

    /// 从解码器还原音调钻石及去重有理音级表
    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let lim = try c.decode(Int.self, forKey: .oddLimit)
        let ids = try c.decode([Int64].self, forKey: .oddIdentities)
        let cls = try c.decode([Cell].self, forKey: .cells)
        self.oddLimit = lim
        self.oddIdentities = ids
        self.cells = cls
        self.uniqueSortedRatios = Self.extractUniqueRatios(from: cls)
    }

    /// 序列化音调钻石核心字段
    public func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(oddLimit, forKey: .oddLimit)
        try c.encode(oddIdentities, forKey: .oddIdentities)
        try c.encode(cells, forKey: .cells)
    }

    fileprivate static func extractUniqueRatios(from cells: [Cell]) -> [(numerator: Int64, denominator: Int64, cents: Double)] {
        var seen: Set<String> = []
        var unique: [(Int64, Int64, Double)] = []
        for cell in cells {
            let key = "\(cell.numerator)/\(cell.denominator)"
            if seen.insert(key).inserted {
                unique.append((cell.numerator, cell.denominator, cell.cents))
            }
        }
        unique.sort { $0.2 < $1.2 }
        return unique
    }
}

/// 【职责说明】：描述 Adriaan Fokker 二维五限纯律周期块（2D Euler-Fokker Periodicity Block，由两个同音音差向量 Unison Vectors $\mathbf{u}_1, \mathbf{u}_2 \in \mathbb{Z}^2$ 在 `(3^x · 5^y)` 晶格商群 $\mathbb{Z}^2 / \Lambda$ 中切出的有限循环纯律音阶）。
/// 【设计模式】：二维商晶格基础域模型值对象（Fokker 2D Quotient Lattice Block DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），通过整数二阶行列式 $|\det U|$ 与 Hermite 正规形（HNF）无遗漏、无重复地枚举商群陪集代表元。
public struct Fokker2DPeriodicityBlock: Equatable, Codable, Sendable {
    /// 【职责说明】：二维纯律晶格基础平行四边形内的单个陪集代表格点。
    /// 【设计模式】：纯律晶格坐标值对象（Lattice Point Coset Representative）。
    /// 【设计原则】：遵循值语义与并发安全（Sendable）。
    public struct LatticeTileNode: Equatable, Codable, Sendable, Identifiable {
        /// 节点在升序音阶中的序号（`0 ..< determinantPitchCount`）
        public let degreeIndex: Int
        /// 纯五度轴（素因子 3）幂次坐标 $x$
        public let fifthExponentX: Int
        /// 纯律大三度轴（素因子 5）幂次坐标 $y$
        public let thirdExponentY: Int
        /// 八度归一化至 `[1, 2)` 后的精确有理分子
        public let numerator: Int64
        /// 八度归一化至 `[1, 2)` 后的精确有理分母
        public let denominator: Int64
        /// 精确纯律音分（`[0.0, 1200.0)`）
        public let cents: Double

        /// Identifiable 协议唯一序号键
        public var id: Int { degreeIndex }

        /// 构造晶格瓦片节点
        public init(
            degreeIndex: Int,
            fifthExponentX: Int,
            thirdExponentY: Int,
            numerator: Int64,
            denominator: Int64,
            cents: Double
        ) {
            self.degreeIndex = degreeIndex
            self.fifthExponentX = fifthExponentX
            self.thirdExponentY = thirdExponentY
            self.numerator = numerator
            self.denominator = denominator
            self.cents = cents
        }
    }

    /// 周期块学术名称
    public let blockTitle: String
    /// 第一个同音音差向量 $\mathbf{u}_1 = (u_{1x}, u_{1y})$
    public let unisonVector1: [Int]
    /// 第二个同音音差向量 $\mathbf{u}_2 = (u_{2x}, u_{2y})$
    public let unisonVector2: [Int]
    /// 整数商晶格行列式绝对值 $|\det U|$（严格等于周期块内的独立纯律音高总数）
    public let determinantPitchCount: Int
    /// Hermite 正规形上三角基矩阵 `[a, b, 0, d]`
    public let hermiteNormalBasis: [Int]
    /// 按八度内音分升序排列的全部 $|\det U|$ 个陪集代表格点
    public let sortedTileNodes: [LatticeTileNode]

    /// 构造二维 Fokker 周期块解算结果
    public init(
        blockTitle: String,
        unisonVector1: [Int],
        unisonVector2: [Int],
        determinantPitchCount: Int,
        hermiteNormalBasis: [Int],
        sortedTileNodes: [LatticeTileNode]
    ) {
        self.blockTitle = blockTitle
        self.unisonVector1 = unisonVector1
        self.unisonVector2 = unisonVector2
        self.determinantPitchCount = determinantPitchCount
        self.hermiteNormalBasis = hermiteNormalBasis
        self.sortedTileNodes = sortedTileNodes
    }
}

/// 【职责说明】：统一执行 Erv Wilson MOS 对称矩连分数生成树、CPS 多胞体（Hexany / Dekany / Pentadekany / Eikosany）三维投影、Harry Partch $p$-Limit 音调钻石与 Adriaan Fokker 二维同音向量周期块 HNF 商晶格分解的数学律学求解器。
/// 【设计模式】：无状态代数与几何律学引擎（Stateless Xenharmonic Lattice & Polytope Solver）。
/// 【设计原则】：遵循单一职责原则（SRP），所有组合子集枚举、最大公约数约分与扩展欧几里得 Hermite 约化均具备确定性上界。
public struct WilsonMosPolytopeAndFokkerSolver: Sendable {

    /// 构造无状态几何微音律求解器
    public init() {}

    /// 沿着任意生成音程 `generatorCents` 与重复周期 `periodCents` 扫描阶数 `2 ... maxScaleSize`，识别所有满足严格两步长互素条件（True Primitive MOS）的 Erv Wilson MOS 节点链
    public static func discoverMosHorogramTree(
        generatorCents: Double,
        periodCents: Double = 1200.0,
        maxScaleSize: Int = 56
    ) -> [WilsonMosScaleNode] {
        let safePeriod = max(100.0, periodCents.isFinite ? periodCents : 1200.0)
        var normGen = (generatorCents.isFinite ? generatorCents : 701.955).truncatingRemainder(dividingBy: safePeriod)
        if normGen < 0.0 { normGen += safePeriod }
        let limitN = min(max(maxScaleSize, 3), 96)

        var discovered: [WilsonMosScaleNode] = []
        let eps = 0.025

        for n in 2...limitN {
            var pcs: [Double] = []
            pcs.reserveCapacity(n)
            for k in 0..<n {
                var val = (Double(k) * normGen).truncatingRemainder(dividingBy: safePeriod)
                if val < 0.0 { val += safePeriod }
                pcs.append(val)
            }
            pcs.sort()

            var steps: [Double] = []
            steps.reserveCapacity(n)
            for i in 0..<n {
                let nextVal = (i + 1 < n) ? pcs[i + 1] : (pcs[0] + safePeriod)
                steps.append(nextVal - pcs[i])
            }

            var clusters: [(meanSize: Double, count: Int)] = []
            for s in steps {
                if let matchIdx = clusters.firstIndex(where: { abs($0.meanSize - s) <= eps }) {
                    let old = clusters[matchIdx]
                    let newCount = old.count + 1
                    let newMean = (old.meanSize * Double(old.count) + s) / Double(newCount)
                    clusters[matchIdx] = (newMean, newCount)
                } else {
                    clusters.append((s, 1))
                }
            }

            guard clusters.count == 2 else { continue }
            clusters.sort { $0.meanSize > $1.meanSize }
            let large = clusters[0]
            let small = clusters[1]

            guard small.meanSize > eps,
                  MusicXmlAndLilyPondScoreEngraver.gcd(large.count, small.count) == 1 else {
                continue
            }

            var myhillHolds = true
            for span in 1..<n {
                var spanSizes: [Double] = []
                for i in 0..<n {
                    let j = (i + span) % n
                    let wrap = (i + span >= n) ? safePeriod : 0.0
                    let diff = (pcs[j] + wrap) - pcs[i]
                    if !spanSizes.contains(where: { abs($0 - diff) <= eps * Double(span + 1) }) {
                        spanSizes.append(diff)
                    }
                }
                if spanSizes.count != 2 {
                    myhillHolds = false
                    break
                }
            }

            discovered.append(
                WilsonMosScaleNode(
                    noteCount: n,
                    largeStepCount: large.count,
                    smallStepCount: small.count,
                    largeStepSizeCents: large.meanSize,
                    smallStepSizeCents: small.meanSize,
                    stepSizeRatioLOverS: large.meanSize / small.meanSize,
                    satisfiesMyhillProperty: myhillHolds,
                    sortedPitchClassesCents: pcs
                )
            )
        }

        return discovered
    }

    /// 构建任意 $\binom{n}{k}$ Erv Wilson 组合乘积集（Hexany $\binom{4}{2}=6$ 正八面体、Dekany $\binom{5}{2}=10$、Pentadekany $\binom{6}{2}=15$、Eikosany $\binom{6}{3}=20$）及其三维多胞体顶点、共因子邻接棱边与 Otonal/Utonal 谐波三和弦面
    public static func buildCombinationProductSet(
        seedFactors: [Int],
        combinationOrderK: Int
    ) -> WilsonCpsPolytopeGraph {
        let cleanSeeds = seedFactors.map { max(1, $0) }
        let n = cleanSeeds.count
        let k = min(max(combinationOrderK, 1), max(1, n - 1))

        var subsets: [[Int]] = []
        func enumerateSubsets(start: Int, current: [Int]) {
            if current.count == k {
                subsets.append(current)
                return
            }
            if start >= n { return }
            for idx in start..<(n - (k - current.count) + 1) {
                enumerateSubsets(start: idx + 1, current: current + [idx])
            }
        }
        enumerateSubsets(start: 0, current: [])

        guard let firstSubset = subsets.first else {
            return WilsonCpsPolytopeGraph(
                polytopeName: "Empty CPS",
                seedFactors: cleanSeeds,
                combinationOrderK: k,
                vertices: [],
                edges: [],
                harmonicTriadFaces: []
            )
        }

        let anchorProduct = firstSubset.reduce(1.0) { $0 * Double(cleanSeeds[$1]) }

        let seedVectors3D: [[Double]] = {
            if n == 4 {
                return [
                    [ 1.0,  1.0,  1.0],
                    [ 1.0, -1.0, -1.0],
                    [-1.0,  1.0, -1.0],
                    [-1.0, -1.0,  1.0]
                ]
            }
            return (0..<n).map { i in
                let y = 1.0 - (2.0 * (Double(i) + 0.5)) / Double(max(1, n))
                let r = Foundation.sqrt(max(0.0, 1.0 - y * y))
                let phi = Double(i) * 2.399963229728653
                return [r * Foundation.cos(phi), y, r * Foundation.sin(phi)]
            }
        }()

        var vertices: [WilsonCpsPolytopeGraph.Vertex] = []
        vertices.reserveCapacity(subsets.count)

        for (vIdx, sub) in subsets.enumerated() {
            let rawProd = sub.reduce(1.0) { $0 * Double(cleanSeeds[$1]) }
            var cents = (1200.0 * Foundation.log2(rawProd / anchorProduct)).truncatingRemainder(dividingBy: 1200.0)
            if cents < -1.0e-9 { cents += 1200.0 }
            if abs(cents) < 1.0e-9 || abs(cents - 1200.0) < 1.0e-9 { cents = 0.0 }

            let label = sub.map { "\(cleanSeeds[$0])" }.joined(separator: "×")

            var sumX = 0.0, sumY = 0.0, sumZ = 0.0
            for fIdx in sub {
                sumX += seedVectors3D[fIdx][0]
                sumY += seedVectors3D[fIdx][1]
                sumZ += seedVectors3D[fIdx][2]
            }
            let scale = (n == 4 && k == 2) ? 0.5 : (1.0 / Double(max(1, k)))
            vertices.append(
                WilsonCpsPolytopeGraph.Vertex(
                    index: vIdx,
                    factorIndices: sub,
                    factorProductLabel: label,
                    rawHarmonicProduct: rawProd,
                    octaveReducedCents: cents,
                    position3D: [sumX * scale, sumY * scale, sumZ * scale]
                )
            )
        }

        var edges: [WilsonCpsPolytopeGraph.HarmonicEdge] = []
        let subSetsAsSet = subsets.map(Set.init)

        for i in 0..<vertices.count {
            for j in (i + 1)..<vertices.count {
                if subSetsAsSet[i].intersection(subSetsAsSet[j]).count == (k - 1) {
                    let rawDiff = abs(vertices[j].octaveReducedCents - vertices[i].octaveReducedCents)
                    let minSpan = min(rawDiff, 1200.0 - rawDiff)
                    edges.append(
                        WilsonCpsPolytopeGraph.HarmonicEdge(
                            fromVertex: i,
                            toVertex: j,
                            intervalSpanCents: minSpan
                        )
                    )
                }
            }
        }

        var adjacency: [Set<Int>] = Array(repeating: [], count: vertices.count)
        for e in edges {
            adjacency[e.fromVertex].insert(e.toVertex)
            adjacency[e.toVertex].insert(e.fromVertex)
        }
        var triadFaces: [[Int]] = []
        for a in 0..<vertices.count {
            for b in adjacency[a] where b > a {
                for c in adjacency[a].intersection(adjacency[b]) where c > b {
                    triadFaces.append([a, b, c])
                }
            }
        }

        let title: String
        switch (n, k) {
        case (4, 2): title = "Hexany C(4,2) Octahedron"
        case (5, 2): title = "Dekany C(5,2) 4-Simplex"
        case (5, 3): title = "Dual Dekany C(5,3)"
        case (6, 2): title = "Pentadekany C(6,2)"
        case (6, 3): title = "Eikosany C(6,3) 20-Tone"
        default:     title = "CPS C(\(n),\(k)) Polytope"
        }

        return WilsonCpsPolytopeGraph(
            polytopeName: title,
            seedFactors: cleanSeeds,
            combinationOrderK: k,
            vertices: vertices,
            edges: edges,
            harmonicTriadFaces: triadFaces
        )
    }

    /// 构建任意奇次上限（5-, 7-, 9-, 11-, 13-, 15-Limit）的 Harry Partch 音调钻石矩阵
    public static func buildPartchTonalityDiamond(oddLimit: Int = 11) -> PartchTonalityDiamond {
        let clampedLim = min(max(oddLimit, 3), 19)
        let oddLimitAligned = (clampedLim % 2 == 1) ? clampedLim : (clampedLim + 1)
        let identities: [Int64] = stride(from: 1, through: oddLimitAligned, by: 2).map { Int64($0) }

        var cells: [PartchTonalityDiamond.Cell] = []
        cells.reserveCapacity(identities.count * identities.count)

        for (rIdx, utonalDen) in identities.enumerated() {
            for (cIdx, otonalNum) in identities.enumerated() {
                let reduced = octaveReducePositiveFraction(numerator: otonalNum, denominator: utonalDen)
                let cents = 1200.0 * Foundation.log2(Double(reduced.num) / Double(reduced.den))
                cells.append(
                    PartchTonalityDiamond.Cell(
                        rowIndex: rIdx,
                        colIndex: cIdx,
                        numerator: reduced.num,
                        denominator: reduced.den,
                        cents: cents
                    )
                )
            }
        }

        return PartchTonalityDiamond(
            oddLimit: oddLimitAligned,
            oddIdentities: identities,
            cells: cells,
            uniqueSortedRatios: PartchTonalityDiamond.extractUniqueRatios(from: cells)
        )
    }

    /// 利用整数矩阵的扩展欧几里得 Hermite 正规形（HNF）分解，由任意一对二维线性无关同音音差向量精确切出包含 $|\det U|$ 个纯律音高的 Fokker 周期块
    public static func solveFokker2DPeriodicityBlock(
        blockTitle: String,
        unisonVector1: (dx: Int, dy: Int),
        unisonVector2: (dx: Int, dy: Int)
    ) -> Fokker2DPeriodicityBlock {
        let u1x = unisonVector1.dx
        let u1y = unisonVector1.dy
        let u2x = unisonVector2.dx
        let u2y = unisonVector2.dy

        let rawDet = u1x * u2y - u1y * u2x
        if rawDet == 0 || abs(rawDet) > 256 {
            return solveFokker2DPeriodicityBlock(
                blockTitle: blockTitle.isEmpty ? "Fokker 12-Tone Fallback Block" : blockTitle,
                unisonVector1: (4, -1),
                unisonVector2: (0, 3)
            )
        }

        let ext = extendedGcd(u1y, u2y)
        let gY = ext.gcd

        let hnfA: Int
        let hnfB: Int
        let hnfD: Int

        if gY == 0 {
            hnfA = abs(rawDet)
            hnfB = 0
            hnfD = 1
        } else {
            let aUnsigned = abs(rawDet) / gY
            let dUnsigned = gY
            let rawB = ext.coeffS * u1x + ext.coeffT * u2x
            var modB = rawB % aUnsigned
            if modB < 0 { modB += aUnsigned }
            hnfA = aUnsigned
            hnfB = modB
            hnfD = dUnsigned
        }

        let totalCount = hnfA * hnfD
        var rawNodes: [(x: Int, y: Int, num: Int64, den: Int64, cents: Double)] = []
        rawNodes.reserveCapacity(totalCount)

        for yBase in 0..<hnfD {
            for xBase in 0..<hnfA {
                var bestX = xBase
                var bestY = yBase
                var bestCost = Double.greatestFiniteMagnitude

                for nShift in -2...2 {
                    let candY = yBase + nShift * hnfD
                    for mShift in -2...2 {
                        let candX = xBase + nShift * hnfB + mShift * hnfA
                        let cost = Double(candX * candX) + 1.85 * Double(candY * candY)
                        if cost < bestCost {
                            bestCost = cost
                            bestX = candX
                            bestY = candY
                        }
                    }
                }

                let frac = ratioFor35LatticePoint(x: bestX, y: bestY)
                rawNodes.append((bestX, bestY, frac.num, frac.den, frac.cents))
            }
        }

        rawNodes.sort { $0.cents < $1.cents }
        let tiles: [Fokker2DPeriodicityBlock.LatticeTileNode] = rawNodes.enumerated().map { idx, item in
            Fokker2DPeriodicityBlock.LatticeTileNode(
                degreeIndex: idx,
                fifthExponentX: item.x,
                thirdExponentY: item.y,
                numerator: item.num,
                denominator: item.den,
                cents: item.cents
            )
        }

        return Fokker2DPeriodicityBlock(
            blockTitle: blockTitle,
            unisonVector1: [u1x, u1y],
            unisonVector2: [u2x, u2y],
            determinantPitchCount: totalCount,
            hermiteNormalBasis: [hnfA, hnfB, 0, hnfD],
            sortedTileNodes: tiles
        )
    }

    private static func octaveReducePositiveFraction(numerator: Int64, denominator: Int64) -> (num: Int64, den: Int64) {
        var n = max(1, numerator)
        var d = max(1, denominator)
        while n < d { n *= 2 }
        while n >= 2 * d { d *= 2 }
        let g = Int64(MusicXmlAndLilyPondScoreEngraver.gcd(Int(n), Int(d)))
        return (n / g, d / g)
    }

    private static func ratioFor35LatticePoint(x: Int, y: Int) -> (num: Int64, den: Int64, cents: Double) {
        if abs(x) <= 12 && abs(y) <= 8 {
            var num: Int64 = 1
            var den: Int64 = 1
            if x >= 0 { for _ in 0..<x { num *= 3 } } else { for _ in 0..<(-x) { den *= 3 } }
            if y >= 0 { for _ in 0..<y { num *= 5 } } else { for _ in 0..<(-y) { den *= 5 } }
            while Double(num) < Double(den) {
                if num <= Int64.max / 2 { num *= 2 } else { den = max(1, den / 2) }
            }
            while Double(num) >= 2.0 * Double(den) {
                if den <= Int64.max / 2 { den *= 2 } else { num = max(1, num / 2) }
            }
            var a = num, b = den
            while b != 0 { let t = a % b; a = b; b = t }
            let g = max(1, a)
            let rNum = num / g
            let rDen = den / g
            let c = (rNum == rDen) ? 0.0 : (1200.0 * Foundation.log2(Double(rNum) / Double(rDen)))
            return (rNum, rDen, c)
        } else {
            let c3 = 1200.0 * Foundation.log2(3.0)
            let c5 = 1200.0 * Foundation.log2(5.0)
            var c = (Double(x) * c3 + Double(y) * c5).truncatingRemainder(dividingBy: 1200.0)
            if c < 0.0 { c += 1200.0 }
            let approxNum = Int64((Foundation.pow(2.0, c / 1200.0) * 10000.0).rounded())
            let reduced = octaveReducePositiveFraction(numerator: approxNum, denominator: 10000)
            return (reduced.num, reduced.den, c)
        }
    }

    private static func extendedGcd(_ a: Int, _ b: Int) -> (gcd: Int, coeffS: Int, coeffT: Int) {
        var oldR = a, r = b
        var oldS = 1, s = 0
        var oldT = 0, t = 1
        while r != 0 {
            let q = oldR / r
            (oldR, r) = (r, oldR - q * r)
            (oldS, s) = (s, oldS - q * s)
            (oldT, t) = (t, oldT - q * t)
        }
        if oldR < 0 { return (-oldR, -oldS, -oldT) }
        return (oldR, oldS, oldT)
    }
}
