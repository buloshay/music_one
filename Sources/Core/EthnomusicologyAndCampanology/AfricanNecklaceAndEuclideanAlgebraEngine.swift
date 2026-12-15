import Foundation

/// 【职责说明】：描述撒哈拉以南非洲、中非俾格米及非裔离散传统中经典非对称时间线（Asymmetric Timeline / Bell Pattern）的民族音乐学档案条目。
/// 【设计模式】：不可变民族节奏档案值对象（Ethnomusicological Timeline Entry Value Object）。
/// 【设计原则】：遵循单一职责原则（SRP），显式编码总脉冲长度 $N$、起奏二值掩码、发源民族礼仪传统与转子多边形映射建议。
public struct CanonicalAfricanTimelineEntry: Equatable, Codable, Sendable, Identifiable {
    /// 稳定目录键（`"AF01"` ... `"AF28"`）
    public let id: String
    /// 英文民族节奏规范名称
    public let englishName: String
    /// 发源民族、地理流域或器乐传统
    public let culturalOrigin: String
    /// 周期总等时脉冲槽位数 $N$（典型 `8`, `12`, `16`, `24`）
    public let cyclePulseCount: Int
    /// 发声敲击脉冲所在 0-based 槽位升序数组
    public let onsetPositions: [Int]
    /// 节奏结构与复合二拍/三拍双稳态（3:2 Polymetric Feel）解说
    public let structuralNotes: String

    /// 构造经典非洲与非裔时间线档案条目
    public init(
        catalogIndex: Int,
        englishName: String,
        culturalOrigin: String,
        cyclePulseCount: Int,
        onsetPositions: [Int],
        structuralNotes: String
    ) {
        self.id = String(format: "AF%02d", catalogIndex)
        self.englishName = englishName
        self.culturalOrigin = culturalOrigin
        let n = max(2, cyclePulseCount)
        self.cyclePulseCount = n
        self.onsetPositions = Array(Set(onsetPositions.filter { $0 >= 0 && $0 < n })).sorted()
        self.structuralNotes = structuralNotes
    }

    /// 有效敲击次数 $k$
    public var onsetCountK: Int { onsetPositions.count }

    /// 转换为长度 `cyclePulseCount` 的布尔脉冲环（`true` = 铁钟敲击，`false` = 静音休止）
    public var binaryPulseMask: [Bool] {
        let set = Set(onsetPositions)
        return (0..<cyclePulseCount).map { set.contains($0) }
    }

    /// 环形相邻敲击间隔序列（Inter-Onset Intervals, IOI Vector）
    public var interOnsetIntervals: [Int] {
        guard !onsetPositions.isEmpty else { return [] }
        var iois: [Int] = []
        iois.reserveCapacity(onsetPositions.count)
        for i in 0..<onsetPositions.count {
            let cur = onsetPositions[i]
            let nxt = (i + 1 < onsetPositions.count) ? onsetPositions[i + 1] : (onsetPositions[0] + cyclePulseCount)
            iois.append(nxt - cur)
        }
        return iois
    }

    /// 箱式符号串表示（`'x'` 代表敲击，`'.'` 代表休止）
    public var boxNotationString: String {
        binaryPulseMask.map { $0 ? "x" : "." }.joined()
    }
}

/// 【职责说明】：汇总 Godfried Toussaint 计算民族音乐学关于任意环形节奏多边形的全部几何与组合代数不变量审计报告。
/// 【设计模式】：节奏几何不变量综合快照值对象（Rhythm Necklace Geometry Audit DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），一次性输出项链/手镯等价类标准型、全音程直方图、Erdős 深度性、奇异性（Rhythm Oddity）、离心重心与互补影子节奏。
public struct NecklaceAlgebraAuditReport: Equatable, Codable, Sendable {
    /// 周期总脉冲数 $N$
    public let pulseCountN: Int
    /// 发声脉冲数 $k$
    public let onsetCountK: Int
    /// 循环移位等价类（Necklace）的字典序最大二进制规范代表串
    public let canonicalNecklaceSignature: String
    /// 二面体翻转加循环移位等价类（Chiral Bracelet）的规范代表串
    public let canonicalBraceletSignature: String
    /// 该节奏是否具有手性不对称（Chirality）
    public let isChiralAsymmetric: Bool
    /// 是否为 Bjorklund 最大均匀欧几里得节奏 $E(k, N)$ 的某个循环旋转同构体
    public let isEuclideanMaximalEven: Bool
    /// 测地距离全音程直方图（长度 $\lfloor N/2 \rfloor$）
    public let geodesicIntervalHistogram: [Int]
    /// 是否满足 Erdős-Winograd 深度节奏性质
    public let hasErdosDeepnessProperty: Bool
    /// 是否满足 Simha Arom 非洲节奏奇异性公理（圆周上不存在任何一对平分周期的对径敲击点）
    public let hasAromRhythmOddity: Bool
    /// 单位圆多边形顶点质心模长（`0.0 ... 1.0`）
    public let polygonCentroidEccentricity: Double
    /// Keith Pressing 节拍切分认知复杂度得分
    public let syncopationComplexityScore: Double
    /// 相邻敲击对中点生成的互补影子节奏（Shadow Rhythm）槽位列表
    public let shadowRhythmMidpointPulses: [Double]

    /// 构造节奏项链代数审计报告
    public init(
        pulseCountN: Int,
        onsetCountK: Int,
        canonicalNecklaceSignature: String,
        canonicalBraceletSignature: String,
        isChiralAsymmetric: Bool,
        isEuclideanMaximalEven: Bool,
        geodesicIntervalHistogram: [Int],
        hasErdosDeepnessProperty: Bool,
        hasAromRhythmOddity: Bool,
        polygonCentroidEccentricity: Double,
        syncopationComplexityScore: Double,
        shadowRhythmMidpointPulses: [Double]
    ) {
        self.pulseCountN = pulseCountN
        self.onsetCountK = onsetCountK
        self.canonicalNecklaceSignature = canonicalNecklaceSignature
        self.canonicalBraceletSignature = canonicalBraceletSignature
        self.isChiralAsymmetric = isChiralAsymmetric
        self.isEuclideanMaximalEven = isEuclideanMaximalEven
        self.geodesicIntervalHistogram = geodesicIntervalHistogram
        self.hasErdosDeepnessProperty = hasErdosDeepnessProperty
        self.hasAromRhythmOddity = hasAromRhythmOddity
        self.polygonCentroidEccentricity = polygonCentroidEccentricity
        self.syncopationComplexityScore = syncopationComplexityScore
        self.shadowRhythmMidpointPulses = shadowRhythmMidpointPulses
    }
}

/// 【职责说明】：收录 28 套撒哈拉以南非洲与非裔拉美经典时间线，并实现 Bjorklund 欧几里得/Sturmian 生成、项链/手镯等价类归约、Erdős 深度性、Arom 奇异性与最小相邻交换距离的核心民族节奏代数引擎。
/// 【设计模式】：静态档案库与计算几何节奏求解器（Ethnomusicological Timeline Atlas & Necklace Algebra Solver）。
/// 【设计原则】：遵循单一职责原则（SRP），所有数论与环形运输距离计算均为确定性纯函数。
public struct AfricanNecklaceAndEuclideanAlgebraEngine: Sendable {

    /// 构造无状态非洲时间线与项链代数引擎
    public init() {}

    /// 28 套权威民族音乐学实录时间线目录（`AF01 .. AF28`）
    public static let all28Timelines: [CanonicalAfricanTimelineEntry] = [
        CanonicalAfricanTimelineEntry(
            catalogIndex: 1,
            englishName: "Ewe Standard Gankogui Bell (Agbadza)",
            culturalOrigin: "Anlo-Ewe, Southeastern Ghana & Togo",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 4, 5, 7, 9, 11],
            structuralNotes: "IOI [2,2,1,2,2,2,1]: rotational twin of the diatonic scale and E(7,12), locking 4 dotted quarters against 6 quarters."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 2,
            englishName: "Yoruba Bembe / Konkolo Iron Bell",
            culturalOrigin: "Yoruba Nigeria & Afro-Cuban Lucumi",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 4, 6, 7, 9, 10],
            structuralNotes: "IOI [2,2,2,1,2,1,2]: satisfies Simha Arom's Rhythm Oddity property (no two strokes bisect the 12-pulse circle at distance 6)."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 3,
            englishName: "Akan Ashanti Adowa Dawuro Bell",
            culturalOrigin: "Ashanti Royal Court, Kumasi Ghana",
            cyclePulseCount: 12,
            onsetPositions: [0, 3, 5, 6, 8, 10],
            structuralNotes: "Six-stroke funeral & royal court bell timeline emphasizing the off-beat 5th and 8th pulses."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 4,
            englishName: "Aka Pygmy Mokondi 24-Pulse Polyphony",
            culturalOrigin: "Aka Forest Nomads, Central African Republic",
            cyclePulseCount: 24,
            onsetPositions: [0, 2, 4, 6, 8, 9, 11, 13, 15, 17, 18, 20, 22],
            structuralNotes: "Thirteen-stroke asymmetric 24-pulse iron blade timeline documented by Simha Arom, strictly obeying Rhythm Oddity."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 5,
            englishName: "BaAka Mabo Hunting Interlock Bell",
            culturalOrigin: "Sangha River Basin, Congo & CAR",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 4, 7, 9],
            structuralNotes: "Maximal-even pentatonic necklace E(5,12) [2,2,3,2,3] anchoring multi-part yodeled vocal hocket."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 6,
            englishName: "Shona Nhemamusasa Hosho & Woodblock",
            culturalOrigin: "Shona Mashonaland, Zimbabwe",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 3, 5, 7, 9, 10],
            structuralNotes: "Seven-stroke timeline driving the 48-pulse Mbira Dzavadzimu Kushaura/Kutsinhira cross-rhythm."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 7,
            englishName: "Ga Kpanlogo Ceremonial Bell",
            culturalOrigin: "Ga People, Greater Accra Ghana",
            cyclePulseCount: 16,
            onsetPositions: [0, 3, 6, 10, 12],
            structuralNotes: "Quaternary 16-pulse cousin of Son Clave with IOI [3,3,4,2,4], propelled by three-drum conversational bounce."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 8,
            englishName: "Fume-Fume Ga Spirit Dance Timeline",
            culturalOrigin: "Ga-Adangbe Coast, Ghana",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 4, 7, 10],
            structuralNotes: "IOI [2,2,3,3,2]: bridges ternary 12/8 bell phrasing with duple handclap backbeats."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 9,
            englishName: "Malian Bamana Wolosoundoun Bell",
            culturalOrigin: "Wassoulou & Segou, Mali",
            cyclePulseCount: 12,
            onsetPositions: [0, 3, 5, 8, 10],
            structuralNotes: "Rotated E(5,12) [3,2,3,2,2] driving djembe and dundun polyrhythmic praise dances."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 10,
            englishName: "Ewe Atsiagbekor War Dance Bell",
            culturalOrigin: "Southern Volta Ewe, Ghana & Benin",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 5, 7, 9, 11],
            structuralNotes: "Six-stroke Gankogui high-bell variant omitting the 4th pulse for spacious master-drum Atsimevu solos."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 11,
            englishName: "Yoruba Bata Igbin Shango Cycle",
            culturalOrigin: "Oyo Empire Yoruba, Nigeria",
            cyclePulseCount: 16,
            onsetPositions: [0, 3, 5, 7, 10, 12, 14],
            structuralNotes: "Seven-stroke 16-pulse interlocking talking-drum framework for three double-headed Bata drums."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 12,
            englishName: "Luba Katanga Likembe Iron Rod",
            culturalOrigin: "Upper Congo / Luba-Kasai, DRC",
            cyclePulseCount: 12,
            onsetPositions: [0, 1, 3, 5, 7, 8, 10],
            structuralNotes: "Chiral seven-stroke Central African lamellophone bottle-tap timeline with sharp leading double tap."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 13,
            englishName: "Baganda Amadinda Xylophone Interlock",
            culturalOrigin: "Buganda Kingdom, Lake Victoria Uganda",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 4, 6, 8, 10],
            structuralNotes: "Isochronous 6-pulse Okunaga skeleton designed to interleave at 50% phase offset with the Okwawula player."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 14,
            englishName: "Tuareg Tende Sahara Mortar Drum",
            culturalOrigin: "Hoggar & Air Mountains, Niger & Mali",
            cyclePulseCount: 12,
            onsetPositions: [0, 3, 4, 7, 9],
            structuralNotes: "Asymmetric desert camel-pace lilt [3,1,3,2,3] pairing water-drum resonance with women's choral claps."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 15,
            englishName: "Ethiopian Chikchika / Tizita 6/8 Pulse",
            culturalOrigin: "Amhara Highlands, Ethiopia",
            cyclePulseCount: 12,
            onsetPositions: [0, 3, 5, 6, 9, 11],
            structuralNotes: "Symmetric two-half [3,2,1 | 3,2,1] shoulder-dance Eskista accompaniment pulse."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 16,
            englishName: "Cuban Son Clave 3-2",
            culturalOrigin: "Havana & Matanzas, Cuba",
            cyclePulseCount: 16,
            onsetPositions: [0, 3, 6, 10, 12],
            structuralNotes: "Canonical 16-pulse 3-2 Tresillo + Two-Side IOI [3,3,4,2,4], possessing full Erdos Deepness."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 17,
            englishName: "Cuban Guaguanco Rumba Clave 3-2",
            culturalOrigin: "Matanzas Dockworkers, Cuba",
            cyclePulseCount: 16,
            onsetPositions: [0, 3, 7, 10, 12],
            structuralNotes: "Delays the 3rd clave stroke from pulse 6 to pulse 7 ([3,4,3,2,4]), creating chiral tension and Rhythm Oddity."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 18,
            englishName: "Afro-Cuban 6/8 Columbia Clave",
            culturalOrigin: "Matanzas Abakua & Lucumi, Cuba",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 4, 7, 9],
            structuralNotes: "Ternary five-stroke clave [2,2,3,2,3] directly preserving the West African BaAka/Yoruba 5-in-12 necklace."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 19,
            englishName: "Haitian Vodou Yanvalou Ogan Bell",
            culturalOrigin: "Rada Rite, Haiti (Dahomey Fon Lineage)",
            cyclePulseCount: 12,
            onsetPositions: [0, 3, 6, 8, 10],
            structuralNotes: "Undulating wave-dance iron ogan timeline [3,3,2,2,2] bridging pure triple and duple subdivisions."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 20,
            englishName: "Brazilian Bossa Nova Tamborim Timeline",
            culturalOrigin: "Rio de Janeiro, Brazil",
            cyclePulseCount: 16,
            onsetPositions: [0, 3, 6, 10, 13],
            structuralNotes: "Euclidean E(5,16) rotation [3,3,4,3,3]: smooths Son Clave's 4th/5th strokes by shifting pulse 12 to pulse 13."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 21,
            englishName: "Brazilian Samba Agogo & Tamborim",
            culturalOrigin: "Bahia & Rio Samba Schools, Brazil",
            cyclePulseCount: 16,
            onsetPositions: [0, 2, 4, 7, 9, 11, 14],
            structuralNotes: "Euclidean E(7,16) necklace [2,2,3,2,2,3,2] weaving uninterrupted syncopated forward momentum across barlines."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 22,
            englishName: "Afro-Brazilian Candomble Ketu Aguere",
            culturalOrigin: "Salvador da Bahia, Brazil",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 5, 7, 10],
            structuralNotes: "Sacred Oxossi hunter Gankogui bell [2,3,2,3,2], mirror-palindromic rotation of E(5,12)."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 23,
            englishName: "Colombian Bullerengue & Cumbia Alegre",
            culturalOrigin: "Palenque de San Basilio, Caribbean Colombia",
            cyclePulseCount: 8,
            onsetPositions: [0, 3, 6],
            structuralNotes: "Fundamental E(3,8) Habanera / Tresillo cell [3,3,2], atomic building block of Atlantic rhythmic diaspora."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 24,
            englishName: "Afro-Uruguayan Candombe Chico/Piano Clave",
            culturalOrigin: "Montevideo Barrio Sur, Uruguay",
            cyclePulseCount: 16,
            onsetPositions: [0, 3, 6, 9, 12],
            structuralNotes: "Five-stroke [3,3,3,3,4] stacked dotted-sixteenth Madera wood-shell clave driving three walking tambor drums."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 25,
            englishName: "Puerto Rican Bomba Sica Cua Sticks",
            culturalOrigin: "Loiza Aldea, Puerto Rico",
            cyclePulseCount: 16,
            onsetPositions: [0, 3, 4, 6, 8, 11, 12, 14],
            structuralNotes: "Eight-stroke hardwood barrel-side Cua pattern locking dancers' skirt snaps (Piquetes) to the Subidor drum."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 26,
            englishName: "Moroccan Gnawa Qraqeb Iron Castanets",
            culturalOrigin: "Essaouira & Marrakech, Morocco",
            cyclePulseCount: 12,
            onsetPositions: [0, 2, 3, 6, 8, 9],
            structuralNotes: "Hypnotic metal-clapper gallop [2,1,3,2,1,3] accompanying the three-string Guembri bass lute."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 27,
            englishName: "Tanzanian Gogo Muheme Polyrhythm",
            culturalOrigin: "Dodoma Wagogo, Central Tanzania",
            cyclePulseCount: 15,
            onsetPositions: [0, 2, 4, 7, 9, 11, 13],
            structuralNotes: "Fifteen-pulse quintuple-triple E(7,15) timeline [2,2,3,2,2,2,2] combining 5-beat and 3-beat phrasing."
        ),
        CanonicalAfricanTimelineEntry(
            catalogIndex: 28,
            englishName: "Tony Allen Afrobeat 16-Pulse Hi-Hat Engine",
            culturalOrigin: "Lagos, Nigeria (Africa 70 Kit Architecture)",
            cyclePulseCount: 16,
            onsetPositions: [0, 2, 3, 5, 7, 9, 10, 12, 14],
            structuralNotes: "Nine-stroke E(9,16) necklace [2,1,2,2,2,1,2,2,2] floating weightlessly over four-on-the-floor kick."
        )
    ]

    /// 利用 Christoffel 下取整线性斜率公式生成最大均匀欧几里得二值节奏环 $E(k, n)$
    public static func generateEuclideanMask(pulsesK: Int, stepsN: Int, rotationPhase: Int = 0) -> [Bool] {
        let n = min(max(stepsN, 1), 256)
        let k = min(max(pulsesK, 0), n)
        if k == 0 { return Array(repeating: false, count: n) }
        if k == n { return Array(repeating: true, count: n) }

        var base: [Bool] = []
        base.reserveCapacity(n)
        for i in 0..<n {
            let hits = ((i * k) % n) < k
            base.append(hits)
        }

        let rot = ((rotationPhase % n) + n) % n
        if rot == 0 { return base }
        return (0..<n).map { idx in base[(idx - rot + n) % n] }
    }

    /// 对任意二值节奏掩码执行完整的 Toussaint 计算几何节奏代数审计
    public static func auditRhythmNecklace(_ mask: [Bool]) -> NecklaceAlgebraAuditReport {
        let n = mask.count
        guard n >= 2 else {
            return NecklaceAlgebraAuditReport(
                pulseCountN: n,
                onsetCountK: mask.filter { $0 }.count,
                canonicalNecklaceSignature: mask.first == true ? "1" : "0",
                canonicalBraceletSignature: mask.first == true ? "1" : "0",
                isChiralAsymmetric: false,
                isEuclideanMaximalEven: true,
                geodesicIntervalHistogram: [],
                hasErdosDeepnessProperty: true,
                hasAromRhythmOddity: true,
                polygonCentroidEccentricity: 0.0,
                syncopationComplexityScore: 0.0,
                shadowRhythmMidpointPulses: []
            )
        }

        let onsets = mask.enumerated().compactMap { $0.element ? $0.offset : nil }
        let k = onsets.count

        func maxRotationString(_ bits: [Bool]) -> String {
            var best = ""
            for shift in 0..<n {
                var chars: [Character] = []
                chars.reserveCapacity(n)
                for i in 0..<n {
                    chars.append(bits[(i + shift) % n] ? "1" : "0")
                }
                let s = String(chars)
                if s > best { best = s }
            }
            return best
        }

        let necklaceSig = maxRotationString(mask)
        let reversedMask = Array(mask.reversed())
        let reversedNecklaceSig = maxRotationString(reversedMask)
        let braceletSig = max(necklaceSig, reversedNecklaceSig)
        let isChiral = (necklaceSig != reversedNecklaceSig)

        let euclidMask = generateEuclideanMask(pulsesK: k, stepsN: n)
        let isEuclidean = (necklaceSig == maxRotationString(euclidMask))

        let maxArc = n / 2
        var histogram = Array(repeating: 0, count: maxArc)
        if k >= 2 {
            for a in 0..<k {
                for b in (a + 1)..<k {
                    let rawDiff = onsets[b] - onsets[a]
                    let arc = min(rawDiff, n - rawDiff)
                    if arc >= 1 && arc <= maxArc {
                        histogram[arc - 1] += 1
                    }
                }
            }
        }

        let nonZeroCounts = histogram.filter { $0 > 0 }
        let hasDeepness = (nonZeroCounts.count >= 2) && (Set(nonZeroCounts).count == nonZeroCounts.count)

        let hasOddity: Bool
        if (n % 2) == 1 {
            hasOddity = true
        } else {
            hasOddity = (maxArc >= 1) ? (histogram[maxArc - 1] == 0) : true
        }

        var sumCos = 0.0
        var sumSin = 0.0
        var shadowMidpoints: [Double] = []
        if k > 0 {
            for idx in 0..<k {
                let pos = onsets[idx]
                let angle = (2.0 * Double.pi * Double(pos)) / Double(n)
                sumCos += Foundation.cos(angle)
                sumSin += Foundation.sin(angle)

                let nextPos = (idx + 1 < k) ? onsets[idx + 1] : (onsets[0] + n)
                var mid = 0.5 * Double(pos + nextPos)
                if mid >= Double(n) { mid -= Double(n) }
                shadowMidpoints.append(mid)
            }
            shadowMidpoints.sort()
        }
        let eccentricity = (k > 0) ? (Foundation.hypot(sumCos, sumSin) / Double(k)) : 0.0

        var syncopation = 0.0
        let weights: [Double] = (0..<n).map { pos in
            if pos == 0 { return 4.0 }
            var w = 0.0
            var step = n
            while (step % 2 == 0) || (step % 3 == 0) {
                if step % 2 == 0 { step /= 2 } else { step /= 3 }
                if step > 0 && (pos % step == 0) { w += 1.0 }
            }
            return w
        }
        for i in 0..<n where mask[i] {
            let nextI = (i + 1) % n
            if !mask[nextI] && weights[nextI] > weights[i] {
                syncopation += (weights[nextI] - weights[i])
            }
        }

        return NecklaceAlgebraAuditReport(
            pulseCountN: n,
            onsetCountK: k,
            canonicalNecklaceSignature: necklaceSig,
            canonicalBraceletSignature: braceletSig,
            isChiralAsymmetric: isChiral,
            isEuclideanMaximalEven: isEuclidean,
            geodesicIntervalHistogram: histogram,
            hasErdosDeepnessProperty: hasDeepness,
            hasAromRhythmOddity: hasOddity,
            polygonCentroidEccentricity: eccentricity,
            syncopationComplexityScore: syncopation,
            shadowRhythmMidpointPulses: shadowMidpoints
        )
    }

    /// 计算两条同周期 $N$、同脉冲数 $k$ 的时间线在圆周上的最小相邻交换推土机测地距离（Circular Swap / Earth-Mover Distance）
    public static func circularEarthMoverSwapDistance(
        fromOnsets source: [Int],
        toOnsets target: [Int],
        cyclePulseCount n: Int
    ) -> (minimumTotalSwaps: Int, optimalStepDisplacements: [Int]) {
        let safeN = max(2, n)
        let src = source.map { (($0 % safeN) + safeN) % safeN }.sorted()
        let tgt = target.map { (($0 % safeN) + safeN) % safeN }.sorted()
        let k = min(src.count, tgt.count)
        guard k > 0, src.count == tgt.count else { return (0, []) }

        var bestCost = Int.max
        var bestDeltas: [Int] = Array(repeating: 0, count: k)

        for shift in 0..<k {
            let unwrappedTgt: [Int] = (0..<k).map { i in
                let idx = (i + shift) % k
                return tgt[idx] + ((i + shift >= k) ? safeN : 0)
            }
            for wrapMult in -1...1 {
                var cost = 0
                var deltas: [Int] = []
                deltas.reserveCapacity(k)
                for i in 0..<k {
                    let d = (unwrappedTgt[i] + wrapMult * safeN) - src[i]
                    deltas.append(d)
                    cost += abs(d)
                }
                if cost < bestCost {
                    bestCost = cost
                    bestDeltas = deltas
                }
            }
        }
        return (bestCost, bestDeltas)
    }
}
