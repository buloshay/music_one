import Foundation

/// 【职责说明】定义机械万年历钟表的日历机械级别，区分年历、4 年闰年万年历与 400 年格里高利世纪万年历。
/// 【设计模式】代数枚举模式（Algebraic Enum）。
/// 【设计原则】单一职责原则（SRP）：明确区分各类日历机构在世纪非闰年（如 2100 年）是否需要手动调校。
public enum HorologicalCalendarGrade: String, CaseIterable, Sendable, Codable {
    /// 简易年历（Annual Calendar，仅区分 30/31 天，每年 2 月底需手动调校）。
    case annualCalendar
    /// 传统四年循环机械万年历（48-Month Perpetual Calendar，2100 年需调校一天）。
    case fourYearPerpetualCalendar
    /// 格里高利世纪万年历（Secular Perpetual Calendar，内置 400 年凸轮自动跳过 2100/2200/2300 闰日）。
    case secularGregorianPerpetual

    /// 英文可读日历级别名称。
    public var displayName: String {
        switch self {
        case .annualCalendar:
            return "Annual Calendar (Manual Feb)"
        case .fourYearPerpetualCalendar:
            return "48-Month Perpetual Calendar"
        case .secularGregorianPerpetual:
            return "400-Year Secular Perpetual Calendar"
        }
    }
}

/// 【职责说明】封装机械月相传动轮系精度等级档案（从 59 齿标准月相到 200 万年双月相轮系）。
/// 【设计模式】不可变目录实体（Immutable Catalog Entry）。
/// 【设计原则】齿轮计量精确原则：记录真实齿数比、单朔望月机械周期与累积 1 天误差所需年数。
public struct LunarGearTrainPrecisionSpec: Identifiable, Sendable, Codable, Equatable {
    /// 月相轮系唯一标识。
    public let id: String
    /// 月相架构英文名称。
    public let trainName: String
    /// 机械实现的等效朔望月天数（真实天文朔望月为 29.530588853 天）。
    public let realizedSynodicPeriodDays: Double
    /// 单月时间误差（秒/月）。
    public let errorSecondsPerLunation: Double
    /// 累积误差达到整整 1 天（24 小时）所需的运行年数。
    public let yearsToAccumulateOneDayError: Double
    /// 代表表款或制表师（纯英文）。
    public let referenceTimepiece: String

    /// 初始化月相传动轮系规格。
    public init(
        id: String,
        trainName: String,
        realizedSynodicPeriodDays: Double,
        errorSecondsPerLunation: Double,
        yearsToAccumulateOneDayError: Double,
        referenceTimepiece: String
    ) {
        self.id = id
        self.trainName = trainName
        self.realizedSynodicPeriodDays = realizedSynodicPeriodDays
        self.errorSecondsPerLunation = errorSecondsPerLunation
        self.yearsToAccumulateOneDayError = yearsToAccumulateOneDayError
        self.referenceTimepiece = referenceTimepiece
    }
}

/// 【职责说明】封装 48 月大凸轮（Grand Lever & 48-Month Program Wheel）在指定日期处的机械切口深度与闰年状态。
/// 【设计模式】物理求解结果对象（Physics Result DTO）。
/// 【设计原则】机械状态可视化原则：精确输出凸轮阶梯深度（0=31天，1=30天，2=29天，3=28天）与下一世纪干预年。
public struct PerpetualCalendarCamStateReport: Sendable, Codable, Equatable {
    /// 评估年份。
    public let year: Int
    /// 评估月份（1 至 12）。
    public let month: Int
    /// 该月真实格里高利天数（28、29、30 或 31）。
    public let gregorianDaysInMonth: Int
    /// 48 月程序凸轮切口阶梯深度（0 = 最浅/31天，1 = 30天，2 = 29天，3 = 最深/28天）。
    public let programCamNotchDepthLevel: Int
    /// 是否为格里高利闰年。
    public let isGregorianLeapYear: Bool
    /// 是否为世纪非闰年例外（如 2100、2200、2300 年，可被 100 整除但不可被 400 整除）。
    public let isSecularSkippedLeapYear: Bool
    /// 48 月传统万年历与真实历法之间在该日期是否存在 1 天偏差。
    public let requiresManualAdjustmentOnStandardPerpetual: Bool
    /// 距离下一个需要手动校准的世纪非闰年的剩余年数。
    public let yearsUntilNextSecularIntervention: Int

    /// 初始化万年历凸轮状态报告。
    public init(
        year: Int,
        month: Int,
        gregorianDaysInMonth: Int,
        programCamNotchDepthLevel: Int,
        isGregorianLeapYear: Bool,
        isSecularSkippedLeapYear: Bool,
        requiresManualAdjustmentOnStandardPerpetual: Bool,
        yearsUntilNextSecularIntervention: Int
    ) {
        self.year = year
        self.month = month
        self.gregorianDaysInMonth = gregorianDaysInMonth
        self.programCamNotchDepthLevel = programCamNotchDepthLevel
        self.isGregorianLeapYear = isGregorianLeapYear
        self.isSecularSkippedLeapYear = isSecularSkippedLeapYear
        self.requiresManualAdjustmentOnStandardPerpetual = requiresManualAdjustmentOnStandardPerpetual
        self.yearsUntilNextSecularIntervention = yearsUntilNextSecularIntervention
    }
}

/// 【职责说明】封装格里高利万年历、48 月马耳他十字凸轮编码与精密天文月相轮系漂移计算引擎。
/// 【设计模式】无状态领域计量引擎（Stateless Metrological Engine）。
/// 【设计原则】天文历法绝对精确原则：严格执行 400 年格里高利置闰规则与高精度朔望月常数 29.530588853 天。
public enum PerpetualCalendarMoonphaseAndAstronomicalComplicationsEngine: Sendable {
    /// J2000.0 天文平均朔望月长度（天）。
    public static let trueSynodicMonthDays: Double = 29.530588853
    /// 格里高利回归年平均天数（365.2425 天）。
    public static let gregorianMeanYearDays: Double = 365.2425

    /// 8 种历史与当代精密机械月相轮系规格目录。
    public static let lunarGearTrainCatalog: [LunarGearTrainPrecisionSpec] = [
        LunarGearTrainPrecisionSpec(
            id: "moon_59_tooth_classic",
            trainName: "Classic 59-Tooth Dual-Moon Wheel",
            realizedSynodicPeriodDays: 29.5,
            errorSecondsPerLunation: 2642.88,
            yearsToAccumulateOneDayError: 2.64,
            referenceTimepiece: "Traditional Pocket & Dress Watches"
        ),
        LunarGearTrainPrecisionSpec(
            id: "moon_135_tooth_precision",
            trainName: "135-Tooth Precision Astronomical Moon",
            realizedSynodicPeriodDays: 29.53125,
            errorSecondsPerLunation: 57.12,
            yearsToAccumulateOneDayError: 122.2,
            referenceTimepiece: "Patek Philippe Ref. 3940 / A. Lange & Sohne"
        ),
        LunarGearTrainPrecisionSpec(
            id: "moon_iwc_577_year",
            trainName: "IWC Eternal Double-Reduction Lunar Train",
            realizedSynodicPeriodDays: 29.530448,
            errorSecondsPerLunation: 12.17,
            yearsToAccumulateOneDayError: 577.5,
            referenceTimepiece: "IWC Portugieser Perpetual Calendar"
        ),
        LunarGearTrainPrecisionSpec(
            id: "moon_lange_1058_year",
            trainName: "Glashutte 1058-Year High-Ratio Lunar Train",
            realizedSynodicPeriodDays: 29.530512,
            errorSecondsPerLunation: 6.64,
            yearsToAccumulateOneDayError: 1058.0,
            referenceTimepiece: "A. Lange & Sohne Richard Lange Terraluna"
        ),
        LunarGearTrainPrecisionSpec(
            id: "moon_ochs_3478_year",
            trainName: "Ludwig Oechslin 5-Gear Epicyclic Moon",
            realizedSynodicPeriodDays: 29.530612,
            errorSecondsPerLunation: 2.00,
            yearsToAccumulateOneDayError: 3478.3,
            referenceTimepiece: "Ochs und Junior Selene"
        ),
        LunarGearTrainPrecisionSpec(
            id: "moon_christiaan_11000_year",
            trainName: "Klaauw Real Moon Joure 3D Sphere",
            realizedSynodicPeriodDays: 29.530581,
            errorSecondsPerLunation: 0.68,
            yearsToAccumulateOneDayError: 11000.0,
            referenceTimepiece: "Christiaan van der Klaauw Real Moon"
        ),
        LunarGearTrainPrecisionSpec(
            id: "moon_andreas_strehler_2m_year",
            trainName: "Andreas Strehler Sauterelle a Lune Perpetuelle",
            realizedSynodicPeriodDays: 29.5305889,
            errorSecondsPerLunation: 0.004,
            yearsToAccumulateOneDayError: 2_060_757.0,
            referenceTimepiece: "Andreas Strehler Lune Exacte (Guinness Record)"
        ),
        LunarGearTrainPrecisionSpec(
            id: "moon_iwc_eternal_45m_year",
            trainName: "IWC Eternal Calendar 45-Million-Year Gear",
            realizedSynodicPeriodDays: 29.530588853,
            errorSecondsPerLunation: 0.00015,
            yearsToAccumulateOneDayError: 45_000_000.0,
            referenceTimepiece: "IWC Portugieser Eternal Calendar (2024)"
        )
    ]

    /// 判定给定公历年份是否为格里高利闰年。
    public static func isGregorianLeapYear(_ year: Int) -> Bool {
        if year % 400 == 0 { return true }
        if year % 100 == 0 { return false }
        return year % 4 == 0
    }

    /// 计算给定公历年月对应的 48 月程序凸轮切口深度与世纪非闰年干预状态。
    public static func evaluatePerpetualCalendarCamState(
        year: Int,
        month: Int,
        calendarGrade: HorologicalCalendarGrade = .fourYearPerpetualCalendar
    ) -> PerpetualCalendarCamStateReport {
        let clampedMonth = max(1, min(12, month))
        let isLeap = isGregorianLeapYear(year)
        let isSecularSkipped = (year % 100 == 0) && (year % 400 != 0)

        let days: Int
        switch clampedMonth {
        case 1, 3, 5, 7, 8, 10, 12:
            days = 31
        case 4, 6, 9, 11:
            days = 30
        case 2:
            days = isLeap ? 29 : 28
        default:
            days = 30
        }

        // 凸轮切口深度：31 天为 0，30 天为 1，29 天为 2，28 天为 3
        let notchDepth = max(0, min(3, 31 - days))
        let needsManual = (calendarGrade == .fourYearPerpetualCalendar && isSecularSkipped && clampedMonth == 2)
            || (calendarGrade == .annualCalendar && clampedMonth == 2)

        // 查找下一个世纪非闰年（例如 2100、2200、2300）
        var nextSecular = ((year / 100) + 1) * 100
        while nextSecular % 400 == 0 {
            nextSecular += 100
        }
        let yearsRemaining = max(0, nextSecular - year)

        return PerpetualCalendarCamStateReport(
            year: year,
            month: clampedMonth,
            gregorianDaysInMonth: days,
            programCamNotchDepthLevel: notchDepth,
            isGregorianLeapYear: isLeap,
            isSecularSkippedLeapYear: isSecularSkipped,
            requiresManualAdjustmentOnStandardPerpetual: needsManual,
            yearsUntilNextSecularIntervention: yearsRemaining
        )
    }

    /// 根据给定的分子/分母齿轮传动比计算等效机械朔望月天数与累积 1 天误差所需年数。
    public static func auditCustomLunarGearRatio(
        numeratorTeethProduct: Double,
        denominatorTeethProduct: Double
    ) -> (realizedDays: Double, errorSecondsPerMonth: Double, yearsPerDayDrift: Double) {
        let realized = max(1.0, numeratorTeethProduct / max(1.0, denominatorTeethProduct))
        let diffDays = abs(realized - trueSynodicMonthDays)
        let errorSec = diffDays * 86_400.0
        let lunationsPerYear = gregorianMeanYearDays / trueSynodicMonthDays
        let yearsPerDay = diffDays > 1e-12 ? (1.0 / (diffDays * lunationsPerYear)) : 1.0e9
        return (realizedDays: realized, errorSecondsPerMonth: errorSec, yearsPerDayDrift: yearsPerDay)
    }
}
