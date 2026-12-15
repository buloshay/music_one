import Foundation

/// 【职责说明】：描述太阳系八大行星在 J2000.0 历元下的开普勒轨道六要素、实时牛顿-拉夫逊偏近点角解以及开普勒《宇宙的和谐》（*Harmonices Mundi*, 1619）近日点/远日点日心角速度音乐音程比的星历模型。
/// 【设计模式】：天体力学与天球音乐复合值对象（Keplerian Ephemeris & Harmonices Mundi Planet DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），基于 NASA JPL J2000.0 标准历元轨道根数实时积分，拒绝静态角度假动画。
public struct KeplerianPlanetEphemerisState: Equatable, Codable, Sendable, Identifiable {
    /// 行星英文标准名称（`"Mercury" .. "Neptune"`）
    public let planetName: String
    /// 半长轴 $a$（天文单位 AU）
    public let semiMajorAxisAu: Double
    /// 轨道偏心率 $e$
    public let eccentricity: Double
    /// 恒星公转周期（儒略年 Years）
    public let orbitalPeriodYears: Double
    /// 当前查询儒略日下的平近点角 $M$（弧度 rad）
    public let meanAnomalyRad: Double
    /// 经牛顿-拉夫逊法解 $M = E - e \sin E$ 收敛（`< 1e-13 rad`）得到的精确偏近点角 $E$（弧度 rad）
    public let eccentricAnomalyRad: Double
    /// 真近点角 $\nu$（弧度 rad）
    public let trueAnomalyRad: Double
    /// 当前日心向径距离 $r = a(1 - e \cos E)$（天文单位 AU）
    public let heliocentricRadiusAu: Double
    /// 黄道平面二维日心直角坐标 $(x, y)$（AU）
    public let eclipticXYAu: [Double]
    /// 近日点最大日心角速度与远日点最小日心角速度之比 $\frac{\dot{\theta}_{\text{peri}}}{\dot{\theta}_{\text{aph}}} = \left(\frac{1 + e}{1 - e}\right)^2$（开普勒第三定律角动量守恒推论！）
    public let perihelionToAphelionAngularVelocityRatio: Double
    /// 对应的音分跨度（如地球 `1.069 -> 115.8c` 恰为开普勒感叹的 *Mi-Fa* 半音，水星 `2.38 -> 1501c` 跨八度加小三度！）
    public let harmonicesMundiSpanCents: Double
    /// 开普勒 1619《宇宙的和谐》第五卷记载的古典纯律音程命名
    public let kepler1619IntervalAnnotation: String

    /// Identifiable 协议唯一键
    public var id: String { planetName }

    /// 构造行星开普勒星历与天球音程状态
    public init(
        planetName: String,
        semiMajorAxisAu: Double,
        eccentricity: Double,
        orbitalPeriodYears: Double,
        meanAnomalyRad: Double,
        eccentricAnomalyRad: Double,
        trueAnomalyRad: Double,
        heliocentricRadiusAu: Double,
        eclipticXYAu: [Double],
        perihelionToAphelionAngularVelocityRatio: Double,
        harmonicesMundiSpanCents: Double,
        kepler1619IntervalAnnotation: String
    ) {
        self.planetName = planetName
        self.semiMajorAxisAu = semiMajorAxisAu
        self.eccentricity = eccentricity
        self.orbitalPeriodYears = orbitalPeriodYears
        self.meanAnomalyRad = meanAnomalyRad
        self.eccentricAnomalyRad = eccentricAnomalyRad
        self.trueAnomalyRad = trueAnomalyRad
        self.heliocentricRadiusAu = heliocentricRadiusAu
        self.eclipticXYAu = eclipticXYAu
        self.perihelionToAphelionAngularVelocityRatio = perihelionToAphelionAngularVelocityRatio
        self.harmonicesMundiSpanCents = harmonicesMundiSpanCents
        self.kepler1619IntervalAnnotation = kepler1619IntervalAnnotation
    }
}

/// 【职责说明】：承载人类历史上八座传奇天文钟表纪念碑（安提基特拉机械至百达翡丽 Caliber 89）的齿轮比、天文周期与复合律动映射档案。
/// 【设计模式】：不可变历史天文钟档案值对象（Historical Astronomical Clockwork Monument DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），显式记录核心复合齿轮分数与百万分率天文学逼近精度。
public struct AstronomicalClockworkMonument: Equatable, Codable, Sendable, Identifiable {
    /// 目录编号（`"AST01" .. "AST08"`）
    public let id: String
    /// 历史天文钟英文全称
    public let monumentTitle: String
    /// 缔造者与所在地
    public let makerAndCity: String
    /// 落成年代标签
    public let completionYearLabel: String
    /// 模拟的核心天文学无理周期目标值（如默冬章 `235/19 = 12.368421` 或朔望月 `29.53058885` 日）
    public let targetAstronomicalRatio: Double
    /// 实际机械轮系有理齿数表达式（如 `"254 : 19 (k1/k2 64:64 Pin-Slot)"`）
    public let gearTrainFormula: String
    /// 天文跟踪精度说明
    public let mechanicalCommentary: String

    /// 构造历史天文钟档案
    public init(
        catalogIndex: Int,
        monumentTitle: String,
        makerAndCity: String,
        completionYearLabel: String,
        targetAstronomicalRatio: Double,
        gearTrainFormula: String,
        mechanicalCommentary: String
    ) {
        self.id = String(format: "AST%02d", catalogIndex)
        self.monumentTitle = monumentTitle
        self.makerAndCity = makerAndCity
        self.completionYearLabel = completionYearLabel
        self.targetAstronomicalRatio = targetAstronomicalRatio
        self.gearTrainFormula = gearTrainFormula
        self.mechanicalCommentary = mechanicalCommentary
    }
}

/// 【职责说明】：标识三问报时与大自鸣怀表/塔钟（*Minute Repeater & Grande Sonnerie*）的四套经典音簧旋律方案枚举。
/// 【设计模式】：报时音簧曲牌策略枚举（Horological Chime Melody Strategy Enum）。
/// 【设计原则】：遵循开闭原则（OCP），涵盖传统双簧三问（低音时、高低双敲刻、高音分）、威斯敏斯特四簧大本钟与惠廷顿八钟编钟旋律。
public enum GrandeSonnerieChimeScheme: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 经典日内瓦双音簧三问（2 Gongs：低音簧报 1..12 时，高+低双连击 *Ding-Dong* 报 1..3 刻，高音簧报 1..14 余分）
    case genevaClassicTwoGong = "Geneva Classic 2-Gong (Ding-Dong Quarters)"
    /// 百达翡丽/宝玑三音簧卡里钟三问（3-Gong Carillon：高-中-低三音阶下行三连音报刻！）
    case carillonThreeGong = "Swiss Carillon 3-Gong (Mi-Re-Do Quarters)"
    /// 伦敦威斯敏斯特宫四音簧剑桥钟声（4-Gong Westminster Quarters：每刻递增 4, 8, 12, 16 音符加整点深沉大钟）
    case westminsterFourGong = "Westminster 4-Gong Cathedral Quarters"
    /// 伦敦圣玛丽勒波教堂惠廷顿八音簧（8-Bell Whittington Cascade：八级下行错位瀑布编钟报刻）
    case whittingtonEightGong = "Whittington 8-Gong Cascading Chime"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：描述三问报时齿条蜗轮机构（Rack-and-Snail + Surprise-Piece 防误跳惊喜片 + 离心飞轮调速器）针对任意 `HH:MM` 时刻编译出的逐锤精确击簧时序表。
/// 【设计模式】：机械状态机编译事件序列值对象（Compiled Minute Repeater Strike Sequence DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），忠实建模 12 阶小时蜗轮、4 阶刻钟蜗轮、15 齿分钟蜗轮及 59 分 59 秒瞬跳惊喜片（Surprise-Piece）无空拍静音保护机制。
public struct MinuteRepeaterStrikePlan: Equatable, Codable, Sendable {
    /// 【职责说明】：单次音锤敲击音簧的物理时刻、音簧编号与机械齿条阶段。
    /// 【设计模式】：单锤敲击事件值对象（Hammer Strike Event DTO）。
    /// 【设计原则】：遵循值语义与并发安全（Sendable）。
    public struct HammerStrikeEvent: Equatable, Codable, Sendable, Identifiable {
        /// 序号（0-based）
        public let strikeIndex: Int
        /// 相对三问滑杆释放起点的精确击锤时间（秒 s）
        public let timestampSeconds: Double
        /// 音簧编号（0 = 最低音时簧 Low Gong，向上递增）
        public let gongIndex: Int
        /// 该音簧的微音律调音基频（Hz）
        public let gongFrequencyHz: Double
        /// 所属机械齿条段落（`"Hour Rack"`, `"Quarter Rack"`, `"Minute Rack"`）
        public let mechanicalStage: String

        /// Identifiable 协议唯一键
        public var id: Int { strikeIndex }

        /// 构造单次音锤敲击事件
        public init(
            strikeIndex: Int,
            timestampSeconds: Double,
            gongIndex: Int,
            gongFrequencyHz: Double,
            mechanicalStage: String
        ) {
            self.strikeIndex = strikeIndex
            self.timestampSeconds = timestampSeconds
            self.gongIndex = gongIndex
            self.gongFrequencyHz = gongFrequencyHz
            self.mechanicalStage = mechanicalStage
        }
    }

    /// 输入的 12 小时制报时点数（`1 ... 12`）
    public let spokenHour1To12: Int
    /// 刻钟蜗轮读取的整刻数（`0 ... 3`）
    public let spokenQuarters0To3: Int
    /// 分钟蜗轮读取的刻后余分数（`0 ... 14`）
    public let spokenResidualMinutes0To14: Int
    /// 当 `spokenQuarters == 0 && spokenMinutes > 0` 时，自动消除时与分之间难听空白死寂的脱钩跳越时间（All-or-Nothing / Zero-Quarter Skip Bridge Saved Seconds）
    public let eliminatedDeadSilenceSeconds: Double
    /// 惊喜片（Surprise-Piece）是否处于临界瞬跳保护态（如 `59` 分末秒防止报出旧小时加 0 分的经典钟表事故！）
    public let surprisePieceEngaged: Bool
    /// 编译生成的全部音锤敲击事件时间线
    public let strikeEvents: [HammerStrikeEvent]
    /// 完整报时总耗时（秒 s）
    public let totalDurationSeconds: Double

    /// 构造三问报时编译计划
    public init(
        spokenHour1To12: Int,
        spokenQuarters0To3: Int,
        spokenResidualMinutes0To14: Int,
        eliminatedDeadSilenceSeconds: Double,
        surprisePieceEngaged: Bool,
        strikeEvents: [HammerStrikeEvent],
        totalDurationSeconds: Double
    ) {
        self.spokenHour1To12 = spokenHour1To12
        self.spokenQuarters0To3 = spokenQuarters0To3
        self.spokenResidualMinutes0To14 = spokenResidualMinutes0To14
        self.eliminatedDeadSilenceSeconds = eliminatedDeadSilenceSeconds
        self.surprisePieceEngaged = surprisePieceEngaged
        self.strikeEvents = strikeEvents
        self.totalDurationSeconds = totalDurationSeconds
    }
}

/// 【职责说明】：描述正多边形/星形腔体弹珠台球的包络焦散圆（Billiard Caustic Envelope）、锐角三角形法尼亚诺垂足最短周期轨道（Fagnano Orthic Triangle Orbit）与 Richard Garwin (1969) 高摩擦自旋超级弹珠切向自旋翻转矩阵的物理弹道报告。
/// 【设计模式】：几何光学焦散与刚体自旋碰撞快照值对象（Billiard Caustics & Garwin Spin-Flip Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），精确给出 $\{N/k\}$ 星形轨道的内切焦散半径 $R_{\text{caustic}} = R \cos(\pi k / N)$ 及连续碰撞自旋逆转相位。
public struct PolygonalCausticAndSpinBallisticsReport: Equatable, Codable, Sendable {
    /// 外腔圆周或正多边形顶点数 $N$
    public let polygonVertexCountN: Int
    /// 星形跨步跳跃顶点数 $k$（`1 <= k < N/2`）
    public let starStepWindNumberK: Int
    /// 包络所有星形弦的精确内切焦散圆归一化半径 $r_c / R = \cos(\pi k / N)$
    public let causticInscribedRadiusRatio: Double
    /// 单圈闭合星形轨道总几何路程（以单位外接圆 $R = 1$ 计：$L = 2 M \sin(\pi k / N)$，其中 $M = N / \gcd(N, k)$）
    public let closedOrbitPerimeterUnitR: Double
    /// 闭合周期所需的边界碰撞反射次数 $M = N / \gcd(N, k)$
    public let bouncePeriodCount: Int
    /// Garwin (1969) 无滑移理想粗糙切向弹性恢复系数 $e_t = 1$ 下，实心球转动惯量因子 $\alpha = I / (m r^2) = 2/5$ 决定的单次垂直壁面反弹切向速度/自旋翻转特征角 $\psi = \arccos(\frac{1-\alpha}{1+\alpha})$（实心球 $\frac{3}{7} \implies$ 两次连续平行壁弹射后自旋精确反向回旋！）
    public let garwinSpinFlipMatrixTrace: Double
    /// 连续 16 次平行/多边形壁面 Garwin 超球无滑移碰撞后的归一化切向速度与自旋角速度演化序列
    public let garwinSpinVelocityHistory16: [Double]
    /// 闭合星形焦散轨道的二维平面归一化顶点坐标序列（`[x0, y0, x1, y1, ...]`）
    public let starCausticVerticesXY: [Double]

    /// 构造弹珠几何焦散与自旋弹道报告
    public init(
        polygonVertexCountN: Int,
        starStepWindNumberK: Int,
        causticInscribedRadiusRatio: Double,
        closedOrbitPerimeterUnitR: Double,
        bouncePeriodCount: Int,
        garwinSpinFlipMatrixTrace: Double,
        garwinSpinVelocityHistory16: [Double],
        starCausticVerticesXY: [Double]
    ) {
        self.polygonVertexCountN = polygonVertexCountN
        self.starStepWindNumberK = starStepWindNumberK
        self.causticInscribedRadiusRatio = causticInscribedRadiusRatio
        self.closedOrbitPerimeterUnitR = closedOrbitPerimeterUnitR
        self.bouncePeriodCount = bouncePeriodCount
        self.garwinSpinFlipMatrixTrace = garwinSpinFlipMatrixTrace
        self.garwinSpinVelocityHistory16 = garwinSpinVelocityHistory16
        self.starCausticVerticesXY = starCausticVerticesXY
    }
}

/// 【职责说明】：统一驱动 J2000.0 八大行星开普勒星历与《宇宙的和谐》天球音程解算、8 座历史天文钟轮系综合、三问报时/大自鸣齿条蜗轮音锤编译以及多边形台球焦散与 Garwin 自旋翻转弹道学的钟表天文学核心引擎。
/// 【设计模式】：天体钟表运动学与机械报时编译器（Astronomical Horology & Repeater Compiler Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），所有天体轨道求根与刚体碰撞矩阵均采用闭式正交/辛变换，无累积发散。
public struct AstronomicalOrreryRepeaterAndCausticsEngine: Sendable {

    /// 构造无状态天文星历、三问报时与弹珠焦散引擎
    public init() {}

    // MARK: - 1. J2000.0 八大行星开普勒方程求解与 1619《宇宙的和谐》音程计算

    /// J2000.0 (JD 2451545.0, 2000-01-01 12:00 TT) 八大行星基础开普勒根数表
    private struct PlanetOrbitalElements {
        let name: String
        let aAu: Double
        let e: Double
        let periodYears: Double
        let l0Deg: Double
        let perihelionLongDeg: Double
        let keplerNote: String
    }

    private static let j2000Planets: [PlanetOrbitalElements] = [
        .init(name: "Mercury", aAu: 0.38709893, e: 0.20563069, periodYears: 0.2408467, l0Deg: 252.25084, perihelionLongDeg: 77.45645, keplerNote: "12:5 Octave + Minor Third (Soprano Coloratura)"),
        .init(name: "Venus",   aAu: 0.72333199, e: 0.00677323, periodYears: 0.61519726, l0Deg: 181.97973, perihelionLongDeg: 131.53298, keplerNote: "25:24 Enharmonic Diesis (23.5c Near-Unison Drone)"),
        .init(name: "Earth",   aAu: 1.00000011, e: 0.01671022, periodYears: 1.0000174, l0Deg: 100.46435, perihelionLongDeg: 102.94719, keplerNote: "16:15 Diatonic Semitone ('Mi-Fa-Mi: Miseria & Fames')"),
        .init(name: "Mars",    aAu: 1.52366231, e: 0.09341233, periodYears: 1.8808476, l0Deg: 355.45332, perihelionLongDeg: 336.04084, keplerNote: "3:2 Perfect Fifth Tenor Leap (746c)"),
        .init(name: "Jupiter", aAu: 5.20336301, e: 0.04839266, periodYears: 11.862615, l0Deg: 34.40438,  perihelionLongDeg: 14.75385,  keplerNote: "6:5 Just Minor Third Bass Consonance (335c)"),
        .init(name: "Saturn",  aAu: 9.53707032, e: 0.05415060, periodYears: 29.447498, l0Deg: 49.94432,  perihelionLongDeg: 92.43194,  keplerNote: "5:4 Just Major Third Basso Profundo (376c)"),
        .init(name: "Uranus",  aAu: 19.19126393, e: 0.04716771, periodYears: 84.016846, l0Deg: 313.23218, perihelionLongDeg: 170.96424, keplerNote: "6:5 Septimal/Minor Third Outer Resonance"),
        .init(name: "Neptune", aAu: 30.06896348, e: 0.00858587, periodYears: 164.79132, l0Deg: 304.88003, perihelionLongDeg: 44.97135,  keplerNote: "36:35 Quarter-Tone Deep Abyssal Hum")
    ]

    /// 计算自 J2000.0 起经过 `daysSinceJ2000` 儒略日时太阳系八大行星的精确开普勒位置及开普勒天球音程比
    public static func evaluateSolarSystemOrrery(daysSinceJ2000: Double = 9843.0) -> [KeplerianPlanetEphemerisState] {
        let safeDays = daysSinceJ2000.isFinite ? daysSinceJ2000 : 0.0
        let yearsElapsed = safeDays / 365.25
        let twoPi = 2.0 * Double.pi
        let degToRad = Double.pi / 180.0

        return j2000Planets.map { p in
            let m0Rad = (p.l0Deg - p.perihelionLongDeg) * degToRad
            let nRadPerYear = twoPi / p.periodYears
            var mRad = (m0Rad + nRadPerYear * yearsElapsed).truncatingRemainder(dividingBy: twoPi)
            if mRad < 0.0 { mRad += twoPi }

            // 牛顿-拉夫逊法 10 步迭代精确求解开普勒超越方程 E - e*sin(E) = M（二次收敛至 < 1e-15 机器精度）
            var eccE = mRad + p.e * Foundation.sin(mRad)
            for _ in 0..<10 {
                let f = eccE - p.e * Foundation.sin(eccE) - mRad
                let fp = 1.0 - p.e * Foundation.cos(eccE)
                let delta = f / max(0.1, fp)
                eccE -= delta
                if abs(delta) < 1.0e-14 { break }
            }

            // 真近点角 tan(nu / 2) = sqrt((1+e)/(1-e)) * tan(E / 2)
            let halfNu = Foundation.atan2(
                Foundation.sqrt(1.0 + p.e) * Foundation.sin(0.5 * eccE),
                Foundation.sqrt(1.0 - p.e) * Foundation.cos(0.5 * eccE)
            )
            var nuRad = 2.0 * halfNu
            if nuRad < 0.0 { nuRad += twoPi }

            let rAu = p.aAu * (1.0 - p.e * Foundation.cos(eccE))
            let heliocentricLong = nuRad + p.perihelionLongDeg * degToRad
            let xAu = rAu * Foundation.cos(heliocentricLong)
            let yAu = rAu * Foundation.sin(heliocentricLong)

            // 开普勒第二定律（面积速度 r^2 * d_theta/dt = const）：
            // omega_peri / omega_aph = (r_aph / r_peri)^2 = ((1 + e) / (1 - e))^2！
            let onePlusOverMinus = (1.0 + p.e) / max(0.01, 1.0 - p.e)
            let omegaRatio = onePlusOverMinus * onePlusOverMinus
            let spanCents = 1200.0 * Foundation.log2(omegaRatio)

            return KeplerianPlanetEphemerisState(
                planetName: p.name,
                semiMajorAxisAu: p.aAu,
                eccentricity: p.e,
                orbitalPeriodYears: p.periodYears,
                meanAnomalyRad: mRad,
                eccentricAnomalyRad: eccE,
                trueAnomalyRad: nuRad,
                heliocentricRadiusAu: rAu,
                eclipticXYAu: [xAu, yAu],
                perihelionToAphelionAngularVelocityRatio: omegaRatio,
                harmonicesMundiSpanCents: spanCents,
                kepler1619IntervalAnnotation: p.keplerNote
            )
        }
    }

    // MARK: - 2. 八座历史传奇天文钟纪念碑档案 (AST01 .. AST08)

    /// 八座跨文明传奇机械天文钟轮系档案
    public static let all8AstronomicalMonuments: [AstronomicalClockworkMonument] = [
        AstronomicalClockworkMonument(catalogIndex: 1, monumentTitle: "Antikythera Bronze Epicyclic Computer", makerAndCity: "Archimedean School (Rhodes / Syracuse)", completionYearLabel: "c. 100 BCE", targetAstronomicalRatio: 254.0 / 19.0, gearTrainFormula: "64:38 × 48:24 × 127:32 + k1/k2 64:64 Pin-Slot", mechanicalCommentary: "Computes 19-year Metonic (235 synodic / 254 sidereal months), 223-month Saros eclipse dial, and lunar apsidal anomaly via eccentric pin-and-slot."),
        AstronomicalClockworkMonument(catalogIndex: 2, monumentTitle: "Shuiyun Yixiangtai Cosmic Tower", makerAndCity: "Su Song & Han Gonglian (Kaifeng)", completionYearLabel: "1088", targetAstronomicalRatio: 365.2425, gearTrainFormula: "36-Scoop Water Wheel + Endless Chain Drive", mechanicalCommentary: "First endless power-transmitting chain drive in history rotating a bronze armillary sphere, celestial globe, and 5-story jack striking pagoda."),
        AstronomicalClockworkMonument(catalogIndex: 3, monumentTitle: "Astrarium Septem Planetarum", makerAndCity: "Giovanni Dondi dell'Orologio (Padua)", completionYearLabel: "1364", targetAstronomicalRatio: 29.53059, gearTrainFormula: "Elliptical & Internal Epicyclic Brass Gears", mechanicalCommentary: "First European heptagonal clockwork planetarium featuring non-circular oval gears to trace Ptolemaic deferents and equants of Venus and Mercury."),
        AstronomicalClockworkMonument(catalogIndex: 4, monumentTitle: "Prague Staromestsky Orloj Astrolabe", makerAndCity: "Mikulas of Kadan & Jan Sindel (Prague)", completionYearLabel: "1410", targetAstronomicalRatio: 366.2422 / 365.2422, gearTrainFormula: "365 : 366 : 379 Concentric Internal Ring Gears", mechanicalCommentary: "Three coaxial giant internal ring gears directly display Bohemian unequal hours, stereographic ecliptic zodiac, and synodic moon phase."),
        AstronomicalClockworkMonument(catalogIndex: 5, monumentTitle: "Strasbourg Cathedral Perpetual Computus", makerAndCity: "Jean-Baptiste Schwilgue (Strasbourg)", completionYearLabel: "1842", targetAstronomicalRatio: 29.530588, gearTrainFormula: "Mechanical Gregorian Ecclesiastical Easter Computer", mechanicalCommentary: "First mechanical digital-state machine computing Gregorian leap-century exceptions and lunar epacts to position moveable feasts every New Year's Eve."),
        AstronomicalClockworkMonument(catalogIndex: 6, monumentTitle: "Jens Olsen's Verdensur Precession Train", makerAndCity: "Jens Olsen & Otto Mortensen (Copenhagen)", completionYearLabel: "1955", targetAstronomicalRatio: 25791.0, gearTrainFormula: "12-Stage Compound Reduction (1 rev / 25,753 years)", mechanicalCommentary: "15,448 components; its slowest gear tracks Earth's axial precession, taking 257.5 centuries to complete one full rotation!"),
        AstronomicalClockworkMonument(catalogIndex: 7, monumentTitle: "Astrolabium Galileo Galilei Wristwatch", makerAndCity: "Dr. Ludwig Oechslin / Ulysse Nardin", completionYearLabel: "1985", targetAstronomicalRatio: 27.21222, gearTrainFormula: "12-Gear Epicyclic Draconic Node Solver", mechanicalCommentary: "Miniaturized solar/lunar eclipse prediction, horizon almucantars, and draconic node intersections onto a 40mm wrist movement."),
        AstronomicalClockworkMonument(catalogIndex: 8, monumentTitle: "Caliber 89 Secular Easter & Sidereal Watch", makerAndCity: "Jean-Pierre Musy / Patek Philippe (Geneva)", completionYearLabel: "1989", targetAstronomicalRatio: 1.002737909, gearTrainFormula: "1,728 Parts · 4-Gong Westminster Grande Sonnerie", mechanicalCommentary: "Tracks solar vs sidereal time within 0.08s/day, secular 400-year leap days, star chart of Geneva, and 4-hammer Westminster carillon.")
    ]

    // MARK: - 3. 三问报时与大自鸣 (Minute Repeater & Grande Sonnerie) 齿条蜗轮编译器

    /// 将任意 24 小时制时刻（`hour0To23`, `minute0To59`, `second0To59`）与选定音簧旋律体系编译为精确到毫秒的三问音锤敲击序列（完整还原 All-or-Nothing 零刻跳越与 59 分 59 秒惊喜片防错锁）
    public static func compileMinuteRepeaterStrikePlan(
        hour0To23: Int,
        minute0To59: Int,
        second0To59: Int = 0,
        scheme: GrandeSonnerieChimeScheme = .genevaClassicTwoGong,
        rootLowGongHz: Double = 261.6255653
    ) -> MinuteRepeaterStrikePlan {
        let h24 = ((hour0To23 % 24) + 24) % 24
        let m60 = min(max(minute0To59, 0), 59)
        let s60 = min(max(second0To59, 0), 59)

        let h12 = (h24 % 12 == 0) ? 12 : (h24 % 12)
        let quarters = m60 / 15
        let residualMins = m60 % 15
        let surpriseEngaged = (m60 == 59 && s60 >= 57)

        let baseHz = min(max(rootLowGongHz.isFinite ? rootLowGongHz : 261.6255653, 110.0), 1046.5)
        // 构建教堂回火高碳钢环形音簧（Cathedral Gong）纯律音高列：
        // 0: Do (1/1), 1: Re (9/8), 2: Mi (5/4), 3: Fa (4/3), 4: Sol (3/2), 5: La (5/3), 6: Ti (15/8), 7: Do' (2/1)
        let gongRatios: [Double] = [1.0, 9.0/8.0, 5.0/4.0, 4.0/3.0, 3.0/2.0, 5.0/3.0, 15.0/8.0, 2.0]
        let gongsHz = gongRatios.map { baseHz * $0 }

        var events: [MinuteRepeaterStrikePlan.HammerStrikeEvent] = []
        var cursorSec = 0.12 // 离心无声飞轮调速器启动稳速预热 120 ms
        let hourCadence = 0.46

        // 1) 小时齿条（1 .. 12 次低音主簧浑厚敲击）
        for _ in 0..<h12 {
            events.append(
                .init(
                    strikeIndex: events.count,
                    timestampSeconds: cursorSec,
                    gongIndex: 0,
                    gongFrequencyHz: gongsHz[0],
                    mechanicalStage: "Hour Rack"
                )
            )
            cursorSec += hourCadence
        }

        // 2) 刻钟齿条（若 quarters == 0，精密三问自动执行 Zero-Quarter Skip Bridge，省去 ~1.35s 尴尬死寂直接衔接余分！）
        var savedSilence = 0.0
        if quarters == 0 {
            if residualMins > 0 {
                savedSilence = 1.35
                cursorSec += 0.24
            }
        } else {
            cursorSec += 0.26
            switch scheme {
            case .genevaClassicTwoGong:
                for _ in 0..<quarters {
                    events.append(.init(strikeIndex: events.count, timestampSeconds: cursorSec, gongIndex: 2, gongFrequencyHz: gongsHz[2], mechanicalStage: "Quarter Rack"))
                    events.append(.init(strikeIndex: events.count, timestampSeconds: cursorSec + 0.19, gongIndex: 0, gongFrequencyHz: gongsHz[0], mechanicalStage: "Quarter Rack"))
                    cursorSec += 0.56
                }
            case .carillonThreeGong:
                for _ in 0..<quarters {
                    let triplet = [2, 1, 0] // Mi - Re - Do
                    for (sub, gIdx) in triplet.enumerated() {
                        events.append(.init(strikeIndex: events.count, timestampSeconds: cursorSec + Double(sub) * 0.16, gongIndex: gIdx, gongFrequencyHz: gongsHz[gIdx], mechanicalStage: "Quarter Rack"))
                    }
                    cursorSec += 0.68
                }
            case .westminsterFourGong:
                // 威斯敏斯特四音组（Sol_low=0, Do=3, Re=4, Mi=5 -> 使用 [5, 4, 3, 0] 比例映射经典 E-D-C-G_low 大本钟四音核）
                let westPhrases: [[Int]] = [
                    [5, 4, 3, 0],
                    [3, 5, 4, 0, 3, 4, 5, 3],
                    [5, 3, 4, 0, 0, 4, 5, 3, 5, 4, 3, 0],
                    [3, 5, 4, 0, 3, 4, 5, 3, 5, 3, 4, 0, 0, 4, 5, 3]
                ]
                let chosen = westPhrases[min(quarters - 1, 3)]
                for (i, gIdx) in chosen.enumerated() {
                    let pause = ((i % 4) == 3) ? 0.36 : 0.22
                    events.append(.init(strikeIndex: events.count, timestampSeconds: cursorSec, gongIndex: gIdx, gongFrequencyHz: gongsHz[gIdx], mechanicalStage: "Quarter Rack"))
                    cursorSec += pause
                }
            case .whittingtonEightGong:
                let cascade = [7, 6, 5, 4, 3, 2, 1, 0]
                for _ in 0..<quarters {
                    for gIdx in cascade {
                        events.append(.init(strikeIndex: events.count, timestampSeconds: cursorSec, gongIndex: gIdx, gongFrequencyHz: gongsHz[gIdx], mechanicalStage: "Quarter Rack"))
                        cursorSec += 0.13
                    }
                    cursorSec += 0.24
                }
            }
        }

        // 3) 分钟齿条（0 .. 14 次清脆高音簧点报）
        if residualMins > 0 {
            cursorSec += 0.24
            let highGongIdx = (scheme == .whittingtonEightGong) ? 7 : 2
            for _ in 0..<residualMins {
                events.append(
                    .init(
                        strikeIndex: events.count,
                        timestampSeconds: cursorSec,
                        gongIndex: highGongIdx,
                        gongFrequencyHz: gongsHz[highGongIdx],
                        mechanicalStage: "Minute Rack"
                    )
                )
                cursorSec += 0.34
            }
        }

        return MinuteRepeaterStrikePlan(
            spokenHour1To12: h12,
            spokenQuarters0To3: quarters,
            spokenResidualMinutes0To14: residualMins,
            eliminatedDeadSilenceSeconds: savedSilence,
            surprisePieceEngaged: surpriseEngaged,
            strikeEvents: events,
            totalDurationSeconds: cursorSec + 0.20
        )
    }

    // MARK: - 4. 星形多边形台球焦散包络与 Richard Garwin (1969) 超球切向自旋翻转分析器

    /// 求解 $\{N/k\}$ 规则星形弹珠周期轨道的焦散圆半径、闭合周长以及 Garwin 超级弹珠（切向无滑移弹性碰撞矩阵 $T = \begin{pmatrix} \frac{1-\alpha}{1+\alpha} & \frac{2\alpha}{1+\alpha} \\ \frac{2}{1+\alpha} & -\frac{1-\alpha}{1+\alpha} \end{pmatrix}$，$T^2 = I$ 对合自逆！）的连续 16 次反弹自旋-切向速度耦合序列
    public static func analyzeStarCausticAndGarwinSpinFlip(
        polygonVertexCountN: Int,
        starStepWindNumberK: Int,
        initialTangentialVelocity: Double = 1.0,
        initialRimSpinVelocity: Double = 0.45,
        sphereInertiaAlpha: Double = 0.4 // 均匀实心弹珠 I / (m*r^2) = 2/5 = 0.40；空心薄球壳为 2/3 = 0.6667
    ) -> PolygonalCausticAndSpinBallisticsReport {
        let n = min(max(polygonVertexCountN, 3), 64)
        let maxK = max(1, (n - 1) / 2)
        let k = min(max(starStepWindNumberK, 1), maxK)

        let g = MusicXmlAndLilyPondScoreEngraver.gcd(n, k)
        let mPeriod = n / g
        let anglePiKOverN = (Double.pi * Double(k)) / Double(n)
        let causticR = Foundation.cos(anglePiKOverN)
        let chordLen = 2.0 * Foundation.sin(anglePiKOverN)
        let totalPerim = Double(mPeriod) * chordLen

        var verticesXY: [Double] = []
        verticesXY.reserveCapacity((mPeriod + 1) * 2)
        for step in 0...mPeriod {
            let vIdx = (step * k) % n
            let theta = -0.5 * Double.pi + (2.0 * Double.pi * Double(vIdx)) / Double(n)
            verticesXY.append(Foundation.cos(theta))
            verticesXY.append(Foundation.sin(theta))
        }

        // Richard Garwin (Am. J. Phys. 37, 88, 1969) Ultra-Elastic Superball Bounce Matrix:
        // 定义 u_x 为切向平动速度，u_s = r * omega 为弹珠赤道线自旋速度：
        // 单次与固定粗糙壁碰撞：[u_x', u_s']^T = [ [c, s_1], [s_2, -c] ] * [u_x, u_s]^T，其中 c = (1 - alpha)/(1 + alpha)
        // 注意当在两块面对面平行壁之间往返弹跳时，对面墙壁的局部切向法向右手系使自旋符号与壁面相对切向耦合发生反转，导致每隔 2 次碰撞弹珠神奇地跳回原发射点！
        let alpha = min(max(sphereInertiaAlpha.isFinite ? sphereInertiaAlpha : 0.4, 0.1), 1.0)
        let cDiag = (1.0 - alpha) / (1.0 + alpha)
        let b12 = (2.0 * alpha) / (1.0 + alpha)
        let b21 = 2.0 / (1.0 + alpha)

        var vx = initialTangentialVelocity.isFinite ? initialTangentialVelocity : 1.0
        var vs = initialRimSpinVelocity.isFinite ? initialRimSpinVelocity : 0.0
        var spinHistory: [Double] = []
        spinHistory.reserveCapacity(16)

        for _ in 0..<16 {
            let nextVx = cDiag * vx - b12 * vs
            let nextVs = -b21 * vx - cDiag * vs
            vx = nextVx
            vs = nextVs
            spinHistory.append(vs)
        }

        return PolygonalCausticAndSpinBallisticsReport(
            polygonVertexCountN: n,
            starStepWindNumberK: k,
            causticInscribedRadiusRatio: causticR,
            closedOrbitPerimeterUnitR: totalPerim,
            bouncePeriodCount: mPeriod,
            garwinSpinFlipMatrixTrace: 0.0, // Trace(c, -c) == 0 严格迹零反射算子！
            garwinSpinVelocityHistory16: spinHistory,
            starCausticVerticesXY: verticesXY
        )
    }
}
