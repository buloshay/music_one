import SwiftUI

/// 【职责说明】：渲染 Piece 3（`EuclideanMicrotonal` 欧几里得异形锻造与世界微音律实验台）完整自适应工作舱，聚合异形谐振腔锻造盘、5-Limit/7-Limit 纯律 `Tonnetz` 晶格、Sethares 拍频粗糙度凹槽吸附仪、11 种 OCP 多态律制检视台与故障修复抽屉。
/// 【设计模式】：自适应工作舱组合视图模式（Piece 3 Adaptive Euclidean & Microtonal Workbench View）。
/// 【设计原则】：遵循单一职责原则（SRP）、开闭原则（OCP）与双设备零重叠排版铁律，复用 `HorologyCompactSubTabBar`、`HorologyFaultDiagnosisDrawer` 与 `HorologyParameterKnobStrip` 保持零跨工作舱重复代码。
public struct EuclideanMicrotonalWorkbenchView: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    @Bindable private var facade: MicrotonalForgeFacade
    private let isCompactViewport: Bool
    @State private var temperamentPage: Int = 0

    /// 【业务意图】：绑定全局会话协调器与微音律锻造门面构造 Piece 3 主视图。
    /// 【边界条件】：挂载时自动同步最新制琴模态谱与根音频率预计算快照。
    /// 【副作用说明】：纯视图构造。
    public init(
        coordinator: PolyBoxSessionCoordinator,
        facade: MicrotonalForgeFacade,
        isCompactViewport: Bool
    ) {
        self.coordinator = coordinator
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染顶部状态铭牌、iPad 双栏或 iPhone 紧凑可滚动精密微音律与几何锻造仪表台
    public var body: some View {
        let palette = themeFactory.palette

        VStack(spacing: isCompactViewport ? 5 : PolyLayoutTokens.moduleGridSpacing) {
            workbenchHeaderStrip(palette: palette)

            if isCompactViewport {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 6) {
                        EuclideanPolygonForgeCanvas(facade: facade, isCompactViewport: true)
                        HorologyCompactSubTabBar(
                            identifierPrefix: "microtonal",
                            selection: $facade.activeInspectorTab
                        )
                        compactActiveSubInstrumentPanel(palette: palette)
                        HorologyParameterKnobStrip(
                            coordinator: coordinator,
                            addresses: [.rootNoteMidi, .temperamentIndex, .youngsModulusNormalized, .masterTempoBpm],
                            isCompact: true
                        ) {
                            facade.recomputeAllPrecomputedSnapshots()
                        }
                    }
                    .padding(.bottom, 10)
                }
                .verticalScrollEdgeFade(bottomFadeFraction: 0.05)
            } else {
                HStack(alignment: .top, spacing: PolyLayoutTokens.moduleGridSpacing) {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                            EuclideanPolygonForgeCanvas(facade: facade, isCompactViewport: false)
                            TonnetzLatticeCanvas(facade: facade, isCompactViewport: false)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                            SensoryDissonanceCurveCanvas(facade: facade, isCompactViewport: false)
                            polymorphicTemperamentDeck(palette: palette)
                            HorologyParameterKnobStrip(
                                coordinator: coordinator,
                                addresses: [.rootNoteMidi, .temperamentIndex, .youngsModulusNormalized, .masterTempoBpm],
                                isCompact: false
                            ) {
                                facade.recomputeAllPrecomputedSnapshots()
                            }
                            sharedMicrotonalFaultDrawer()
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .onAppear {
            facade.recomputeAllPrecomputedSnapshots()
            jumpTemperamentPage(to: facade.activeTemperament)
        }
        .onChange(of: facade.activeTemperament) { _, updatedTemperament in
            jumpTemperamentPage(to: updatedTemperament)
        }
    }

    private func workbenchHeaderStrip(palette: PolyThemePalette) -> some View {
        let strategy = facade.activeTemperamentStrategy
        return HStack(spacing: 6) {
            Text(HorologyWorkbenchID.euclideanMicrotonal.fullTitle.uppercased())
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .semibold))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                .horologicalTelemetryPill(
                    horizontalPadding: isCompactViewport ? 8 : 10,
                    verticalPadding: isCompactViewport ? 3 : 5
                )
                .accessibilityIdentifier("stage.activeWorkbenchBadge")

            Spacer(minLength: 4)

            Text(
                facade.isScaleSnappedToValleys
                    ? "\(facade.activeTemperament.shortBadge) · VALLEY-LOCKED"
                    : "\(facade.activeTemperament.fullTitle) (\(String(format: "%.3g:1", strategy.periodRatio)))"
            )
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
            .foregroundStyle(
                facade.isScaleSnappedToValleys
                    ? palette.accentCeladonPhosphor.swiftUIColor
                    : palette.accentTourbillonBrass.swiftUIColor
            )
            .lineLimit(1)
            .horologicalTelemetryPill(
                horizontalPadding: isCompactViewport ? 8 : 10,
                verticalPadding: isCompactViewport ? 3 : 5
            )
            .accessibilityIdentifier("microtonal.activeTemperamentBadge")
        }
    }

    @ViewBuilder
    private func compactActiveSubInstrumentPanel(palette: PolyThemePalette) -> some View {
        switch facade.activeInspectorTab {
        case .tonnetzLattice:
            TonnetzLatticeCanvas(facade: facade, isCompactViewport: true)
        case .dissonanceCurve:
            SensoryDissonanceCurveCanvas(facade: facade, isCompactViewport: true)
        case .worldTemperaments:
            polymorphicTemperamentDeck(palette: palette)
        case .faultDrills:
            sharedMicrotonalFaultDrawer()
        }
    }

    private func sharedMicrotonalFaultDrawer() -> some View {
        HorologyFaultDiagnosisDrawer(
            drawerHeaderTitle: "MICROTONAL & EUCLIDEAN FAULT DRILLS",
            identifierPrefix: "microtonal",
            lessons: facade.microtonalAndEuclideanLessons,
            activeLesson: facade.activeFaultLesson,
            evaluation: facade.activeLessonEvaluation,
            onSelectLesson: { facade.activateFaultLesson($0) },
            onApplyReferenceRepair: {
                do {
                    try facade.applyReferenceSolutionForActiveLesson()
                } catch {
                    // 满环瞬态忽略
                }
            },
            onExitDrill: { facade.clearActiveFaultLesson() }
        )
    }

    private func polymorphicTemperamentDeck(palette: PolyThemePalette) -> some View {
        let currentDesc = facade.activeTemperament
        let activeStrat = facade.activeTemperamentStrategy
        let strategies = facade.registeredTemperamentStrategies
        let pageTotal = max(1, (strategies.count + 3) / 4)
        let activePage = min(max(temperamentPage, 0), pageTotal - 1)
        let sliceRange = (activePage * 4)..<min((activePage + 1) * 4, strategies.count)
        let daylightMode = (palette.mode == .ceramicDaylight)

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("11 WORLD & HISTORICAL TEMPERAMENT STRATEGIES")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: .bold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.84)
                    Text("\(activeStrat.degreesPerPeriod) STEPS · \(String(format: "%.3g:1", activeStrat.periodRatio))")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: .semibold))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                }

                Spacer(minLength: 4)

                temperamentPagerControls(activePage: activePage, pageTotal: pageTotal, palette: palette)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 2), spacing: 6) {
                ForEach(Array(strategies[sliceRange].enumerated()), id: \.offset) { _, strat in
                    temperamentStrategyTile(
                        strategy: strat,
                        isSelected: strat.descriptor == currentDesc,
                        daylightMode: daylightMode,
                        palette: palette
                    )
                }
            }

            Text(activeStrat.historicalOriginSummary)
                .font(PolyLayoutTokens.controlLabelFont(size: 11.0, weight: .regular))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .lineLimit(2)
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
        .overlay(
            RoundedRectangle(cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius, style: .continuous)
                .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: daylightMode ? 1.35 : 0.0)
        )
    }

    private func temperamentPagerControls(activePage: Int, pageTotal: Int, palette: PolyThemePalette) -> some View {
        HStack(spacing: 4) {
            Button {
                temperamentPage = (activePage - 1 + pageTotal) % pageTotal
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .frame(minWidth: PolyLayoutTokens.minimumHitTargetDimension, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: false, cornerRadius: 9)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Previous Temperament Page")
            .accessibilityIdentifier("microtonal.temperamentPagePrev")

            Text("\(activePage + 1)/\(pageTotal)")
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .monospacedDigit()

            Button {
                temperamentPage = (activePage + 1) % pageTotal
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .frame(minWidth: PolyLayoutTokens.minimumHitTargetDimension, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: false, cornerRadius: 9)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Next Temperament Page")
            .accessibilityIdentifier("microtonal.temperamentPageNext")
        }
    }

    private func temperamentStrategyTile(
        strategy: any TemperamentTuningStrategy,
        isSelected: Bool,
        daylightMode: Bool,
        palette: PolyThemePalette
    ) -> some View {
        let desc = strategy.descriptor
        return Button {
            do {
                try facade.applyTemperament(desc)
            } catch {
                // 满队列瞬态安全忽略
            }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(desc.fullTitle)
                    .font(PolyLayoutTokens.controlLabelFont(size: 11.0, weight: .semibold))
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                Text(strategy.stepRatioLabels.joined(separator: " · "))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(isSelected ? palette.accentTourbillonBrass.swiftUIColor : palette.inkPrimary.swiftUIColor)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension, alignment: .leading)
            .horologicalChipSurface(isSelected: false, cornerRadius: 10)
            .phosphorGlow(accent: palette.accentTourbillonBrass, isIlluminated: isSelected, cornerRadius: 10)
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: (daylightMode && !isSelected) ? 1.35 : 0.0)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("microtonal.temperament.\(desc.rawValue)")
    }

    private func jumpTemperamentPage(to descriptor: MicrotonalTemperamentDescriptor) {
        if let idx = facade.registeredTemperamentStrategies.firstIndex(where: { $0.descriptor == descriptor }) {
            let nextPage = idx / 4
            if temperamentPage != nextPage {
                temperamentPage = nextPage
            }
        }
    }
}
