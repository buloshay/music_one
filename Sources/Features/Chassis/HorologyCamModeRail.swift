import SwiftUI

/// 【职责说明】：标识六档机械凸轮模式轨（`HorologyCamModeRail`）在自适应机壳中的物理安装形态。
/// 【设计模式】：响应式布局形态枚举（Cam Rail Layout Orientation）。
/// 【设计原则】：遵循开闭原则（OCP），使同一凸轮导航组件无缝适配 iPhone 底部零遮挡悬浮轨与 iPad 左侧双栏精密仪表轨。
public enum CamRailPlacementStyle: Sendable, Equatable {
    /// iPhone 紧凑视口底部 `.safeAreaInset(edge: .bottom)` 零遮挡横向六档拨片轨
    case compactBottomDock
    /// iPad 双栏视口（`>= 860pt`）左侧全铭牌纵向机械凸轮控制台
    case regularSideConsole
}

/// 【职责说明】：渲染无系统 `TabView` 的一体式六档机械凸轮工作舱拨盘轨（`HorologyCamModeRail`），并联动钟表棘爪触觉反馈与双主题高对比度发光边缘。
/// 【设计模式】：自适应组合导航控件（Adaptive Horological Cam Selector）。
/// 【设计原则】：遵循单一职责原则（SRP）与 Apple HIG 触控铁律，所有档位按钮尺寸严格 `>= 44×44pt`，零省略号断词，完整保留 `camRail.<slug>` 自动化测试标识符。
public struct HorologyCamModeRail: View {
    @Environment(\.polyThemeFactory) private var themeFactory

    /// 当前选中的六档工作舱
    public let activeWorkbench: HorologyWorkbenchID
    /// 布局安装形态（底部紧凑悬浮轨 vs 左侧双栏控制台）
    public let placementStyle: CamRailPlacementStyle
    /// 当前活跃复合律动拍比徽章（供 iPad 侧轨实时铭牌显示）
    public let activeRatioBadge: String
    /// 主速度双向绑定（供 iPad 侧轨游标推子实时控速）
    public let masterTempoBinding: Binding<Double>
    /// 速度手势提交回调（压入 `HorologyCommandHistory`）
    public let onCommitTempo: (Double, Double) -> Void
    /// 打开全局快捷命令面板回调
    public let onOpenCommandPalette: () -> Void
    /// 切换目标工作舱回调
    public let onSelectWorkbench: (HorologyWorkbenchID) -> Void

    /// 【业务意图】：构造自适应六档机械凸轮工作舱导航轨。
    /// 【边界条件】：所有回调均在主线程同步派发，零重型计算。
    /// 【副作用说明】：纯 SwiftUI 视图构造。
    public init(
        activeWorkbench: HorologyWorkbenchID,
        placementStyle: CamRailPlacementStyle,
        activeRatioBadge: String,
        masterTempoBinding: Binding<Double>,
        onCommitTempo: @escaping (Double, Double) -> Void,
        onOpenCommandPalette: @escaping () -> Void,
        onSelectWorkbench: @escaping (HorologyWorkbenchID) -> Void
    ) {
        self.activeWorkbench = activeWorkbench
        self.placementStyle = placementStyle
        self.activeRatioBadge = activeRatioBadge
        self.masterTempoBinding = masterTempoBinding
        self.onCommitTempo = onCommitTempo
        self.onOpenCommandPalette = onOpenCommandPalette
        self.onSelectWorkbench = onSelectWorkbench
    }

    /// 按 `placementStyle` 渲染底部悬浮六档凸轮轨或 iPad 左侧双栏精密机械侧轨
    public var body: some View {
        let palette = themeFactory.palette
        switch placementStyle {
        case .compactBottomDock:
            compactBottomRailBody(palette: palette)
        case .regularSideConsole:
            regularSideConsoleBody(palette: palette)
        }
    }

    private func compactBottomRailBody(palette: PolyThemePalette) -> some View {
        HStack(spacing: 4) {
            ForEach(HorologyWorkbenchID.allCases) { workbench in
                let isSelected = (activeWorkbench == workbench)
                Button {
                    onSelectWorkbench(workbench)
                } label: {
                    VStack(spacing: 3) {
                        ZStack {
                            if isSelected {
                                Capsule()
                                    .fill(palette.accentTourbillonBrass.swiftUIColor.opacity(0.18))
                                    .frame(width: 30, height: 20)
                            }
                            Image(systemName: workbench.symbolName)
                                .font(.system(size: 14.0, weight: .semibold))
                        }
                        Text(workbench.compactRailLabel)
                            .font(PolyLayoutTokens.controlLabelFont(size: 10.5, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundStyle(
                        isSelected ? palette.accentTourbillonBrass.swiftUIColor : palette.inkSecondary.swiftUIColor
                    )
                    .frame(maxWidth: .infinity, minHeight: 50.0)
                    .contentShape(Rectangle())
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(isSelected ? palette.cardElevated.swiftUIColor : Color.clear)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(
                                isSelected ? palette.accentTourbillonBrass.swiftUIColor : Color.clear,
                                lineWidth: 1.25
                            )
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(workbench.fullTitle)
                .accessibilityIdentifier("camRail.\(workbench.rawValue)")
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .padding(.bottom, 4)
        .background(
            palette.translucentDockOverlay.composited(over: palette.chassisVoid).swiftUIColor
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(palette.bezelHairline.swiftUIColor)
                .frame(height: 1.0)
        }
    }

    private func regularSideConsoleBody(palette: PolyThemePalette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("POLYBOX HOROLOGY")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.5, weight: .bold))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Text("CAM ESCAPEMENT · \(activeRatioBadge)")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .medium))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.80)
                }
                Spacer(minLength: 4)
                Button {
                    onOpenCommandPalette()
                } label: {
                    Image(systemName: "command")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .frame(
                            width: PolyLayoutTokens.minimumHitTargetDimension,
                            height: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: false, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open Command Palette")
                .accessibilityIdentifier("camRail.commandPaletteButton")
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 2)

            ForEach(Array(HorologyWorkbenchID.allCases.enumerated()), id: \.element.id) { index, workbench in
                let isSelected = (activeWorkbench == workbench)
                Button {
                    onSelectWorkbench(workbench)
                } label: {
                    HStack(spacing: 10) {
                        Text(String(format: "0%d", index + 1))
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                            .foregroundStyle(
                                isSelected ? palette.accentTourbillonBrass.swiftUIColor : palette.inkSecondary.swiftUIColor
                            )
                        Image(systemName: workbench.symbolName)
                            .font(.system(size: 14.5, weight: .semibold))
                            .frame(width: 20)
                        Text(workbench.fullTitle)
                            .font(PolyLayoutTokens.controlLabelFont(size: 12.5, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.84)
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(
                        isSelected ? palette.accentTourbillonBrass.swiftUIColor : palette.inkPrimary.swiftUIColor
                    )
                    .padding(.horizontal, 10)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .contentShape(Rectangle())
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(isSelected ? palette.cardElevated.swiftUIColor : Color.clear)
                    )
                    .phosphorGlow(accent: palette.accentTourbillonBrass, isIlluminated: isSelected, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(workbench.fullTitle)
                .accessibilityIdentifier("camRail.\(workbench.rawValue)")
            }

            Spacer(minLength: 8)

            VernierStepSlider(
                title: "Master Tempo",
                value: masterTempoBinding,
                in: PolyParameterAddress.masterTempoBpm.validRange,
                step: 0.5,
                defaultValue: PolyParameterAddress.masterTempoBpm.defaultValue,
                valueFormatter: { PolyParameterAddress.masterTempoBpm.formattedReadout(for: $0) },
                onCommit: onCommitTempo
            )
            .padding(.horizontal, 2)
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }
}
