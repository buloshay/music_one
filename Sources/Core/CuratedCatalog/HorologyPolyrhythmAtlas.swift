import Foundation

/// 【职责说明】：描述一套经典跨文化复合律动（Polyrhythm / Polymeter）原型的数论周期、合成脉冲相位时间轴与听觉锚点指南。
/// 【设计模式】：音乐数论图谱值对象（Polyrhythm Mathematical Archetype DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），由领域层预计算最小公倍数网格、归一化打击时刻与互质复杂度，直接赋能节奏道场与典藏馆百科。
public struct PolyrhythmArchetypeEntry: Sendable, Equatable, Codable, Identifiable {
    /// 律动原型唯一标识符（如 `"poly-04-kyoto-3-4-5"`）
    public let id: String
    /// 纯英文学术与器乐律动名称
    public let englishName: String
    /// 历史或民族音乐学传统流派标签
    public let culturalLineage: String
    /// 参与啮合的多边形边数列表（3 ~ 5 组整数）
    public let polygonVoices: [Int]
    /// 推荐练习与审听的速度区间（BPM）
    public let recommendedTempoRangeBpm: ClosedRange<Double>
    /// 面向英文节奏道场的听觉内化助记口诀与相位感知解析
    public let auditoryMnemonicGuide: String
    /// 关联的代表性出厂机芯 ID（直连 `CuratedHorologyCatalog`）
    public let exemplarMechanismID: String

    /// 【业务意图】：构造复合律动数论条目并清洗边数列表至合法多边形区间 `[3, 16]`。
    /// 【边界条件】：至少保留 2 个有效声部。
    /// 【副作用说明】：纯不可变值构造。
    public init(
        id: String,
        name: String,
        lineage: String,
        voices: [Int],
        tempoRange: ClosedRange<Double>,
        guide: String,
        mechanismID: String
    ) {
        self.id = id
        self.englishName = name
        self.culturalLineage = lineage
        let cleaned = voices.map { min(max($0, 3), 16) }
        self.polygonVoices = cleaned.count >= 2 ? cleaned : [3, 4]
        self.recommendedTempoRangeBpm = tempoRange
        self.auditoryMnemonicGuide = guide
        self.exemplarMechanismID = mechanismID
    }

    /// 格式化整数拍比徽章（如 `"3 : 4 : 5"`）
    public var ratioLabel: String {
        polygonVoices.map(String.init).joined(separator: " : ")
    }

    /// 一个完整大重合周期所包含的最小公倍数细分网格脉冲数（LCM）
    public var macroCycleLcmSubdivisions: Int {
        polygonVoices.reduce(1) { Self.lcm($0, $1) }
    }

    /// 各声部是否满足两两严格互质（Pairwise Coprime，最大无冗余织体密度指标）
    public var isPairwiseCoprime: Bool {
        guard polygonVoices.count >= 2 else { return true }
        for i in 0..<(polygonVoices.count - 1) {
            for j in (i + 1)..<polygonVoices.count {
                if Self.gcd(polygonVoices[i], polygonVoices[j]) > 1 {
                    return false
                }
            }
        }
        return true
    }

    /// 【业务意图】：生成一个完整大周期 `[0.0, 1.0)` 内所有声部叠加去重后的合成阴影律动（Composite Shadow Rhythm）归一化时刻序列。
    /// 【边界条件】：返回严格单调递增且位于 `[0.0, 1.0)` 的唯一相位点数组（起点恒为 `0.0`）。
    /// 【副作用说明】：纯数学无状态计算。
    public func compositeOnsetPhases() -> [Double] {
        let cycleLcm = macroCycleLcmSubdivisions
        var gridTicks = Set<Int>()
        for voice in polygonVoices {
            let step = max(1, cycleLcm / voice)
            var tick = 0
            while tick < cycleLcm {
                gridTicks.insert(tick)
                tick += step
            }
        }
        return gridTicks.sorted().map { Double($0) / Double(cycleLcm) }
    }

    /// 【业务意图】：计算合成阴影律动相邻起音间隔的香农信息熵（Shannon Rhythmic Syncopation Entropy，单位 bits），定量刻画切分丰富度。
    /// 【边界条件】：等距脉冲节拍的间隔熵恒等于 `0.0 bits`；互质多声部复合拍具有更高的切分间隔熵。
    /// 【副作用说明】：纯函数无状态计算。
    public func rhythmicIntervalEntropyBits() -> Double {
        let phases = compositeOnsetPhases()
        guard phases.count >= 2 else { return 0.0 }

        var countsByQuantizedGap: [Int: Int] = [:]
        let lcmVal = Double(macroCycleLcmSubdivisions)

        for idx in 0..<phases.count {
            let nextPhase = (idx + 1 < phases.count) ? phases[idx + 1] : 1.0
            let gapTicks = Int(((nextPhase - phases[idx]) * lcmVal).rounded())
            countsByQuantizedGap[max(1, gapTicks), default: 0] += 1
        }

        let total = Double(phases.count)
        var entropy = 0.0
        for (_, freq) in countsByQuantizedGap {
            let p = Double(freq) / total
            if p > 0.0 {
                entropy -= p * Foundation.log2(p)
            }
        }
        return max(0.0, entropy)
    }

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let r = x % y
            x = y
            y = r
        }
        return max(1, x)
    }

    private static func lcm(_ a: Int, _ b: Int) -> Int {
        (a / gcd(a, b)) * b
    }
}

/// 【职责说明】：提供 16 套从双声部基础 Hemiola 到五声部超级互质大周期的权威复合律动数论图谱，支撑节奏道场（Piece 5）分级进阶与典藏馆联动。
/// 【设计模式】：不可变音乐数论知识库（Master Polyrhythm Theory Atlas）。
/// 【设计原则】：遵循单一职责原则（SRP），每套原型均严格绑定已验证存在的 `CuratedHorologyCatalog` 代表机芯。
public enum HorologyPolyrhythmAtlas {
    /// 按最小公倍数与声部复杂度由浅入深排列的 16 套核心复合律动图谱
    public static let allArchetypes: [PolyrhythmArchetypeEntry] = [
        PolyrhythmArchetypeEntry(
            id: "poly-01-classic-hemiola-3-2", name: "Baroque & Sub-Saharan 3:2 Hemiola", lineage: "Universal Cross-Rhythm Foundation",
            voices: [3, 4, 6], tempoRange: 72.0...132.0,
            guide: "Anchor the 6-subdivision grid: Triangle hits 0-2-4, Square splits 0-3-6-9 across two bars, locking the timeless 'not diff-i-cult' cadence.",
            mechanismID: "horology-17-ubud-kebyar-kotekan"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-02-passamezzo-4-3-triad", name: "Chopin & West African 4:3 Cross-Pulse", lineage: "12-Pulse Duodecadic Grid",
            voices: [3, 4], tempoRange: 68.0...120.0,
            guide: "Subdivide the cycle into 12 ticks: strikes land at 0, 3, 4, 6, 8, 9 ('pass the gold-en but-ter'), resolving cleanly every bar.",
            mechanismID: "horology-13-enrian-shishi-odoshi-pendulum"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-03-quintuple-5-4-pendulum", name: "Quintuple 5:4 Elastic Swing", lineage: "20-Pulse Modernist Chamber",
            voices: [4, 5], tempoRange: 64.0...108.0,
            guide: "Across 20 micro-pulses, the 5-gon steps every 4 ticks while the 4-gon steps every 5 ticks, creating symmetric mirror acceleration toward midpoint 10.",
            mechanismID: "horology-03-neuchatel-guilloche-trio"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-04-kyoto-pythagorean-3-4-5", name: "Kyoto Tourbillon 3:4:5 Triad", lineage: "60-Pulse Sexagesimal Horology",
            voices: [3, 4, 5], tempoRange: 76.0...112.0,
            guide: "Three pairwise-coprime polygons divide the 60-second watch dial into 20-, 15-, and 12-tick intervals—Babylonian sexagesimal time made audible.",
            mechanismID: "horology-01-kyoto-tourbillon"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-05-major-harmonic-4-5-6", name: "Just-Intonation 4:5:6 Triad Meter", lineage: "60-Pulse Spectral Rhythm-Pitch Isomorphism",
            voices: [4, 5, 6], tempoRange: 80.0...118.0,
            guide: "Mirrors a 4:5:6 pure major triad slowed down by eight octaves into rhythmic tempo space, converging every 60 subdivisions.",
            mechanismID: "horology-03-neuchatel-guilloche-trio"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-06-septimal-zen-3-5-7", name: "Arashiyama 3:5:7 Odd-Prime Cistern", lineage: "105-Pulse Asymmetric Meditation",
            voices: [3, 5, 7], tempoRange: 60.0...96.0,
            guide: "Eliminating all even subdivisions yields a floating 105-pulse cycle with an exact palindromic reflection at tick 52.5.",
            mechanismID: "horology-09-arashiyama-bamboo-cistern"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-07-cathedral-fibonacci-3-5-8", name: "Fibonacci 3:5:8 Cathedral Repeater", lineage: "120-Pulse Golden-Ratio Escapement",
            voices: [3, 5, 8], tempoRange: 72.0...104.0,
            guide: "Consecutive Fibonacci numbers approximate the golden ratio phi (1.618), pairing crisp 8-gon sixteenth subdivisions against 3:5 cross-phrasing.",
            mechanismID: "horology-02-geneva-minute-repeater"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-08-westminster-5-cage-120", name: "Grande Sonnerie 3:4:5:6:8 Carillon", lineage: "120-Pulse Five-Rotor Westminster",
            voices: [3, 4, 5, 6, 8], tempoRange: 84.0...112.0,
            guide: "Packs five active concentric cages into a remarkably compact 120-pulse cycle because 6 and 8 share factors with 3 and 4.",
            mechanismID: "horology-07-jura-grand-sonnerie-five"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-09-balkan-aksak-4-5-7", name: "Balkan Aksak 4:5:7 Titanium Rebound", lineage: "140-Pulse Limping Dance Polymeter",
            voices: [4, 5, 7], tempoRange: 88.0...124.0,
            guide: "Combines quadratic 4-beat grounding against 5- and 7-beat Aksak asymmetry, snapping back into alignment every 140 ticks.",
            mechanismID: "horology-26-titanium-aksak-star-forge"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-10-saxon-chronometer-4-7-9", name: "Saxon Chronometer 4:7:9 Crystal Weave", lineage: "252-Pulse Marine Observatory",
            voices: [4, 7, 9], tempoRange: 68.0...96.0,
            guide: "Pairwise-coprime square, prime, and compound-triple polygons unfold across 252 subdivisions without a single shared mid-cycle two-way downbeat.",
            mechanismID: "horology-06-glashutte-crystal-chronometer"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-11-breguet-quartet-3-4-7-9", name: "Blued Hairspring 3:4:7:9 Quartet", lineage: "252-Pulse Nested Triple-Septimal",
            voices: [3, 4, 7, 9], tempoRange: 76.0...104.0,
            guide: "The 3-gon anchors every third strike of the outer 9-gon while the 4-gon and 7-gon weave a 28-pulse counter-grid.",
            mechanismID: "horology-04-breguet-hairspring-quartet"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-12-observatory-prime-5-7-11", name: "Observatory 5:7:11 Triple-Prime Standard", lineage: "385-Pulse Pure Prime Triplet",
            voices: [5, 7, 11], tempoRange: 84.0...120.0,
            guide: "Three consecutive primes above 3 generate 385 non-repeating micro-intervals, training deep independence from duple or triple crutches.",
            mechanismID: "horology-08-observatory-tuning-fork-chronograph"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-13-antwerp-virginal-3-4-5-7-9", name: "Flemish Epicyclic 3:4:5:7:9 Virginal", lineage: "1,260-Pulse Baroque Planetary Counterpoint",
            voices: [3, 4, 5, 7, 9], tempoRange: 88.0...118.0,
            guide: "Five counter-rotating planetary gears create shimmering five-part harpsichord diminution across a 1,260-tick architectural span.",
            mechanismID: "horology-34-antwerp-ruckers-virginal"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-14-nancarrow-canon-5-6-7-8-9", name: "Nancarrow 5:6:7:8:9 Convergence Canon", lineage: "2,520-Pulse Player-Piano Tempo Study",
            voices: [5, 6, 7, 8, 9], tempoRange: 92.0...128.0,
            guide: "Five adjacent integers produce a dramatic accelerando wave immediately preceding their simultaneous 2,520-tick structural convergence point.",
            mechanismID: "horology-45-nancarrow-player-piano-canon"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-15-tritave-odd-chain-3-5-7-9-11", name: "Bohlen-Pierce 3:5:7:9:11 Odd Chain", lineage: "3,465-Pulse Tritave Harmonic Dual",
            voices: [3, 5, 7, 9, 11], tempoRange: 80.0...106.0,
            guide: "The exact rhythmic dual of odd-harmonic 3:1 tritave acoustics—five odd polygons yielding an all-odd 3,465-subdivision super-cycle.",
            mechanismID: "horology-47-tritave-planetary-lambda-lattice"
        ),
        PolyrhythmArchetypeEntry(
            id: "poly-16-prague-zodiac-5-3-4-7-11", name: "Prague Orrery 5:3:4:7:11 Zodiacal Train", lineage: "4,620-Pulse Astronomical Complication",
            voices: [5, 3, 4, 7, 11], tempoRange: 78.0...100.0,
            guide: "Four pairwise-coprime factors (3, 4, 5, 7, 11) span 4,620 subdivisions, modeling long-horizon planetary conjunctions.",
            mechanismID: "horology-35-prague-astronomical-orrery"
        )
    ]

    /// 【业务意图】：按原型唯一 ID 查询复合律动数论条目。
    /// 【边界条件】：未命中返回 nil。
    /// 【副作用说明】：纯只读检索。
    public static func archetype(withID id: String) -> PolyrhythmArchetypeEntry? {
        allArchetypes.first { $0.id == id }
    }
}
