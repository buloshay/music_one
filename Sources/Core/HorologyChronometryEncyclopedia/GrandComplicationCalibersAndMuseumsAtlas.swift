import Foundation

/// 【职责说明】：标识历史级钟表与天文仪器主动力储能与恒力传动拓扑（重锤滑轮、宝塔轮芝麻链、发条盒直接传动、重力/游丝恒力装置与水轮擒纵）。
/// 【设计模式】：钟表动力拓扑策略枚举（Horological Power Topology）。
/// 【设计原则】：遵循开闭原则（OCP）与纯英文工程术语规范。
public enum HorologicalPowerTopology: String, CaseIterable, Identifiable, Sendable {
    /// 重锤滑轮恒力牵引（天文台精密摆钟与大教堂天文钟）
    case gravityWeightDriven = "Gravity Weight-Driven"
    /// 宝塔轮与芝麻链等力矩补偿（英国航海天文钟与早期怀表）
    case fuseeAndChain = "Fusee & Chain Equalizer"
    /// 发条盒直接齿轮传动（现代自动/手动上链腕表机芯）
    case directMainspringBarrel = "Direct Mainspring Barrel"
    /// 恒力擒纵/中间发条重装器（Remontoire d'Egalite）
    case constantForceRemontoire = "Constant-Force Remontoire"
    /// 古代水力天衡/浮标受水壶驱动（苏颂水运仪象台与贾扎里水钟）
    case hydraulicEscapementWheel = "Hydraulic Water-Wheel"

    /// 唯一稳定标识符
    public var id: String { rawValue }
}

/// 【职责说明】：描述单件博物馆级历史超复杂机芯或天文台的完整计量参数档案（零件数、宝石轴承数、振频、动力储存、复杂功能数、传动级数与历史实测日差）。
/// 【设计模式】：不可变超复杂机芯档案值对象（Immutable Grand Complication Caliber Entry）。
/// 【设计原则】：遵循值类型不可变性与国际单位制计量原则。
public struct GrandComplicationCaliberEntry: Identifiable, Sendable {
    /// 档案唯一编码（CAL-01 .. CAL-24）
    public let id: String
    /// 机芯或天文钟英文历史名号
    public let caliberTitle: String
    /// 制表大师、工坊与完成年份
    public let makerAndYear: String
    /// 主动力储能拓扑
    public let powerTopology: HorologicalPowerTopology
    /// 机芯零件总数
    public let componentCount: Int
    /// 红宝石/蓝宝石轴承数（古代天文钟记为 0）
    public let jewelCount: Int
    /// 复杂功能总数
    public let complicationCount: Int
    /// 摆轮或钟摆标称振动频率（Hz，例如 0.5 Hz 秒摆、2.5 Hz 18000 vph、4.0 Hz 28800 vph）
    public let oscillationFrequencyHz: Double
    /// 额定动力储存时长（小时）
    public let powerReserveHours: Double
    /// 主传动齿轮啮合级数 N（决定总传动机械效率 eta^N）
    public let gearMeshStageCount: Int
    /// 历史实测日走时精度（秒/日，正值绝对误差）
    public let historicalDailyErrorSecPerDay: Double
    /// 纯英文馆藏与机械史意义简评
    public let horologyMuseumNote: String

    /// 构造单件博物馆级超复杂机芯档案
    public init(
        id: String,
        caliberTitle: String,
        makerAndYear: String,
        powerTopology: HorologicalPowerTopology,
        componentCount: Int,
        jewelCount: Int,
        complicationCount: Int,
        oscillationFrequencyHz: Double,
        powerReserveHours: Double,
        gearMeshStageCount: Int,
        historicalDailyErrorSecPerDay: Double,
        horologyMuseumNote: String
    ) {
        self.id = id
        self.caliberTitle = caliberTitle
        self.makerAndYear = makerAndYear
        self.powerTopology = powerTopology
        self.componentCount = componentCount
        self.jewelCount = jewelCount
        self.complicationCount = complicationCount
        self.oscillationFrequencyHz = oscillationFrequencyHz
        self.powerReserveHours = powerReserveHours
        self.gearMeshStageCount = gearMeshStageCount
        self.historicalDailyErrorSecPerDay = historicalDailyErrorSecPerDay
        self.horologyMuseumNote = horologyMuseumNote
    }
}

/// 【职责说明】：汇总超复杂机芯在完整动力储存周期内的 24 点发条/恒力输出扭矩衰减曲线、多级齿轮啮合总效率、等时性振幅跌落率与温漂审计结果。
/// 【设计模式】：机芯能量与等时性求解只读快照（Caliber Torque & Efficiency Report）。
/// 【设计原则】：保持纯不可变结构，供天文台仪表与单元测试直接验证。
public struct CaliberTorqueAndEfficiencyReport: Sendable {
    /// 对应的机芯档案编号
    public let caliberID: String
    /// 单级齿轮啮合平均效率（0.86 .. 0.97）
    public let perStageMeshEfficiency: Double
    /// N 级主传动链累计机械效率（eta^N，0..1）
    public let cumulativeGearTrainEfficiency: Double
    /// 24 采样点全动力储存期归一化有效输出扭矩曲线（0..1）
    public let normalizedTorqueCurve24: [Double]
    /// 24 小时后相对满链状态的扭矩平坦度保持率（%，恒力/重锤可达 > 98%）
    public let twentyFourHourTorqueFlatnessPercent: Double
    /// 满链至 80% 放电区间因扭矩下降引起的预期摆幅跌落（度）
    public let expectedAmplitudeDropDeg: Double
    /// 温度每变化 10°C 对应的综合温漂日差（秒/日）
    public let tenKelvinThermalDriftSecPerDay: Double
    /// 机芯每复杂功能平均零件复杂度比（零件数 / 复杂功能数）
    public let componentsPerComplicationRatio: Double

    /// 构造超复杂机芯扭矩与传动效率报告
    public init(
        caliberID: String,
        perStageMeshEfficiency: Double,
        cumulativeGearTrainEfficiency: Double,
        normalizedTorqueCurve24: [Double],
        twentyFourHourTorqueFlatnessPercent: Double,
        expectedAmplitudeDropDeg: Double,
        tenKelvinThermalDriftSecPerDay: Double,
        componentsPerComplicationRatio: Double
    ) {
        self.caliberID = caliberID
        self.perStageMeshEfficiency = perStageMeshEfficiency
        self.cumulativeGearTrainEfficiency = cumulativeGearTrainEfficiency
        self.normalizedTorqueCurve24 = normalizedTorqueCurve24
        self.twentyFourHourTorqueFlatnessPercent = twentyFourHourTorqueFlatnessPercent
        self.expectedAmplitudeDropDeg = expectedAmplitudeDropDeg
        self.tenKelvinThermalDriftSecPerDay = tenKelvinThermalDriftSecPerDay
        self.componentsPerComplicationRatio = componentsPerComplicationRatio
    }
}

/// 【职责说明】：收录跨越两千年的 24 座历史天文钟与超复杂机芯博物馆级档案（安提基特拉至当代 57260 与 RD#4），提供发条扭矩平坦度、宝塔轮/恒力装置补偿与多级轮系效率求解器。
/// 【设计模式】：超复杂制表博物馆档案与力学求解门面（Grand Complication Encyclopedia Facade）。
/// 【设计原则】：遵循单一职责原则（SRP）与无状态确定性数值求解规范。
public enum GrandComplicationCalibersAndMuseumsAtlas {
    /// 24 件人类钟表与天文机械史巅峰作品全集（CAL-01 .. CAL-24）
    public static let all24MasterworkCalibers: [GrandComplicationCaliberEntry] = [
        GrandComplicationCaliberEntry(
            id: "CAL-01",
            caliberTitle: "Antikythera Astronomical Computer",
            makerAndYear: "Hellenistic Rhodes School, c. 100 BCE",
            powerTopology: .gravityWeightDriven,
            componentCount: 37,
            jewelCount: 0,
            complicationCount: 7,
            oscillationFrequencyHz: 0.1,
            powerReserveHours: 24.0,
            gearMeshStageCount: 9,
            historicalDailyErrorSecPerDay: 45.0,
            horologyMuseumNote: "Bronze epicyclic pin-and-slot differential computing Metonic, Saros, and lunar anomaly cycles."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-02",
            caliberTitle: "Kaifeng Cosmic Water-Clock Tower",
            makerAndYear: "Su Song, Northern Song Dynasty 1088",
            powerTopology: .hydraulicEscapementWheel,
            componentCount: 240,
            jewelCount: 0,
            complicationCount: 6,
            oscillationFrequencyHz: 0.04,
            powerReserveHours: 168.0,
            gearMeshStageCount: 6,
            historicalDailyErrorSecPerDay: 18.0,
            horologyMuseumNote: "Chain-driven armillary sphere regulated by weighted water-bucket celestial balance escapement."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-03",
            caliberTitle: "Diyarbakir Elephant Water Clock",
            makerAndYear: "Ismail al-Jazari, Artuqid Dynasty 1206",
            powerTopology: .hydraulicEscapementWheel,
            componentCount: 165,
            jewelCount: 0,
            complicationCount: 5,
            oscillationFrequencyHz: 0.00055,
            powerReserveHours: 12.0,
            gearMeshStageCount: 4,
            historicalDailyErrorSecPerDay: 60.0,
            horologyMuseumNote: "Perforated sinking bowl automaton combining Greek hydrology with mechanical ball-release chimes."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-04",
            caliberTitle: "Prague Old Town Orloj",
            makerAndYear: "Mikulas of Kadan & Jan Sindel, 1410",
            powerTopology: .gravityWeightDriven,
            componentCount: 420,
            jewelCount: 0,
            complicationCount: 8,
            oscillationFrequencyHz: 0.25,
            powerReserveHours: 48.0,
            gearMeshStageCount: 7,
            historicalDailyErrorSecPerDay: 12.0,
            horologyMuseumNote: "Oldest operating stereographic astrolabe dial displaying Babylonian, Old Czech, and sidereal time."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-05",
            caliberTitle: "Strasbourg Cathedral Third Clock",
            makerAndYear: "Jean-Baptiste Schwilgue, 1842",
            powerTopology: .gravityWeightDriven,
            componentCount: 1850,
            jewelCount: 0,
            complicationCount: 16,
            oscillationFrequencyHz: 0.5,
            powerReserveHours: 192.0,
            gearMeshStageCount: 8,
            historicalDailyErrorSecPerDay: 0.8,
            horologyMuseumNote: "First mechanical computus solving the movable date of Easter and ecclesiastical perpetual calendar."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-06",
            caliberTitle: "H4 Marine Watch No. 1",
            makerAndYear: "John Harrison, London 1759",
            powerTopology: .constantForceRemontoire,
            componentCount: 195,
            jewelCount: 14,
            complicationCount: 3,
            oscillationFrequencyHz: 2.5,
            powerReserveHours: 30.0,
            gearMeshStageCount: 5,
            historicalDailyErrorSecPerDay: 0.06,
            horologyMuseumNote: "Diamond-pallet verge with 7.5-second remontoire and bimetallic strip conquering oceanic longitude."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-07",
            caliberTitle: "Pocket Chronometer No. 36",
            makerAndYear: "John Arnold, London 1778",
            powerTopology: .fuseeAndChain,
            componentCount: 148,
            jewelCount: 15,
            complicationCount: 2,
            oscillationFrequencyHz: 2.5,
            powerReserveHours: 36.0,
            gearMeshStageCount: 4,
            historicalDailyErrorSecPerDay: 0.18,
            horologyMuseumNote: "Introduced gold helical hairspring with inward terminal curves and pivoted detent escapement."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-08",
            caliberTitle: "Box Marine Chronometer No. 506",
            makerAndYear: "Thomas Earnshaw, London 1796",
            powerTopology: .fuseeAndChain,
            componentCount: 162,
            jewelCount: 13,
            complicationCount: 2,
            oscillationFrequencyHz: 2.0,
            powerReserveHours: 56.0,
            gearMeshStageCount: 4,
            historicalDailyErrorSecPerDay: 0.09,
            horologyMuseumNote: "Perfected the spring-detent escapement and cut bimetallic balance adopted by navies for 150 years."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-09",
            caliberTitle: "No. 160 Marie Antoinette",
            makerAndYear: "Abraham-Louis Breguet, Paris 1827",
            powerTopology: .directMainspringBarrel,
            componentCount: 823,
            jewelCount: 42,
            complicationCount: 15,
            oscillationFrequencyHz: 2.5,
            powerReserveHours: 48.0,
            gearMeshStageCount: 6,
            historicalDailyErrorSecPerDay: 2.2,
            horologyMuseumNote: "Rock-crystal dial exposing perpetual calendar, equation of time, minute repeater, and pare-chute."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-10",
            caliberTitle: "Pendule Sympathique No. 128",
            makerAndYear: "Abraham-Louis Breguet, Paris 1808",
            powerTopology: .constantForceRemontoire,
            componentCount: 640,
            jewelCount: 24,
            complicationCount: 9,
            oscillationFrequencyHz: 1.0,
            powerReserveHours: 192.0,
            gearMeshStageCount: 5,
            historicalDailyErrorSecPerDay: 0.35,
            horologyMuseumNote: "Master table clock automatically winding, setting, and regulating a docked pocket watch at midnight."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-11",
            caliberTitle: "Type A Vacuum Observatory Regulator",
            makerAndYear: "Sigmund Riefler, Munich 1893",
            powerTopology: .gravityWeightDriven,
            componentCount: 310,
            jewelCount: 18,
            complicationCount: 4,
            oscillationFrequencyHz: 0.5,
            powerReserveHours: 720.0,
            gearMeshStageCount: 4,
            historicalDailyErrorSecPerDay: 0.01,
            horologyMuseumNote: "Invar pendulum sealed inside a constant-pressure glass cylinder serving as world time standard."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-12",
            caliberTitle: "Leroy 01 Ultra-Complication",
            makerAndYear: "Louis Leroy, Besancon 1900",
            powerTopology: .directMainspringBarrel,
            componentCount: 975,
            jewelCount: 72,
            complicationCount: 24,
            oscillationFrequencyHz: 2.5,
            powerReserveHours: 42.0,
            gearMeshStageCount: 6,
            historicalDailyErrorSecPerDay: 1.9,
            horologyMuseumNote: "Grand Prix winner of the 1900 Paris Exposition uniting sky chart, hygrometer, and 125-city dial."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-13",
            caliberTitle: "Shortt-Synchronome Free Pendulum",
            makerAndYear: "William Hamilton Shortt, London 1921",
            powerTopology: .constantForceRemontoire,
            componentCount: 410,
            jewelCount: 12,
            complicationCount: 3,
            oscillationFrequencyHz: 0.5,
            powerReserveHours: 720.0,
            gearMeshStageCount: 3,
            historicalDailyErrorSecPerDay: 0.002,
            horologyMuseumNote: "Vacuum master pendulum receiving 30-second gravity impulses; first clock more accurate than Earth."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-14",
            caliberTitle: "Henry Graves Jr. Supercomplication",
            makerAndYear: "Patek Philippe, Geneva 1933",
            powerTopology: .directMainspringBarrel,
            componentCount: 920,
            jewelCount: 70,
            complicationCount: 24,
            oscillationFrequencyHz: 2.5,
            powerReserveHours: 44.0,
            gearMeshStageCount: 6,
            historicalDailyErrorSecPerDay: 1.5,
            horologyMuseumNote: "Hand-built masterpiece featuring Westminster chimes and New York celestial chart from Fifth Avenue."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-15",
            caliberTitle: "Space Traveller I Independent",
            makerAndYear: "George Daniels, Isle of Man 1982",
            powerTopology: .directMainspringBarrel,
            componentCount: 448,
            jewelCount: 36,
            complicationCount: 9,
            oscillationFrequencyHz: 2.5,
            powerReserveHours: 40.0,
            gearMeshStageCount: 5,
            historicalDailyErrorSecPerDay: 0.45,
            horologyMuseumNote: "Twin independent co-axial escapements simultaneously displaying mean solar and sidereal time."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-16",
            caliberTitle: "Calibre 89 Sesquicentennial",
            makerAndYear: "Patek Philippe, Geneva 1989",
            powerTopology: .directMainspringBarrel,
            componentCount: 1728,
            jewelCount: 126,
            complicationCount: 33,
            oscillationFrequencyHz: 2.5,
            powerReserveHours: 48.0,
            gearMeshStageCount: 7,
            historicalDailyErrorSecPerDay: 1.1,
            horologyMuseumNote: "Double-faced 1.1 kg pocket complication incorporating secular perpetual calendar and Easter cam."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-17",
            caliberTitle: "Chronometre a Resonance Cal. 1499",
            makerAndYear: "Francois-Paul Journe, Geneva 2000",
            powerTopology: .directMainspringBarrel,
            componentCount: 314,
            jewelCount: 40,
            complicationCount: 4,
            oscillationFrequencyHz: 3.0,
            powerReserveHours: 42.0,
            gearMeshStageCount: 5,
            historicalDailyErrorSecPerDay: 0.30,
            horologyMuseumNote: "Dual free-sprung balances phase-lock via acoustic plate coupling, canceling wrist-shock drift."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-18",
            caliberTitle: "Gyrotourbillon 1 Calibre 177",
            makerAndYear: "Jaeger-LeCoultre, Le Sentier 2004",
            powerTopology: .directMainspringBarrel,
            componentCount: 679,
            jewelCount: 117,
            complicationCount: 7,
            oscillationFrequencyHz: 3.0,
            powerReserveHours: 192.0,
            gearMeshStageCount: 6,
            historicalDailyErrorSecPerDay: 0.40,
            horologyMuseumNote: "Multi-axis spherical aluminum tourbillon cage paired with sapphire-barrel 8-day reserve."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-19",
            caliberTitle: "Quadruple Tourbillon a Differentiel",
            makerAndYear: "Greubel Forsey, La Chaux-de-Fonds 2008",
            powerTopology: .directMainspringBarrel,
            componentCount: 534,
            jewelCount: 63,
            complicationCount: 5,
            oscillationFrequencyHz: 3.0,
            powerReserveHours: 50.0,
            gearMeshStageCount: 6,
            historicalDailyErrorSecPerDay: 0.25,
            horologyMuseumNote: "Spherical differential averages instantaneous rates across two independent 30-degree twin cages."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-20",
            caliberTitle: "Zeitwerk Calibre L043.1",
            makerAndYear: "A. Lange & Sohne, Glashutte 2009",
            powerTopology: .constantForceRemontoire,
            componentCount: 415,
            jewelCount: 68,
            complicationCount: 4,
            oscillationFrequencyHz: 2.5,
            powerReserveHours: 36.0,
            gearMeshStageCount: 5,
            historicalDailyErrorSecPerDay: 0.65,
            horologyMuseumNote: "One-minute remontoire isolates escapement while releasing abrupt impulse to jump three numeral discs."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-21",
            caliberTitle: "Reference 57260 Calibre 3750",
            makerAndYear: "Vacheron Constantin, Geneva 2015",
            powerTopology: .directMainspringBarrel,
            componentCount: 2826,
            jewelCount: 242,
            complicationCount: 57,
            oscillationFrequencyHz: 2.5,
            powerReserveHours: 60.0,
            gearMeshStageCount: 8,
            historicalDailyErrorSecPerDay: 0.90,
            horologyMuseumNote: "Armillary sphere tourbillon, Hebraic perpetual calendar, and double-retrograde rattrapante."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-22",
            caliberTitle: "Code 11.59 Universelle RD#4 Cal. 1000",
            makerAndYear: "Audemars Piguet, Le Brassus 2023",
            powerTopology: .directMainspringBarrel,
            componentCount: 1140,
            jewelCount: 90,
            complicationCount: 40,
            oscillationFrequencyHz: 3.0,
            powerReserveHours: 64.0,
            gearMeshStageCount: 7,
            historicalDailyErrorSecPerDay: 0.75,
            horologyMuseumNote: "Supersonnerie soundboard caseback paired with split-seconds flyback and grand sonnerie."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-23",
            caliberTitle: "DB28 Kind of Blue Resonance",
            makerAndYear: "De Bethune, L'Auberson 2016",
            powerTopology: .directMainspringBarrel,
            componentCount: 298,
            jewelCount: 39,
            complicationCount: 4,
            oscillationFrequencyHz: 4.0,
            powerReserveHours: 144.0,
            gearMeshStageCount: 5,
            historicalDailyErrorSecPerDay: 0.35,
            horologyMuseumNote: "Self-regulating twin barrel and flat terminal-curve hairspring feeding blued titanium balance."
        ),
        GrandComplicationCaliberEntry(
            id: "CAL-24",
            caliberTitle: "Freak Dual-Direct Silicon Carrousel",
            makerAndYear: "Ulysse Nardin, Le Locle 2001",
            powerTopology: .directMainspringBarrel,
            componentCount: 215,
            jewelCount: 32,
            complicationCount: 3,
            oscillationFrequencyHz: 3.0,
            powerReserveHours: 168.0,
            gearMeshStageCount: 5,
            historicalDailyErrorSecPerDay: 0.55,
            horologyMuseumNote: "Oil-free dual-direct silicon impulse wheels rotating as the minute hand in a 7-day carrousel."
        )
    ]

    /// 求解指定超复杂机芯在完整动力储存周期内的扭矩曲线、N 级齿轮效率乘积与等时性振幅跌落评估
    public static func analyzeCaliberTorqueAndEfficiency(
        entry: GrandComplicationCaliberEntry,
        ambientTemperatureDeltaK: Double = 10.0
    ) -> CaliberTorqueAndEfficiencyReport {
        // 单级齿轮啮合效率：现代红宝石轴承 + 摆线齿形约 0.945，古代手工青铜轮约 0.885
        let stageEff: Double = (entry.jewelCount >= 12) ? 0.945 : 0.892
        let stages = max(1, entry.gearMeshStageCount)
        let totalEff = pow(stageEff, Double(stages))

        // 生成 24 点全动力储存期（0% -> 100% 放电）有效扭矩曲线
        var curve24: [Double] = []
        curve24.reserveCapacity(24)
        for i in 0..<24 {
            let u = Double(i) / 23.0  // 0.0 = 满链, 1.0 = 放空
            let torque: Double
            switch entry.powerTopology {
            case .gravityWeightDriven, .hydraulicEscapementWheel:
                torque = 0.995 - 0.006 * u
            case .constantForceRemontoire:
                // 恒力装置在前 92% 行程保持近乎绝对平坦，仅末端跌落
                torque = (u < 0.92) ? (0.992 - 0.008 * u) : max(0.75, 0.985 - 2.4 * (u - 0.92))
            case .fuseeAndChain:
                // 宝塔轮补偿将发条落差压缩至 < 4%
                torque = 0.985 - 0.035 * pow(u, 1.6)
            case .directMainspringBarrel:
                // 经典 S 形发条曲线：初段满链略高、中段平缓、尾段（> 78%）迅速滑落
                let initialBoost = 0.09 * exp(-8.0 * u)
                let tailDrop = 0.34 * pow(max(0.0, u - 0.72) / 0.28, 2.1)
                torque = max(0.42, 0.91 + initialBoost - 0.11 * u - tailDrop)
            }
            curve24.append(torque)
        }

        // 计算 24 小时节点在总动储中的相对位置并取扭矩平坦保持率
        let idx24h = min(23, max(1, Int((24.0 / max(12.0, entry.powerReserveHours)) * 23.0)))
        let flatness24h = (curve24[idx24h] / max(0.1, curve24[0])) * 100.0

        // 满链至 80% 放电处（index 18）因扭矩下降导致的摆轮稳态振幅跌落（度）
        let torqueRatio80 = curve24[18] / max(0.1, curve24[0])
        let ampDropDeg = max(0.5, 290.0 * (1.0 - sqrt(max(0.2, torqueRatio80))))

        // 温漂评估（每 10 K 温差）：Invar/硅游丝与双金属补偿摆轮显著优于早期黄铜摆轮
        let baseThermalCoeff: Double
        if entry.historicalDailyErrorSecPerDay < 0.05 {
            baseThermalCoeff = 0.015
        } else if entry.jewelCount >= 30 {
            baseThermalCoeff = 0.22
        } else {
            baseThermalCoeff = 1.85
        }
        let drift10K = baseThermalCoeff * abs(ambientTemperatureDeltaK) / 10.0
        let compRatio = Double(entry.componentCount) / Double(max(1, entry.complicationCount))

        return CaliberTorqueAndEfficiencyReport(
            caliberID: entry.id,
            perStageMeshEfficiency: stageEff,
            cumulativeGearTrainEfficiency: totalEff,
            normalizedTorqueCurve24: curve24,
            twentyFourHourTorqueFlatnessPercent: flatness24h,
            expectedAmplitudeDropDeg: ampDropDeg,
            tenKelvinThermalDriftSecPerDay: drift10K,
            componentsPerComplicationRatio: compRatio
        )
    }
}
