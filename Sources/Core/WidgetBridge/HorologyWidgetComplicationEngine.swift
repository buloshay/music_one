import Foundation

/// 【职责说明】：描述面向锁屏与桌面微件的月相渐开线齿轮天文历法快照（精确朔望月月龄、照度百分比、月相称谓与 135 齿月相轮角度）。
/// 【设计模式】：天文微件不可变快照对象（Involute Moonphase Ephemeris DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），零网络依赖，采用 Jean Meeus 朔望月周期 `29.530588853` 天解析推算。
public struct HorologyMoonphaseComplicationSnapshot: Equatable, Codable, Sendable {
    /// 朔望月龄（天，0 ..< 29.530588853）
    public let lunarAgeDays: Double
    /// 归一化朔望月相位（0=新月，0.5=满月，1=下一新月）
    public let normalizedLunarPhase: Double
    /// 太阳照亮面积百分比（0..100）
    public let illuminationPercent: Double
    /// 经典 135 齿双月相盘齿轮当前旋转角（度，0..360）
    public let moonWheelAngleDeg: Double
    /// 纯英文传统钟表月相称谓
    public let englishPhaseTitle: String

    /// 构造月相复杂功能快照
    public init(
        lunarAgeDays: Double,
        normalizedLunarPhase: Double,
        illuminationPercent: Double,
        moonWheelAngleDeg: Double,
        englishPhaseTitle: String
    ) {
        self.lunarAgeDays = lunarAgeDays
        self.normalizedLunarPhase = normalizedLunarPhase
        self.illuminationPercent = illuminationPercent
        self.moonWheelAngleDeg = moonWheelAngleDeg
        self.englishPhaseTitle = englishPhaseTitle
    }
}

/// 【职责说明】：描述面向桌面微件的复合律动欧几里得双环与每日道场 FSRS 复习队列摘要。
/// 【设计模式】：复合微件视图数据快照（Polyrhythm & Dojo Complication DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），严格控制序列化体积以符合 WidgetKit 内存预算。
public struct PolyrhythmDojoComplicationSnapshot: Equatable, Codable, Sendable {
    /// 主外环复合律动脉冲数与步数（例如 `5:7`）
    public let ratioDisplayLabel: String
    /// 外环欧几里得脉冲掩码（长度 3..16）
    public let outerRingPulses: [Bool]
    /// 内环欧几里得脉冲掩码（长度 3..16）
    public let innerRingPulses: [Bool]
    /// 当前活跃主速度（BPM）
    public let masterTempoBpm: Double
    /// 连续练习天数（Streak）
    public let practiceStreakDays: Int
    /// FSRS v4.5 今日待复习律动卡片数量
    public let fsrsDueReviewCount: Int
    /// 一键深链唤起目标工作舱标识
    public let deepLinkRouteToken: String

    /// 构造复合律动与道场复习微件快照
    public init(
        ratioDisplayLabel: String,
        outerRingPulses: [Bool],
        innerRingPulses: [Bool],
        masterTempoBpm: Double,
        practiceStreakDays: Int,
        fsrsDueReviewCount: Int,
        deepLinkRouteToken: String
    ) {
        self.ratioDisplayLabel = ratioDisplayLabel
        self.outerRingPulses = outerRingPulses
        self.innerRingPulses = innerRingPulses
        self.masterTempoBpm = masterTempoBpm
        self.practiceStreakDays = max(0, practiceStreakDays)
        self.fsrsDueReviewCount = max(0, fsrsDueReviewCount)
        self.deepLinkRouteToken = deepLinkRouteToken
    }
}

/// 【职责说明】：描述桌面与锁屏表盘 Canvas 复杂功能渲染所需的轻量级综合快照（欧几里得脉冲步进掩码、归一化月相照度、纯英文月相称谓与拍比标签）。
/// 【设计模式】：复杂功能表盘视图快照对象（Horology Complication Canvas Snapshot DTO）。
/// 【设计原则】：遵循单一职责原则（SRP）与 WidgetKit 低内存预算边界，纯值类型安全跨并发域传递。
public struct HorologyWidgetComplicationSnapshot: Equatable, Codable, Sendable {
    /// 外圈 Bresenham 欧几里得复节奏脉冲步进掩码（长度 2..16）
    public let euclideanStepMask: [Bool]
    /// 太阳照亮面积归一化分数（0.0...1.0）
    public let lunarIlluminationFraction: Double
    /// 纯英文传统钟表月相称谓
    public let lunarPhaseTitle: String
    /// 外圈欧几里得脉冲与步数拍比标签（例如 `5:12`）
    public let euclideanRatioLabel: String

    /// 构造融合月相照度与欧几里得脉冲环的桌面复杂功能表盘快照
    public init(
        euclideanStepMask: [Bool],
        lunarIlluminationFraction: Double,
        lunarPhaseTitle: String,
        euclideanRatioLabel: String
    ) {
        self.euclideanStepMask = euclideanStepMask
        self.lunarIlluminationFraction = min(max(lunarIlluminationFraction, 0.0), 1.0)
        self.lunarPhaseTitle = lunarPhaseTitle
        self.euclideanRatioLabel = euclideanRatioLabel
    }
}

/// 【职责说明】：提供桌面/锁屏钟表复杂功能所需的 Meeus 月相渐开线齿轮历法解算、欧几里得双环掩码生成及微件时间线快照构造引擎。
/// 【设计模式】：轻量无状态微件计算引擎（Stateless Widget Complication Engine）。
/// 【设计原则】：遵循单一职责原则（SRP）与 WidgetExtension 严格内存/算力边界，绝不依赖重型音频框架。
public struct HorologyWidgetComplicationEngine: Sendable {
    /// 现代平均朔望月周期（天）
    public static let synodicMonthDays: Double = 29.530588853

    /// 参考已知新月历元：2000 年 1 月 6 日 18:14 UTC（Unix 时间戳秒数 `947182440`）
    public static let referenceNewMoonUnixSeconds: Double = 947_182_440.0

    /// 构造钟表复杂功能微件计算引擎
    public init() {}

    /// 根据任意给定日期确定性解算精确月相年龄、照度、135 齿月相轮角度与纯英文月相称谓
    public static func evaluateMoonphase(for date: Date) -> HorologyMoonphaseComplicationSnapshot {
        let elapsedDays = (date.timeIntervalSince1970 - referenceNewMoonUnixSeconds) / 86_400.0
        let rawCycles = elapsedDays / synodicMonthDays
        let normPhase = rawCycles - Foundation.floor(rawCycles)
        let lunarAge = normPhase * synodicMonthDays
        let illumination = 50.0 * (1.0 - Foundation.cos(2.0 * Double.pi * normPhase))
        // 双月盘每两个朔望月转一圈（180 度对应一个朔望月）
        let wheelDeg = (normPhase * 180.0).truncatingRemainder(dividingBy: 360.0)

        let title: String
        switch normPhase {
        case 0.0..<0.03, 0.97...1.0:
            title = "New Moon"
        case 0.03..<0.22:
            title = "Waxing Crescent"
        case 0.22..<0.28:
            title = "First Quarter"
        case 0.28..<0.47:
            title = "Waxing Gibbous"
        case 0.47..<0.53:
            title = "Full Moon"
        case 0.53..<0.72:
            title = "Waning Gibbous"
        case 0.72..<0.78:
            title = "Last Quarter"
        default:
            title = "Waning Crescent"
        }

        return HorologyMoonphaseComplicationSnapshot(
            lunarAgeDays: lunarAge,
            normalizedLunarPhase: normPhase,
            illuminationPercent: illumination,
            moonWheelAngleDeg: wheelDeg,
            englishPhaseTitle: title
        )
    }

    /// 使用轻量化 Bresenham 整数累加器生成欧几里得脉冲环，供锁屏/桌面微件绘制双轨复合律动齿轮
    public static func buildComplicationEuclideanMask(pulses: Int, steps: Int) -> [Bool] {
        let safeSteps = min(max(steps, 2), 16)
        let safePulses = min(max(pulses, 1), safeSteps)
        var mask = [Bool](repeating: false, count: safeSteps)
        var bucket = 0
        for i in 0..<safeSteps {
            bucket += safePulses
            if bucket >= safeSteps {
                bucket -= safeSteps
                mask[i] = true
            }
        }
        return mask
    }

    /// 构造融合 Meeus 月相照度与 Bresenham 欧几里得脉冲掩码的桌面表盘复杂功能快照
    public static func makeComplicationSnapshot(
        for date: Date = Date(),
        outerPulses: Int = 5,
        outerSteps: Int = 12
    ) -> HorologyWidgetComplicationSnapshot {
        let moonphase = evaluateMoonphase(for: date)
        let safeSteps = min(max(outerSteps, 2), 16)
        let safePulses = min(max(outerPulses, 1), safeSteps)
        let mask = buildComplicationEuclideanMask(pulses: safePulses, steps: safeSteps)
        return HorologyWidgetComplicationSnapshot(
            euclideanStepMask: mask,
            lunarIlluminationFraction: moonphase.illuminationPercent / 100.0,
            lunarPhaseTitle: moonphase.englishPhaseTitle,
            euclideanRatioLabel: "\(safePulses):\(safeSteps)"
        )
    }

    /// 构造默认复合律动与道场复习微件快照
    public static func buildPolyrhythmComplication(
        outerPulses: Int = 5,
        outerSteps: Int = 12,
        innerPulses: Int = 7,
        innerSteps: Int = 12,
        masterTempoBpm: Double = 108.0,
        practiceStreakDays: Int = 14,
        fsrsDueReviewCount: Int = 6
    ) -> PolyrhythmDojoComplicationSnapshot {
        PolyrhythmDojoComplicationSnapshot(
            ratioDisplayLabel: "\(outerPulses):\(innerPulses)",
            outerRingPulses: buildComplicationEuclideanMask(pulses: outerPulses, steps: outerSteps),
            innerRingPulses: buildComplicationEuclideanMask(pulses: innerPulses, steps: innerSteps),
            masterTempoBpm: masterTempoBpm,
            practiceStreakDays: practiceStreakDays,
            fsrsDueReviewCount: fsrsDueReviewCount,
            deepLinkRouteToken: "polybox://open?workbench=dojo"
        )
    }
}
