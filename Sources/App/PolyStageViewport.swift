import SwiftUI

/// 【职责说明】：承载一体式钟表声学硬件机壳、顶部机芯遥测与 Undo/Redo/CommandPalette 工具栏、六档自适应凸轮导航（`HorologyCamModeRail`）及工作舱动态路由的主视口。
/// 【设计模式】：自适应组合机壳与策略路由视口（Adaptive Horological Chassis Shell）。
/// 【设计原则】：遵循单一职责原则（SRP）与迪米特法则（LoD），彻底禁用系统 `TabView`/`List`/`Form`，所有按钮触控热区 `>= 44×44pt`，`View.body` 零物理积分运算。
public struct PolyStageViewport: View {
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    private let kineticArenaFacade: KineticArenaFacade
    private let modalLuthieryFacade: ModalLuthieryFacade
    private let microtonalForgeFacade: MicrotonalForgeFacade
    private let soundboxLooperFacade: SoundboxLooperFacade
    private let polyrhythmDojoFacade: PolyrhythmDojoFacade
    private let horologyVaultFacade: HorologyVaultFacade

    @State private var isCommandPalettePresented: Bool = false
    @State private var isObservatoryPresented: Bool

    /// 【业务意图】：绑定顶层会话协调器及各已挂载工作舱门面构造一体式自适应机壳视口，并按启动参数决定是否直接展开科学天文台。
    /// 【边界条件】：自动从协调器解析当前活跃的 `PolyThemeFactory` 并注入整棵子树环境；`initialObservatoryPresented` 默认从 `PolyBoxLaunchConfig` 解析，保持全部既有调用方零改动兼容。
    /// 【副作用说明】：纯视图声明。
    public init(
        coordinator: PolyBoxSessionCoordinator,
        kineticArenaFacade: KineticArenaFacade,
        modalLuthieryFacade: ModalLuthieryFacade,
        microtonalForgeFacade: MicrotonalForgeFacade,
        soundboxLooperFacade: SoundboxLooperFacade,
        polyrhythmDojoFacade: PolyrhythmDojoFacade,
        horologyVaultFacade: HorologyVaultFacade,
        initialObservatoryPresented: Bool = PolyBoxLaunchConfig().launchObservatoryPresented
    ) {
        self.coordinator = coordinator
        self.kineticArenaFacade = kineticArenaFacade
        self.modalLuthieryFacade = modalLuthieryFacade
        self.microtonalForgeFacade = microtonalForgeFacade
        self.soundboxLooperFacade = soundboxLooperFacade
        self.polyrhythmDojoFacade = polyrhythmDojoFacade
        self.horologyVaultFacade = horologyVaultFacade
        self._isObservatoryPresented = State(initialValue: initialObservatoryPresented)
    }

    /// 渲染自适应 iPhone `.safeAreaInset(edge: .bottom)` 零遮挡凸轮轨与 iPad `>= 860pt` 双栏精密控制台
    public var body: some View {
        let factory = coordinator.activeThemeFactory
        let palette = factory.palette

        GeometryReader { proxy in
            let isShortLandscapeHeight = proxy.size.height < 520.0
            let isRegularDualColumn = proxy.size.width >= PolyLayoutTokens.dualColumnWorkbenchMinWidth && !isShortLandscapeHeight
            let showSideConsole = proxy.size.width >= 980.0 && !isShortLandscapeHeight
            let outerPad = proxy.size.width < PolyLayoutTokens.compactMaxWidth
                ? PolyLayoutTokens.compactOuterPadding
                : PolyLayoutTokens.chassisOuterPadding

            ZStack {
                palette.chassisVoid.swiftUIColor
                    .ignoresSafeArea()

                if showSideConsole {
                    HStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                        makeCamRail(style: .regularSideConsole)
                            .frame(width: 248.0)

                        VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                            mechanismHeaderStrip(palette: palette, isCompact: false)
                            alertBannerIfPresent(palette: palette)
                            routedWorkbenchContent(palette: palette, factory: factory, isCompact: false)
                        }
                    }
                    .padding(outerPad)
                } else {
                    VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                        mechanismHeaderStrip(palette: palette, isCompact: !isRegularDualColumn)
                        alertBannerIfPresent(palette: palette)
                        routedWorkbenchContent(palette: palette, factory: factory, isCompact: !isRegularDualColumn)
                    }
                    .padding(.horizontal, outerPad)
                    .padding(.top, 6)
                    .padding(.bottom, 6)
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        makeCamRail(style: .compactBottomDock)
                    }
                }
            }
        }
        .environment(\.polyThemeFactory, factory)
        .preferredColorScheme(factory.systemColorScheme)
        .sheet(isPresented: $isCommandPalettePresented) {
            HorologyCommandPaletteSheet(
                onDismiss: { isCommandPalettePresented = false },
                onExecuteItem: { item in
                    executeCommandPaletteAction(item)
                }
            )
            .environment(\.polyThemeFactory, factory)
            .preferredColorScheme(factory.systemColorScheme)
        }
        .fullScreenCover(isPresented: $isObservatoryPresented) {
            ScientificObservatoryRootView(
                palette: palette,
                onDismiss: { isObservatoryPresented = false },
                onLoadMechanismPreset: { preset in
                    coordinator.loadMechanismPreset(preset)
                    isObservatoryPresented = false
                }
            )
            .environment(\.polyThemeFactory, factory)
            .preferredColorScheme(factory.systemColorScheme)
        }
    }

    private func makeCamRail(style: CamRailPlacementStyle) -> some View {
        HorologyCamModeRail(
            activeWorkbench: coordinator.activeWorkbench,
            placementStyle: style,
            activeRatioBadge: coordinator.activePolyrhythmRatioSummary,
            masterTempoBinding: Binding(
                get: { coordinator.value(for: .masterTempoBpm) },
                set: { coordinator.setParameterLive(.masterTempoBpm, rawValue: $0) }
            ),
            onCommitTempo: { prev, next in
                coordinator.commitParameterMutation(.masterTempoBpm, from: prev, to: next)
            },
            onOpenCommandPalette: {
                isCommandPalettePresented = true
            },
            onSelectWorkbench: { destination in
                kineticArenaFacade.hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
                coordinator.selectWorkbench(destination)
            }
        )
    }

    private func mechanismHeaderStrip(palette: PolyThemePalette, isCompact: Bool) -> some View {
        Group {
            if isCompact {
                VStack(spacing: 4) {
                    HStack(spacing: 6) {
                        Text(coordinator.activePresetTitle)
                            .font(PolyLayoutTokens.instrumentTitleFont(size: 14.5))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)
                            .layoutPriority(1)

                        Spacer(minLength: 4)

                        compactTelemetryCapsule(palette: palette)
                    }

                    HStack(spacing: 5) {
                        headerIconButton(
                            symbol: "scope",
                            compactMicroLabel: "LAB",
                            accessibilityTitle: "Scientific Observatory",
                            identifierOverride: "header.scientificObservatory",
                            tintOverride: palette.accentTourbillonBrass.swiftUIColor,
                            isEnabled: true,
                            isCompactExpanded: true,
                            palette: palette
                        ) {
                            isObservatoryPresented = true
                        }

                        headerIconButton(
                            symbol: "command",
                            compactMicroLabel: "CMD",
                            accessibilityTitle: "Command Palette",
                            identifierOverride: "header.commandPalette",
                            tintOverride: palette.accentCeladonPhosphor.swiftUIColor,
                            isEnabled: true,
                            isCompactExpanded: true,
                            palette: palette
                        ) {
                            isCommandPalettePresented = true
                        }

                        headerIconButton(
                            symbol: "arrow.uturn.backward",
                            compactMicroLabel: "UNDO",
                            accessibilityTitle: "Undo",
                            isEnabled: coordinator.commandHistory.canUndo,
                            isCompactExpanded: true,
                            palette: palette
                        ) {
                            coordinator.performUndo()
                        }

                        headerIconButton(
                            symbol: "arrow.uturn.forward",
                            compactMicroLabel: "REDO",
                            accessibilityTitle: "Redo",
                            isEnabled: coordinator.commandHistory.canRedo,
                            isCompactExpanded: true,
                            palette: palette
                        ) {
                            coordinator.performRedo()
                        }

                        headerIconButton(
                            symbol: coordinator.themeMode.symbolName,
                            compactMicroLabel: "THEME",
                            accessibilityTitle: "Switch Visual Theme",
                            identifierOverride: "header.themeToggle",
                            tintOverride: palette.accentTourbillonBrass.swiftUIColor,
                            isEnabled: true,
                            isCompactExpanded: true,
                            palette: palette
                        ) {
                            let nextTheme: HorologyThemeMode = (coordinator.themeMode == .smokedObsidian)
                                ? .ceramicDaylight
                                : .smokedObsidian
                            coordinator.setThemeMode(nextTheme, userInitiated: true)
                        }
                    }
                }
            } else {
                HStack(spacing: 6) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(coordinator.activePresetTitle)
                            .font(PolyLayoutTokens.instrumentTitleFont(size: 17.5))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        HStack(spacing: 5) {
                            Text("RATIO \(coordinator.activePolyrhythmRatioSummary)")
                                .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .semibold))
                                .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

                            Text("·")
                                .foregroundStyle(palette.inkSecondary.swiftUIColor)

                            Text(PolyParameterAddress.temperamentIndex.formattedReadout(for: coordinator.value(for: .temperamentIndex)))
                                .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .medium))
                                .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    }

                    Spacer(minLength: 4)

                    HStack(spacing: 4) {
                        headerIconButton(
                            symbol: "scope",
                            accessibilityTitle: "Scientific Observatory",
                            identifierOverride: "header.scientificObservatory",
                            tintOverride: palette.accentTourbillonBrass.swiftUIColor,
                            isEnabled: true,
                            palette: palette
                        ) {
                            isObservatoryPresented = true
                        }

                        headerIconButton(
                            symbol: "command",
                            accessibilityTitle: "Command Palette",
                            identifierOverride: "header.commandPalette",
                            tintOverride: palette.accentCeladonPhosphor.swiftUIColor,
                            isEnabled: true,
                            palette: palette
                        ) {
                            isCommandPalettePresented = true
                        }

                        headerIconButton(
                            symbol: "arrow.uturn.backward",
                            accessibilityTitle: "Undo",
                            isEnabled: coordinator.commandHistory.canUndo,
                            palette: palette
                        ) {
                            coordinator.performUndo()
                        }

                        headerIconButton(
                            symbol: "arrow.uturn.forward",
                            accessibilityTitle: "Redo",
                            isEnabled: coordinator.commandHistory.canRedo,
                            palette: palette
                        ) {
                            coordinator.performRedo()
                        }

                        headerIconButton(
                            symbol: coordinator.themeMode.symbolName,
                            accessibilityTitle: "Switch Visual Theme",
                            identifierOverride: "header.themeToggle",
                            tintOverride: palette.accentTourbillonBrass.swiftUIColor,
                            isEnabled: true,
                            palette: palette
                        ) {
                            let nextTheme: HorologyThemeMode = (coordinator.themeMode == .smokedObsidian)
                                ? .ceramicDaylight
                                : .smokedObsidian
                            coordinator.setThemeMode(nextTheme, userInitiated: true)
                        }
                    }
                }
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: isCompact ? 7 : 10
        )
    }

    private func compactTelemetryCapsule(palette: PolyThemePalette) -> some View {
        let temperamentName = PolyParameterAddress.temperamentIndex.formattedReadout(
            for: coordinator.value(for: .temperamentIndex)
        )
        return HStack(spacing: 4) {
            Text("RATIO \(coordinator.activePolyrhythmRatioSummary)")
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

            Text("·")
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)

            Text(temperamentName)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.82)
        .fixedSize(horizontal: true, vertical: false)
        .horologicalTelemetryPill(horizontalPadding: 7.0, verticalPadding: 3.0)
    }

    private func headerIconButton(
        symbol: String,
        compactMicroLabel: String? = nil,
        accessibilityTitle: String,
        identifierOverride: String? = nil,
        tintOverride: Color? = nil,
        isEnabled: Bool,
        isCompactExpanded: Bool = false,
        palette: PolyThemePalette,
        action: @escaping () -> Void
    ) -> some View {
        let resolvedTint = tintOverride ?? (isEnabled ? palette.inkPrimary.swiftUIColor : palette.inkDisabled.swiftUIColor)
        let resolvedIdentifier = identifierOverride ?? "header.\(accessibilityTitle.lowercased())"
        return Button {
            guard isEnabled else { return }
            action()
        } label: {
            Group {
                if isCompactExpanded, let microLabel = compactMicroLabel {
                    HStack(spacing: 3) {
                        Image(systemName: symbol)
                            .font(.system(size: 12.0, weight: .semibold))
                        Text(microLabel)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.0, weight: .bold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .foregroundStyle(resolvedTint)
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                } else {
                    Image(systemName: symbol)
                        .font(.system(size: 14.0, weight: .semibold))
                        .foregroundStyle(resolvedTint)
                        .frame(
                            width: PolyLayoutTokens.minimumHitTargetDimension,
                            height: PolyLayoutTokens.minimumHitTargetDimension
                        )
                }
            }
            .horologicalChipSurface(isSelected: false, cornerRadius: 10)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityTitle)
        .accessibilityValue(isEnabled ? "Available" : "Unavailable")
        .accessibilityIdentifier(resolvedIdentifier)
    }

    @ViewBuilder
    private func alertBannerIfPresent(palette: PolyThemePalette) -> some View {
        if let alert = coordinator.activeAlertBanner {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(palette.accentCopperHarmonic.swiftUIColor)

                VStack(alignment: .leading, spacing: 2) {
                    Text(alert.title)
                        .font(PolyLayoutTokens.controlLabelFont(size: 12.5, weight: .semibold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    Text(alert.recoveryGuidance)
                        .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .regular))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(2)
                }

                Spacer(minLength: 4)

                Button {
                    coordinator.dismissAlertBanner()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .frame(
                            width: PolyLayoutTokens.minimumHitTargetDimension,
                            height: PolyLayoutTokens.minimumHitTargetDimension
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss diagnostic alert")
            }
            .horologicalBezel(isElevatedCard: true, cornerRadius: 12, innerPadding: 8)
        }
    }

    @ViewBuilder
    private func routedWorkbenchContent(
        palette: PolyThemePalette,
        factory: any PolyThemeFactory,
        isCompact: Bool
    ) -> some View {
        switch coordinator.activeWorkbench {
        case .kineticArena:
            KineticArenaWorkbenchView(
                coordinator: coordinator,
                facade: kineticArenaFacade,
                isCompactViewport: isCompact
            )
        case .modalLuthiery:
            ModalLuthieryWorkbenchView(
                coordinator: coordinator,
                facade: modalLuthieryFacade,
                isCompactViewport: isCompact
            )
        case .euclideanMicrotonal:
            EuclideanMicrotonalWorkbenchView(
                coordinator: coordinator,
                facade: microtonalForgeFacade,
                isCompactViewport: isCompact
            )
        case .soundboxLooper:
            SoundboxLooperWorkbenchView(
                coordinator: coordinator,
                facade: soundboxLooperFacade,
                isCompactViewport: isCompact
            )
        case .polyrhythmDojo:
            PolyrhythmDojoWorkbenchView(
                coordinator: coordinator,
                facade: polyrhythmDojoFacade,
                isCompactViewport: isCompact
            )
        case .horologyVault:
            HorologyVaultWorkbenchView(
                coordinator: coordinator,
                facade: horologyVaultFacade,
                isCompactViewport: isCompact
            )
        }
    }

    private func executeCommandPaletteAction(_ item: HorologyCommandPaletteItem) {
        kineticArenaFacade.hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
        switch item.action {
        case let .switchWorkbench(wb):
            coordinator.selectWorkbench(wb)
        case let .switchTopology(modeIdx):
            coordinator.selectWorkbench(.kineticArena)
            do {
                try kineticArenaFacade.selectTopologyMode(modeIdx)
            } catch {
                // 越界保护已由门面拦截
            }
        case let .toggleTheme(theme):
            coordinator.setThemeMode(theme, userInitiated: true)
        case let .loadFactoryMechanism(presetID):
            if let preset = CuratedHorologyCatalog.mechanism(withID: presetID) {
                coordinator.loadMechanismPreset(preset)
                kineticArenaFacade.motionTiltDriver.calibrateDeskVortexAnchor(
                    presetWellBlend: preset.parameterValues[.magneticWellBlend] ?? 0.75,
                    presetTiltY: preset.parameterValues[.gravityTiltY] ?? 0.34
                )
            }
        case .resetStageMarbles:
            coordinator.reloadActiveMechanismOrbits()
        }
    }
}
