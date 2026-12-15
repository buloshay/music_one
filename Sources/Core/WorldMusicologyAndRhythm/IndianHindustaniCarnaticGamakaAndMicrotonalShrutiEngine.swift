import Foundation

/// 印度古典音乐 22 Shruti（微音分音）标准纯律条目结构体。
/// 【职责说明】记录每一枚 Shruti 的梵文拉丁转写名称、所属七音级（Swara）、精确纯律分子分母比及相对主音 Sa 的音分值。
/// 【设计模式】不可变值对象（Immutable Value Object）。
/// 【设计原则】单一职责原则（SRP），将 22 Shruti 千年纯律微音常量表与拉格/装饰音算法解耦。
public struct IndianShrutiPitchSpec: Sendable, Equatable, Hashable, Identifiable {
    /// Shruti 序号（1...22）。
    public let index: Int
    /// 传统梵文拉丁转写名（如 "Tivra", "Kumudvati", "Atikomal Re"）。
    public let traditionalName: String
    /// 所属音级简写（"Sa", "Re", "Ga", "Ma", "Pa", "Dha", "Ni"）。
    public let swaraSymbol: String
    /// 精确纯律分子。
    public let ratioNumerator: Int
    /// 精确纯律分母。
    public let ratioDenominator: Int

    /// 唯一标识符。
    public var id: Int { index }

    /// 计算该 Shruti 相对主音 Sa 的精确纯律音分值（cents）。
    public var centsFromSa: Double {
        1200.0 * log2(Double(ratioNumerator) / Double(ratioDenominator))
    }

    /// 初始化单枚 Shruti 微音规格。
    public init(
        index: Int,
        traditionalName: String,
        swaraSymbol: String,
        ratioNumerator: Int,
        ratioDenominator: Int
    ) {
        self.index = index
        self.traditionalName = traditionalName
        self.swaraSymbol = swaraSymbol
        self.ratioNumerator = ratioNumerator
        self.ratioDenominator = ratioDenominator
    }
}

/// 南印度 72 Melakarta 完整音阶解码结果结构体。
/// 【职责说明】根据 1...72 编号精确解析所属 12 Chakra 轮序、Ma 类型（Shuddha Ma 或 Prati Ma）及 7 个 Swara 半音偏移。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），完整体现 Venkatamakhin 72 Melakarta 组合数学对称性。
public struct CarnaticMelakartaScaleSpec: Sendable, Equatable, Hashable {
    /// Melakarta 编号（1...72）。
    public let melakartaNumber: Int
    /// 所属 Chakra 轮序（1...12，每轮含 6 个 Melakarta）。
    public let chakraIndex: Int
    /// Chakra 英文/梵文传统轮名。
    public let chakraName: String
    /// 是否使用升中音 Prati Madhyama（编号 37...72）。
    public let usesPratiMadhyama: Bool
    /// 7 个阶音（Sa, Ri, Ga, Ma, Pa, Da, Ni）对应的 12 半音索引数组（0...11）。
    public let semitoneOffsets: [Int]
    /// 对应 22 Shruti 推荐微音索引数组（1...22）。
    public let recommendedShrutiIndices: [Int]

    /// 初始化 72 Melakarta 解码规格。
    public init(
        melakartaNumber: Int,
        chakraIndex: Int,
        chakraName: String,
        usesPratiMadhyama: Bool,
        semitoneOffsets: [Int],
        recommendedShrutiIndices: [Int]
    ) {
        self.melakartaNumber = melakartaNumber
        self.chakraIndex = chakraIndex
        self.chakraName = chakraName
        self.usesPratiMadhyama = usesPratiMadhyama
        self.semitoneOffsets = semitoneOffsets
        self.recommendedShrutiIndices = recommendedShrutiIndices
    }
}

/// Gamaka 滑音与震颤装饰音类型枚举。
/// 【职责说明】区分南/北印度古典音乐中 Kampita（周期摆动）、Meend（长音程连续滑音）、Andolan（慢速微音起伏）与 Jaru（快速抛物线滑奏）。
/// 【设计模式】策略枚举（Strategy Enum）。
/// 【设计原则】开闭原则（OCP），新装饰音包络曲线可扩展新增枚举项。
public enum IndianGamakaOrnamentType: String, CaseIterable, Sendable, Equatable, Hashable {
    /// Kampita：在基准音与上方邻音之间高频往复摆动（核心 Carnatic 装饰音）。
    case kampitaOscillation = "KAMPITA"
    /// Meend：两个音高之间的连续平滑滑音（核心 Hindustani Dhrupad / Sitar 技法）。
    case meendGlide = "MEEND"
    /// Andolan：极慢速柔和微音摇曳（常用于 Raga Darbari Kanada 的 Komal Ga）。
    case andolanGentleSway = "ANDOLAN"
    /// Jaru：快速上行或下行指数滑奏。
    case jaruFastSlide = "JARU"

    /// 返回用户界面可读英文名称。
    public var displayName: String {
        switch self {
        case .kampitaOscillation: return "Kampita (Periodic Shake)"
        case .meendGlide: return "Meend (Continuous Glide)"
        case .andolanGentleSway: return "Andolan (Slow Microtonal Sway)"
        case .jaruFastSlide: return "Jaru (Rapid Pitch Slide)"
        }
    }
}

/// 印度 22 Shruti 微音纯律、72 Melakarta 解码与 Gamaka 装饰音合成引擎。
/// 【职责说明】内置完整 22 Shruti 5-Limit 纯律对照表、Venkatamakhin 72 Melakarta 数学解码器及 Gamaka 连续音分轨迹采样器。
/// 【设计模式】无状态纯函数民族音乐学引擎（Stateless Ethnomusicology Solver）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），精确保留 81/80 合成音差（Syntonic Comma）微音区分。
public enum IndianHindustaniCarnaticGamakaAndMicrotonalShrutiEngine: Sendable {
    /// 完整 22 Shruti（含基准 Sa = 1/1，共 22 枚一个八度内微音）标准 5-Limit 纯律目录。
    public static let all22Shrutis: [IndianShrutiPitchSpec] = [
        IndianShrutiPitchSpec(index: 1,  traditionalName: "Chandovati (Sa)",    swaraSymbol: "Sa",  ratioNumerator: 1,   ratioDenominator: 1),
        IndianShrutiPitchSpec(index: 2,  traditionalName: "Dayavati (r1)",      swaraSymbol: "Re",  ratioNumerator: 256, ratioDenominator: 243),
        IndianShrutiPitchSpec(index: 3,  traditionalName: "Ranjani (r2)",       swaraSymbol: "Re",  ratioNumerator: 16,  ratioDenominator: 15),
        IndianShrutiPitchSpec(index: 4,  traditionalName: "Raktika (R1)",       swaraSymbol: "Re",  ratioNumerator: 10,  ratioDenominator: 9),
        IndianShrutiPitchSpec(index: 5,  traditionalName: "Raudri (R2)",        swaraSymbol: "Re",  ratioNumerator: 9,   ratioDenominator: 8),
        IndianShrutiPitchSpec(index: 6,  traditionalName: "Krodha (g1)",        swaraSymbol: "Ga",  ratioNumerator: 32,  ratioDenominator: 27),
        IndianShrutiPitchSpec(index: 7,  traditionalName: "Vajrika (g2)",       swaraSymbol: "Ga",  ratioNumerator: 6,   ratioDenominator: 5),
        IndianShrutiPitchSpec(index: 8,  traditionalName: "Prasarini (G1)",     swaraSymbol: "Ga",  ratioNumerator: 5,   ratioDenominator: 4),
        IndianShrutiPitchSpec(index: 9,  traditionalName: "Priti (G2)",         swaraSymbol: "Ga",  ratioNumerator: 81,  ratioDenominator: 64),
        IndianShrutiPitchSpec(index: 10, traditionalName: "Marjani (m1)",       swaraSymbol: "Ma",  ratioNumerator: 4,   ratioDenominator: 3),
        IndianShrutiPitchSpec(index: 11, traditionalName: "Kshiti (m2)",        swaraSymbol: "Ma",  ratioNumerator: 27,  ratioDenominator: 20),
        IndianShrutiPitchSpec(index: 12, traditionalName: "Rakta (M1)",         swaraSymbol: "Ma",  ratioNumerator: 45,  ratioDenominator: 32),
        IndianShrutiPitchSpec(index: 13, traditionalName: "Sandipani (M2)",     swaraSymbol: "Ma",  ratioNumerator: 729, ratioDenominator: 512),
        IndianShrutiPitchSpec(index: 14, traditionalName: "Alapini (Pa)",       swaraSymbol: "Pa",  ratioNumerator: 3,   ratioDenominator: 2),
        IndianShrutiPitchSpec(index: 15, traditionalName: "Madanti (d1)",       swaraSymbol: "Dha", ratioNumerator: 128, ratioDenominator: 81),
        IndianShrutiPitchSpec(index: 16, traditionalName: "Rohini (d2)",        swaraSymbol: "Dha", ratioNumerator: 8,   ratioDenominator: 5),
        IndianShrutiPitchSpec(index: 17, traditionalName: "Ramya (D1)",         swaraSymbol: "Dha", ratioNumerator: 5,   ratioDenominator: 3),
        IndianShrutiPitchSpec(index: 18, traditionalName: "Ugra (D2)",          swaraSymbol: "Dha", ratioNumerator: 27,  ratioDenominator: 16),
        IndianShrutiPitchSpec(index: 19, traditionalName: "Kshobhini (n1)",     swaraSymbol: "Ni",  ratioNumerator: 16,  ratioDenominator: 9),
        IndianShrutiPitchSpec(index: 20, traditionalName: "Tivra (n2)",         swaraSymbol: "Ni",  ratioNumerator: 9,   ratioDenominator: 5),
        IndianShrutiPitchSpec(index: 21, traditionalName: "Kumudvati (N1)",     swaraSymbol: "Ni",  ratioNumerator: 15,  ratioDenominator: 8),
        IndianShrutiPitchSpec(index: 22, traditionalName: "Manda (N2)",         swaraSymbol: "Ni",  ratioNumerator: 243, ratioDenominator: 128)
    ]

    /// 12 个南印度 Melakarta Chakra 传统轮名。
    public static let melakartaChakraNames: [String] = [
        "Indu", "Netra", "Agni", "Veda", "Bana", "Rutu",
        "Rishi", "Vasu", "Brahma", "Disi", "Rudra", "Aditya"
    ]

    /// 精确解码第 1...72 号南印度 Carnatic Melakarta 完整七声音阶结构。
    /// - Parameter number: Melakarta 编号（自动限幅至 1...72，如 29 = Dheerasankarabharanam 大调，65 = Mechakalyani 利底亚调）。
    /// - Returns: `CarnaticMelakartaScaleSpec` 完整音阶解码结果。
    public static func decodeMelakarta(number: Int) -> CarnaticMelakartaScaleSpec {
        let m = max(1, min(72, number))
        let zeroBased = m - 1
        let usesPratiMa = zeroBased >= 36
        let halfOffset = usesPratiMa ? (zeroBased - 36) : zeroBased
        let lowerPairIndex = halfOffset / 6
        let upperPairIndex = halfOffset % 6
        let chakraIdx = (zeroBased / 6) + 1

        let riGaPairs: [(Int, Int)] = [(1, 2), (1, 3), (1, 4), (2, 3), (2, 4), (3, 4)]
        let daNiPairs: [(Int, Int)] = [(8, 9), (8, 10), (8, 11), (9, 10), (9, 11), (10, 11)]

        let (riSemi, gaSemi) = riGaPairs[lowerPairIndex]
        let (daSemi, niSemi) = daNiPairs[upperPairIndex]
        let maSemi = usesPratiMa ? 6 : 5
        let semis = [0, riSemi, gaSemi, maSemi, 7, daSemi, niSemi]

        let shrutiMap: [Int: Int] = [
            0: 1, 1: 3, 2: 5, 3: 7, 4: 8, 5: 10,
            6: 12, 7: 14, 8: 16, 9: 17, 10: 19, 11: 21
        ]
        let shrutis = semis.map { shrutiMap[$0] ?? 1 }

        return CarnaticMelakartaScaleSpec(
            melakartaNumber: m,
            chakraIndex: chakraIdx,
            chakraName: melakartaChakraNames[chakraIdx - 1],
            usesPratiMadhyama: usesPratiMa,
            semitoneOffsets: semis,
            recommendedShrutiIndices: shrutis
        )
    }

    /// 采样一条 Gamaka 装饰音的连续音高轨迹（Hz），用于合成器滑音曲线或交互示波器显示。
    /// - Parameters:
    ///   - ornament: Gamaka 装饰音类型。
    ///   - startFrequencyHz: 起始音高（Hz）。
    ///   - targetFrequencyHz: 目标或上限音高（Hz）。
    ///   - durationSeconds: 装饰音总持续时间（秒）。
    ///   - sampleCount: 轨迹采样点数（如 64 或 128）。
    /// - Returns: 长度为 `sampleCount` 的瞬时频率（Hz）曲线数组。
    public static func sampleGamakaPitchContourHz(
        ornament: IndianGamakaOrnamentType,
        startFrequencyHz: Double,
        targetFrequencyHz: Double,
        durationSeconds: Double = 0.8,
        sampleCount: Int = 64
    ) -> [Double] {
        let count = max(4, sampleCount)
        let f0 = max(40.0, startFrequencyHz)
        let f1 = max(40.0, targetFrequencyHz)
        let deltaCents = 1200.0 * log2(f1 / f0)
        let dur = max(0.1, durationSeconds)

        return (0..<count).map { i in
            let u = Double(i) / Double(count - 1)
            let centsOffset: Double
            switch ornament {
            case .kampitaOscillation:
                let env = sin(Double.pi * u)
                let cycles = 5.5 * dur
                centsOffset = deltaCents * (0.5 - 0.5 * cos(2.0 * Double.pi * cycles * u)) * env
            case .meendGlide:
                let smooth = u * u * (3.0 - 2.0 * u)
                centsOffset = deltaCents * smooth
            case .andolanGentleSway:
                let env = sin(Double.pi * u)
                centsOffset = deltaCents * 0.45 * (1.0 - cos(2.0 * Double.pi * 1.6 * dur * u)) * env
            case .jaruFastSlide:
                centsOffset = deltaCents * (1.0 - exp(-5.2 * u))
            }
            return f0 * pow(2.0, centsOffset / 1200.0)
        }
    }
}
