import Foundation

/// 【职责说明】定义世界经典交响音乐厅与歌剧院的建筑平面声学几何原型（鞋盒式、葡萄园式、马蹄铁式与扇形）。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分不同建筑几何在早期侧向反射能（LF80 / BQI）与视觉亲密感上的声学特性。
public enum ConcertHallArchitecturalGeometry: String, CaseIterable, Sendable, Codable {
    /// 古典鞋盒厅（Rectangular Shoebox，极强早期侧向反射与宽广表观声源宽度 ASW）。
    case rectangularShoebox
    /// 葡萄园梯田厅（Vineyard Terraced，由 Hans Scharoun 柏林爱乐首创，矮墙提供局部侧反射）。
    case vineyardTerraced
    /// 意大利马蹄铁歌剧院（Horseshoe Opera House，高吸声包厢环绕、短混响高语言清晰度）。
    case horseshoeOperaHouse
    /// 扇形或圆顶大礼堂（Fan-Shaped / Rotunda Auditorium）。
    case fanOrRotundaHall

    /// 英文可读建筑形态名称。
    public var displayName: String {
        switch self {
        case .rectangularShoebox:
            return "Classical Rectangular Shoebox"
        case .vineyardTerraced:
            return "Vineyard Terraced Hall"
        case .horseshoeOperaHouse:
            return "Italian Horseshoe Opera House"
        case .fanOrRotundaHall:
            return "Fan-Shaped / Rotunda Hall"
        }
    }
}

/// 【职责说明】封装世界 14 座殿堂级交响音乐厅与歌剧院的 Leo Beranek 实测声学档案规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】建筑声学实证原则：采用 Beranek《Concert Halls and Opera Houses》经典实测容积、座位数、满场混响、温暖度与双耳质量指数。
public struct WorldConcertHallAcousticRecord: Identifiable, Sendable, Codable, Equatable {
    /// 音乐厅档案唯一标识。
    public let id: String
    /// 音乐厅或歌剧院英文名称。
    public let hallName: String
    /// 所在城市与国家（纯英文）。
    public let cityAndCountry: String
    /// 落成年代。
    public let yearOpened: Int
    /// 建筑几何形态。
    public let geometry: ConcertHallArchitecturalGeometry
    /// 厅堂净声学容积（立方米）。
    public let volumeCubicMeters: Double
    /// 观众席总座位数。
    public let seatCount: Int
    /// 满场低频混响时间 $T_{60,\text{low}}$（125/250 Hz 均值，秒）。
    public let occupiedLowRt60Seconds: Double
    /// 满场中频混响时间 $T_{60,\text{mid}}$（500/1000 Hz 均值，秒）。
    public let occupiedMidRt60Seconds: Double
    /// 满场高频混响时间 $T_{60,\text{high}}$（2000/4000 Hz 均值，秒）。
    public let occupiedHighRt60Seconds: Double
    /// 初始时间延迟间隙 ITDG（毫秒，衡量声学亲密感，越短越亲密）。
    public let initialTimeDelayGapMs: Double
    /// 早期双耳质量指数 BQI = $1 - \text{IACC}_{E3}$（越高表明空间包围感与声像宽度越佳）。
    public let binauralQualityIndexBqi: Double
    /// 舞台早期声支持度 $ST_{\text{early}}$（分贝，影响乐手互相听清的能力，理想值 -14 至 -11 dB）。
    public let stageSupportStEarlyDb: Double

    /// 初始化音乐厅声学档案记录。
    public init(
        id: String,
        hallName: String,
        cityAndCountry: String,
        yearOpened: Int,
        geometry: ConcertHallArchitecturalGeometry,
        volumeCubicMeters: Double,
        seatCount: Int,
        occupiedLowRt60Seconds: Double,
        occupiedMidRt60Seconds: Double,
        occupiedHighRt60Seconds: Double,
        initialTimeDelayGapMs: Double,
        binauralQualityIndexBqi: Double,
        stageSupportStEarlyDb: Double
    ) {
        self.id = id
        self.hallName = hallName
        self.cityAndCountry = cityAndCountry
        self.yearOpened = yearOpened
        self.geometry = geometry
        self.volumeCubicMeters = volumeCubicMeters
        self.seatCount = seatCount
        self.occupiedLowRt60Seconds = occupiedLowRt60Seconds
        self.occupiedMidRt60Seconds = occupiedMidRt60Seconds
        self.occupiedHighRt60Seconds = occupiedHighRt60Seconds
        self.initialTimeDelayGapMs = initialTimeDelayGapMs
        self.binauralQualityIndexBqi = binauralQualityIndexBqi
        self.stageSupportStEarlyDb = stageSupportStEarlyDb
    }
}

/// 【职责说明】封装音乐厅的 Beranek 低音温暖度（Bass Ratio）、明亮度（Brilliance Ratio）、人均容积与声学质量指数评估报告。
/// 【设计模式】声学综合评价对象（Evaluation Report DTO）。
/// 【设计原则】建筑声学多维平衡原则：同步量化丰满度、亲密感、宽广度与舞台乐手监听支持度。
public struct ConcertHallBeranekAuditReport: Sendable, Codable, Equatable {
    /// 音乐厅名称。
    public let hallName: String
    /// 每座声学容积 $V / N$（立方米/座，交响厅理想值 9.0–12.0，歌剧院 5.0–7.5）。
    public let volumePerSeatCubicMeters: Double
    /// Beranek 低音温暖度比 $BR = T_{\text{low}} / T_{\text{mid}}$（理想值 1.10 至 1.25）。
    public let bassWarmthRatio: Double
    /// 高频明亮度比 $T_{\text{high}} / T_{\text{mid}}$（理想值 0.78 至 0.92）。
    public let brillianceRatio: Double
    /// 估计混响声压强度指数 $G_{\text{mid}}$（分贝，相对于 10 米自由场）。
    public let estimatedStrengthIndexGDb: Double
    /// 舞台乐手监听评级标签（纯英文："Optimal Ensemble Hearing", "Dry Stage", "Over-Reverberant Stage"）。
    public let stageEnsembleVerdict: String
    /// 综合 Beranek 声学品质评分（0.0 到 100.0）。
    public let beranekCompositeScore: Double

    /// 初始化音乐厅 Beranek 声学审计报告。
    public init(
        hallName: String,
        volumePerSeatCubicMeters: Double,
        bassWarmthRatio: Double,
        brillianceRatio: Double,
        estimatedStrengthIndexGDb: Double,
        stageEnsembleVerdict: String,
        beranekCompositeScore: Double
    ) {
        self.hallName = hallName
        self.volumePerSeatCubicMeters = volumePerSeatCubicMeters
        self.bassWarmthRatio = bassWarmthRatio
        self.brillianceRatio = brillianceRatio
        self.estimatedStrengthIndexGDb = estimatedStrengthIndexGDb
        self.stageEnsembleVerdict = stageEnsembleVerdict
        self.beranekCompositeScore = beranekCompositeScore
    }
}

/// 【职责说明】世界 14 座传奇音乐厅与歌剧院声学档案库及 Leo Beranek 低音温暖度/舞台支持度综合评价引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】实证声学原则：基于 Sabine 声能强度指数 $G$ 与 Beranek 正交主成分权重进行透明量化评分。
public enum ConcertHallStageAcousticsBassRatioAndWarmthAtlas: Sendable {
    /// 14 座世界级音乐厅与歌剧院声学实测档案库。
    public static let worldConcertHalls: [WorldConcertHallAcousticRecord] = [
        WorldConcertHallAcousticRecord(
            id: "hall_musikverein_vienna",
            hallName: "Grosser Musikvereinssaal (Golden Hall)",
            cityAndCountry: "Vienna, Austria",
            yearOpened: 1870,
            geometry: .rectangularShoebox,
            volumeCubicMeters: 15_000.0,
            seatCount: 1680,
            occupiedLowRt60Seconds: 2.28,
            occupiedMidRt60Seconds: 2.00,
            occupiedHighRt60Seconds: 1.66,
            initialTimeDelayGapMs: 12.0,
            binauralQualityIndexBqi: 0.71,
            stageSupportStEarlyDb: -12.1
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_symphony_hall_boston",
            hallName: "Boston Symphony Hall",
            cityAndCountry: "Boston, USA",
            yearOpened: 1900,
            geometry: .rectangularShoebox,
            volumeCubicMeters: 18_750.0,
            seatCount: 2625,
            occupiedLowRt60Seconds: 2.04,
            occupiedMidRt60Seconds: 1.90,
            occupiedHighRt60Seconds: 1.56,
            initialTimeDelayGapMs: 15.0,
            binauralQualityIndexBqi: 0.65,
            stageSupportStEarlyDb: -13.4
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_concertgebouw_amsterdam",
            hallName: "Royal Concertgebouw Main Hall",
            cityAndCountry: "Amsterdam, Netherlands",
            yearOpened: 1888,
            geometry: .rectangularShoebox,
            volumeCubicMeters: 18_780.0,
            seatCount: 2037,
            occupiedLowRt60Seconds: 2.22,
            occupiedMidRt60Seconds: 2.04,
            occupiedHighRt60Seconds: 1.62,
            initialTimeDelayGapMs: 21.0,
            binauralQualityIndexBqi: 0.62,
            stageSupportStEarlyDb: -13.8
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_berlin_philharmonie",
            hallName: "Berliner Philharmonie (Hans Scharoun)",
            cityAndCountry: "Berlin, Germany",
            yearOpened: 1963,
            geometry: .vineyardTerraced,
            volumeCubicMeters: 21_000.0,
            seatCount: 2218,
            occupiedLowRt60Seconds: 2.08,
            occupiedMidRt60Seconds: 1.92,
            occupiedHighRt60Seconds: 1.62,
            initialTimeDelayGapMs: 21.0,
            binauralQualityIndexBqi: 0.68,
            stageSupportStEarlyDb: -13.2
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_suntory_tokyo",
            hallName: "Suntory Hall Main Auditorium",
            cityAndCountry: "Tokyo, Japan",
            yearOpened: 1986,
            geometry: .vineyardTerraced,
            volumeCubicMeters: 21_000.0,
            seatCount: 2006,
            occupiedLowRt60Seconds: 2.18,
            occupiedMidRt60Seconds: 2.02,
            occupiedHighRt60Seconds: 1.72,
            initialTimeDelayGapMs: 20.0,
            binauralQualityIndexBqi: 0.66,
            stageSupportStEarlyDb: -12.6
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_walt_disney_la",
            hallName: "Walt Disney Concert Hall",
            cityAndCountry: "Los Angeles, USA",
            yearOpened: 2003,
            geometry: .vineyardTerraced,
            volumeCubicMeters: 30_600.0,
            seatCount: 2265,
            occupiedLowRt60Seconds: 2.25,
            occupiedMidRt60Seconds: 2.05,
            occupiedHighRt60Seconds: 1.76,
            initialTimeDelayGapMs: 22.0,
            binauralQualityIndexBqi: 0.67,
            stageSupportStEarlyDb: -12.9
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_elbphilharmonie_hamburg",
            hallName: "Elbphilharmonie Grosser Saal",
            cityAndCountry: "Hamburg, Germany",
            yearOpened: 2017,
            geometry: .vineyardTerraced,
            volumeCubicMeters: 23_000.0,
            seatCount: 2100,
            occupiedLowRt60Seconds: 2.24,
            occupiedMidRt60Seconds: 2.08,
            occupiedHighRt60Seconds: 1.78,
            initialTimeDelayGapMs: 18.0,
            binauralQualityIndexBqi: 0.69,
            stageSupportStEarlyDb: -12.4
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_kkl_lucerne",
            hallName: "KKL Luzern Concert Hall (Russell Johnson)",
            cityAndCountry: "Lucerne, Switzerland",
            yearOpened: 1998,
            geometry: .rectangularShoebox,
            volumeCubicMeters: 19_000.0,
            seatCount: 1898,
            occupiedLowRt60Seconds: 2.32,
            occupiedMidRt60Seconds: 2.12,
            occupiedHighRt60Seconds: 1.82,
            initialTimeDelayGapMs: 17.0,
            binauralQualityIndexBqi: 0.68,
            stageSupportStEarlyDb: -12.2
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_carnegie_ny",
            hallName: "Carnegie Hall Stern Auditorium",
            cityAndCountry: "New York, USA",
            yearOpened: 1891,
            geometry: .rectangularShoebox,
            volumeCubicMeters: 24_270.0,
            seatCount: 2804,
            occupiedLowRt60Seconds: 2.02,
            occupiedMidRt60Seconds: 1.80,
            occupiedHighRt60Seconds: 1.48,
            initialTimeDelayGapMs: 23.0,
            binauralQualityIndexBqi: 0.60,
            stageSupportStEarlyDb: -14.2
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_konzerthaus_berlin",
            hallName: "Konzerthaus Berlin (Schauspielhaus)",
            cityAndCountry: "Berlin, Germany",
            yearOpened: 1984,
            geometry: .rectangularShoebox,
            volumeCubicMeters: 15_000.0,
            seatCount: 1575,
            occupiedLowRt60Seconds: 2.34,
            occupiedMidRt60Seconds: 2.00,
            occupiedHighRt60Seconds: 1.65,
            initialTimeDelayGapMs: 16.0,
            binauralQualityIndexBqi: 0.69,
            stageSupportStEarlyDb: -11.9
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_la_scala_milan",
            hallName: "Teatro alla Scala",
            cityAndCountry: "Milan, Italy",
            yearOpened: 1778,
            geometry: .horseshoeOperaHouse,
            volumeCubicMeters: 11_252.0,
            seatCount: 2015,
            occupiedLowRt60Seconds: 1.38,
            occupiedMidRt60Seconds: 1.24,
            occupiedHighRt60Seconds: 1.04,
            initialTimeDelayGapMs: 15.0,
            binauralQualityIndexBqi: 0.61,
            stageSupportStEarlyDb: -13.5
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_bayreuth_festspielhaus",
            hallName: "Bayreuth Festspielhaus (Covered Pit)",
            cityAndCountry: "Bayreuth, Germany",
            yearOpened: 1876,
            geometry: .fanOrRotundaHall,
            volumeCubicMeters: 10_300.0,
            seatCount: 1925,
            occupiedLowRt60Seconds: 1.84,
            occupiedMidRt60Seconds: 1.55,
            occupiedHighRt60Seconds: 1.22,
            initialTimeDelayGapMs: 22.0,
            binauralQualityIndexBqi: 0.63,
            stageSupportStEarlyDb: -11.4
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_snape_maltings",
            hallName: "Snape Maltings Concert Hall (Britten)",
            cityAndCountry: "Suffolk, United Kingdom",
            yearOpened: 1967,
            geometry: .rectangularShoebox,
            volumeCubicMeters: 7_900.0,
            seatCount: 832,
            occupiedLowRt60Seconds: 2.16,
            occupiedMidRt60Seconds: 1.98,
            occupiedHighRt60Seconds: 1.68,
            initialTimeDelayGapMs: 14.0,
            binauralQualityIndexBqi: 0.66,
            stageSupportStEarlyDb: -11.8
        ),
        WorldConcertHallAcousticRecord(
            id: "hall_royal_albert_london",
            hallName: "Royal Albert Hall (Acoustic Mushrooms)",
            cityAndCountry: "London, United Kingdom",
            yearOpened: 1871,
            geometry: .fanOrRotundaHall,
            volumeCubicMeters: 86_650.0,
            seatCount: 5090,
            occupiedLowRt60Seconds: 2.65,
            occupiedMidRt60Seconds: 2.45,
            occupiedHighRt60Seconds: 1.88,
            initialTimeDelayGapMs: 36.0,
            binauralQualityIndexBqi: 0.56,
            stageSupportStEarlyDb: -16.8
        )
    ]

    /// 对指定音乐厅或歌剧院执行 Leo Beranek 声学品质、温暖度、声压强度指数 $G$ 与舞台支持度综合审计。
    public static func auditConcertHall(
        hall: WorldConcertHallAcousticRecord
    ) -> ConcertHallBeranekAuditReport {
        let volPerSeat = hall.volumeCubicMeters / Double(max(1, hall.seatCount))
        let bassRatio = hall.occupiedLowRt60Seconds / max(0.2, hall.occupiedMidRt60Seconds)
        let brilliance = hall.occupiedHighRt60Seconds / max(0.2, hall.occupiedMidRt60Seconds)

        // Barron-Lee 近似中频声压强度指数 G_mid ≈ 10 * log10(31200 * T_mid / V) + 1.2
        let gMidDb = 10.0 * log10((31_200.0 * hall.occupiedMidRt60Seconds) / max(1000.0, hall.volumeCubicMeters)) + 1.2

        let stageVerdict: String
        if hall.stageSupportStEarlyDb >= -14.0 && hall.stageSupportStEarlyDb <= -11.0 {
            stageVerdict = "Optimal Ensemble Hearing"
        } else if hall.stageSupportStEarlyDb < -14.0 {
            stageVerdict = "Dry Stage (Low Return)"
        } else {
            stageVerdict = "Over-Reverberant Stage"
        }

        // Beranek 综合品质模型（针对交响厅或歌剧院分别校准目标混响与亲密感）
        let targetRt = (hall.geometry == .horseshoeOperaHouse) ? 1.30 : 2.00
        let rtPenalty = min(22.0, abs(hall.occupiedMidRt60Seconds - targetRt) * 28.0)
        let itdgPenalty = min(20.0, max(0.0, hall.initialTimeDelayGapMs - 14.0) * 0.95)
        let bqiBonus = min(25.0, hall.binauralQualityIndexBqi * 34.0)
        let warmthBonus = (bassRatio >= 1.08 && bassRatio <= 1.26) ? 14.0 : 8.0
        let score = max(35.0, min(99.0, 62.0 + bqiBonus + warmthBonus - rtPenalty - itdgPenalty))

        return ConcertHallBeranekAuditReport(
            hallName: hall.hallName,
            volumePerSeatCubicMeters: volPerSeat,
            bassWarmthRatio: bassRatio,
            brillianceRatio: brilliance,
            estimatedStrengthIndexGDb: gMidDb,
            stageEnsembleVerdict: stageVerdict,
            beranekCompositeScore: score
        )
    }
}
