import SwiftUI
import WidgetKit

/// 【职责说明】：承载桌面小组件单帧时间轴渲染所需的时间戳与共享机芯/FSRS 快照数据。
/// 【设计模式】：WidgetKit 时间轴条目值对象（TimelineEntry Value Model）。
/// 【设计原则】：遵循单一职责原则（SRP），纯值类型安全跨线程传递。
public struct PolyBoxWidgetEntry: TimelineEntry, Sendable {
    /// 系统调度时间点
    public let date: Date
    /// 从共享 App Group 加载的快照负载
    public let snapshot: WidgetHorologyBundleSnapshot

    /// 【业务意图】：构造一条桌面小组件时间轴渲染记录。
    /// 【边界条件】：snapshot 永不为空，缺省回退至出厂种子快照。
    /// 【副作用说明】：纯值构造。
    public init(date: Date, snapshot: WidgetHorologyBundleSnapshot) {
        self.date = date
        self.snapshot = snapshot
    }
}

/// 【职责说明】：从 `AppGroupWidgetSnapshotBridge` 读取最新机芯与节奏道场数据并构建桌面小组件刷新时间轴。
/// 【设计模式】：时间轴数据提供者模式（WidgetKit TimelineProvider）。
/// 【设计原则】：遵循依赖倒置原则（DIP）与零静默 `try?` 铁律，显式捕获序列化错误并安全回退至出厂种子快照。
public struct PolyBoxTimelineProvider: TimelineProvider {
    private let bridge: any WidgetSnapshotSyncing

    /// 【业务意图】：初始化绑定共享 App Group 快照桥的时间轴提供者。
    /// 【边界条件】：默认使用 `AppGroupWidgetSnapshotBridge()`。
    /// 【副作用说明】：无。
    public init(bridge: any WidgetSnapshotSyncing = AppGroupWidgetSnapshotBridge()) {
        self.bridge = bridge
    }

    /// 返回桌面小组件库加载态的占位种子条目
    public func placeholder(in context: Context) -> PolyBoxWidgetEntry {
        PolyBoxWidgetEntry(date: Date(), snapshot: .factorySeedSnapshot())
    }

    /// 返回添加小组件预览抽屉中的实时快照条目
    public func getSnapshot(in context: Context, completion: @escaping (PolyBoxWidgetEntry) -> Void) {
        completion(PolyBoxWidgetEntry(date: Date(), snapshot: loadSafeSnapshot()))
    }

    /// 生成每 30 分钟刷新或受主应用驱动主动刷新的桌面时间轴
    public func getTimeline(in context: Context, completion: @escaping (Timeline<PolyBoxWidgetEntry>) -> Void) {
        let now = Date()
        let entry = PolyBoxWidgetEntry(date: now, snapshot: loadSafeSnapshot())
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func loadSafeSnapshot() -> WidgetHorologyBundleSnapshot {
        do {
            return try bridge.readLatestSnapshot()
        } catch {
            return WidgetHorologyBundleSnapshot.factorySeedSnapshot()
        }
    }
}

/// 【职责说明】：为桌面小组件 `systemMedium` 宽卡片预计算并绘制同心多边形机芯或圆相位相干环缩略表盘。
/// 【设计模式】：轻量桌面矢量表盘组件（Widget Horological Dial Miniature）。
/// 【设计原则】：遵循单一职责原则（SRP），将拍比字符串解析为几何环而不在 `Canvas` 内分配重型资源。
private struct WidgetConcentricDialBadge: View {
    let ratioBadge: String
    let coherenceFraction: Double?
    let palette: PolyThemePalette

    private var parsedPolygonCounts: [Int] {
        let parts = ratioBadge
            .split(separator: ":")
            .compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
            .filter { $0 >= 3 && $0 <= 12 }
        return parts.isEmpty ? [3, 4, 5] : Array(parts.prefix(4))
    }

    var body: some View {
        let polygons = parsedPolygonCounts
        Canvas { context, size in
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
            let maxR = min(size.width, size.height) * 0.44

            let bezelRect = CGRect(x: center.x - maxR, y: center.y - maxR, width: maxR * 2.0, height: maxR * 2.0)
            context.stroke(
                Path(ellipseIn: bezelRect),
                with: .color(palette.bezelHairline.swiftUIColor),
                lineWidth: 1.1
            )

            if let rFrac = coherenceFraction {
                let clamped = min(max(rFrac, 0.05), 1.0)
                var arc = Path()
                arc.addArc(
                    center: center,
                    radius: maxR * 0.82,
                    startAngle: .radians(-Double.pi * 0.5),
                    endAngle: .radians(-Double.pi * 0.5 + 2.0 * Double.pi * clamped),
                    clockwise: false
                )
                context.stroke(arc, with: .color(palette.accentCeladonPhosphor.swiftUIColor), lineWidth: 3.0)
            } else {
                for (rank, sides) in polygons.enumerated() {
                    let ringR = maxR * CGFloat(0.36 + 0.52 * (Double(rank + 1) / Double(max(1, polygons.count))))
                    var poly = Path()
                    for idx in 0...sides {
                        let ang = -Double.pi * 0.5 + (Double(idx % sides) / Double(sides)) * 2.0 * Double.pi
                        let pt = CGPoint(
                            x: center.x + ringR * CGFloat(Foundation.cos(ang)),
                            y: center.y + ringR * CGFloat(Foundation.sin(ang))
                        )
                        if idx == 0 { poly.move(to: pt) } else { poly.addLine(to: pt) }
                    }
                    poly.closeSubpath()
                    let strokeColor = (rank % 2 == 0)
                        ? palette.accentTourbillonBrass.swiftUIColor
                        : palette.accentCeladonPhosphor.swiftUIColor
                    context.stroke(poly, with: .color(strokeColor), lineWidth: 1.4)
                }
            }
        }
    }
}

/// 【职责说明】：渲染桌面“今日钟表复合律动机芯”卡片（`DailyHorologyMechanismWidget`），适配 `systemSmall` 与 `systemMedium` 双尺寸并一键深链唤醒主舞台。
/// 【设计模式】：双主题同步桌面卡片视图（Dual-Theme Synchronized Widget Card）。
/// 【设计原则】：遵循单一职责原则（SRP）与 WCAG AA 对比度标准，深链 URL 不携带强制 `theme` 覆写以保护会话内未保存主题编辑。
public struct DailyMechanismWidgetCardView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    /// 当前时间轴渲染快照条目
    public let entry: PolyBoxWidgetEntry

    /// 【业务意图】：构造今日机芯小组件视图。
    /// 【边界条件】：根据快照 `activeThemeRaw` 自动匹配暗房黑曜石或日光白瓷调色板。
    /// 【副作用说明】：纯视图渲染。
    public init(entry: PolyBoxWidgetEntry) {
        self.entry = entry
    }

    private var palette: PolyThemePalette {
        entry.snapshot.activeThemeRaw == "light" ? .ceramicDaylight : .smokedObsidian
    }

    /// 渲染包含活跃机芯标题、同心多边形缩略表盘（Medium）、复合拍比徽章、微音律与 BPM 的桌面卡片视图
    public var body: some View {
        let snap = entry.snapshot
        let deepLink = URL(string: "polybox://open?workbench=arena&preset=\(snap.activePresetID)")

        HStack(spacing: 10) {
            if widgetFamily == .systemMedium {
                WidgetConcentricDialBadge(
                    ratioBadge: snap.rotorRatioBadge,
                    coherenceFraction: nil,
                    palette: palette
                )
                .frame(width: 78, height: 78)
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 5) {
                    Image(systemName: "gearshape.2.fill")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Text("HOROLOGY STAGE")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: .bold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }

                Text(snap.activePresetTitle)
                    .font(PolyLayoutTokens.instrumentTitleFont(size: widgetFamily == .systemMedium ? 16.0 : 14.5))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)

                Text("RATIO \(snap.rotorRatioBadge)")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 12.5, weight: .bold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Spacer(minLength: 2)

                HStack(spacing: 5) {
                    Text(snap.temperamentBadge)
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: .semibold))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    Text("·")
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    Text(String(format: "%.0f BPM", snap.tempoBpm))
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: .medium))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    if widgetFamily == .systemMedium {
                        Text("· \(snap.luthieryMaterialBadge)")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .medium))
                            .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.82)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(deepLink)
        .containerBackground(for: .widget) {
            palette.chassisVoid.swiftUIColor
        }
    }
}

/// 【职责说明】：渲染桌面“FSRS 待复习复合律动与元认知校准”卡片（`PolyrhythmDueRecallWidget`），适配 `systemSmall` 与 `systemMedium` 并深链直达节奏道场。
/// 【设计模式】：双主题同步学习科学小组件视图（FSRS Pedagogy Widget Card）。
/// 【设计原则】：遵循单一职责原则（SRP），零截断展示待练卡片数、相位矢量集中度 R 与 Brier 校准分。
public struct PolyrhythmDueWidgetCardView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    /// 当前时间轴渲染快照条目
    public let entry: PolyBoxWidgetEntry

    /// 【业务意图】：构造 FSRS 复合律动待练小组件视图。
    /// 【边界条件】：高对比度适配 `systemSmall` 与 `systemMedium` 双尺寸。
    /// 【副作用说明】：纯视图渲染。
    public init(entry: PolyBoxWidgetEntry) {
        self.entry = entry
    }

    private var palette: PolyThemePalette {
        entry.snapshot.activeThemeRaw == "light" ? .ceramicDaylight : .smokedObsidian
    }

    /// 渲染包含 FSRS 待练队列计数、目标跨拍比率、相位相干环（Medium）与 Brier 得分的卡片视图
    public var body: some View {
        let snap = entry.snapshot
        let deepLink = URL(string: "polybox://open?workbench=dojo")

        HStack(spacing: 10) {
            if widgetFamily == .systemMedium {
                WidgetConcentricDialBadge(
                    ratioBadge: snap.rotorRatioBadge,
                    coherenceFraction: snap.averagePhaseCoherenceR,
                    palette: palette
                )
                .frame(width: 78, height: 78)
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 5) {
                    Image(systemName: "metronome.fill")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    Text("FSRS DOJO")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: .bold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Text("\(snap.duePolyrhythmCardCount) DUE")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: .bold))
                        .foregroundStyle(palette.accentCopperHarmonic.swiftUIColor)
                        .lineLimit(1)
                }

                Text(snap.nextDuePolyrhythmTitle)
                    .font(PolyLayoutTokens.instrumentTitleFont(size: widgetFamily == .systemMedium ? 16.0 : 14.5))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 2)

                HStack(spacing: 8) {
                    Text(String(format: "R %.0f%%", snap.averagePhaseCoherenceR * 100.0))
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .semibold))
                        .foregroundStyle(palette.accentCobaltGear.swiftUIColor)
                    Text(String(format: "Brier %.2f", snap.recentBrierCalibrationScore))
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .medium))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    if widgetFamily == .systemMedium {
                        Text("· 5-STAGE DRILL")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.8, weight: .semibold))
                            .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.82)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(deepLink)
        .containerBackground(for: .widget) {
            palette.chassisVoid.swiftUIColor
        }
    }
}

/// 【职责说明】：声明“今日钟表机芯”桌面小组件配置入口。
/// 【设计模式】：WidgetKit 组件声明配置（StaticConfiguration Widget）。
/// 【设计原则】：遵循开闭原则（OCP），支持 `systemSmall` 与 `systemMedium` 桌面尺寸。
public struct DailyHorologyMechanismWidget: Widget {
    /// 小组件系统唯一注册标识串
    public let kind: String = "com.polybox.horology.widget.mechanism"

    /// 初始化今日机芯小组件声明
    public init() {}

    /// 构建绑定 `PolyBoxTimelineProvider` 的静态小组件配置体
    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PolyBoxTimelineProvider()) { entry in
            DailyMechanismWidgetCardView(entry: entry)
        }
        .configurationDisplayName("Daily Horology Mechanism")
        .description("Launch your active tourbillon or planetary gear polyrhythm chamber.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

/// 【职责说明】：声明“FSRS 待复习复合律动与相位校准”桌面小组件配置入口。
/// 【设计模式】：WidgetKit 组件声明配置（StaticConfiguration Widget）。
/// 【设计原则】：遵循开闭原则（OCP），直接唤醒 `PolyrhythmDojo` 五阶盲敲训练。
public struct PolyrhythmDueRecallWidget: Widget {
    /// 小组件系统唯一注册标识串
    public let kind: String = "com.polybox.horology.widget.dojo"

    /// 初始化 FSRS 节奏道场小组件声明
    public init() {}

    /// 构建绑定 `PolyBoxTimelineProvider` 的静态小组件配置体
    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PolyBoxTimelineProvider()) { entry in
            PolyrhythmDueWidgetCardView(entry: entry)
        }
        .configurationDisplayName("Polyrhythm FSRS Recall")
        .description("Track due two-hand cross-pulse drills, phase coherence, and Brier calibration.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

/// 【职责说明】：聚合 `PolyBoxWidgetExtension` 提供的全部桌面小组件套装入口。
/// 【设计模式】：组件包聚合入口（WidgetBundle Entry Point）。
/// 【设计原则】：遵循单一职责原则（SRP），统一注册双小组件。
@main
public struct PolyBoxWidgetBundle: WidgetBundle {
    /// 初始化桌面小组件套装入口
    public init() {}

    /// 注册并暴露双桌面小组件集合
    public var body: some Widget {
        DailyHorologyMechanismWidget()
        PolyrhythmDueRecallWidget()
    }
}
