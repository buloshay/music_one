import Foundation

/// 计时腕表专业功能刻度类型枚举。
/// 【职责说明】覆盖测速计、蜗牛低速测速计、声速测距计、脉搏计、呼吸计、帆船赛倒计时与航空对数计算尺。
/// 【设计模式】值类型枚举（Value Enum）。
/// 【设计原则】单一职责原则（SRP），将各刻度表圈的工程用途与计量单位清晰分层。
public enum ChronographBezelScaleType: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 标准测速计（Tachymeter，$3600 / t$ 单位/小时）。
    case tachymeter = "TACHYMETER"
    /// 多圈蜗牛低速测速计（Snail Tachymeter，支持 20–60 km/h 扩展至 3 分钟）。
    case snailTachymeter = "SNAIL_TACHYMETER"
    /// 声速测距计（Telemeter，通过闪电/炮火与声响时间差测距）。
    case telemeter = "TELEMETER"
    /// 医师脉搏计（Pulsometer，计 30 次心跳直读每分钟心率 BPM）。
    case pulsometer30 = "PULSOMETER_30"
    /// 医师呼吸计（Asthmometer，计 5 次呼吸直读每分钟呼吸频率）。
    case asthmometer5 = "ASTHMOMETER_5"
    /// 帆船赛倒计时（Regatta Countdown，5/10 分钟三色视窗计时）。
    case regattaCountdown = "REGATTA_COUNTDOWN"
    /// 航空 E6B / Navitimer 环形对数计算尺。
    case aviationSlideRuleE6B = "AVIATION_E6B"

    /// 返回用户界面可读英文刻度名称。
    public var displayName: String {
        switch self {
        case .tachymeter: return "Tachymeter (3600/t)"
        case .snailTachymeter: return "Snail Tachymeter (Multi-Turn)"
        case .telemeter: return "Telemeter (Speed of Sound)"
        case .pulsometer30: return "Pulsometer (Base 30)"
        case .asthmometer5: return "Asthmometer (Base 5)"
        case .regattaCountdown: return "Regatta Countdown"
        case .aviationSlideRuleE6B: return "E6B Logarithmic Slide Rule"
        }
    }
}

/// 测速与测距刻度读数结果结构体。
/// 【职责说明】封装经过时间对应的指针方位角（度）、刻盘直读数值、物理单位字符串及相邻刻度分辨精度。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】单一职责原则（SRP），供计时表表盘渲染与科学观察台交互标尺共享。
public struct ChronographScaleReading: Sendable, Equatable {
    /// 刻度类型。
    public let scaleType: ChronographBezelScaleType
    /// 中央计时秒针运行经过时间（秒）。
    public let elapsedSeconds: Double
    /// 计时秒针在表盘上的顺时针角度（度，12 点钟为 0°）。
    public let handAngleDegrees: Double
    /// 刻度盘对应物理读数。
    public let primaryReadingValue: Double
    /// 英文物理单位标签（如 "km/h", "km", "BPM"）。
    public let unitLabel: String
    /// 当前读数处的表盘刻线分辨率（每 0.2 秒机械振频步进引起的读数变化量）。
    public let resolutionPerFifthSecond: Double

    /// 初始化计时表刻度读数结果。
    public init(
        scaleType: ChronographBezelScaleType,
        elapsedSeconds: Double,
        handAngleDegrees: Double,
        primaryReadingValue: Double,
        unitLabel: String,
        resolutionPerFifthSecond: Double
    ) {
        self.scaleType = scaleType
        self.elapsedSeconds = elapsedSeconds
        self.handAngleDegrees = handAngleDegrees
        self.primaryReadingValue = primaryReadingValue
        self.unitLabel = unitLabel
        self.resolutionPerFifthSecond = resolutionPerFifthSecond
    }
}

/// 帆船赛（Regatta）倒计时三阶段视窗状态枚举。
/// 【职责说明】反映 10 分钟或 5 分钟起航倒计时中，5 个圆形色盘视窗从准备（蓝）到警告（红）再到起航（白/银）的机械跳转状态。
/// 【设计模式】状态枚举（State Enum）。
/// 【设计原则】单一职责原则（SRP），映射经典 Yacht-Timer 机械跳盘逻辑。
public enum RegattaCountdownPhase: String, CaseIterable, Sendable, Equatable, Hashable {
    /// 预备阶段（剩余 > 5 分钟，5 个视窗逐分钟转为蓝色）。
    case preparatoryBlue = "PREPARATORY_BLUE"
    /// 最终冲刺警告阶段（剩余 <= 5 分钟，5 个视窗逐分钟转为红色）。
    case finalWarningRed = "FINAL_WARNING_RED"
    /// 起航枪响（倒计时归零，全视窗归白并转入正计时）。
    case raceStarted = "RACE_STARTED"

    /// 返回英文阶段说明。
    public var displayName: String {
        switch self {
        case .preparatoryBlue: return "Preparatory Sequence (Blue)"
        case .finalWarningRed: return "Final 5-Min Warning (Red)"
        case .raceStarted: return "Start Gun Fired"
        }
    }
}

/// 航空 E6B 环形对数计算尺解算结果结构体。
/// 【职责说明】记录外圈可旋转对数表圈与内圈固定刻度对齐时的旋转角度（度）、乘积或商值以及航速/航程/燃油消耗换算。
/// 【设计模式】不可变值对象（Value Object）。
/// 【设计原则】接口隔离原则（ISP），同时输出几何旋转角与航空计算值。
public struct AviationSlideRuleSolution: Sendable, Equatable {
    /// 外圈相对内圈 10（Index）的顺时针旋转角度（度，0°..<360°）。
    public let outerBezelRotationDegrees: Double
    /// 内圈读数（被乘数、除数或时间分钟数）。
    public let innerScaleValue: Double
    /// 外圈对应读数（乘积、被除数或距离）。
    public let outerScaleValue: Double
    /// 换算等效海里（NM）值。
    public let nauticalMilesEquivalent: Double
    /// 换算等效公里（km）值。
    public let kilometersEquivalent: Double
    /// 换算等效法定英里（STAT）值。
    public let statuteMilesEquivalent: Double

    /// 初始化航空对数计算尺解算结果。
    public init(
        outerBezelRotationDegrees: Double,
        innerScaleValue: Double,
        outerScaleValue: Double,
        nauticalMilesEquivalent: Double,
        kilometersEquivalent: Double,
        statuteMilesEquivalent: Double
    ) {
        self.outerBezelRotationDegrees = outerBezelRotationDegrees
        self.innerScaleValue = innerScaleValue
        self.outerScaleValue = outerScaleValue
        self.nauticalMilesEquivalent = nauticalMilesEquivalent
        self.kilometersEquivalent = kilometersEquivalent
        self.statuteMilesEquivalent = statuteMilesEquivalent
    }
}

/// 计时表测速、测距、脉搏、帆船倒计时与航空 E6B 对数表圈计算引擎。
/// 【职责说明】实现所有经典机械计时表工具刻度的精确数学解算：含测速双曲分辨率导数、气温修正声速测距、医师脉搏/呼吸直读、帆船赛 5 孔视窗状态机以及以 10 为底的 360° 环形对数计算尺。
/// 【设计模式】无状态纯函数钟表工具服务（Stateless Horological Instrument Engine）。
/// 【设计原则】高内聚与并发安全原则（Sendable），所有公式严格遵守物理常数与国际航空换算定义。
public enum ChronographTachymeterTelemeterPulsometerScaleEngine: Sendable {
    /// 计算标准测速计或蜗牛多圈测速计在给定经过时间下的速度读数与 1/5 秒机械分辨灵敏度。
    /// - Parameters:
    ///   - elapsedSeconds: 通过 1 单位基准距离（如 1 km 或 1 mile）所耗时间（秒）。
    ///   - referenceDistanceUnits: 基准测距长度（默认 1.0 km）。
    ///   - isSnailMultiTurn: 是否为 3 圈蜗牛低速测速表盘（允许 `elapsedSeconds` 达 180 秒）。
    /// - Returns: `ChronographScaleReading` 测速读数报告。
    public static func evaluateTachymeter(
        elapsedSeconds: Double,
        referenceDistanceUnits: Double = 1.0,
        isSnailMultiTurn: Bool = false
    ) -> ChronographScaleReading {
        let minTime = 3.0
        let maxTime = isSnailMultiTurn ? 180.0 : 60.0
        let t = max(minTime, min(maxTime, elapsedSeconds))
        let speed = (3600.0 * max(0.01, referenceDistanceUnits)) / t
        // d(speed)/dt * 0.2s 给出 18,000 vph（1/5 秒）计时表在该刻度的物理分辨率
        let stepDelta = abs((3600.0 * referenceDistanceUnits) / (t * t)) * 0.2
        let angle = (t.truncatingRemainder(dividingBy: 60.0)) * 6.0

        return ChronographScaleReading(
            scaleType: isSnailMultiTurn ? .snailTachymeter : .tachymeter,
            elapsedSeconds: t,
            handAngleDegrees: angle,
            primaryReadingValue: speed,
            unitLabel: "units/h",
            resolutionPerFifthSecond: stepDelta
        )
    }

    /// 计算声速测距计（Telemeter）在给定光声时间差与环境气温下的距离读数（公里）。
    /// - Parameters:
    ///   - flashToSoundSeconds: 看到闪光与听到声音之间的时间差（秒）。
    ///   - ambientTemperatureCelsius: 环境气温（°C，标准测距表盘按 20°C 声速 343.2 m/s 标定）。
    /// - Returns: `ChronographScaleReading` 测距读数报告（单位 km）。
    public static func evaluateTelemeter(
        flashToSoundSeconds: Double,
        ambientTemperatureCelsius: Double = 20.0
    ) -> ChronographScaleReading {
        let t = max(0.2, min(60.0, flashToSoundSeconds))
        let speedOfSoundMetersPerSec = 331.3 + 0.606 * ambientTemperatureCelsius
        let distanceKm = (speedOfSoundMetersPerSec * t) / 1000.0
        let resolutionKm = (speedOfSoundMetersPerSec * 0.2) / 1000.0
        let angle = (t.truncatingRemainder(dividingBy: 60.0)) * 6.0

        return ChronographScaleReading(
            scaleType: .telemeter,
            elapsedSeconds: t,
            handAngleDegrees: angle,
            primaryReadingValue: distanceKm,
            unitLabel: "km",
            resolutionPerFifthSecond: resolutionKm
        )
    }

    /// 计算医师脉搏计（Base 30）或呼吸计（Base 5）读数。
    /// - Parameters:
    ///   - elapsedSeconds: 计满基准搏动或呼吸次数所耗时间（秒）。
    ///   - graduationBaseCount: 刻度基准计数（脉搏计通常为 30 或 15；呼吸计通常为 5）。
    /// - Returns: `ChronographScaleReading` 频率读数（单位 BPM 或 breaths/min）。
    public static func evaluateMedicalRateScale(
        elapsedSeconds: Double,
        graduationBaseCount: Int = 30
    ) -> ChronographScaleReading {
        let base = max(1, graduationBaseCount)
        let t = max(2.0, min(60.0, elapsedSeconds))
        let ratePerMinute = (60.0 * Double(base)) / t
        let resolution = ((60.0 * Double(base)) / (t * t)) * 0.2
        let angle = (t.truncatingRemainder(dividingBy: 60.0)) * 6.0
        let isBreath = base <= 10

        return ChronographScaleReading(
            scaleType: isBreath ? .asthmometer5 : .pulsometer30,
            elapsedSeconds: t,
            handAngleDegrees: angle,
            primaryReadingValue: ratePerMinute,
            unitLabel: isBreath ? "breaths/min" : "BPM",
            resolutionPerFifthSecond: resolution
        )
    }

    /// 计算经典 5 视窗帆船赛（Regatta）10 分钟倒计时盘在指定剩余秒数下的阶段与激活色孔数量。
    /// - Parameter remainingSeconds: 距起航枪响的剩余时间（秒，0...600）。
    /// - Returns: 元组（当前阶段 `phase`、已翻转警示的圆孔数 `litApertureCount` 0...5、当前分钟内秒针剩余秒数 `secondsInCurrentMinute`）。
    public static func evaluateRegattaCountdown(
        remainingSeconds: Double
    ) -> (phase: RegattaCountdownPhase, litApertureCount: Int, secondsInCurrentMinute: Double) {
        let clamped = max(0.0, min(600.0, remainingSeconds))
        if clamped <= 0.001 {
            return (.raceStarted, 0, 0.0)
        }
        let fullMinutesRemaining = Int(ceil(clamped / 60.0))
        let secInMin = clamped.truncatingRemainder(dividingBy: 60.0)
        if clamped > 300.0 {
            let blueCount = max(1, min(5, fullMinutesRemaining - 5))
            return (.preparatoryBlue, blueCount, secInMin)
        } else {
            let redCount = max(1, min(5, fullMinutesRemaining))
            return (.finalWarningRed, redCount, secInMin)
        }
    }

    /// 解算航空 E6B / Navitimer 环形对数计算尺的乘法/航速-航时-航程与国际航程单位换算。
    /// - Parameters:
    ///   - groundSpeedKnots: 飞行地速（节 knots，对齐内圈 60 分钟 MPH/KTS 指针）。
    ///   - flightTimeMinutes: 飞行时长（分钟，内圈读数）。
    /// - Returns: `AviationSlideRuleSolution` 包含表圈顺时针旋转角与外圈直读航程。
    public static func solveAviationSlideRuleFlightLeg(
        groundSpeedKnots: Double,
        flightTimeMinutes: Double
    ) -> AviationSlideRuleSolution {
        let speed = max(10.0, groundSpeedKnots)
        let minutes = max(1.0, flightTimeMinutes)
        // 外圈数值 X 位于角度 360 * frac(log10(X))；将外圈 speed 对准内圈 60 刻线
        let speedAngle = logarithmicCircleAngleDegrees(speed)
        let index60Angle = logarithmicCircleAngleDegrees(60.0)
        var bezelRotation = (index60Angle - speedAngle).truncatingRemainder(dividingBy: 360.0)
        if bezelRotation < 0.0 { bezelRotation += 360.0 }

        let distanceNM = speed * (minutes / 60.0)
        let distanceKm = distanceNM * 1.852
        let distanceStatute = distanceNM * 1.15077945

        return AviationSlideRuleSolution(
            outerBezelRotationDegrees: bezelRotation,
            innerScaleValue: minutes,
            outerScaleValue: distanceNM,
            nauticalMilesEquivalent: distanceNM,
            kilometersEquivalent: distanceKm,
            statuteMilesEquivalent: distanceStatute
        )
    }

    /// 将正实数映射为环形对数计算尺上的顺时针表盘角度（0°..<360°）。
    /// - Parameter value: 正实数读数。
    /// - Returns: 表盘对数刻度角度（度）。
    public static func logarithmicCircleAngleDegrees(_ value: Double) -> Double {
        let safeVal = max(1e-6, value)
        let logVal = log10(safeVal)
        let frac = logVal - floor(logVal)
        return frac * 360.0
    }
}
