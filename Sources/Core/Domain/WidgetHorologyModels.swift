import Foundation

/// 【职责说明】：封装主应用向桌面小组件（`PolyBoxWidgetExtension`）原子同步的“今日钟表机芯”与“FSRS 待练复合律动”共享快照模型。
/// 【设计模式】：跨进程数据传输值对象（Cross-Extension Codable Snapshot DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP）与纯值 `Sendable` 并发安全规范，零 UI 框架耦合。
public struct WidgetHorologyBundleSnapshot: Codable, Sendable, Equatable {
    /// 快照模式版本号（用于平滑向后兼容升级）
    public let schemaVersion: Int
    /// 快照写入时间戳
    public let generatedAt: Date
    /// 当前激活的主题模式（"dark" 或 "light"）
    public let activeThemeRaw: String
    /// 当前载入的机芯预设唯一 ID
    public let activePresetID: String
    /// 当前机芯英文标题（如 "Kyoto Tourbillon 3:4:5"）
    public let activePresetTitle: String
    /// 当前多腔边数复合拍比摘要（如 "3 : 4 : 5"）
    public let rotorRatioBadge: String
    /// 当前微音律英文简称（如 "In-Sen" 或 "5-Just"）
    public let temperamentBadge: String
    /// 当前主时钟速度（BPM）
    public let tempoBpm: Double
    /// 当前制琴材质英文摘要（如 "Borosilicate Plate"）
    public let luthieryMaterialBadge: String
    /// FSRS v4.5 今日到期需复习的复合律动卡片数量
    public let duePolyrhythmCardCount: Int
    /// 下一张优先待练复合律动比（如 "5 : 4 Cross-Pulse"）
    public let nextDuePolyrhythmTitle: String
    /// 最近 7 日双手相位矢量集中度均值（0.0 ~ 1.0）
    public let averagePhaseCoherenceR: Double
    /// Murphy-Brier 元认知校准得分（越低代表把握度越准，范围 0.0 ~ 1.0）
    public let recentBrierCalibrationScore: Double

    /// 【业务意图】：构造完整的桌面小组件共享状态快照。
    /// 【边界条件】：对浮点百分比与比率指标执行有限数与区间钳位保护。
    /// 【副作用说明】：纯值初始化。
    public init(
        schemaVersion: Int = 2,
        generatedAt: Date = Date(),
        activeThemeRaw: String = "dark",
        activePresetID: String = "horology-01-kyoto-tourbillon",
        activePresetTitle: String = "Kyoto Tourbillon",
        rotorRatioBadge: String = "3 : 4 : 5",
        temperamentBadge: String = "5-Just",
        tempoBpm: Double = 96.0,
        luthieryMaterialBadge: String = "Kyoto Glass Plate",
        duePolyrhythmCardCount: Int = 3,
        nextDuePolyrhythmTitle: String = "5 : 4 Cross-Pulse",
        averagePhaseCoherenceR: Double = 0.88,
        recentBrierCalibrationScore: Double = 0.09
    ) {
        self.schemaVersion = schemaVersion
        self.generatedAt = generatedAt
        self.activeThemeRaw = activeThemeRaw
        self.activePresetID = activePresetID
        self.activePresetTitle = activePresetTitle
        self.rotorRatioBadge = rotorRatioBadge
        self.temperamentBadge = temperamentBadge
        self.tempoBpm = tempoBpm.isFinite ? min(max(tempoBpm, 30.0), 220.0) : 96.0
        self.luthieryMaterialBadge = luthieryMaterialBadge
        self.duePolyrhythmCardCount = max(0, duePolyrhythmCardCount)
        self.nextDuePolyrhythmTitle = nextDuePolyrhythmTitle
        self.averagePhaseCoherenceR = averagePhaseCoherenceR.isFinite ? min(max(averagePhaseCoherenceR, 0.0), 1.0) : 0.0
        self.recentBrierCalibrationScore = recentBrierCalibrationScore.isFinite ? min(max(recentBrierCalibrationScore, 0.0), 1.0) : 0.25
    }

    /// 【业务意图】：提供首次安装尚未打开主应用时的开箱即用高质量默认桌面快照。
    /// 【边界条件】：所有文案均为精炼英文，杜绝空状态白板卡片。
    /// 【副作用说明】：纯静态工厂方法。
    public static func factorySeedSnapshot(now: Date = Date()) -> WidgetHorologyBundleSnapshot {
        WidgetHorologyBundleSnapshot(generatedAt: now)
    }
}
