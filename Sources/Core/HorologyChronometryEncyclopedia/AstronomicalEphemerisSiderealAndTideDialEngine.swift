import Foundation

/// 【职责说明】：描述天文腕表星空盘（Celestial Planisphere）收录的 24 颗航海与天文台亮星 J2000.0 赤经、赤纬、视星等与光谱色温档案。
/// 【设计模式】：不可变恒星历表条目值对象（Immutable Bright Star Catalog Entry）。
/// 【设计原则】：遵循值类型不可变性与国际天文学联合会（IAU）J2000.0 历元标准。
public struct NavigationalBrightStarEntry: Identifiable, Sendable {
    /// 恒星编号（STR-01 .. STR-24）
    public let id: String
    /// 恒星英文标准名
    public let starName: String
    /// 所属星座英文名
    public let constellationName: String
    /// J2000.0 赤经（小时，0.0 ..< 24.0）
    public let rightAscensionHours: Double
    /// J2000.0 赤纬（度，-90.0 .. +90.0）
    public let declinationDeg: Double
    /// 视星等（数值越小越亮，如天狼星 -1.46）
    public let visualMagnitude: Double
    /// 光谱型简记（如 "A1V", "K1.5III", "M1Iab"）
    public let spectralClass: String

    /// 构造单颗航海亮星历表记录
    public init(
        id: String,
        starName: String,
        constellationName: String,
        rightAscensionHours: Double,
        declinationDeg: Double,
        visualMagnitude: Double,
        spectralClass: String
    ) {
        self.id = id
        self.starName = starName
        self.constellationName = constellationName
        self.rightAscensionHours = rightAscensionHours
        self.declinationDeg = declinationDeg
        self.visualMagnitude = visualMagnitude
        self.spectralClass = spectralClass
    }
}

/// 【职责说明】：表示单颗恒星在指定观测地理经纬度与儒略日下的地平高度角、方位角与星空腕表盘面立体投影坐标 `(x, y)`。
/// 【设计模式】：恒星地平与盘面投影快照（Projected Planisphere Star State）。
/// 【设计原则】：保持纯不可变结构，供 SwiftUI Canvas 天文表盘直接渲染。
public struct ProjectedPlanisphereStar: Identifiable, Sendable {
    /// 恒星编号
    public let id: String
    /// 恒星英文名
    public let starName: String
    /// 地平高度角（度，> 0 表示在地平线上方可见）
    public let altitudeDeg: Double
    /// 地平方位角（度，0=正北, 90=正东, 180=正南, 270=正西）
    public let azimuthDeg: Double
    /// 是否位于地平线上方
    public let isAboveHorizon: Bool
    /// 腕表星空盘归一化极投影 X 坐标（-1..+1）
    public let dialNormalizedX: Double
    /// 腕表星空盘归一化极投影 Y 坐标（-1..+1）
    public let dialNormalizedY: Double
    /// 视星等（控制表盘星点渲染半径）
    public let visualMagnitude: Double

    /// 构造投影后的恒星表盘状态
    public init(
        id: String,
        starName: String,
        altitudeDeg: Double,
        azimuthDeg: Double,
        isAboveHorizon: Bool,
        dialNormalizedX: Double,
        dialNormalizedY: Double,
        visualMagnitude: Double
    ) {
        self.id = id
        self.starName = starName
        self.altitudeDeg = altitudeDeg
        self.azimuthDeg = azimuthDeg
        self.isAboveHorizon = isAboveHorizon
        self.dialNormalizedX = dialNormalizedX
        self.dialNormalizedY = dialNormalizedY
        self.visualMagnitude = visualMagnitude
    }
}

/// 【职责说明】：汇总指定观测时刻与地点的儒略日、格林威治/地方恒星时、均时差双分量（偏心率与黄赤交角）、5 分潮海洋潮汐曲线及 24 颗亮星盘面投影。
/// 【设计模式】：天文历表与潮汐表盘综合快照（Astronomical Ephemeris & Tide Dial Report）。
/// 【设计原则】：遵循单一职责原则（SRP），杜绝视图层执行天球三角转换。
public struct AstronomicalSiderealAndTideReport: Sendable {
    /// 儒略日（Julian Day）
    public let julianDay: Double
    /// 简化儒略日（MJD = JD - 2400000.5）
    public let modifiedJulianDay: Double
    /// 格林威治平恒星时 GMST（小时，0..24）
    public let greenwichMeanSiderealHours: Double
    /// 观测点地方平恒星时 LMST（小时，0..24）
    public let localMeanSiderealHours: Double
    /// 地球轨道偏心率引起的均时差分量（分钟）
    public let eotEccentricityComponentMinutes: Double
    /// 黄赤交角（23.439°）引起的均时差分量（分钟）
    public let eotObliquityComponentMinutes: Double
    /// 总均时差（真太阳时 - 平太阳时，分钟）
    public let totalEquationOfTimeMinutes: Double
    /// 未来 24 小时逐时 5 分潮（M2+S2+N2+K1+O1）归一化潮位曲线（-1..+1）
    public let hourlyTideHeights24: [Double]
    /// 潮汐大潮/小潮状态描述（如 "Spring Tide Window" 或 "Neap Tide Window"）
    public let springNeapRegimeLabel: String
    /// 24 颗航海亮星的地平与盘面立体投影数组
    public let projectedStars24: [ProjectedPlanisphereStar]
    /// 当前位于地平线上方的可见亮星总数
    public let visibleBrightStarCount: Int

    /// 构造天文恒星时、均时差与潮汐表盘报告
    public init(
        julianDay: Double,
        modifiedJulianDay: Double,
        greenwichMeanSiderealHours: Double,
        localMeanSiderealHours: Double,
        eotEccentricityComponentMinutes: Double,
        eotObliquityComponentMinutes: Double,
        totalEquationOfTimeMinutes: Double,
        hourlyTideHeights24: [Double],
        springNeapRegimeLabel: String,
        projectedStars24: [ProjectedPlanisphereStar],
        visibleBrightStarCount: Int
    ) {
        self.julianDay = julianDay
        self.modifiedJulianDay = modifiedJulianDay
        self.greenwichMeanSiderealHours = greenwichMeanSiderealHours
        self.localMeanSiderealHours = localMeanSiderealHours
        self.eotEccentricityComponentMinutes = eotEccentricityComponentMinutes
        self.eotObliquityComponentMinutes = eotObliquityComponentMinutes
        self.totalEquationOfTimeMinutes = totalEquationOfTimeMinutes
        self.hourlyTideHeights24 = hourlyTideHeights24
        self.springNeapRegimeLabel = springNeapRegimeLabel
        self.projectedStars24 = projectedStars24
        self.visibleBrightStarCount = visibleBrightStarCount
    }
}

/// 【职责说明】：提供儒略日转换、恒星时（GMST/LMST）、均时差偏心率与黄赤交角双分量分解、5 分潮海洋潮汐钟表预测器与 24 颗航海亮星立体投影星空盘求解器。
/// 【设计模式】：天文历表与星空表盘计算门面（Astronomical Ephemeris & Planisphere Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性求解规范，所有三角与反三角函数输入均施加安全夹紧。
public enum AstronomicalEphemerisSiderealAndTideDialEngine {
    /// 24 颗经典天文腕表与航海六分仪亮星 J2000.0 星表（STR-01 .. STR-24）
    public static let all24NavigationalBrightStars: [NavigationalBrightStarEntry] = [
        NavigationalBrightStarEntry(id: "STR-01", starName: "Sirius", constellationName: "Canis Major", rightAscensionHours: 6.7525, declinationDeg: -16.7161, visualMagnitude: -1.46, spectralClass: "A1V"),
        NavigationalBrightStarEntry(id: "STR-02", starName: "Canopus", constellationName: "Carina", rightAscensionHours: 6.3992, declinationDeg: -52.6957, visualMagnitude: -0.74, spectralClass: "A9II"),
        NavigationalBrightStarEntry(id: "STR-03", starName: "Arcturus", constellationName: "Bootes", rightAscensionHours: 14.2610, declinationDeg: 19.1824, visualMagnitude: -0.05, spectralClass: "K1.5III"),
        NavigationalBrightStarEntry(id: "STR-04", starName: "Rigil Kentaurus", constellationName: "Centaurus", rightAscensionHours: 14.6601, declinationDeg: -60.8339, visualMagnitude: -0.01, spectralClass: "G2V"),
        NavigationalBrightStarEntry(id: "STR-05", starName: "Vega", constellationName: "Lyra", rightAscensionHours: 18.6156, declinationDeg: 38.7837, visualMagnitude: 0.03, spectralClass: "A0V"),
        NavigationalBrightStarEntry(id: "STR-06", starName: "Capella", constellationName: "Auriga", rightAscensionHours: 5.2782, declinationDeg: 45.9980, visualMagnitude: 0.08, spectralClass: "G8III"),
        NavigationalBrightStarEntry(id: "STR-07", starName: "Rigel", constellationName: "Orion", rightAscensionHours: 5.2423, declinationDeg: -8.2016, visualMagnitude: 0.13, spectralClass: "B8Ia"),
        NavigationalBrightStarEntry(id: "STR-08", starName: "Procyon", constellationName: "Canis Minor", rightAscensionHours: 7.6550, declinationDeg: 5.2250, visualMagnitude: 0.34, spectralClass: "F5IV"),
        NavigationalBrightStarEntry(id: "STR-09", starName: "Achernar", constellationName: "Eridanus", rightAscensionHours: 1.6286, declinationDeg: -57.2368, visualMagnitude: 0.46, spectralClass: "B6Vep"),
        NavigationalBrightStarEntry(id: "STR-10", starName: "Betelgeuse", constellationName: "Orion", rightAscensionHours: 5.9195, declinationDeg: 7.4071, visualMagnitude: 0.50, spectralClass: "M1Iab"),
        NavigationalBrightStarEntry(id: "STR-11", starName: "Hadar", constellationName: "Centaurus", rightAscensionHours: 14.0637, declinationDeg: -60.3730, visualMagnitude: 0.61, spectralClass: "B1III"),
        NavigationalBrightStarEntry(id: "STR-12", starName: "Altair", constellationName: "Aquila", rightAscensionHours: 19.8464, declinationDeg: 8.8683, visualMagnitude: 0.76, spectralClass: "A7V"),
        NavigationalBrightStarEntry(id: "STR-13", starName: "Acrux", constellationName: "Crux", rightAscensionHours: 12.4433, declinationDeg: -63.0991, visualMagnitude: 0.76, spectralClass: "B0.5IV"),
        NavigationalBrightStarEntry(id: "STR-14", starName: "Aldebaran", constellationName: "Taurus", rightAscensionHours: 4.5987, declinationDeg: 16.5093, visualMagnitude: 0.86, spectralClass: "K5III"),
        NavigationalBrightStarEntry(id: "STR-15", starName: "Spica", constellationName: "Virgo", rightAscensionHours: 13.4199, declinationDeg: -11.1613, visualMagnitude: 0.97, spectralClass: "B1III"),
        NavigationalBrightStarEntry(id: "STR-16", starName: "Antares", constellationName: "Scorpius", rightAscensionHours: 16.4901, declinationDeg: -26.4320, visualMagnitude: 0.96, spectralClass: "M1.5Iab"),
        NavigationalBrightStarEntry(id: "STR-17", starName: "Pollux", constellationName: "Gemini", rightAscensionHours: 7.7553, declinationDeg: 28.0262, visualMagnitude: 1.14, spectralClass: "K0III"),
        NavigationalBrightStarEntry(id: "STR-18", starName: "Fomalhaut", constellationName: "Piscis Austrinus", rightAscensionHours: 22.9608, declinationDeg: -29.6222, visualMagnitude: 1.16, spectralClass: "A3V"),
        NavigationalBrightStarEntry(id: "STR-19", starName: "Deneb", constellationName: "Cygnus", rightAscensionHours: 20.6905, declinationDeg: 45.2803, visualMagnitude: 1.25, spectralClass: "A2Ia"),
        NavigationalBrightStarEntry(id: "STR-20", starName: "Mimosa", constellationName: "Crux", rightAscensionHours: 12.7954, declinationDeg: -59.6888, visualMagnitude: 1.25, spectralClass: "B0.5III"),
        NavigationalBrightStarEntry(id: "STR-21", starName: "Regulus", constellationName: "Leo", rightAscensionHours: 10.1395, declinationDeg: 11.9672, visualMagnitude: 1.35, spectralClass: "B8IV"),
        NavigationalBrightStarEntry(id: "STR-22", starName: "Adhara", constellationName: "Canis Major", rightAscensionHours: 6.9771, declinationDeg: -28.9721, visualMagnitude: 1.50, spectralClass: "B2II"),
        NavigationalBrightStarEntry(id: "STR-23", starName: "Castor", constellationName: "Gemini", rightAscensionHours: 7.5767, declinationDeg: 31.8883, visualMagnitude: 1.58, spectralClass: "A1V"),
        NavigationalBrightStarEntry(id: "STR-24", starName: "Polaris", constellationName: "Ursa Minor", rightAscensionHours: 2.5303, declinationDeg: 89.2641, visualMagnitude: 1.98, spectralClass: "F7Ib")
    ]

    /// 将格里高利历日期与 UTC 小时换算为精确儒略日（Jean Meeus Astronomical Algorithms 公式）
    public static func julianDayFromGregorian(
        year: Int,
        month: Int,
        day: Int,
        utcHours: Double = 0.0
    ) -> Double {
        var y = year
        var m = min(12, max(1, month))
        if m <= 2 {
            y -= 1
            m += 12
        }
        let a = Int(floor(Double(y) / 100.0))
        let b = 2 - a + Int(floor(Double(a) / 4.0))
        let dFrac = Double(min(31, max(1, day))) + (utcHours / 24.0)
        return floor(365.25 * Double(y + 4716))
            + floor(30.6001 * Double(m + 1))
            + dFrac + Double(b) - 1524.5
    }

    /// 综合求解指定日期、UTC 时间与地理经纬度下的恒星时、均时差双分量、5 分潮海洋潮汐曲线及 24 亮星立体投影
    public static func evaluateSiderealTideAndPlanisphere(
        year: Int = 2026,
        month: Int = 6,
        day: Int = 21,
        utcHours: Double = 22.0,
        latitudeDeg: Double = 46.2044,
        longitudeEastDeg: Double = 6.1432
    ) -> AstronomicalSiderealAndTideReport {
        let jd = julianDayFromGregorian(year: year, month: month, day: day, utcHours: utcHours)
        let mjd = jd - 2_400_000.5
        let dJ2000 = jd - 2_451_545.0
        let tCenturies = dJ2000 / 36525.0

        // IAU 1982 格林威治平恒星时（度 -> 小时）
        let gmstDegRaw = 280.46061837
            + 360.98564736629 * dJ2000
            + 0.000387933 * tCenturies * tCenturies
            - (tCenturies * tCenturies * tCenturies) / 38_710_000.0
        let gmstDeg = gmstDegRaw.truncatingRemainder(dividingBy: 360.0)
        let gmstDegPos = gmstDeg < 0.0 ? gmstDeg + 360.0 : gmstDeg
        let gmstHours = gmstDegPos / 15.0

        let lmstRaw = (gmstHours + longitudeEastDeg / 15.0).truncatingRemainder(dividingBy: 24.0)
        let lmstHours = lmstRaw < 0.0 ? lmstRaw + 24.0 : lmstRaw

        // 均时差双分量分解（偏心率分量 -7.655*sin(M) 与黄赤交角分量 +9.873*sin(2*L)）
        let deg2Rad = Double.pi / 180.0
        let meanAnomalyRad = (357.5291 + 0.98560028 * dJ2000) * deg2Rad
        let meanLongitudeRad = (280.459 + 0.98564736 * dJ2000) * deg2Rad
        let eotEccMin = -7.655 * sin(meanAnomalyRad)
        let eotOblMin = 9.873 * sin(2.0 * meanLongitudeRad)
        let totalEotMin = eotEccMin + eotOblMin

        // 5 分潮（M2, S2, N2, K1, O1）谐波潮汐预测器（以 J2000 经过小时数为相位参考）
        let hoursSinceJ2000 = dJ2000 * 24.0
        let constituents: [(amp: Double, periodHours: Double, phaseRad: Double)] = [
            (0.46, 12.4206012, 0.0),    // M2 主太阴半日潮
            (0.21, 12.0000000, 0.42),   // S2 主太阳半日潮
            (0.09, 12.6583475, 1.15),   // N2 太阴椭圆半日潮
            (0.14, 23.9344696, 2.05),   // K1 日月合成全日潮
            (0.10, 25.8193417, 0.88)    // O1 主太阴全日潮
        ]
        var tide24: [Double] = []
        tide24.reserveCapacity(24)
        var maxTideAbs = 0.0
        for h in 0..<24 {
            let tH = hoursSinceJ2000 + Double(h)
            var sum = 0.0
            for c in constituents {
                sum += c.amp * cos((2.0 * Double.pi * tH) / c.periodHours + c.phaseRad)
            }
            let clamped = min(1.0, max(-1.0, sum))
            tide24.append(clamped)
            maxTideAbs = max(maxTideAbs, abs(clamped))
        }
        let tideRegime: String
        if maxTideAbs >= 0.72 {
            tideRegime = "Spring Tide Window (Syzygy)"
        } else if maxTideAbs <= 0.45 {
            tideRegime = "Neap Tide Window (Quadrature)"
        } else {
            tideRegime = "Intermediate Tidal Range"
        }

        // 24 颗亮星实时地平高度/方位角及星空表盘等距方位投影
        let latRad = min(89.5, max(-89.5, latitudeDeg)) * deg2Rad
        let sinLat = sin(latRad)
        let cosLat = cos(latRad)
        var projected: [ProjectedPlanisphereStar] = []
        projected.reserveCapacity(all24NavigationalBrightStars.count)
        var visibleCount = 0

        for star in all24NavigationalBrightStars {
            let haHours = lmstHours - star.rightAscensionHours
            let haRad = haHours * 15.0 * deg2Rad
            let decRad = star.declinationDeg * deg2Rad

            let sinAlt = min(1.0, max(-1.0, sin(decRad) * sinLat + cos(decRad) * cosLat * cos(haRad)))
            let altRad = asin(sinAlt)
            let altDeg = altRad * (180.0 / Double.pi)

            let cosAlt = max(1e-6, cos(altRad))
            let cosAz = min(1.0, max(-1.0, (sin(decRad) - sinAlt * sinLat) / max(1e-6, cosAlt * cosLat)))
            var azDeg = acos(cosAz) * (180.0 / Double.pi)
            if sin(haRad) > 0.0 {
                azDeg = 360.0 - azDeg
            }

            let above = altDeg > 0.0
            if above { visibleCount += 1 }

            // 星空盘极坐标等距投影（天顶 alt=90° 位于中心 r=0，地平线 alt=0° 位于圆周 r=1）
            let rNorm = min(1.35, max(0.0, (90.0 - altDeg) / 90.0))
            let azRad = azDeg * deg2Rad
            let dialX = rNorm * sin(azRad)
            let dialY = -rNorm * cos(azRad)

            projected.append(
                ProjectedPlanisphereStar(
                    id: star.id,
                    starName: star.starName,
                    altitudeDeg: altDeg,
                    azimuthDeg: azDeg,
                    isAboveHorizon: above,
                    dialNormalizedX: dialX,
                    dialNormalizedY: dialY,
                    visualMagnitude: star.visualMagnitude
                )
            )
        }

        return AstronomicalSiderealAndTideReport(
            julianDay: jd,
            modifiedJulianDay: mjd,
            greenwichMeanSiderealHours: gmstHours,
            localMeanSiderealHours: lmstHours,
            eotEccentricityComponentMinutes: eotEccMin,
            eotObliquityComponentMinutes: eotOblMin,
            totalEquationOfTimeMinutes: totalEotMin,
            hourlyTideHeights24: tide24,
            springNeapRegimeLabel: tideRegime,
            projectedStars24: projected,
            visibleBrightStarCount: visibleCount
        )
    }
}
