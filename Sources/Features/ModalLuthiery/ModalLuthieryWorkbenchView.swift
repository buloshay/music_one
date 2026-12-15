import SwiftUI

/// 【职责说明】：渲染 Piece 2（`ModalLuthiery` 物理模态制琴工坊）完整自适应工作舱，聚合三态谐振体切换器、二维克拉尼驻波节线画布、三维等轴测模态衰减瀑布谱、赫兹接触滞回曲线仪、24 种制琴材料选择器及 12 节故障修复抽屉。
/// 【设计模式】：自适应工作舱组合视图模式（Piece 2 Adaptive Luthiery Workbench View）。
/// 【设计原则】：遵循单一职责原则（SRP）与 DRY 原则，复用 `HorologyCompactSubTabBar`、`HorologyFaultDiagnosisDrawer` 与 `HorologyParameterKnobStrip`，确保零跨工作舱重复代码与不低于 `44×44pt` 热区。
public struct ModalLuthieryWorkbenchView: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    @Bindable private var facade: ModalLuthieryFacade
    private let isCompactViewport: Bool
    @State private var materialPage: Int = 0

    /// 【业务意图】：绑定会话协调器与制琴工坊门面构造 Piece 2 主视图。
    /// 【边界条件】：挂载时自动刷新一次预计算快照，同步来自其他工作舱或命令面板的参数变更。
    /// 【副作用说明】：纯视图构造。
    public init(
        coordinator: PolyBoxSessionCoordinator,
        facade: ModalLuthieryFacade,
        isCompactViewport: Bool
    ) {
        self.coordinator = coordinator
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染自适应宽屏左右并排工作台或紧凑可滚动精密制琴仪表台
    public var body: some View {
        let palette = themeFactory.palette

        VStack(spacing: isCompactViewport ? 4 : PolyLayoutTokens.moduleGridSpacing) {
            workbenchHeaderAndBodySelector(palette: palette)

            if isCompactViewport {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 5) {
                        ChladniNodalPlateCanvas(facade: facade, isCompactViewport: true)
                        HorologyCompactSubTabBar(
                            identifierPrefix: "luthiery",
                            selection: $facade.activeInspectorTab
                        )
                        compactActiveSubInstrumentPanel(palette: palette)
                        HorologyParameterKnobStrip(
                            coordinator: coordinator,
                            addresses: [.youngsModulusNormalized, .plateAspectOrTension, .modalDecaySeconds, .rootNoteMidi],
                            isCompact: true
                        ) {
                            facade.recomputeAllPrecomputedSnapshots()
                        }
                    }
                    .padding(.bottom, 12)
                }
            } else {
                HStack(alignment: .top, spacing: PolyLayoutTokens.moduleGridSpacing) {
                    VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                        ChladniNodalPlateCanvas(facade: facade, isCompactViewport: false)
                        HorologyParameterKnobStrip(
                            coordinator: coordinator,
                            addresses: [.youngsModulusNormalized, .plateAspectOrTension, .modalDecaySeconds, .rootNoteMidi],
                            isCompact: false
                        ) {
                            facade.recomputeAllPrecomputedSnapshots()
                        }
                    }
                    .frame(maxWidth: .infinity)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                            ModalDecayWaterfallCanvas(facade: facade)
                            MalletHysteresisCurveCanvas(coordinator: coordinator, facade: facade)
                            materialCatalogAndBlueprintPanel(palette: palette)
                            sharedLuthieryFaultDrawer()
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .onAppear {
            facade.recomputeAllPrecomputedSnapshots()
            syncMaterialPage(for: facade.activeMaterial.id)
        }
        .onChange(of: facade.activeMaterial.id) { _, nextMaterialID in
            syncMaterialPage(for: nextMaterialID)
        }
    }

    private func workbenchHeaderAndBodySelector(palette: PolyThemePalette) -> some View {
        let currentBody = facade.activeBodyDescriptor

        return VStack(spacing: isCompactViewport ? 3 : 6) {
            HStack(spacing: 6) {
                Text(HorologyWorkbenchID.modalLuthiery.fullTitle.uppercased())
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .horologicalTelemetryPill(
                        horizontalPadding: isCompactViewport ? 8 : 10,
                        verticalPadding: isCompactViewport ? 3 : 5
                    )
                    .accessibilityIdentifier("stage.activeWorkbenchBadge")

                Spacer(minLength: 4)

                Text(conciseMaterialDisplayTitle(facade.activeMaterial.englishName))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .semibold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .lineLimit(1)
                    .horologicalTelemetryPill(
                        horizontalPadding: isCompactViewport ? 8 : 10,
                        verticalPadding: isCompactViewport ? 3 : 5
                    )
            }

            HStack(spacing: 6) {
                ForEach(ResonatorBodyDescriptor.allCases) { desc in
                    let isSelected = (currentBody == desc)
                    Button {
                        do {
                            try facade.selectResonatorBody(desc)
                        } catch {
                            // 满队列瞬态安全忽略
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: desc.symbolName)
                                .font(.system(size: 12.5, weight: .semibold))
                            Text(isCompactViewport ? desc.compactBadge : desc.fullTitle)
                                .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: isSelected ? .semibold : .medium))
                                .lineLimit(1)
                        }
                        .foregroundStyle(
                            isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                        )
                        .padding(.horizontal, isCompactViewport ? 8 : 12)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: isSelected, cornerRadius: 10)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(desc.fullTitle)
                    .accessibilityIdentifier("luthiery.body.\(desc.rawValue)")
                }
            }
        }
    }

    @ViewBuilder
    private func compactActiveSubInstrumentPanel(palette: PolyThemePalette) -> some View {
        switch facade.activeInspectorTab {
        case .modalWaterfall:
            ModalDecayWaterfallCanvas(facade: facade)
                .padding(.bottom, 4)
        case .malletHysteresis:
            MalletHysteresisCurveCanvas(coordinator: coordinator, facade: facade)
        case .materialBlueprint:
            materialCatalogAndBlueprintPanel(palette: palette)
        case .faultDiagnosis:
            sharedLuthieryFaultDrawer()
        }
    }

    private func sharedLuthieryFaultDrawer() -> some View {
        HorologyFaultDiagnosisDrawer(
            drawerHeaderTitle: "LUTHIERY FAULT DIAGNOSIS DRAWER",
            identifierPrefix: "luthiery",
            lessons: facade.luthieryFaultLessons,
            activeLesson: facade.activeFaultLesson,
            evaluation: facade.activeLessonEvaluation,
            onSelectLesson: { facade.activateFaultDiagnosisLesson($0) },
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

    private func materialCatalogAndBlueprintPanel(palette: PolyThemePalette) -> some View {
        let mat = facade.activeMaterial
        let bp = facade.dimensionalBlueprint
        let catalog = MaterialMechanicsCatalog.allMaterials
        let totalPages = max(1, (catalog.count + 3) / 4)
        let currentPage = min(max(materialPage, 0), totalPages - 1)
        let lowerBound = currentPage * 4
        let pageSlice = Array(catalog[lowerBound..<min(lowerBound + 4, catalog.count)])
        let isDaylight = (palette.mode == .ceramicDaylight)
        let gridColumns = [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)]

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("24 LUTHIERY MATERIALS & SI BLUEPRINT")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.84)
                    Text(String(format: "E=%.1f GPa · Q=%.0f", mat.youngsModulusExGPa, mat.mechanicalQualityFactorQ))
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                HStack(spacing: 4) {
                    Button {
                        materialPage = (currentPage - 1 + totalPages) % totalPages
                    } label: {
                        Text("‹")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 14.0, weight: .bold))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .frame(
                                minWidth: PolyLayoutTokens.minimumHitTargetDimension,
                                minHeight: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Previous Material Page")
                    .accessibilityIdentifier("luthiery.materialPagePrev")

                    Text("\(currentPage + 1)/\(totalPages)")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .monospacedDigit()
                        .frame(minWidth: 26)

                    Button {
                        materialPage = (currentPage + 1) % totalPages
                    } label: {
                        Text("›")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 14.0, weight: .bold))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .frame(
                                minWidth: PolyLayoutTokens.minimumHitTargetDimension,
                                minHeight: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Next Material Page")
                    .accessibilityIdentifier("luthiery.materialPageNext")
                }
            }

            LazyVGrid(columns: gridColumns, spacing: 6) {
                ForEach(pageSlice) { item in
                    let isChosen = (item.id == mat.id)
                    Button {
                        do {
                            try facade.applyAcousticMaterial(item)
                        } catch {
                            // 满环瞬态忽略
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(conciseMaterialDisplayTitle(item.englishName))
                                .font(PolyLayoutTokens.controlLabelFont(size: 11.2, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.80)
                            Text(String(format: "%.0f kg/m3 · %.1f GPa", item.densityKgPerM3, item.youngsModulusExGPa))
                                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.2, weight: .regular))
                                .lineLimit(1)
                                .minimumScaleFactor(0.78)
                        }
                        .foregroundStyle(
                            isChosen ? palette.accentTourbillonBrass.swiftUIColor : palette.inkPrimary.swiftUIColor
                        )
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension, alignment: .leading)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 10)
                        .phosphorGlow(accent: palette.accentTourbillonBrass, isIlluminated: isChosen, cornerRadius: 10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: (isDaylight && !isChosen) ? 1.35 : 0.0)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("luthiery.material.\(item.id)")
                }
            }

            HStack(spacing: 8) {
                Text(String(format: "SPAN %.1f mm", bp.primarySpanMillimeters))
                Text("·")
                Text(String(format: "THICK %.2f mm", bp.nominalThicknessMillimeters))
                Text("·")
                Text(String(format: "DRIFT %+.1f ct/10C", bp.thermalDriftCentsPerTenCelsius))
            }
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .medium))
            .foregroundStyle(palette.inkSecondary.swiftUIColor)
            .lineLimit(1)
            .minimumScaleFactor(0.85)
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
        .overlay(
            RoundedRectangle(cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius, style: .continuous)
                .strokeBorder(palette.bezelHairline.swiftUIColor, lineWidth: isDaylight ? 1.35 : 0.0)
        )
    }

    private func syncMaterialPage(for materialID: String) {
        if let idx = MaterialMechanicsCatalog.allMaterials.firstIndex(where: { $0.id == materialID }) {
            let targetPage = idx / 4
            if materialPage != targetPage {
                materialPage = targetPage
            }
        }
    }

    private func conciseMaterialDisplayTitle(_ rawTitle: String) -> String {
        let trimSuffixes = [
            " Soundboard",
            " Koto Wood",
            " Singing Bowl",
            " Acoustic Shell",
            " High-C Steel",
            " Alloy"
        ]
        var result = rawTitle
        for suffix in trimSuffixes where result.hasSuffix(suffix) {
            result = String(result.dropLast(suffix.count))
        }
        result = result
            .replacingOccurrences(of: "Quarter-Sawn ", with: "")
            .replacingOccurrences(of: "Kiln-Seasoned ", with: "")
            .replacingOccurrences(of: "Tempered Music-Box ", with: "")
            .replacingOccurrences(of: "Swiss Watchmaker ", with: "")
            .replacingOccurrences(of: "Reference Standard ", with: "")
            .replacingOccurrences(of: "Optical Fused ", with: "Fused ")
            .replacingOccurrences(of: "Gas-Nitrided ", with: "")
        return result
    }
}
