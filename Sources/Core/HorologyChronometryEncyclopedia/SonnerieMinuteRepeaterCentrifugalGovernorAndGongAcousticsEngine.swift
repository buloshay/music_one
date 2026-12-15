import Foundation

/// 报时表音簧几何构型枚举，区分标准单圈音簧、大教堂双圈音簧与蓝宝石水晶一体音簧。
/// 【职责说明】定义不同音簧构型的有效展开长度倍率、基频音区、余韵衰减时间（RT60）及阻尼品质因数。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】单一职责原则（SRP），封装打簧表声学共振元件参数。
public enum RepeaterGongArchitecture: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 标准单圈淬火钢丝音簧（约 0.9 圈绕机芯外缘）。
    case standardSteelWire = "STANDARD_STEEL_WIRE"
    /// 大教堂双圈音簧（Cathedral Gong，约 1.85 圈双层绕行，低频更浑厚、余韵更长）。
    case cathedralDoubleTurn = "CATHEDRAL_DOUBLE_TURN"
    /// 蓝宝石表镜耦合一体音簧（如 Cristallin / Monobloc 方案，高频辐射效率极高）。
    case sapphireCoupledMonobloc = "SAPPHIRE_COUPLED_MONOBLOC"

    /// 返回用户界面可读英文名称。
    public var displayName: String {
        switch self {
        case .standardSteelWire: return "Standard Single-Turn Steel Gong"
        case .cathedralDoubleTurn: return "Cathedral Double-Turn Gong"
        case .sapphireCoupledMonobloc: return "Sapphire-Coupled Monobloc Gong"
        }
    }

    /// 返回音簧有效弯曲长度倍率（以标准单圈为 1.0）。
    public var effectiveLengthMultiplier: Double {
        switch self {
        case .standardSteelWire: return 1.00
        case .cathedralDoubleTurn: return 1.88
        case .sapphireCoupledMonobloc: return 1.12
        }
    }

    /// 返回典型表壳内声学衰减常数（秒）。
    public var nominalDecaySeconds: Double {
        switch self {
        case .standardSteelWire: return 0.72
        case .cathedralDoubleTurn: return 1.45
        case .sapphireCoupledMonobloc: return 1.18
        }
    }
}

/// 三问表打簧单次击锤事件结构体。
/// 【职责说明】记录每一次音锤敲击的时间戳、声部（小时低音、刻钟双音、分钟高音）与目标基频。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），可直接驱动声音合成器或时间轴波形可视化。
public struct MinuteRepeaterStrikeEvent: Sendable, Equatable, Hashable {
    /// 相对报时滑杆启动时刻的精确触发时间（秒）。
    public let timestampSeconds: Double
    /// 敲击声部标识（"Hour", "Quarter-High", "Quarter-Low", "Minute"）。
    public let strikeCategory: String
    /// 触发音簧的基频（Hz）。
    public let gongFrequencyHz: Double
    /// 音锤敲击相对力度（0.0...1.0）。
    public let hammerVelocity: Double

    /// 初始化单次击锤事件。
    public init(
        timestampSeconds: Double,
        strikeCategory: String,
        gongFrequencyHz: Double,
        hammerVelocity: Double
    ) {
        self.timestampSeconds = timestampSeconds
        self.strikeCategory = strikeCategory
        self.gongFrequencyHz = gongFrequencyHz
        self.hammerVelocity = hammerVelocity
    }
}

/// 三问表报时序列编译报告结构体。
/// 【职责说明】汇总特定时刻的小时数、刻钟数、剩余分钟数、总击锤数、是否触发零刻钟静默间隙消除及完整击锤时间表。
/// 【设计模式】数据传输对象（DTO）。
/// 【设计原则】接口隔离原则（ISP），为机械动画、音频回放与机构审计提供统一序列视图。
public struct MinuteRepeaterSequenceReport: Sendable, Equatable {
    /// 12 小时制报时小时数（1...12）。
    public let hourCount: Int
    /// 刻钟敲击对数（0...3）。
    public let quarterPairCount: Int
    /// 余下分钟敲击数（0...14）。
    public let minuteCount: Int
    /// 总单锤敲击次数（`hourCount + 2 * quarterPairCount + minuteCount`）。
    public let totalHammerStrikes: Int
    /// 完整报时耗时（秒）。
    public let totalChimeDurationSeconds: Double
    /// 当 `quarterPairCount == 0` 且 `minuteCount > 0` 时，是否因传统齿条导致静默停顿（现代静音消除机构可缩减此间隙）。
    public let hasZeroQuarterSilentGap: Bool
    /// 按时间升序排列的全部击锤事件列表。
    public let strikeEvents: [MinuteRepeaterStrikeEvent]

    /// 初始化三问表报时序列编译报告。
    public init(
        hourCount: Int,
        quarterPairCount: Int,
        minuteCount: Int,
        totalHammerStrikes: Int,
        totalChimeDurationSeconds: Double,
        hasZeroQuarterSilentGap: Bool,
        strikeEvents: [MinuteRepeaterStrikeEvent]
    ) {
        self.hourCount = hourCount
        self.quarterPairCount = quarterPairCount
        self.minuteCount = minuteCount
        self.totalHammerStrikes = totalHammerStrikes
        self.totalChimeDurationSeconds = totalChimeDurationSeconds
        self.hasZeroQuarterSilentGap = hasZeroQuarterSilentGap
        self.strikeEvents = strikeEvents
    }
}

/// 离心静默调速器力学平衡评估结构体。
/// 【职责说明】计算三问表打簧轮系离心调速器在不同主发条力矩下的稳态转速、飞重张开角、制动摩擦力矩与噪声本底（dBA）。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），将传统擒纵调速器与离心飞重调速器的声学优劣量化对比。
public struct CentrifugalGovernorAudit: Sendable, Equatable {
    /// 稳态飞重旋转角速度（转/分钟 RPM）。
    public let steadyStateRpm: Double
    /// 离心飞重径向张开偏移量（微米）。
    public let flyweightExpansionMicrons: Double
    /// 相对标称目标节拍的转速波动率（%）。
    public let speedRegulationErrorPercent: Double
    /// 距离表壳 10 cm 处测得的调速器机械运行本底噪声（dBA）。
    public let mechanicalNoiseFloorDba: Double

    /// 初始化离心调速器评估结构体。
    public init(
        steadyStateRpm: Double,
        flyweightExpansionMicrons: Double,
        speedRegulationErrorPercent: Double,
        mechanicalNoiseFloorDba: Double
    ) {
        self.steadyStateRpm = steadyStateRpm
        self.flyweightExpansionMicrons = flyweightExpansionMicrons
        self.speedRegulationErrorPercent = speedRegulationErrorPercent
        self.mechanicalNoiseFloorDba = mechanicalNoiseFloorDba
    }
}

/// 三问表打簧编排、音簧欧拉-伯努利模态与离心调速器物理引擎。
/// 【职责说明】实现标准 12 小时三问报时编码（含 12:59 最长 32 锤验证与零刻钟静音间隙抑制）、音簧悬臂梁固有频率与调音音程计算、以及离心静默调速器稳态转速与声噪评估。
/// 【设计模式】无状态纯函数钟表声学引擎（Stateless Horological Acoustics Engine）。
/// 【设计原则】纯函数与严格并发安全原则（Sendable），逻辑清晰无副作用。
public enum SonnerieMinuteRepeaterCentrifugalGovernorAndGongAcousticsEngine: Sendable {
    /// 为任意给定时刻编译完整的三问表打簧击锤序列。
    /// - Parameters:
    ///   - hour24: 24 小时制小时（0...23，内部自动折算为 1...12）。
    ///   - minute: 分钟（0...59）。
    ///   - hourGongHz: 低音小时音簧基频（Hz，默认约 2150 Hz 经典黄金表壳调音）。
    ///   - minuteGongHz: 高音分钟音簧基频（Hz，默认约 2710 Hz，构成大三度音程）。
    ///   - beatIntervalSeconds: 单次击锤标准节拍间隔（秒，典型 0.42–0.50 s）。
    ///   - suppressSilentQuarterGap: 是否启用现代零刻钟静默间隙消除机构（Silent-Pause Eliminator）。
    /// - Returns: `MinuteRepeaterSequenceReport` 完整报时序列。
    public static func compileMinuteRepeaterSequence(
        hour24: Int,
        minute: Int,
        hourGongHz: Double = 2150.0,
        minuteGongHz: Double = 2710.0,
        beatIntervalSeconds: Double = 0.46,
        suppressSilentQuarterGap: Bool = true
    ) -> MinuteRepeaterSequenceReport {
        let clampedHour24 = ((hour24 % 24) + 24) % 24
        let hour12 = (clampedHour24 % 12 == 0) ? 12 : (clampedHour24 % 12)
        let clampedMin = max(0, min(59, minute))
        let quarters = clampedMin / 15
        let remMinutes = clampedMin % 15
        let beat = max(0.25, min(0.85, beatIntervalSeconds))

        var events: [MinuteRepeaterStrikeEvent] = []
        var cursor = 0.0

        // 1. 小时低音连击
        for _ in 0..<hour12 {
            events.append(
                MinuteRepeaterStrikeEvent(
                    timestampSeconds: cursor,
                    strikeCategory: "Hour",
                    gongFrequencyHz: hourGongHz,
                    hammerVelocity: 0.95
                )
            )
            cursor += beat
        }

        // 2. 刻钟双音（高音-低音 ding-dong 快速双击）
        let hasSilentGap = (quarters == 0 && remMinutes > 0 && !suppressSilentQuarterGap)
        if quarters > 0 {
            cursor += beat * 0.65
            for _ in 0..<quarters {
                events.append(
                    MinuteRepeaterStrikeEvent(
                        timestampSeconds: cursor,
                        strikeCategory: "Quarter-High",
                        gongFrequencyHz: minuteGongHz,
                        hammerVelocity: 0.90
                    )
                )
                events.append(
                    MinuteRepeaterStrikeEvent(
                        timestampSeconds: cursor + beat * 0.42,
                        strikeCategory: "Quarter-Low",
                        gongFrequencyHz: hourGongHz,
                        hammerVelocity: 0.92
                    )
                )
                cursor += beat * 1.35
            }
        } else if hasSilentGap {
            // 传统三问齿条未消除空转间隙时约产生 1.8 秒静默停顿
            cursor += beat * 3.8
        }

        // 3. 剩余分钟高音连击
        if remMinutes > 0 {
            cursor += beat * 0.55
            for _ in 0..<remMinutes {
                events.append(
                    MinuteRepeaterStrikeEvent(
                        timestampSeconds: cursor,
                        strikeCategory: "Minute",
                        gongFrequencyHz: minuteGongHz,
                        hammerVelocity: 0.88
                    )
                )
                cursor += beat
            }
        }

        let totalDuration = (events.last?.timestampSeconds ?? 0.0) + beat
        return MinuteRepeaterSequenceReport(
            hourCount: hour12,
            quarterPairCount: quarters,
            minuteCount: remMinutes,
            totalHammerStrikes: events.count,
            totalChimeDurationSeconds: totalDuration,
            hasZeroQuarterSilentGap: hasSilentGap,
            strikeEvents: events
        )
    }

    /// 基于欧拉-伯努利圆截面悬臂梁弯曲振动方程估算淬火钢音簧前三阶固有模态频率（Hz）。
    /// - Parameters:
    ///   - architecture: 音簧几何构型（标准单圈 / 大教堂双圈 / 蓝宝石一体）。
    ///   - wireDiameterMm: 音簧钢丝截径（毫米，典型 0.55–0.75 mm）。
    ///   - baseLengthMm: 单圈基准自由悬臂长度（毫米，典型 78–92 mm）。
    /// - Returns: 前三阶固有模态频率数组 `[f1, f2, f3]`（Hz）。
    public static func evaluateGongCantileverModalFrequencies(
        architecture: RepeaterGongArchitecture,
        wireDiameterMm: Double = 0.62,
        baseLengthMm: Double = 84.0
    ) -> [Double] {
        // 高碳淬火音簧钢：E ≈ 210 GPa，rho ≈ 7850 kg/m^3
        let youngsModulus = 210.0e9
        let density = 7850.0
        let dMeters = max(0.3, wireDiameterMm) * 1e-3
        let radiusOfGyration = dMeters * 0.25 // 圆截面回转半径 r_g = d / 4
        let lengthMeters = max(0.03, (baseLengthMm * architecture.effectiveLengthMultiplier) * 1e-3)

        // 悬臂梁前三个特征根 beta_n * L = 1.8751, 4.6941, 7.8548；高阶弯曲模态主导听感基频（通常第 3/4 弯曲模态落入 2–4 kHz）
        let betaLValues = [4.6941, 7.8548, 10.9955]
        let waveFactor = sqrt(youngsModulus / density) * radiusOfGyration / (2.0 * Double.pi * lengthMeters * lengthMeters)
        return betaLValues.map { bl in
            (bl * bl) * waveFactor
        }
    }

    /// 评估离心静默调速器与传统锚式擒纵调速器在不同打簧主发条力矩下的稳态转速与运行噪声。
    /// - Parameters:
    ///   - barrelTorqueFactor: 打簧主发条剩余力矩比例（0.5 = 末端衰减，1.0 = 满链标称，1.2 = 刚拉满滑杆）。
    ///   - isCentrifugalSilentGovernor: `true` 为现代离心飞重静默调速器；`false` 为古董锚式擒纵调速器。
    /// - Returns: `CentrifugalGovernorAudit` 调速稳态报告。
    public static func evaluateStrikeGovernorRegulation(
        barrelTorqueFactor: Double,
        isCentrifugalSilentGovernor: Bool
    ) -> CentrifugalGovernorAudit {
        let torque = max(0.35, min(1.5, barrelTorqueFactor))
        let targetRpm = isCentrifugalSilentGovernor ? 1800.0 : 900.0
        if isCentrifugalSilentGovernor {
            // 离心飞重随 omega^2 张开贴合固定制动环，提供极强非线性负反馈（力矩翻倍转速波动 < 3.5%）
            let rpm = targetRpm * pow(torque, 0.085)
            let expansionMicrons = 140.0 * pow(rpm / targetRpm, 2.0)
            let regError = abs((rpm - targetRpm) / targetRpm) * 100.0
            let noiseDba = 18.5 + 2.2 * torque
            return CentrifugalGovernorAudit(
                steadyStateRpm: rpm,
                flyweightExpansionMicrons: expansionMicrons,
                speedRegulationErrorPercent: regError,
                mechanicalNoiseFloorDba: noiseDba
            )
        } else {
            // 传统锚式擒纵调速器伴随明显高频嗡鸣（~36 dBA）且对发条力矩衰减更敏感
            let rpm = targetRpm * pow(torque, 0.28)
            let regError = abs((rpm - targetRpm) / targetRpm) * 100.0
            let noiseDba = 35.5 + 4.8 * torque
            return CentrifugalGovernorAudit(
                steadyStateRpm: rpm,
                flyweightExpansionMicrons: 0.0,
                speedRegulationErrorPercent: regError,
                mechanicalNoiseFloorDba: noiseDba
            )
        }
    }
}
