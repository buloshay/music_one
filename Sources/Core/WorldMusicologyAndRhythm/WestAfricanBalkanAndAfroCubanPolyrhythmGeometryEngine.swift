import Foundation

/// 【职责说明】定义世界复合节拍与不对称时间线（Timeline / Aksak / Clave）的文化音乐区域分类。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分西非铃鼓时间线、古巴/巴西克拉维、巴尔干 Aksak 与北非格纳瓦律动。
public enum PolyrhythmCulturalRegion: String, CaseIterable, Sendable, Codable {
    /// 西非与中非铃鼓时间线（West & Central African Bell Timelines）。
    case westAfricanTimeline
    /// 古巴与拉丁美洲克拉维（Afro-Cuban & Brazilian Clave）。
    case afroCubanAndBrazilian
    /// 巴尔干与安纳托利亚不对称奇数拍（Balkan Aksak Additive Meters）。
    case balkanAksakMeter
    /// 北非马格里布与格纳瓦复合律动（North African Gnawa & Maghreb）。
    case northAfricanGnawa

    /// 英文可读文化区域名称。
    public var displayName: String {
        switch self {
        case .westAfricanTimeline:
            return "West & Central African Timeline"
        case .afroCubanAndBrazilian:
            return "Afro-Cuban & Brazilian Clave"
        case .balkanAksakMeter:
            return "Balkan Aksak Additive Meter"
        case .northAfricanGnawa:
            return "North African Gnawa & Maghreb"
        }
    }
}

/// 【职责说明】封装世界经典复合节奏与时间线模式的数学目录条目（含脉冲数、起音位与旋转对称性）。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】节奏几何严谨原则：直接保存脉冲总数 $N$、起音位数组与欧几里得最大均匀性标识。
public struct WorldPolyrhythmTimelinePattern: Identifiable, Sendable, Codable, Equatable {
    /// 节奏型唯一代码。
    public let id: String
    /// 节奏型英文名称。
    public let patternName: String
    /// 所属文化区域。
    public let region: PolyrhythmCulturalRegion
    /// 循环总脉冲数 $N$（例如 7、8、9、11、12、13、16）。
    public let totalPulseCount: Int
    /// 起音脉冲索引集合（0-indexed，严格递增）。
    public let onsetIndices: [Int]
    /// 拍子分组记号（纯英文，例如 "2+2+3", "3+3+4+2+4"）。
    public let additiveGroupingLabel: String
    /// 典型演奏速度范围（BPM）。
    public let typicalTempoBpm: Double

    /// 初始化世界复合节奏时间线条目。
    public init(
        id: String,
        patternName: String,
        region: PolyrhythmCulturalRegion,
        totalPulseCount: Int,
        onsetIndices: [Int],
        additiveGroupingLabel: String,
        typicalTempoBpm: Double
    ) {
        self.id = id
        self.patternName = patternName
        self.region = region
        self.totalPulseCount = totalPulseCount
        self.onsetIndices = onsetIndices
        self.additiveGroupingLabel = additiveGroupingLabel
        self.typicalTempoBpm = typicalTempoBpm
    }
}

/// 【职责说明】封装 Godfried Toussaint 节奏几何学评估报告（包含圆周弦长均匀度、切分度与是否全音程节奏）。
/// 【设计模式】几何分析报告对象（Geometric Audit DTO）。
/// 【设计原则】数学可解释性原则：输出单位圆多边形周长比、切分张力指数与旋转手性（Rhythmic Oddity）。
public struct ToussaintRhythmGeometryReport: Sendable, Codable, Equatable {
    /// 脉冲总数 $N$。
    public let pulseCountN: Int
    /// 起音总数 $K$。
    public let onsetCountK: Int
    /// 相邻起音间隔序列（Inter-Onset Intervals, IOI）。
    public let interOnsetIntervals: [Int]
    /// 单位圆内接多边形归一化均匀度（0.0 到 1.0，正 $K$ 边形为 1.0）。
    public let circularPolygonEvenness: Double
    /// 切分张力指数（Keith / Longuet-Higgins 简化切分度量）。
    public let syncopationTensionIndex: Double
    /// 是否具备西非“节奏奇异性”（Rhythmic Oddity，无法将圆环平分为两半且均落在起音上）。
    public let satisfiesRhythmicOddity: Bool
    /// 是否与同参数 Bjorklund 欧几里得节奏在旋转等价意义下同构。
    public let isEuclideanRotationEquivalent: Bool

    /// 初始化 Toussaint 节奏几何评估报告。
    public init(
        pulseCountN: Int,
        onsetCountK: Int,
        interOnsetIntervals: [Int],
        circularPolygonEvenness: Double,
        syncopationTensionIndex: Double,
        satisfiesRhythmicOddity: Bool,
        isEuclideanRotationEquivalent: Bool
    ) {
        self.pulseCountN = pulseCountN
        self.onsetCountK = onsetCountK
        self.interOnsetIntervals = interOnsetIntervals
        self.circularPolygonEvenness = circularPolygonEvenness
        self.syncopationTensionIndex = syncopationTensionIndex
        self.satisfiesRhythmicOddity = satisfiesRhythmicOddity
        self.isEuclideanRotationEquivalent = isEuclideanRotationEquivalent
    }
}

/// 【职责说明】封装双声部复合节拍（Polymeter）在最小公倍数周期内的相位对齐与错位演化分析结果。
/// 【设计模式】数学求解结果对象（Math Result DTO）。
/// 【设计原则】精确算术原则：基于欧几里得最大公约数计算精确的相位重逢小节数与重合脉冲密度。
public struct PolymetricPhaseCycleReport: Sendable, Codable, Equatable {
    /// 声部 A 的循环脉冲数。
    public let cycleLengthA: Int
    /// 声部 B 的循环脉冲数。
    public let cycleLengthB: Int
    /// 两声部最大公约数（GCD）。
    public let greatestCommonDivisor: Int
    /// 两声部相位完全重逢的最小公倍数总脉冲数（LCM）。
    public let phaseRealignmentLcmPulses: Int
    /// 完整相位周期内两声部同时起音（Coincident Attacks）的脉冲数。
    public let coincidentAttackCount: Int
    /// 复合织体总脉冲密度（至少一个声部发声的脉冲占比）。
    public let compositeAttackDensity: Double

    /// 初始化复合节拍相位周期报告。
    public init(
        cycleLengthA: Int,
        cycleLengthB: Int,
        greatestCommonDivisor: Int,
        phaseRealignmentLcmPulses: Int,
        coincidentAttackCount: Int,
        compositeAttackDensity: Double
    ) {
        self.cycleLengthA = cycleLengthA
        self.cycleLengthB = cycleLengthB
        self.greatestCommonDivisor = greatestCommonDivisor
        self.phaseRealignmentLcmPulses = phaseRealignmentLcmPulses
        self.coincidentAttackCount = coincidentAttackCount
        self.compositeAttackDensity = compositeAttackDensity
    }
}

/// 【职责说明】西非、巴尔干 Aksak 与古巴复合节拍几何学、Bjorklund 欧几里得算法与多节拍相位周期引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】确定性组合数学原则：完整实现 Bjorklund 欧几里得分布、Toussaint 均匀度与互质多节拍 LCM 求解。
public enum WestAfricanBalkanAndAfroCubanPolyrhythmGeometryEngine: Sendable {
    /// 16 条跨文化经典时间线与不对称节拍目录。
    public static let crossCulturalTimelines: [WorldPolyrhythmTimelinePattern] = [
        WorldPolyrhythmTimelinePattern(
            id: "poly_bembe_12_7",
            patternName: "West African Standard Bell (Bembe)",
            region: .westAfricanTimeline,
            totalPulseCount: 12,
            onsetIndices: [0, 2, 4, 5, 7, 9, 11],
            additiveGroupingLabel: "2+2+1+2+2+2+1",
            typicalTempoBpm: 124.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_agbadza_12_7",
            patternName: "Ewe Agbadza Gankogui Bell",
            region: .westAfricanTimeline,
            totalPulseCount: 12,
            onsetIndices: [0, 2, 4, 5, 7, 9, 11],
            additiveGroupingLabel: "2+2+1+2+2+2+1",
            typicalTempoBpm: 132.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_fume_fume_12_5",
            patternName: "Ga Fume-Fume 5-in-12 Timeline",
            region: .westAfricanTimeline,
            totalPulseCount: 12,
            onsetIndices: [0, 2, 5, 7, 10],
            additiveGroupingLabel: "2+3+2+3+2",
            typicalTempoBpm: 118.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_gahu_16_5",
            patternName: "Ewe Gahu 16-Pulse Bell",
            region: .westAfricanTimeline,
            totalPulseCount: 16,
            onsetIndices: [0, 3, 6, 10, 14],
            additiveGroupingLabel: "3+3+4+4+2",
            typicalTempoBpm: 112.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_shiko_16_5",
            patternName: "Nigerian Shiko Bell Pattern",
            region: .westAfricanTimeline,
            totalPulseCount: 16,
            onsetIndices: [0, 4, 6, 10, 12],
            additiveGroupingLabel: "4+2+4+2+4",
            typicalTempoBpm: 116.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_son_clave_32",
            patternName: "Afro-Cuban Son Clave (3-2)",
            region: .afroCubanAndBrazilian,
            totalPulseCount: 16,
            onsetIndices: [0, 3, 6, 10, 12],
            additiveGroupingLabel: "3+3+4+2+4",
            typicalTempoBpm: 108.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_rumba_clave_32",
            patternName: "Afro-Cuban Guaguanco Rumba Clave",
            region: .afroCubanAndBrazilian,
            totalPulseCount: 16,
            onsetIndices: [0, 3, 7, 10, 12],
            additiveGroupingLabel: "3+4+3+2+4",
            typicalTempoBpm: 114.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_bossa_nova_clave",
            patternName: "Brazilian Bossa Nova Partido Clave",
            region: .afroCubanAndBrazilian,
            totalPulseCount: 16,
            onsetIndices: [0, 3, 6, 10, 13],
            additiveGroupingLabel: "3+3+4+3+3",
            typicalTempoBpm: 126.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_cascara_16",
            patternName: "Cuban Timbales Cascara Shell",
            region: .afroCubanAndBrazilian,
            totalPulseCount: 16,
            onsetIndices: [0, 2, 3, 5, 7, 8, 10, 12, 14, 15],
            additiveGroupingLabel: "2+1+2+2+1+2+2+2+1+1",
            typicalTempoBpm: 110.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_balkan_ruchenitsa_7",
            patternName: "Bulgarian Ruchenitsa (7/8 Aksak)",
            region: .balkanAksakMeter,
            totalPulseCount: 7,
            onsetIndices: [0, 2, 4],
            additiveGroupingLabel: "2+2+3",
            typicalTempoBpm: 152.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_greek_kalamatianos_7",
            patternName: "Greek Kalamatianos (7/8 Syrtos)",
            region: .balkanAksakMeter,
            totalPulseCount: 7,
            onsetIndices: [0, 3, 5],
            additiveGroupingLabel: "3+2+2",
            typicalTempoBpm: 138.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_bulgarian_daichovo_9",
            patternName: "Bulgarian Daichovo Horo (9/8)",
            region: .balkanAksakMeter,
            totalPulseCount: 9,
            onsetIndices: [0, 2, 4, 6],
            additiveGroupingLabel: "2+2+2+3",
            typicalTempoBpm: 160.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_bulgarian_kopanitsa_11",
            patternName: "Bulgarian Kopanitsa / Gankino (11/8)",
            region: .balkanAksakMeter,
            totalPulseCount: 11,
            onsetIndices: [0, 2, 4, 7, 9],
            additiveGroupingLabel: "2+2+3+2+2",
            typicalTempoBpm: 168.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_krivo_sadovsko_13",
            patternName: "Krivo Sadovsko Horo (13/8)",
            region: .balkanAksakMeter,
            totalPulseCount: 13,
            onsetIndices: [0, 2, 4, 6, 8, 11],
            additiveGroupingLabel: "2+2+2+2+3+2",
            typicalTempoBpm: 164.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_buchimish_15",
            patternName: "Bulgarian Buchimish (15/8)",
            region: .balkanAksakMeter,
            totalPulseCount: 15,
            onsetIndices: [0, 2, 4, 6, 8, 11, 13],
            additiveGroupingLabel: "2+2+2+2+3+2+2",
            typicalTempoBpm: 172.0
        ),
        WorldPolyrhythmTimelinePattern(
            id: "poly_gnawa_chaabi_12",
            patternName: "Moroccan Gnawa Qraqeb 6/8 Cycle",
            region: .northAfricanGnawa,
            totalPulseCount: 12,
            onsetIndices: [0, 2, 3, 6, 8, 9],
            additiveGroupingLabel: "2+1+3+2+1+3",
            typicalTempoBpm: 128.0
        )
    ]

    /// 使用 Bjorklund 算法生成 $E(k, n)$ 最大均匀欧几里得节奏的起音索引数组。
    public static func generateEuclideanOnsets(onsetsK: Int, pulsesN: Int) -> [Int] {
        let n = max(1, min(64, pulsesN))
        let k = max(0, min(n, onsetsK))
        if k == 0 { return [] }
        if k == n { return Array(0..<n) }

        var result: [Int] = []
        result.reserveCapacity(k)
        var bucket = 0
        for step in 0..<n {
            bucket += k
            if bucket >= n {
                bucket -= n
                result.append(step)
            }
        }
        // 旋转使首起音落在第 0 拍
        if let first = result.first, first > 0 {
            result = result.map { ($0 - first + n) % n }.sorted()
        }
        return result
    }

    /// 对任意脉冲序列执行 Godfried Toussaint 几何均匀度、切分张力、节奏奇异性与欧几里得等价性审计。
    public static func analyzeRhythmGeometry(
        pulseCountN: Int,
        onsetIndices: [Int]
    ) -> ToussaintRhythmGeometryReport {
        let n = max(2, pulseCountN)
        let cleanOnsets = Array(Set(onsetIndices.map { (($0 % n) + n) % n })).sorted()
        let k = cleanOnsets.count

        guard k >= 2 else {
            return ToussaintRhythmGeometryReport(
                pulseCountN: n,
                onsetCountK: k,
                interOnsetIntervals: k == 1 ? [n] : [],
                circularPolygonEvenness: k == 1 ? 1.0 : 0.0,
                syncopationTensionIndex: 0.0,
                satisfiesRhythmicOddity: false,
                isEuclideanRotationEquivalent: true
            )
        }

        var iois: [Int] = []
        iois.reserveCapacity(k)
        for i in 0..<k {
            let next = (i + 1 < k) ? cleanOnsets[i + 1] : (cleanOnsets[0] + n)
            iois.append(next - cleanOnsets[i])
        }

        // 计算单位圆内接多边形周长与理想正 K 边形周长之比
        var actualPerimeter = 0.0
        for gap in iois {
            let angle = (Double.pi * Double(gap)) / Double(n)
            actualPerimeter += 2.0 * sin(angle)
        }
        let idealPerimeter = Double(k) * 2.0 * sin(Double.pi / Double(k))
        let evenness = min(1.0, max(0.0, actualPerimeter / max(1e-9, idealPerimeter)))

        // 切分张力：统计落在弱拍且紧邻强拍休止的起音数量
        let onsetSet = Set(cleanOnsets)
        var syncopationHits = 0.0
        let strongStep = (n % 4 == 0) ? (n / 4) : (n % 3 == 0 ? (n / 3) : 2)
        for idx in cleanOnsets {
            let isStrong = (idx % max(1, strongStep) == 0)
            let nextStrong = ((idx + 1) % n)
            if !isStrong && !onsetSet.contains(nextStrong) {
                syncopationHits += 1.0
            }
        }
        let syncTension = syncopationHits / Double(k)

        // 节奏奇异性（Simha Arom 定义）：偶数长度脉冲环上任意两个起音均不构成对径点 (i, i + N/2)
        var hasAntipodalPair = false
        if n % 2 == 0 {
            let half = n / 2
            for idx in cleanOnsets where onsetSet.contains((idx + half) % n) {
                hasAntipodalPair = true
                break
            }
        }
        let oddity = (n % 2 == 0) && !hasAntipodalPair

        let euclideanRef = generateEuclideanOnsets(onsetsK: k, pulsesN: n)
        let isEuclidEquiv = areRotationallyEquivalent(a: cleanOnsets, b: euclideanRef, period: n)

        return ToussaintRhythmGeometryReport(
            pulseCountN: n,
            onsetCountK: k,
            interOnsetIntervals: iois,
            circularPolygonEvenness: evenness,
            syncopationTensionIndex: syncTension,
            satisfiesRhythmicOddity: oddity,
            isEuclideanRotationEquivalent: isEuclidEquiv
        )
    }

    /// 求解两条不同周期节拍（例如 5 对 7，或 12 对 16）在完整最小公倍数周期内的相位对齐与复合密度。
    public static func analyzePolymetricPhaseCycle(
        cycleLengthA: Int,
        onsetsA: [Int],
        cycleLengthB: Int,
        onsetsB: [Int]
    ) -> PolymetricPhaseCycleReport {
        let lenA = max(1, min(64, cycleLengthA))
        let lenB = max(1, min(64, cycleLengthB))
        let gcdVal = greatestCommonDivisor(lenA, lenB)
        let lcmVal = (lenA / gcdVal) * lenB

        let setA = Set(onsetsA.map { (($0 % lenA) + lenA) % lenA })
        let setB = Set(onsetsB.map { (($0 % lenB) + lenB) % lenB })

        var coincident = 0
        var activePulses = 0
        for t in 0..<lcmVal {
            let hitA = setA.contains(t % lenA)
            let hitB = setB.contains(t % lenB)
            if hitA && hitB {
                coincident += 1
            }
            if hitA || hitB {
                activePulses += 1
            }
        }

        return PolymetricPhaseCycleReport(
            cycleLengthA: lenA,
            cycleLengthB: lenB,
            greatestCommonDivisor: gcdVal,
            phaseRealignmentLcmPulses: lcmVal,
            coincidentAttackCount: coincident,
            compositeAttackDensity: Double(activePulses) / Double(max(1, lcmVal))
        )
    }

    /// 欧几里得最大公约数。
    private static func greatestCommonDivisor(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let r = x % y
            x = y
            y = r
        }
        return max(1, x)
    }

    /// 判断两个周期为 `period` 的起音集合是否在循环移位下完全等价。
    private static func areRotationallyEquivalent(a: [Int], b: [Int], period: Int) -> Bool {
        guard a.count == b.count else { return false }
        let setB = Set(b)
        for shift in 0..<period {
            let shiftedA = Set(a.map { ($0 + shift) % period })
            if shiftedA == setB {
                return true
            }
        }
        return false
    }
}
