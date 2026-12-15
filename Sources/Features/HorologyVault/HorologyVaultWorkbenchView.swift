import SwiftUI
import UniformTypeIdentifiers

/// 【职责说明】：承载 Piece 6（`HorologyVault` 典藏馆、36 节声学与律动故障诊断课、5 通道 `CoreMIDI` 矩阵与 SHA-256 `.pbx` 备份舱）的主工作舱视图。
/// 【设计模式】：自适应组合工作舱视图（Piece 6 Adaptive Horology Vault Workbench View）。
/// 【设计原则】：遵循单一职责原则（SRP）与反 4.3 铁律，彻底禁用 `List`/`Form`/`TabView`，全按钮触控热区 `>= 44×44pt`，`iPad` 常规宽度采用双列陈列网。
public struct HorologyVaultWorkbenchView: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    @Bindable private var facade: HorologyVaultFacade
    private let isCompactViewport: Bool

    @State private var customSaveTitleDraft: String = ""
    @State private var isSavePromptExpanded: Bool = false
    @State private var renamingTargetID: String? = nil
    @State private var renameDraftTitle: String = ""
    @State private var isFileImporterPresented: Bool = false

    /// 【业务意图】：绑定顶层协调器与典藏馆门面构造 Piece 6 自适应工作舱视图。
    /// 【边界条件】：挂载时自动异步同步已落盘的收藏、自定义机芯、课程进度与 MIDI 跳线配置。
    /// 【副作用说明】：纯视图声明。
    public init(
        coordinator: PolyBoxSessionCoordinator,
        facade: HorologyVaultFacade,
        isCompactViewport: Bool
    ) {
        self.coordinator = coordinator
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染自适应 iPhone/iPad 的典藏馆、交互课程、CoreMIDI 与 SHA-256 备份工作舱
    public var body: some View {
        let palette = themeFactory.palette

        VStack(spacing: isCompactViewport ? 6 : PolyLayoutTokens.moduleGridSpacing) {
            vaultHeaderStrip(palette: palette)

            HorologyCompactSubTabBar(
                identifierPrefix: "vault",
                selection: $facade.activeSubSection
            )

            if let notice = facade.statusNotice {
                statusNoticeBanner(notice: notice, palette: palette)
            }

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: isCompactViewport ? 8 : PolyLayoutTokens.moduleGridSpacing) {
                    switch facade.activeSubSection {
                    case .mechanisms:
                        mechanismsCatalogSection(palette: palette)
                    case .lessons:
                        lessonsCurriculumSection(palette: palette)
                    case .midiMatrix:
                        HorologyVaultMidiMatrixPanel(
                            facade: facade,
                            isCompact: isCompactViewport
                        )
                    case .backupAndPrefs:
                        HorologyVaultBackupAndPrefsPanel(
                            coordinator: coordinator,
                            facade: facade,
                            isCompact: isCompactViewport,
                            onRequestImportArchive: { isFileImporterPresented = true }
                        )
                    }
                }
                .padding(.bottom, 26)
            }
            .verticalScrollEdgeFade(bottomFadeFraction: 0.05)
        }
        .task {
            await facade.hydrateVaultState()
        }
        .fileImporter(
            isPresented: $isFileImporterPresented,
            allowedContentTypes: [
                UTType(filenameExtension: "pbx") ?? .data,
                .data
            ],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case let .success(urls):
                if let pickedURL = urls.first {
                    Task {
                        await facade.importPbxFileURL(pickedURL)
                    }
                }
            case let .failure(error):
                facade.reportImportError(error)
            }
        }
    }

    private func vaultHeaderStrip(palette: PolyThemePalette) -> some View {
        HStack(spacing: 6) {
            Text(HorologyWorkbenchID.horologyVault.fullTitle.uppercased())
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                .accessibilityIdentifier("stage.activeWorkbenchBadge")

            Spacer(minLength: 4)

            Text("\(facade.totalMechanismCount) MECHS · \(facade.inspectedLessonCount)/36 LESSONS")
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                .accessibilityIdentifier("vault.summaryBadge")
        }
    }

    private func statusNoticeBanner(notice: VaultStatusNotice, palette: PolyThemePalette) -> some View {
        let accent = notice.isWarning
            ? palette.accentCopperHarmonic.swiftUIColor
            : palette.accentCeladonPhosphor.swiftUIColor

        return HStack(spacing: 8) {
            Image(systemName: notice.isWarning ? "shield.lefthalf.filled.trianglebadge.exclamationmark" : "checkmark.seal.fill")
                .font(.system(size: 14.0, weight: .semibold))
                .foregroundStyle(accent)

            VStack(alignment: .leading, spacing: 2) {
                Text(notice.title)
                    .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                Text(notice.detail)
                    .font(PolyLayoutTokens.controlLabelFont(size: 11.0, weight: .regular))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    .lineLimit(2)
            }

            Spacer(minLength: 4)

            Button {
                facade.dismissStatusNotice()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12.0, weight: .bold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    .frame(
                        width: PolyLayoutTokens.minimumHitTargetDimension,
                        height: PolyLayoutTokens.minimumHitTargetDimension
                    )
                    .horologicalChipSurface(isSelected: false, cornerRadius: 9)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss vault notice")
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 12, innerPadding: 8)
    }

    // MARK: - Section 1: 48 Factory & Custom Mechanism Vault

    private func mechanismsCatalogSection(palette: PolyThemePalette) -> some View {
        let cards = facade.visibleMechanismCards()
        let showcaseItem = cards.first(where: { $0.id == facade.activeMechanismID }) ?? cards.first
        return VStack(alignment: .leading, spacing: isCompactViewport ? 6 : 8) {
            mechanismSearchAndFilterCard(palette: palette, visibleCount: cards.count)

            if isSavePromptExpanded {
                saveCustomMechanismCard(palette: palette)
            }

            if let featured = showcaseItem {
                HorologyActiveMechanismShowcaseBanner(
                    item: featured,
                    isCompact: isCompactViewport
                )
            }

            if cards.isEmpty {
                emptyVaultFilterState(palette: palette)
            } else if isCompactViewport {
                LazyVStack(spacing: 7) {
                    ForEach(cards) { card in
                        mechanismCardView(card, palette: palette)
                    }
                }
            } else {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10)
                    ],
                    spacing: 10
                ) {
                    ForEach(cards) { card in
                        mechanismCardView(card, palette: palette)
                    }
                }
            }
        }
    }

    private func mechanismSearchAndFilterCard(palette: PolyThemePalette, visibleCount: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 13.0, weight: .semibold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    TextField(
                        "Search presets or ratios",
                        text: $facade.mechanismSearchQuery,
                        prompt: Text("Search presets or ratios")
                            .foregroundStyle(palette.inkPrimary.swiftUIColor.opacity(0.68))
                    )
                        .font(PolyLayoutTokens.controlLabelFont(size: 13.0))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .accessibilityIdentifier("vault.searchField")
                }
                .padding(.horizontal, 10)
                .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                .horologicalChipSurface(isSelected: false, cornerRadius: 10)

                Button {
                    facade.showFavoritesOnly.toggle()
                } label: {
                    Image(systemName: facade.showFavoritesOnly ? "star.fill" : "star")
                        .font(.system(size: 14.0, weight: .semibold))
                        .foregroundStyle(
                            facade.showFavoritesOnly
                                ? palette.onBrassInk.swiftUIColor
                                : palette.accentTourbillonBrass.swiftUIColor
                        )
                        .frame(
                            width: PolyLayoutTokens.minimumHitTargetDimension,
                            height: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: facade.showFavoritesOnly, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Filter starred mechanisms")
                .accessibilityIdentifier("vault.favoritesOnlyToggle")

                Button {
                    isSavePromptExpanded.toggle()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 13.0, weight: .semibold))
                        if !isCompactViewport {
                            Text("Save Current")
                                .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                        }
                    }
                    .foregroundStyle(palette.onBrassInk.swiftUIColor)
                    .padding(.horizontal, 10)
                    .frame(
                        minWidth: PolyLayoutTokens.minimumHitTargetDimension,
                        minHeight: PolyLayoutTokens.minimumHitTargetDimension
                    )
                    .horologicalChipSurface(isSelected: true, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Save current mechanism preset")
                .accessibilityIdentifier("vault.saveCurrentButton")
            }

            if isCompactViewport {
                // iPhone 紧凑模式采用紧致流式多行胶囊布局，确保 7 枚声学家族标签完整显示且首屏同时露出 #01 与 #02 机芯卡
                HorologyFlowLayout(horizontalSpacing: 5, verticalSpacing: 5) {
                    familyChip(title: "All 48", isSelected: facade.selectedFamilyFilter == nil, id: "all", palette: palette) {
                        facade.selectedFamilyFilter = nil
                    }
                    ForEach(HorologyAcousticFamily.allCases) { family in
                        familyChip(
                            title: family.shortBadge,
                            isSelected: facade.selectedFamilyFilter == family,
                            id: family.rawValue,
                            palette: palette
                        ) {
                            facade.selectedFamilyFilter = (facade.selectedFamilyFilter == family) ? nil : family
                        }
                    }
                }
            } else {
                HStack(alignment: .center, spacing: 8) {
                    HorologyFlowLayout(horizontalSpacing: 6, verticalSpacing: 6) {
                        familyChip(title: "All 48", isSelected: facade.selectedFamilyFilter == nil, id: "all", palette: palette) {
                            facade.selectedFamilyFilter = nil
                        }
                        ForEach(HorologyAcousticFamily.allCases) { family in
                            familyChip(
                                title: family.shortBadge,
                                isSelected: facade.selectedFamilyFilter == family,
                                id: family.rawValue,
                                palette: palette
                            ) {
                                facade.selectedFamilyFilter = (facade.selectedFamilyFilter == family) ? nil : family
                            }
                        }
                    }

                    Spacer(minLength: 4)

                    Text("\(visibleCount) SHOWING")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                }
            }
        }
        .horologicalBezel(isElevatedCard: false, cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius, innerPadding: isCompactViewport ? 7 : 10)
    }

    private func familyChip(
        title: String,
        isSelected: Bool,
        id: String,
        palette: PolyThemePalette,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.8, weight: .bold))
                .foregroundStyle(isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, isCompactViewport ? 10 : 11)
                .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                .horologicalChipSurface(isSelected: isSelected, cornerRadius: 9)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("vault.familyFilter.\(id)")
    }

    private func saveCustomMechanismCard(palette: PolyThemePalette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ARCHIVE CURRENT MECHANISM SNAPSHOT")
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

            HStack(spacing: 8) {
                TextField("English mechanism title (e.g. Kyoto Brass 5:7)", text: $customSaveTitleDraft)
                    .font(PolyLayoutTokens.controlLabelFont(size: 13.0))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .padding(.horizontal, 10)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: false, cornerRadius: 10)

                Button {
                    let draft = customSaveTitleDraft
                    customSaveTitleDraft = ""
                    isSavePromptExpanded = false
                    Task {
                        await facade.captureCurrentMechanismAsCustom(englishTitle: draft)
                    }
                } label: {
                    Text("Archive")
                        .font(PolyLayoutTokens.controlLabelFont(size: 12.5, weight: .semibold))
                        .foregroundStyle(palette.onBrassInk.swiftUIColor)
                        .padding(.horizontal, 14)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: true, cornerRadius: 10)
                }
                .buttonStyle(.plain)
            }
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 12, innerPadding: 10)
    }

    private func familyAccentColor(for family: HorologyAcousticFamily, palette: PolyThemePalette) -> Color {
        switch family {
        case .swissTourbillon: return palette.accentTourbillonBrass.swiftUIColor
        case .kyotoSuikinkutsu: return palette.accentCeladonPhosphor.swiftUIColor
        case .balineseGamelanBronze: return palette.accentCopperHarmonic.swiftUIColor
        case .euclideanHandpan: return palette.accentCobaltGear.swiftUIColor
        case .baroquePlanetary: return palette.accentTourbillonBrass.swiftUIColor
        case .microtonalPendulum: return palette.accentCeladonPhosphor.swiftUIColor
        }
    }

    private func mechanismCardView(_ item: HorologyVaultCardItem, palette: PolyThemePalette) -> some View {
        let isActive = (item.id == facade.activeMechanismID)
        let familyTint = familyAccentColor(for: item.preset.family, palette: palette)
        return HStack(spacing: 0) {
            Capsule(style: .continuous)
                .fill(familyTint.opacity(isActive ? 0.95 : 0.65))
                .frame(width: 3.5)
                .padding(.vertical, 6)
                .padding(.trailing, 7)

            VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 8) {
                MechanismMicroPolygonBadgeCanvas(spec: item.thumbnailSpec, isActive: isActive)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(item.isCustom ? "CUSTOM #\(item.preset.catalogNumber)" : String(format: "#%02d", item.preset.catalogNumber))
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                            .foregroundStyle(
                                item.isCustom
                                    ? palette.accentCeladonPhosphor.swiftUIColor
                                    : palette.inkSecondary.swiftUIColor
                            )

                        Text(item.preset.polyrhythmRatioBadge)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                            .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                            .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: 2)
                    }

                    Text(item.preset.englishTitle)
                        .font(PolyLayoutTokens.instrumentTitleFont(size: 15.0))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.84)

                    Text("\(item.materialName) · \(item.temperamentBadge)")
                        .font(PolyLayoutTokens.controlLabelFont(size: 11.0, weight: .medium))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.84)
                }

                Spacer(minLength: 2)

                Button {
                    Task {
                        await facade.toggleFavorite(mechanismID: item.id)
                    }
                } label: {
                    Image(systemName: item.isFavorite ? "star.fill" : "star")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(
                            item.isFavorite
                                ? palette.accentTourbillonBrass.swiftUIColor
                                : palette.inkSecondary.swiftUIColor
                        )
                        .frame(
                            width: PolyLayoutTokens.minimumHitTargetDimension,
                            height: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Favorite \(item.preset.englishTitle)")
                .accessibilityIdentifier("vault.favoriteButton.\(item.id)")
            }

            if renamingTargetID == item.id {
                HStack(spacing: 6) {
                    TextField("New English title", text: $renameDraftTitle)
                        .font(PolyLayoutTokens.controlLabelFont(size: 12.5))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .padding(.horizontal, 8)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 8)

                    Button {
                        let nextTitle = renameDraftTitle
                        renamingTargetID = nil
                        Task {
                            await facade.renameCustomMechanism(id: item.id, newEnglishTitle: nextTitle)
                        }
                    } label: {
                        Text("Apply")
                            .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                            .foregroundStyle(palette.onBrassInk.swiftUIColor)
                            .padding(.horizontal, 12)
                            .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                            .horologicalChipSurface(isSelected: true, cornerRadius: 8)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 6) {
                HStack(spacing: 4) {
                    Image(systemName: item.preset.family.symbolName)
                        .font(.system(size: 9.5, weight: .bold))
                    Text(item.preset.family.shortBadge.uppercased())
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: .bold))
                }
                .foregroundStyle(familyTint)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(
                    Capsule()
                        .fill(familyTint.opacity(palette.mode == .ceramicDaylight ? 0.12 : 0.16))
                        .overlay(Capsule().stroke(familyTint.opacity(0.32), lineWidth: 0.8))
                )

                if item.isCustom {
                    Button {
                        renamingTargetID = (renamingTargetID == item.id) ? nil : item.id
                        renameDraftTitle = item.preset.englishTitle
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 13.0, weight: .semibold))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .frame(
                                width: PolyLayoutTokens.minimumHitTargetDimension,
                                height: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Rename \(item.preset.englishTitle)")

                    Button {
                        Task {
                            await facade.deleteCustomMechanism(id: item.id)
                        }
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 13.0, weight: .semibold))
                            .foregroundStyle(palette.accentCopperHarmonic.swiftUIColor)
                            .frame(
                                width: PolyLayoutTokens.minimumHitTargetDimension,
                                height: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Delete \(item.preset.englishTitle)")
                }

                Spacer(minLength: 4)

                Button {
                    do {
                        try facade.activateMechanism(withID: item.id)
                    } catch {
                        // 错误由协调器状态横幅呈现
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: isActive ? "checkmark.circle.fill" : "play.fill")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundStyle(
                                isActive
                                    ? palette.onBrassInk.swiftUIColor
                                    : palette.accentTourbillonBrass.swiftUIColor
                            )
                        Text(isActive ? "Active" : "Engage")
                            .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .bold))
                            .foregroundStyle(
                                isActive
                                    ? palette.onBrassInk.swiftUIColor
                                    : palette.inkPrimary.swiftUIColor
                            )
                    }
                    .padding(.horizontal, 14)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(
                        isSelected: isActive,
                        activeFill: palette.accentTourbillonBrass,
                        activeStroke: palette.accentTourbillonBrass,
                        inactiveIsPanelSurface: false,
                        cornerRadius: 9
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(
                                palette.accentTourbillonBrass.swiftUIColor.opacity(isActive ? 0.0 : 0.65),
                                lineWidth: 1.1
                            )
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vault.loadButton.\(item.id)")
            }
            }
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 14, innerPadding: 9)
        .phosphorGlow(
            accent: palette.accentTourbillonBrass,
            isIlluminated: isActive,
            cornerRadius: 14
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("vault.mechanismCard.\(item.id)")
    }

    private func emptyVaultFilterState(palette: PolyThemePalette) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "archivebox")
                .font(.system(size: 24.0))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
            Text("No matching horological mechanisms")
                .font(PolyLayoutTokens.controlLabelFont(size: 13.5, weight: .semibold))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
            Button {
                facade.mechanismSearchQuery = ""
                facade.selectedFamilyFilter = nil
                facade.showFavoritesOnly = false
            } label: {
                Text("Reset Filters")
                    .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                    .foregroundStyle(palette.onBrassInk.swiftUIColor)
                    .padding(.horizontal, 14)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: true, cornerRadius: 9)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .horologicalBezel(isElevatedCard: true, cornerRadius: 14, innerPadding: 16)
    }

    // MARK: - Section 2: 36 Interactive Acoustics & Polyrhythm Fault Lessons

    private func lessonsCurriculumSection(palette: PolyThemePalette) -> some View {
        let lessons = facade.visibleLessons()
        let inspectedSet = Set(facade.archivePayload.inspectedLessonIDs)

        return VStack(alignment: .leading, spacing: 8) {
            if let activeLesson = facade.inspectedLesson, let eval = facade.inspectedLessonEvaluation {
                activeLessonConsoleCard(lesson: activeLesson, eval: eval, palette: palette)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 13.0, weight: .semibold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                    TextField("Search 36 acoustic & polyrhythm fault drills...", text: $facade.lessonSearchQuery)
                        .font(PolyLayoutTokens.controlLabelFont(size: 13.0))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                }
                .padding(.horizontal, 10)
                .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                .horologicalChipSurface(isSelected: false, cornerRadius: 10)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        chapterChip(title: "All 36", isSelected: facade.selectedChapterFilter == nil, palette: palette) {
                            facade.selectedChapterFilter = nil
                        }
                        ForEach(Array(HorologyCurriculumChapter.allCases.enumerated()), id: \.offset) { idx, chapter in
                            chapterChip(
                                title: "Ch. \(idx + 1)",
                                isSelected: facade.selectedChapterFilter == chapter,
                                palette: palette
                            ) {
                                facade.selectedChapterFilter = (facade.selectedChapterFilter == chapter) ? nil : chapter
                            }
                        }
                    }
                }
            }
            .horologicalBezel(isElevatedCard: false, cornerRadius: 14, innerPadding: 10)

            if isCompactViewport {
                LazyVStack(spacing: 8) {
                    ForEach(lessons) { lesson in
                        lessonCardView(lesson, isInspected: inspectedSet.contains(lesson.id), palette: palette)
                    }
                }
            } else {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10)
                    ],
                    spacing: 10
                ) {
                    ForEach(lessons) { lesson in
                        lessonCardView(lesson, isInspected: inspectedSet.contains(lesson.id), palette: palette)
                    }
                }
            }
        }
    }

    private func chapterChip(
        title: String,
        isSelected: Bool,
        palette: PolyThemePalette,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                .foregroundStyle(isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                .padding(.horizontal, 12)
                .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                .horologicalChipSurface(isSelected: isSelected, cornerRadius: 9)
        }
        .buttonStyle(.plain)
    }

    private func activeLessonConsoleCard(
        lesson: InteractiveHorologyLesson,
        eval: LessonDiagnosisEvaluationResult,
        palette: PolyThemePalette
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(lesson.numberedLessonTitle)
                    .font(PolyLayoutTokens.instrumentTitleFont(size: 15.5))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                Spacer(minLength: 4)
                Text(eval.isFullyRepaired ? "VERIFIED 100%" : String(format: "%.0f%% PASS", eval.completionFraction * 100.0))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                    .foregroundStyle(
                        eval.isFullyRepaired
                            ? palette.accentCeladonPhosphor.swiftUIColor
                            : palette.accentCopperHarmonic.swiftUIColor
                    )
                    .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
            }

            Text(lesson.acousticPhysicsBrief)
                .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .regular))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)

            ForEach(Array(eval.checkDetails.enumerated()), id: \.offset) { _, detail in
                HStack(spacing: 6) {
                    Image(systemName: detail.isSatisfied ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(
                            detail.isSatisfied
                                ? palette.accentCeladonPhosphor.swiftUIColor
                                : palette.accentCopperHarmonic.swiftUIColor
                        )
                    Text("\(detail.requirementTitle): \(detail.measuredReadout)")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .medium))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .lineLimit(2)
                }
            }

            HStack(spacing: 8) {
                Button {
                    Task {
                        await facade.applyReferenceRepairForInspectedLesson()
                    }
                } label: {
                    Text("Apply Reference Repair")
                        .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                        .foregroundStyle(palette.onBrassInk.swiftUIColor)
                        .padding(.horizontal, 14)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: true, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vault.lessonRepairButton.\(lesson.id)")

                Button {
                    facade.refreshInspectedLessonEvaluation()
                } label: {
                    Text("Re-Audit")
                        .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .padding(.horizontal, 12)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                }
                .buttonStyle(.plain)
            }
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 14, innerPadding: 12)
        .phosphorGlow(
            accent: eval.isFullyRepaired ? palette.accentCeladonPhosphor : palette.accentCopperHarmonic,
            isIlluminated: true,
            cornerRadius: 14
        )
    }

    private func lessonCardView(
        _ lesson: InteractiveHorologyLesson,
        isInspected: Bool,
        palette: PolyThemePalette
    ) -> some View {
        let isActive = (facade.inspectedLesson?.id == lesson.id)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(String(format: "L%02d · TIER %d", lesson.lessonNumber, lesson.difficultyTier))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

                Spacer(minLength: 4)

                if isInspected {
                    Text("PASSED")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                        .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: 2)
                }
            }

            Text(lesson.englishTitle)
                .font(PolyLayoutTokens.instrumentTitleFont(size: 14.5))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                .lineLimit(2)

            Text(lesson.faultSymptomSummary)
                .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .regular))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .lineLimit(2)

            HStack(spacing: 8) {
                Button {
                    facade.injectLessonFaultState(lesson)
                } label: {
                    Text(isActive ? "Fault Active" : "Inject Fault")
                        .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                        .foregroundStyle(isActive ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                        .padding(.horizontal, 12)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: isActive, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vault.lessonFaultButton.\(lesson.id)")

                Spacer(minLength: 4)

                Text(lesson.chapter.primaryWorkbench.compactRailLabel.uppercased())
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .semibold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 14, innerPadding: 10)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("vault.lessonCard.\(lesson.id)")
    }
}
