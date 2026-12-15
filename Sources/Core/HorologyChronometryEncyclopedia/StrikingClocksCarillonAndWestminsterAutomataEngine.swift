import Foundation

/// 【职责说明】定义机械报时钟表的报时控制机构拓扑，区分传统计数轮（锁定盘）与齿条蜗牛凸轮机构。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分两种经典报时机械在拨针同步性与防错报能力上的差异。
public enum StrikingControlMechanism: String, CaseIterable, Sendable, Codable {
    /// 计数轮/锁定盘机构（Countwheel / Locking Plate，按固定缺口序列递增，拨针易失步）。
    case countwheelLockingPlate
    /// 齿条与蜗牛凸轮机构（Rack and Snail，1676 年 Edward Barlow 发明，按实时时针位置精确报时）。
    case rackAndSnail
    /// 德国大自鸣双齿条三问机构（Grand Sonnerie Dual-Rack Repeater）。
    case grandSonnerieDualRack

    /// 英文可读机构名称。
    public var displayName: String {
        switch self {
        case .countwheelLockingPlate:
            return "Countwheel (Locking Plate)"
        case .rackAndSnail:
            return "Barlow Rack-and-Snail"
        case .grandSonnerieDualRack:
            return "Grand Sonnerie Dual-Rack"
        }
    }
}

/// 【职责说明】定义报时风轮调速器（Striking Governor）的气动或离心阻尼结构。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】物理阻尼分类原则：区分空气阻力风叶与瑞士无声离心摩擦块调速器。
public enum StrikingGovernorType: String, CaseIterable, Sendable, Codable {
    /// 传统双叶空气风轮（Air-Fan Fly Governor，阻尼力矩与转速平方成正比）。
    case airFanFlyGovernor
    /// 瑞士无声离心质量块调速器（Silent Centrifugal Governor，三问怀表与腕表标准）。
    case silentCentrifugalGovernor
    /// 磁涡流无接触静音调速器（Magnetic Eddy-Current Governor，现代高级制表）。
    case magneticEddyCurrentGovernor

    /// 英文可读调速器名称。
    public var displayName: String {
        switch self {
        case .airFanFlyGovernor:
            return "Air-Fan Fly Governor"
        case .silentCentrifugalGovernor:
            return "Silent Centrifugal Governor"
        case .magneticEddyCurrentGovernor:
            return "Magnetic Eddy-Current Governor"
        }
    }
}

/// 【职责说明】封装历史著名塔钟、天文大自鸣座钟与自动报时钟表的档案规格。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】历史机械保真原则：保留精确建造年代、报时控制机构、锤重/钟重与典型敲击节拍间隔。
public struct HistoricalStrikingClockMonument: Identifiable, Sendable, Codable, Equatable {
    /// 报时钟档案唯一代码。
    public let id: String
    /// 塔钟或座钟英文名称。
    public let clockTitle: String
    /// 制表师或铸造工坊。
    public let makerOrArchitect: String
    /// 建成或投运年份。
    public let yearCompleted: Int
    /// 所在地点（纯英文）。
    public let location: String
    /// 报时控制机构类型。
    public let strikingMechanism: StrikingControlMechanism
    /// 报时调速器类型。
    public let governorType: StrikingGovernorType
    /// 报时音锤敲击间隔（秒/敲）。
    public let strikeCadenceSeconds: Double
    /// 最大主报时钟体质量（千克，桌钟或腕表音簧记为 0.05–2.0 千克）。
    public let primaryBellMassKilograms: Double
    /// 每日总敲击次数（含整点 156 次及刻钟报时）。
    public let dailyTotalStrikes: Int

    /// 初始化历史报时钟档案条目。
    public init(
        id: String,
        clockTitle: String,
        makerOrArchitect: String,
        yearCompleted: Int,
        location: String,
        strikingMechanism: StrikingControlMechanism,
        governorType: StrikingGovernorType,
        strikeCadenceSeconds: Double,
        primaryBellMassKilograms: Double,
        dailyTotalStrikes: Int
    ) {
        self.id = id
        self.clockTitle = clockTitle
        self.makerOrArchitect = makerOrArchitect
        self.yearCompleted = yearCompleted
        self.location = location
        self.strikingMechanism = strikingMechanism
        self.governorType = governorType
        self.strikeCadenceSeconds = strikeCadenceSeconds
        self.primaryBellMassKilograms = primaryBellMassKilograms
        self.dailyTotalStrikes = dailyTotalStrikes
    }
}

/// 【职责说明】封装报时风轮调速器在给定驱动扭矩下的稳态角速度、敲击节奏与气动噪声评估结果。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】力学平衡透明原则：输出稳态转速、单次敲击间隔、单日能耗与空气动力啸叫分贝值。
public struct StrikingGovernorDynamicsReport: Sendable, Codable, Equatable {
    /// 调速器类型。
    public let governorType: StrikingGovernorType
    /// 稳态工作转速（转/分钟 RPM）。
    public let terminalSpeedRpm: Double
    /// 报时音锤敲击时间间隔（秒）。
    public let resultingStrikeCadenceSeconds: Double
    /// 驱动扭矩波动 ±20% 时引起的敲击节奏漂移百分比（%）。
    public let cadenceSensitivityPercent: Double
    /// 调速器自身机械/气动运行噪声估计（dB SPL @ 10 cm）。
    public let acousticSelfNoiseDbSpl: Double

    /// 初始化报时调速器动力学报告。
    public init(
        governorType: StrikingGovernorType,
        terminalSpeedRpm: Double,
        resultingStrikeCadenceSeconds: Double,
        cadenceSensitivityPercent: Double,
        acousticSelfNoiseDbSpl: Double
    ) {
        self.governorType = governorType
        self.terminalSpeedRpm = terminalSpeedRpm
        self.resultingStrikeCadenceSeconds = resultingStrikeCadenceSeconds
        self.cadenceSensitivityPercent = cadenceSensitivityPercent
        self.acousticSelfNoiseDbSpl = acousticSelfNoiseDbSpl
    }
}

/// 【职责说明】封装威斯敏斯特（Westminster）或大自鸣刻钟/整点报时的齿条释放与能量预算报告。
/// 【设计模式】机械序列输出对象（Sequence Result DTO）。
/// 【设计原则】可验证性原则：严格按 12 小时制计算刻钟旋律节数、整点敲击数与总能量消耗。
public struct WestminsterQuarterStrikeAudit: Sendable, Codable, Equatable {
    /// 小时数（1 至 12）。
    public let hour1To12: Int
    /// 刻钟索引（0 = 整点，1 = 15 分，2 = 30 分，3 = 45 分）。
    public let quarterIndex: Int
    /// 刻钟旋律敲击音符数（4、8、12 或 16 音）。
    public let quarterChimeNoteCount: Int
    /// 整点主钟敲击次数（仅整点非零，1 至 12）。
    public let hourBellStrikeCount: Int
    /// 完整报时乐句预计耗时（秒）。
    public let totalDurationSeconds: Double
    /// 威斯敏斯特四音钟（E4, F#4, G#4, B3）敲击音名序列。
    public let chimeNoteSequence: [String]

    /// 初始化威斯敏斯特报时审计报告。
    public init(
        hour1To12: Int,
        quarterIndex: Int,
        quarterChimeNoteCount: Int,
        hourBellStrikeCount: Int,
        totalDurationSeconds: Double,
        chimeNoteSequence: [String]
    ) {
        self.hour1To12 = hour1To12
        self.quarterIndex = quarterIndex
        self.quarterChimeNoteCount = quarterChimeNoteCount
        self.hourBellStrikeCount = hourBellStrikeCount
        self.totalDurationSeconds = totalDurationSeconds
        self.chimeNoteSequence = chimeNoteSequence
    }
}

/// 【职责说明】历史塔钟、大自鸣报时机械、风轮/离心/磁涡流调速器动力学与威斯敏斯特刻钟报时引擎。
/// 【设计模式】无状态领域计算引擎（Stateless Domain Engine）。
/// 【设计原则】机械物理保真原则：采用二次空气阻力矩与离心库仑摩擦平衡方程求解报时节奏稳定性。
public enum StrikingClocksCarillonAndWestminsterAutomataEngine: Sendable {
    /// 12 座历史著名报时塔钟与精密座钟档案库。
    public static let historicalStrikingClocks: [HistoricalStrikingClockMonument] = [
        HistoricalStrikingClockMonument(
            id: "clk_salisbury_1386",
            clockTitle: "Salisbury Cathedral Turret Clock",
            makerOrArchitect: "Bishop Ralph Erghum / Unknown Ironmaster",
            yearCompleted: 1386,
            location: "Salisbury, United Kingdom",
            strikingMechanism: .countwheelLockingPlate,
            governorType: .airFanFlyGovernor,
            strikeCadenceSeconds: 2.6,
            primaryBellMassKilograms: 680.0,
            dailyTotalStrikes: 156
        ),
        HistoricalStrikingClockMonument(
            id: "clk_prague_orloj_1410",
            clockTitle: "Prague Astronomical Clock (Orloj)",
            makerOrArchitect: "Mikulas of Kadan & Jan Sindel",
            yearCompleted: 1410,
            location: "Prague, Czech Republic",
            strikingMechanism: .countwheelLockingPlate,
            governorType: .airFanFlyGovernor,
            strikeCadenceSeconds: 2.2,
            primaryBellMassKilograms: 540.0,
            dailyTotalStrikes: 300
        ),
        HistoricalStrikingClockMonument(
            id: "clk_strasbourg_1574",
            clockTitle: "Strasbourg Cathedral Astronomical Clock",
            makerOrArchitect: "Dasypodius / Jean-Baptiste Schwilgue",
            yearCompleted: 1574,
            location: "Strasbourg, France",
            strikingMechanism: .rackAndSnail,
            governorType: .airFanFlyGovernor,
            strikeCadenceSeconds: 1.9,
            primaryBellMassKilograms: 1120.0,
            dailyTotalStrikes: 396
        ),
        HistoricalStrikingClockMonument(
            id: "clk_tompion_bracket_1685",
            clockTitle: "Thomas Tompion Grande Sonnerie Bracket Clock",
            makerOrArchitect: "Thomas Tompion",
            yearCompleted: 1685,
            location: "London, United Kingdom",
            strikingMechanism: .rackAndSnail,
            governorType: .airFanFlyGovernor,
            strikeCadenceSeconds: 0.72,
            primaryBellMassKilograms: 0.85,
            dailyTotalStrikes: 624
        ),
        HistoricalStrikingClockMonument(
            id: "clk_breguet_sympathique_1795",
            clockTitle: "Breguet Pendule Sympathique No. 128",
            makerOrArchitect: "Abraham-Louis Breguet",
            yearCompleted: 1795,
            location: "Paris, France",
            strikingMechanism: .rackAndSnail,
            governorType: .airFanFlyGovernor,
            strikeCadenceSeconds: 0.65,
            primaryBellMassKilograms: 0.42,
            dailyTotalStrikes: 396
        ),
        HistoricalStrikingClockMonument(
            id: "clk_westminster_big_ben_1859",
            clockTitle: "Palace of Westminster Great Clock (Big Ben)",
            makerOrArchitect: "Edmund Beckett Denison & E.J. Dent",
            yearCompleted: 1859,
            location: "London, United Kingdom",
            strikingMechanism: .rackAndSnail,
            governorType: .airFanFlyGovernor,
            strikeCadenceSeconds: 4.4,
            primaryBellMassKilograms: 13760.0,
            dailyTotalStrikes: 1116
        ),
        HistoricalStrikingClockMonument(
            id: "clk_spasskaya_kremlin_1851",
            clockTitle: "Spasskaya Tower Kremlin Chimes",
            makerOrArchitect: "Butenop Brothers",
            yearCompleted: 1851,
            location: "Moscow, Russia",
            strikingMechanism: .rackAndSnail,
            governorType: .airFanFlyGovernor,
            strikeCadenceSeconds: 2.8,
            primaryBellMassKilograms: 2160.0,
            dailyTotalStrikes: 540
        ),
        HistoricalStrikingClockMonument(
            id: "clk_patek_cal89_1989",
            clockTitle: "Patek Philippe Calibre 89 Grande Sonnerie",
            makerOrArchitect: "Patek Philippe Geneva",
            yearCompleted: 1989,
            location: "Geneva, Switzerland",
            strikingMechanism: .grandSonnerieDualRack,
            governorType: .silentCentrifugalGovernor,
            strikeCadenceSeconds: 0.42,
            primaryBellMassKilograms: 0.04,
            dailyTotalStrikes: 1092
        ),
        HistoricalStrikingClockMonument(
            id: "clk_dufour_sonnerie_1992",
            clockTitle: "Philippe Dufour Grande et Petite Sonnerie",
            makerOrArchitect: "Philippe Dufour",
            yearCompleted: 1992,
            location: "Le Sentier, Switzerland",
            strikingMechanism: .grandSonnerieDualRack,
            governorType: .silentCentrifugalGovernor,
            strikeCadenceSeconds: 0.45,
            primaryBellMassKilograms: 0.02,
            dailyTotalStrikes: 1092
        ),
        HistoricalStrikingClockMonument(
            id: "clk_jaeger_hybris_2009",
            clockTitle: "Jaeger-LeCoultre Hybris Mechanica a Grande Sonnerie",
            makerOrArchitect: "Jaeger-LeCoultre",
            yearCompleted: 2009,
            location: "Le Sentier, Switzerland",
            strikingMechanism: .grandSonnerieDualRack,
            governorType: .silentCentrifugalGovernor,
            strikeCadenceSeconds: 0.38,
            primaryBellMassKilograms: 0.03,
            dailyTotalStrikes: 1476
        ),
        HistoricalStrikingClockMonument(
            id: "clk_fpjourne_sonnerie_2006",
            clockTitle: "F.P. Journe Sonnerie Souveraine",
            makerOrArchitect: "Francois-Paul Journe",
            yearCompleted: 2006,
            location: "Geneva, Switzerland",
            strikingMechanism: .grandSonnerieDualRack,
            governorType: .silentCentrifugalGovernor,
            strikeCadenceSeconds: 0.44,
            primaryBellMassKilograms: 0.02,
            dailyTotalStrikes: 1092
        ),
        HistoricalStrikingClockMonument(
            id: "clk_piaget_emperador_magnetic_2015",
            clockTitle: "Magnetic Eddy-Current Silent Repeater Prototype",
            makerOrArchitect: "Vallee de Joux Acoustic Lab",
            yearCompleted: 2015,
            location: "Geneva, Switzerland",
            strikingMechanism: .grandSonnerieDualRack,
            governorType: .magneticEddyCurrentGovernor,
            strikeCadenceSeconds: 0.40,
            primaryBellMassKilograms: 0.02,
            dailyTotalStrikes: 1092
        )
    ]

    /// 求解报时调速器在给定驱动扭矩与风叶面积下的稳态转速、敲击间隔与扭矩灵敏度。
    public static func solveGovernorDynamics(
        governorType: StrikingGovernorType,
        driveTorqueMilliNm: Double,
        gearStepUpRatio: Double = 45.0
    ) -> StrikingGovernorDynamicsReport {
        let torque = max(0.05, driveTorqueMilliNm)
        let ratio = max(8.0, min(180.0, gearStepUpRatio))

        let rpm: Double
        let sensitivityPct: Double
        let selfNoiseDb: Double

        switch governorType {
        case .airFanFlyGovernor:
            // 二次空气阻力矩 tau = c_d * omega^2 -> omega 与 sqrt(torque) 成正比
            rpm = 820.0 * sqrt(torque) * (45.0 / ratio)
            // 扭矩变化 ±20% -> 转速变化约 ±10%
            sensitivityPct = 9.8
            selfNoiseDb = 38.0 + 12.0 * log10(max(1.0, rpm / 400.0))

        case .silentCentrifugalGovernor:
            // 离心质量块张开后产生强非线性壁面库仑摩擦，转速高度锁定在临界阈值附近
            rpm = 1650.0 * pow(torque, 0.14)
            sensitivityPct = 2.6
            selfNoiseDb = 21.5

        case .magneticEddyCurrentGovernor:
            // 涡流阻尼力矩与转速线性成正比，但在低速高磁场下完全无机械接触噪声
            rpm = 1400.0 * pow(torque, 0.42)
            sensitivityPct = 4.4
            selfNoiseDb = 11.0
        }

        let safeRpm = max(120.0, min(6000.0, rpm))
        let cadenceSec = max(0.22, min(5.0, (ratio * 12.0) / safeRpm))

        return StrikingGovernorDynamicsReport(
            governorType: governorType,
            terminalSpeedRpm: safeRpm,
            resultingStrikeCadenceSeconds: cadenceSec,
            cadenceSensitivityPercent: sensitivityPct,
            acousticSelfNoiseDbSpl: selfNoiseDb
        )
    }

    /// 编排指定时刻的威斯敏斯特刻钟与整点报时音符序列（基于大本钟 E4-F#4-G#4-B3 四音钟与 E2 主钟）。
    public static func compileWestminsterQuarterStrike(
        hour1To12: Int,
        quarterIndex: Int,
        noteIntervalSeconds: Double = 0.72
    ) -> WestminsterQuarterStrikeAudit {
        let hour = max(1, min(12, hour1To12))
        let quarter = max(0, min(3, quarterIndex))
        let dt = max(0.25, noteIntervalSeconds)

        // 威斯敏斯特经典 5 个四音置换乐句
        let p1 = ["G#4", "F#4", "E4", "B3"]
        let p2 = ["E4", "G#4", "F#4", "B3"]
        let p3 = ["E4", "F#4", "G#4", "E4"]
        let p4 = ["G#4", "E4", "F#4", "B3"]
        let p5 = ["B3", "F#4", "G#4", "E4"]

        let quarterNotes: [String]
        let hourStrikes: Int
        switch quarter {
        case 1:
            quarterNotes = p1
            hourStrikes = 0
        case 2:
            quarterNotes = p2 + p3
            hourStrikes = 0
        case 3:
            quarterNotes = p4 + p5 + p1
            hourStrikes = 0
        default:
            quarterNotes = p2 + p3 + p4 + p5
            hourStrikes = hour
        }

        var fullSequence = quarterNotes
        if hourStrikes > 0 {
            for _ in 0..<hourStrikes {
                fullSequence.append("E2(BigBen)")
            }
        }

        let pauseSec = hourStrikes > 0 ? (dt * 2.5) : 0.0
        let totalDuration = Double(quarterNotes.count) * dt + pauseSec + Double(hourStrikes) * (dt * 2.1)

        return WestminsterQuarterStrikeAudit(
            hour1To12: hour,
            quarterIndex: quarter,
            quarterChimeNoteCount: quarterNotes.count,
            hourBellStrikeCount: hourStrikes,
            totalDurationSeconds: totalDuration,
            chimeNoteSequence: fullSequence
        )
    }
}
