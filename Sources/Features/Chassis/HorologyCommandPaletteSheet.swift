import SwiftUI

/// 【职责说明】：描述全局机械命令面板（`CommandPalette`）中的单条可执行动作条目（覆盖六大工作舱直达、拓扑/主题快捷切换与 48 套出厂机芯秒级检索载入）。
/// 【设计模式】：命令菜单值对象（Command Palette Action Item DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将搜索过滤计算收拢至纯值模型层，确保 `View.body` 零检索逻辑。
public struct HorologyCommandPaletteItem: Sendable, Equatable, Identifiable {
    /// 【职责说明】：标识命令面板条目触发的具体强类型工作站动作类别。
    /// 【设计模式】：判别联合动作载荷（Discriminated Command Action Payload）。
    /// 【设计原则】：遵循开闭原则（OCP），无字符串硬编码分派工作舱、拓扑、主题与机芯载入动作。
    public enum ActionKind: Sendable, Equatable {
        /// 切换至目标机械工作舱
        case switchWorkbench(HorologyWorkbenchID)
        /// 切换多腔齿轮传动拓扑（0=Tourbillon, 1=Planetary, 2=Pendulum）
        case switchTopology(Int)
        /// 切换暗房黑曜石 / 日光白瓷视觉主题
        case toggleTheme(HorologyThemeMode)
        /// 原子载入指定编号与 ID 的出厂钟表机芯
        case loadFactoryMechanism(String)
        /// 清空舞台全部弹珠或重置至默认三腔轨道
        case resetStageMarbles
    }

    /// 唯一稳定标识符
    public let id: String
    /// 面向英文命令面板的主标题
    public let title: String
    /// 右侧或下方展示的拍比/律制/快捷键类别说明
    public let subtitle: String
    /// SF Symbols 图标名
    public let symbolName: String
    /// 右侧紧凑分类胶囊文本
    public let categoryBadge: String
    /// 具体执行的强类型动作载荷
    public let action: ActionKind
}

/// 【职责说明】：为全局命令面板预构建并按关键词实时检索全部工作舱、传动拓扑、双主题与 48 套大师机芯的无状态索引引擎。
/// 【设计模式】：无状态命令目录检索器（Stateless Command Palette Indexer）。
/// 【设计原则】：遵循单一职责原则（SRP），支持按机芯名、拍比（如 `"3 : 4 : 5"`）、律制或工作舱名称在亚毫秒内过滤结果。
public enum HorologyCommandPaletteIndexer {
    /// 静态预构建的全量命令面板条目表（6 工作舱 + 3 拓扑 + 2 主题 + 1 复位 + 48 出厂机芯 = 60 条完整指令）
    public static let allItems: [HorologyCommandPaletteItem] = {
        var list: [HorologyCommandPaletteItem] = []
        list.reserveCapacity(64)

        for wb in HorologyWorkbenchID.allCases {
            list.append(
                HorologyCommandPaletteItem(
                    id: "cmd.workbench.\(wb.rawValue)",
                    title: "Open \(wb.fullTitle)",
                    subtitle: "Switch active horological workbench cam position",
                    symbolName: wb.symbolName,
                    categoryBadge: "WORKBENCH",
                    action: .switchWorkbench(wb)
                )
            )
        }

        let topologies: [(Int, String, String, String)] = [
            (0, "Engage Concentric Tourbillon", "Nested three-to-five cage gravity-averaging escapement", "dial.high.fill"),
            (1, "Engage Planetary Gear Train", "Willis sun-planet-annulus epicyclic meshing gears", "gearshape.2.fill"),
            (2, "Engage Coupled Pendulum Field", "Lissajous 3:2 chaotic gravity precession field", "gyroscope")
        ]
        for (modeIdx, title, sub, sym) in topologies {
            list.append(
                HorologyCommandPaletteItem(
                    id: "cmd.topology.\(modeIdx)",
                    title: title,
                    subtitle: sub,
                    symbolName: sym,
                    categoryBadge: "TOPOLOGY",
                    action: .switchTopology(modeIdx)
                )
            )
        }

        for theme in HorologyThemeMode.allCases {
            list.append(
                HorologyCommandPaletteItem(
                    id: "cmd.theme.\(theme.rawValue)",
                    title: "Theme · \(theme.displayTitle)",
                    subtitle: "WCAG 2.1 AA high-contrast horological surface palette",
                    symbolName: theme.symbolName,
                    categoryBadge: "APPEARANCE",
                    action: .toggleTheme(theme)
                )
            )
        }

        list.append(
            HorologyCommandPaletteItem(
                id: "cmd.stage.resetMarbles",
                title: "Reload Active Mechanism Orbits",
                subtitle: "Restore factory marble trajectories and spin vectors",
                symbolName: "arrow.counterclockwise.circle.fill",
                categoryBadge: "ACTION",
                action: .resetStageMarbles
            )
        )

        for preset in CuratedHorologyCatalog.allMechanisms {
            list.append(
                HorologyCommandPaletteItem(
                    id: "cmd.preset.\(preset.id)",
                    title: preset.numberedDisplayTitle,
                    subtitle: "\(preset.polyrhythmRatioBadge) · \(preset.subtitle)",
                    symbolName: preset.family.symbolName,
                    categoryBadge: preset.family.shortBadge.uppercased(),
                    action: .loadFactoryMechanism(preset.id)
                )
            )
        }

        return list
    }()

    /// 【业务意图】：根据用户输入的英文关键词过滤匹配的工作舱、拓扑动作或 48 套出厂机芯。
    /// 【边界条件】：查询词为空白时返回全部 60 条命令项。
    /// 【副作用说明】：纯函数无状态过滤。
    public static func filterItems(query: String) -> [HorologyCommandPaletteItem] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !needle.isEmpty else {
            return allItems
        }
        return allItems.filter { item in
            item.title.lowercased().contains(needle) ||
            item.subtitle.lowercased().contains(needle) ||
            item.categoryBadge.lowercased().contains(needle)
        }
    }
}

/// 【职责说明】：渲染零系统默认 `List`/`Form` 的精密钟表全局快捷命令面板浮层（`HorologyCommandPaletteSheet`）。
/// 【设计模式】：模态命令启动器视图（Horological Command Launcher Overlay）。
/// 【设计原则】：遵循单一职责原则（SRP）与无障碍规范，每行动作卡片高度 `>= 48pt`，支持键盘与触控即点即达。
public struct HorologyCommandPaletteSheet: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @State private var searchText: String = ""

    /// 关闭面板回调
    public let onDismiss: () -> Void
    /// 选中并派发某条命令回调
    public let onExecuteItem: (HorologyCommandPaletteItem) -> Void

    /// 【业务意图】：构造全局机械命令面板视图。
    /// 【边界条件】：所有列表项通过 `ScrollView` + `LazyVStack` 自绘金属卡片渲染，零系统 `List` 样式。
    /// 【副作用说明】：纯视图构造。
    public init(
        onDismiss: @escaping () -> Void,
        onExecuteItem: @escaping (HorologyCommandPaletteItem) -> Void
    ) {
        self.onDismiss = onDismiss
        self.onExecuteItem = onExecuteItem
    }

    /// 渲染带即时关键词搜索框与分类徽章列表的命令面板
    public var body: some View {
        let palette = themeFactory.palette
        let matchedItems = HorologyCommandPaletteIndexer.filterItems(query: searchText)

        ZStack {
            palette.chassisVoid.swiftUIColor
                .ignoresSafeArea()

            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "command.square.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

                    Text("HOROLOGY COMMAND PALETTE")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 13.5, weight: .bold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)

                    Spacer()

                    Button {
                        onDismiss()
                    } label: {
                        Text("Close")
                            .font(PolyLayoutTokens.controlLabelFont(size: 13.0, weight: .semibold))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .padding(.horizontal, 14)
                            .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                            .horologicalChipSurface(isSelected: false, cornerRadius: 10)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("commandPalette.closeButton")
                }

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)

                    TextField("Search 48 mechanisms, ratios (3 : 4 : 5), topologies, or workbenches...", text: $searchText)
                        .font(PolyLayoutTokens.controlLabelFont(size: 14.0, weight: .regular))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .autocorrectionDisabled(true)
                        .textInputAutocapitalization(.never)
                        .accessibilityIdentifier("commandPalette.searchField")

                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                                .frame(
                                    width: PolyLayoutTokens.minimumHitTargetDimension,
                                    height: PolyLayoutTokens.minimumHitTargetDimension
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Clear search query")
                    }
                }
                .padding(.horizontal, 12)
                .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                .horologicalChipSurface(isSelected: false, cornerRadius: 12)

                ScrollView(.vertical, showsIndicators: true) {
                    LazyVStack(spacing: 8) {
                        ForEach(matchedItems) { item in
                            Button {
                                onExecuteItem(item)
                                onDismiss()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: item.symbolName)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                                        .frame(width: 28, height: 28)

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.title)
                                            .font(PolyLayoutTokens.controlLabelFont(size: 14.0, weight: .semibold))
                                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                                            .lineLimit(1)
                                        Text(item.subtitle)
                                            .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .regular))
                                            .foregroundStyle(palette.inkSecondary.swiftUIColor)
                                            .lineLimit(1)
                                    }

                                    Spacer(minLength: 6)

                                    Text(item.categoryBadge)
                                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                                        .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .frame(minHeight: 52.0)
                                .contentShape(Rectangle())
                                .horologicalChipSurface(isSelected: false, cornerRadius: 12)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("commandPalette.item.\(item.id)")
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .padding(14)
        }
    }
}
