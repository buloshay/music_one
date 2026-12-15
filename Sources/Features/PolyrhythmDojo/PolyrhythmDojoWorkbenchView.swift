import SwiftUI

/// 【职责说明】：渲染 Piece 5（`PolyrhythmDojo` 复合律动听觉内化与双手相位校准道场）完整自适应工作舱，聚合 7 套跨拍课题拨片条、360° 极坐标圆形玫瑰相位图、五阶守卫进度与双黄铜敲击靶垫、Murphy-Brier 可靠性对角线图、FSRS v4.5 间隔记忆卡片队列与第 V 章故障诊断抽屉。
/// 【设计模式】：自适应工作舱组合视图模式（Piece 5 Adaptive Polyrhythm Dojo Workbench View）。
/// 【设计原则】：遵循单一职责原则（SRP）与 DRY 原则，在 `iPhone 17`（`393pt`）竖屏将五阶指示、玫瑰相位图、把握度投注胶囊与左右双靶垫全部锚定在首屏可视区内，复用 `HorologyCompactSubTabBar`、`HorologicalCatalogOptionCard`、`HorologyFaultDiagnosisDrawer` 与 `HorologyParameterKnobStrip`。
public struct PolyrhythmDojoWorkbenchView: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    @Bindable private var facade: PolyrhythmDojoFacade
    private let isCompactViewport: Bool
    @State private var fsrsPageIndex: Int = 0
    @State private var atlasPageIndex: Int = 0

    /// 【业务意图】：绑定全局会话协调器与复合律动道场门面构造 Piece 5 工作舱视图。
    /// 【边界条件】：挂载时自动异步同步最新 FSRS v4.5 卡片与 Brier 账本快照。
    /// 【副作用说明】：纯视图声明。
    public init(
        coordinator: PolyBoxSessionCoordinator,
        facade: PolyrhythmDojoFacade,
        isCompactViewport: Bool
    ) {
        self.coordinator = coordinator
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染 iPhone 首屏全要素零遮挡道场控制台或 iPad 左右双栏精密节奏教学实验台
    public var body: some View {
        let palette = themeFactory.palette

        VStack(spacing: isCompactViewport ? 6 : PolyLayoutTokens.moduleGridSpacing) {
            dojoHeaderAndRatioStrip(palette: palette)

            if isCompactViewport {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 6) {
                        CircularPhaseRoseCanvas(
                            telemetry: facade.phaseTelemetryReport,
                            geometry: facade.polarRoseGeometry,
                            isMutedGapActive: facade.drillStateMachine.isReferencePulseMuted,
                            isCompact: true,
                            leftTargetPulses: facade.activeCurriculum.leftPulsesPerCycle,
                            rightTargetPulses: facade.activeCurriculum.rightPulsesPerCycle
                        )

                        DualBrassTapPadsDeckView(facade: facade, isCompact: true)

                        HorologyParameterKnobStrip(
                            coordinator: coordinator,
                            addresses: [.masterTempoBpm, .rotor0Sides, .rotor1Sides, .magneticWellBlend],
                            isCompact: true
                        ) {
                            facade.refreshAfterParameterKnobMutation()
                        }

                        HorologyCompactSubTabBar(
                            identifierPrefix: "dojo",
                            selection: $facade.activeInspectorTab
                        )

                        compactSecondaryAnalyticsPanel(palette: palette)
                    }
                    .padding(.bottom, 10)
                }
                .verticalScrollEdgeFade(bottomFadeFraction: 0.05)
            } else {
                HStack(alignment: .top, spacing: PolyLayoutTokens.moduleGridSpacing) {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                            CircularPhaseRoseCanvas(
                                telemetry: facade.phaseTelemetryReport,
                                geometry: facade.polarRoseGeometry,
                                isMutedGapActive: facade.drillStateMachine.isReferencePulseMuted,
                                isCompact: false,
                                leftTargetPulses: facade.activeCurriculum.leftPulsesPerCycle,
                                rightTargetPulses: facade.activeCurriculum.rightPulsesPerCycle
                            )
                            DualBrassTapPadsDeckView(facade: facade, isCompact: false)
                        }
                        .padding(.bottom, 10)
                    }
                    .frame(maxWidth: .infinity)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                            BrierReliabilityCurveCanvas(
                                report: facade.brierDecompositionReport,
                                plotGeometry: facade.brierPlotGeometry,
                                isCompact: false
                            )
                            fsrsSpacedMasteryDeckPanel(palette: palette)
                            polyrhythmTheoryAtlasPanel(palette: palette)
                            HorologyParameterKnobStrip(
                                coordinator: coordinator,
                                addresses: [.masterTempoBpm, .rotor0Sides, .rotor1Sides, .magneticWellBlend],
                                isCompact: false
                            ) {
                                facade.refreshAfterParameterKnobMutation()
                            }
                            sharedPolyrhythmFaultDrawer()
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .task {
            await facade.reloadPersistedLedgerSnapshot()
            syncDojoPagerIndices()
        }
        .onChange(of: facade.activeCurriculum.id) { _, _ in syncDojoPagerIndices() }
        .onChange(of: coordinator.activePresetID) { _, _ in syncDojoPagerIndices() }
    }

    private func syncDojoPagerIndices() {
        if let fIdx = facade.fsrsCards.firstIndex(where: { $0.id == facade.activeCurriculum.id }) {
            fsrsPageIndex = fIdx / 4
        }
        if let aIdx = HorologyPolyrhythmAtlas.allArchetypes.firstIndex(where: { $0.exemplarMechanismID == coordinator.activePresetID }) {
            atlasPageIndex = aIdx / 4
        }
    }

    private func dojoHeaderAndRatioStrip(palette: PolyThemePalette) -> some View {
        VStack(spacing: 5) {
            HStack(spacing: 6) {
                Text(HorologyWorkbenchID.polyrhythmDojo.fullTitle.uppercased())
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                    .accessibilityIdentifier("stage.activeWorkbenchBadge")

                Spacer(minLength: 4)

                Text(facade.dojoStatusReadout)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                    .accessibilityIdentifier("dojo.statusReadoutBadge")
            }

            // 7 套跨拍比等宽单行无渐隐直显条（全部热区 >= 44×44pt，杜绝右缘渐隐裁切）
            HStack(spacing: 4) {
                ForEach(facade.allCurriculumSpecs) { spec in
                    let isSelected = (spec.id == facade.activeCurriculum.id)
                    Button {
                        facade.selectCurriculum(spec)
                    } label: {
                        Text(spec.ratioCode)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: isCompactViewport ? 11.2 : 12.0, weight: .bold))
                            .foregroundStyle(
                                isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.80)
                            .frame(
                                maxWidth: .infinity,
                                minHeight: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: isSelected, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(spec.englishTitle)
                    .accessibilityIdentifier("dojo.ratio.\(spec.ratioCode)")
                }
            }
        }
    }

    @ViewBuilder
    private func compactSecondaryAnalyticsPanel(palette: PolyThemePalette) -> some View {
        switch facade.activeInspectorTab {
        case .brierCalibration:
            BrierReliabilityCurveCanvas(
                report: facade.brierDecompositionReport,
                plotGeometry: facade.brierPlotGeometry,
                isCompact: true
            )
        case .fsrsMasteryQueue:
            fsrsSpacedMasteryDeckPanel(palette: palette)
        case .polyrhythmAtlas:
            polyrhythmTheoryAtlasPanel(palette: palette)
        case .faultDrills:
            sharedPolyrhythmFaultDrawer()
        }
    }

    private func fsrsSpacedMasteryDeckPanel(palette: PolyThemePalette) -> some View {
        let activeCard = facade.activeFsrsCard
        let cards = facade.fsrsCards
        let pageCount = max(1, (cards.count + 3) / 4)
        let safePage = min(max(fsrsPageIndex, 0), pageCount - 1)
        let pageItems = Array(cards.dropFirst(safePage * 4).prefix(4))

        return VStack(alignment: .leading, spacing: 8) {
            dojoPagedDeckHeader(
                title: "FSRS v4.5 SPACED MASTERY",
                metricBadge: String(format: "S=%.1fd · D=%.1f · REV %d", activeCard.stabilityDays, activeCard.difficulty, activeCard.reviewCount),
                metricAccent: palette.accentCobaltGear.swiftUIColor,
                metricIdentifier: "dojo.fsrsActiveCardBadge",
                pageIndex: $fsrsPageIndex,
                pageCount: pageCount,
                pagerPrefix: "dojo.fsrsPage",
                palette: palette
            )

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 7), GridItem(.flexible(), spacing: 7)],
                spacing: 7
            ) {
                ForEach(pageItems) { card in
                    let cardTitle = card.englishTitle.hasPrefix(card.ratioCode) ? card.englishTitle : "\(card.ratioCode) · \(card.englishTitle)"
                    dojoMultiLineCatalogCard(
                        title: cardTitle,
                        telemetrySubtitle: String(
                            format: "S %.1fd · D %.1f · R %.2f",
                            card.stabilityDays,
                            card.difficulty,
                            card.lastVectorStrengthR
                        ),
                        isSelected: card.id == facade.activeCurriculum.id,
                        accessibilityID: "dojo.fsrsCard.\(card.ratioCode)",
                        palette: palette
                    ) {
                        let spec = PolyrhythmRatioCurriculumSpec.resolve(identifierOrCode: card.id)
                        facade.selectCurriculum(spec)
                    }
                }
            }

            Text(facade.activeCurriculum.auditoryCuePhrase)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }

    private func polyrhythmTheoryAtlasPanel(palette: PolyThemePalette) -> some View {
        let archetypes = HorologyPolyrhythmAtlas.allArchetypes
        let pageCount = max(1, (archetypes.count + 3) / 4)
        let safePage = min(max(atlasPageIndex, 0), pageCount - 1)
        let pageItems = Array(archetypes.dropFirst(safePage * 4).prefix(4))

        return VStack(alignment: .leading, spacing: 8) {
            dojoPagedDeckHeader(
                title: "16 POLYRHYTHM ARCHETYPES",
                metricBadge: "LCM & ENTROPY",
                metricAccent: palette.accentCeladonPhosphor.swiftUIColor,
                metricIdentifier: nil,
                pageIndex: $atlasPageIndex,
                pageCount: pageCount,
                pagerPrefix: "dojo.atlasPage",
                palette: palette
            )

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 7), GridItem(.flexible(), spacing: 7)],
                spacing: 7
            ) {
                ForEach(pageItems) { entry in
                    dojoMultiLineCatalogCard(
                        title: entry.englishName,
                        telemetrySubtitle: String(
                            format: "LCM %d · H=%.2f bits",
                            entry.macroCycleLcmSubdivisions,
                            entry.rhythmicIntervalEntropyBits()
                        ),
                        isSelected: coordinator.activePresetID == entry.exemplarMechanismID,
                        accessibilityID: "dojo.atlas.\(entry.id)",
                        palette: palette
                    ) {
                        if let preset = CuratedHorologyCatalog.mechanism(withID: entry.exemplarMechanismID) {
                            coordinator.loadMechanismPreset(preset)
                        }
                    }
                }
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }

    private func dojoPagedDeckHeader(
        title: String,
        metricBadge: String,
        metricAccent: Color,
        metricIdentifier: String?,
        pageIndex: Binding<Int>,
        pageCount: Int,
        pagerPrefix: String,
        palette: PolyThemePalette
    ) -> some View {
        let safeTotal = max(1, pageCount)
        let safeCurrent = min(max(pageIndex.wrappedValue, 0), safeTotal - 1)
        return HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: .bold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .lineLimit(1)
                Text(metricBadge)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.6, weight: .semibold))
                    .foregroundStyle(metricAccent)
                    .lineLimit(1)
                    .accessibilityIdentifier(metricIdentifier ?? "\(pagerPrefix).metric")
            }
            Spacer(minLength: 4)
            HStack(spacing: 4) {
                Button {
                    pageIndex.wrappedValue = (safeCurrent - 1 + safeTotal) % safeTotal
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 11.0, weight: .bold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .frame(width: PolyLayoutTokens.minimumHitTargetDimension, height: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Previous page")
                .accessibilityIdentifier("\(pagerPrefix).prev")

                Text("\(safeCurrent + 1)/\(safeTotal)")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .frame(minWidth: 26)

                Button {
                    pageIndex.wrappedValue = (safeCurrent + 1) % safeTotal
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11.0, weight: .bold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .frame(width: PolyLayoutTokens.minimumHitTargetDimension, height: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Next page")
                .accessibilityIdentifier("\(pagerPrefix).next")
            }
        }
    }

    private func dojoMultiLineCatalogCard(
        title: String,
        telemetrySubtitle: String,
        isSelected: Bool,
        accessibilityID: String,
        palette: PolyThemePalette,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(PolyLayoutTokens.controlLabelFont(size: 11.0, weight: .semibold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.84)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(telemetrySubtitle)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.4, weight: .semibold))
                    .foregroundStyle(
                        isSelected
                            ? palette.accentTourbillonBrass.swiftUIColor
                            : palette.inkSecondary.swiftUIColor
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
            }
            .foregroundStyle(
                isSelected ? palette.accentTourbillonBrass.swiftUIColor : palette.inkPrimary.swiftUIColor
            )
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .frame(
                maxWidth: .infinity,
                minHeight: PolyLayoutTokens.minimumHitTargetDimension,
                alignment: .leading
            )
            .horologicalChipSurface(isSelected: false, cornerRadius: 10)
            .phosphorGlow(
                accent: palette.accentTourbillonBrass,
                isIlluminated: isSelected,
                cornerRadius: 10
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(accessibilityID)
    }

    private func sharedPolyrhythmFaultDrawer() -> some View {
        HorologyFaultDiagnosisDrawer(
            drawerHeaderTitle: "CONCENTRIC POLYRHYTHM FAULT DRILLS",
            identifierPrefix: "dojo",
            lessons: facade.polyrhythmFaultLessons,
            activeLesson: facade.activeFaultLesson,
            evaluation: facade.activeLessonEvaluation,
            onSelectLesson: { facade.activateFaultLesson($0) },
            onApplyReferenceRepair: {
                do {
                    try facade.applyReferenceSolutionForActiveLesson()
                } catch {}
            },
            onExitDrill: { facade.clearActiveFaultLesson() }
        )
    }
}
