import SwiftUI

/// 【职责说明】：渲染 Piece 1（`KineticArena` 多腔陀飞轮与 5 轮行星齿轮主舞台）完整自适应工作舱，集成三态传动拓扑胶囊、120Hz Metal SDF 舞台、六类弹珠材质选择盘与锁相/倾角遥测底座。
/// 【设计模式】：工作舱组合视图模式（Piece 1 Workbench Composite View）。
/// 【设计原则】：遵循单一职责原则（SRP）与无截断响应式规范，所有按钮热区 `>= 44×44pt`，`View.body` 内零物理积分计算，100% 纯地道英文标签。
public struct KineticArenaWorkbenchView: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    @Bindable private var facade: KineticArenaFacade
    private let isCompactViewport: Bool

    /// 【业务意图】：绑定会话协调器与主舞台门面构造 Piece 1 完整工作舱视图。
    /// 【边界条件】：自动按 `isCompactViewport` 切换紧凑单栏或宽屏精密布局，零省略号断词。
    /// 【副作用说明】：在视图挂载时按需激活 `CoreMotion` 设备倾角传感器并在卸载时休眠。
    public init(
        coordinator: PolyBoxSessionCoordinator,
        facade: KineticArenaFacade,
        isCompactViewport: Bool
    ) {
        self.coordinator = coordinator
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染拓扑切换条、120Hz Metal 舞台与弹珠材质/转子阻尼控制底座，全面适配 iPhone 竖屏、iPhone 横屏防坍塌双栏与 iPad 精密双区工作台
    public var body: some View {
        let palette = themeFactory.palette

        GeometryReader { geo in
            let isShortLandscape = geo.size.height < 460.0 && geo.size.width > geo.size.height
            let isWideTabletLandscape = !isCompactViewport && geo.size.width >= 900.0 && geo.size.width > geo.size.height

            Group {
                if isShortLandscape {
                    HStack(spacing: 8) {
                        stageCanvasCard(palette: palette, dialInset: 18)
                            .frame(width: max(220.0, geo.size.width * 0.45))

                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: 8) {
                                topologySelectorAndFieldBar(palette: palette)
                                marbleArchetypeAndRotorDeck(palette: palette, useTwoColDeck: false)
                            }
                        }
                    }
                } else if isWideTabletLandscape {
                    let controlPaneWidth: CGFloat = 390.0
                    VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                        topologySelectorAndFieldBar(palette: palette)

                        HStack(alignment: .top, spacing: PolyLayoutTokens.moduleGridSpacing) {
                            stageCanvasCard(palette: palette, dialInset: 26)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)

                            ScrollView(.vertical, showsIndicators: false) {
                                marbleArchetypeAndRotorDeck(palette: palette, useTwoColDeck: true)
                            }
                            .frame(width: controlPaneWidth)
                        }
                    }
                } else {
                    VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                        topologySelectorAndFieldBar(palette: palette)
                            .fixedSize(horizontal: false, vertical: true)
                            .layoutPriority(2)
                        stageCanvasCard(palette: palette, dialInset: isCompactViewport ? 22 : 26)
                            .frame(minHeight: 192, maxHeight: .infinity)
                            .layoutPriority(0)
                        marbleArchetypeAndRotorDeck(palette: palette, useTwoColDeck: false)
                            .fixedSize(horizontal: false, vertical: true)
                            .layoutPriority(2)
                    }
                }
            }
        }
        .onAppear {
            facade.motionTiltDriver.startHardwareMonitoringIfAvailable()
        }
        .onDisappear {
            facade.motionTiltDriver.stopHardwareMonitoring()
        }
    }

    private func stageCanvasCard(palette: PolyThemePalette, dialInset: CGFloat) -> some View {
        VStack(spacing: 4) {
            stageTopTelemetryBar(palette: palette)

            ZStack {
                ArenaMetalStageView(facade: facade)
                    .vernierScaleRing(tickCount: 72, insetPadding: dialInset)

                ArenaGestureOverlay(facade: facade)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            stageBottomTelemetryBar(palette: palette)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .horologicalBezel(
            isElevatedCard: true,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 6
        )
    }

    private func topologySelectorAndFieldBar(palette: PolyThemePalette) -> some View {
        let currentTopo = facade.topologyModeIndex

        return HStack(spacing: isCompactViewport ? 6 : 8) {
            ForEach(ArenaTopologyDescriptor.allCases) { descriptor in
                let isSelected = (currentTopo == descriptor.rawValue)
                Button {
                    do {
                        try facade.selectTopologyMode(descriptor.rawValue)
                    } catch {
                        // 错误由门面与会话层处理
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: descriptor.symbolName)
                            .font(.system(size: 12.5, weight: .semibold))
                        Text(isCompactViewport ? descriptor.compactBadge : descriptor.fullTitle)
                            .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.84)
                    }
                    .foregroundStyle(
                        isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                    )
                    .padding(.horizontal, isCompactViewport ? 9 : 12)
                    .frame(
                        maxWidth: .infinity,
                        minHeight: PolyLayoutTokens.minimumHitTargetDimension
                    )
                    .horologicalChipSurface(isSelected: isSelected, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(descriptor.fullTitle)
                .accessibilityIdentifier("arena.topology.\(descriptor.rawValue)")
            }

            if !isCompactViewport {
                rimPhaseLockButton(palette: palette)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func rimPhaseLockButton(palette: PolyThemePalette) -> some View {
        let mode = facade.rimPhaseLockMode
        let compactLabel = (mode == .elasticTempoReturn) ? "LOCK" : "NUDGE"
        return Button {
            facade.rimPhaseLockMode = (mode == .elasticTempoReturn) ? .tempoNudgeCommit : .elasticTempoReturn
            facade.hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: mode == .elasticTempoReturn ? "lock.rotation" : "speedometer")
                    .font(.system(size: 12.0, weight: .semibold))
                Text(isCompactViewport ? compactLabel : mode.rawValue)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.8, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.80)
            }
            .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
            .padding(.horizontal, isCompactViewport ? 8 : 12)
            .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
            .horologicalChipSurface(isSelected: false, cornerRadius: 10)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(mode.rawValue)
        .accessibilityIdentifier("arena.rimPhaseLockToggle")
    }

    private func stageTopTelemetryBar(palette: PolyThemePalette) -> some View {
        let motionMode = facade.motionTiltDriver.telemetry.operatingMode

        return HStack(alignment: .center, spacing: 6) {
            Text(HorologyWorkbenchID.kineticArena.fullTitle.uppercased())
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.76)
                .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                .accessibilityIdentifier("stage.activeWorkbenchBadge")

            Spacer(minLength: 4)

            Text(motionMode.rawValue)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .semibold))
                .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.76)
                .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                .accessibilityIdentifier("arena.motionFieldBadge")

            Text(PolyParameterAddress.masterTempoBpm.formattedReadout(for: coordinator.value(for: .masterTempoBpm)))
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.80)
                .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
        }
        .padding(.horizontal, 4)
    }

    private func stageBottomTelemetryBar(palette: PolyThemePalette) -> some View {
        let snap = facade.latestTelemetry

        return HStack(spacing: 6) {
            Text(facade.lastInteractionHudReadout)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .medium))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.76)
                .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                .accessibilityIdentifier("arena.hudStatusPill")

            Spacer(minLength: 4)

            Text("MARBLES \(snap.activeMarbleCount) · VOICES \(snap.activeVoiceCount)")
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .semibold))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
        }
        .padding(.horizontal, 4)
    }

    private func marbleArchetypeAndRotorDeck(palette: PolyThemePalette, useTwoColDeck: Bool) -> some View {
        let rotorAddr = activeRotorSidesAddress(for: coordinator.focusedRotorIndex)
        let rotorCount = (facade.topologyModeIndex == 1) ? 5 : 3

        return VStack(spacing: 8) {
            // 六类光学材质声学弹珠发射选盘（iPad 宽屏右侧控台 2×3 整齐平铺，iPhone 与其他视口 3×2 完整网格零右缘裁切）
            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(), spacing: 6),
                    count: useTwoColDeck ? 2 : 3
                ),
                spacing: 6
            ) {
                ForEach(MarbleArchetypeDescriptor.allCases) { arch in
                    marbleArchetypeButton(arch, palette: palette, fillWidth: true)
                }
            }

            HStack(spacing: 5) {
                ForEach(0..<rotorCount, id: \.self) { rIdx in
                    let isFocused = (coordinator.focusedRotorIndex == rIdx)
                    let accent = themeFactory.accentToken(forRotorIndex: rIdx)
                    Button {
                        coordinator.focusedRotorIndex = rIdx
                        facade.hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
                    } label: {
                        Text("R\(rIdx + 1)")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.5, weight: .bold))
                            .foregroundStyle(isFocused ? palette.inkPrimary.swiftUIColor : palette.inkSecondary.swiftUIColor)
                            .frame(
                                minWidth: PolyLayoutTokens.minimumHitTargetDimension,
                                maxWidth: .infinity,
                                minHeight: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(
                                        isFocused
                                            ? accent.swiftUIColor.opacity(palette.mode == .ceramicDaylight ? 0.22 : 0.26)
                                            : palette.cardElevated.swiftUIColor
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(
                                        isFocused ? accent.swiftUIColor : palette.bezelHairline.swiftUIColor,
                                        lineWidth: isFocused ? 1.8 : 1.0
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Focus Rotor \(rIdx + 1)")
                    .accessibilityIdentifier("arena.focusRotor.\(rIdx)")
                }

                if isCompactViewport {
                    rimPhaseLockButton(palette: palette)
                        .frame(maxWidth: .infinity)
                }
            }

            PolygonRotorPaddles(
                rotorIndex: coordinator.focusedRotorIndex,
                selectedSides: Binding(
                    get: { Int(coordinator.value(for: rotorAddr).rounded()) },
                    set: { coordinator.setParameterLive(rotorAddr, rawValue: Double($0)) }
                ),
                sideChoices: isCompactViewport ? [0, 3, 4, 5, 6] : [0, 3, 4, 5, 6, 8],
                distributeEvenly: true
            ) { prev, next in
                coordinator.commitParameterMutation(rotorAddr, from: Double(prev), to: Double(next))
            }

            if useTwoColDeck {
                VStack(spacing: 10) {
                    HStack(spacing: 12) {
                        arenaRotaryKnob(.motionRateMultiplier)
                        arenaRotaryKnob(.magneticWellBlend)
                    }
                    HStack(spacing: 12) {
                        arenaRotaryKnob(.malletHardness)
                        arenaRotaryKnob(.modalDecaySeconds)
                    }
                }
                .frame(maxWidth: .infinity)
            } else {
                HStack(spacing: 8) {
                    ForEach(
                        [
                            PolyParameterAddress.motionRateMultiplier,
                            .magneticWellBlend,
                            .malletHardness,
                            .modalDecaySeconds
                        ]
                    ) { address in
                        arenaRotaryKnob(address)
                    }
                }
                .padding(.top, 5)
                .padding(.bottom, 3)
                .frame(maxWidth: .infinity)
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }

    private func marbleArchetypeButton(
        _ arch: MarbleArchetypeDescriptor,
        palette: PolyThemePalette,
        fillWidth: Bool
    ) -> some View {
        let isSelected = (facade.selectedMarbleArchetype == arch)
        return Button {
            facade.selectedMarbleArchetype = arch
            facade.hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: arch.symbolName)
                    .font(.system(size: 13.0, weight: .semibold))
                Text(arch.compactChipTitle)
                    .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: isSelected ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
            }
            .foregroundStyle(
                isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
            )
            .padding(.horizontal, fillWidth ? 8 : 10)
            .frame(
                minWidth: fillWidth ? nil : PolyLayoutTokens.minimumHitTargetDimension,
                maxWidth: fillWidth ? .infinity : nil,
                minHeight: PolyLayoutTokens.minimumHitTargetDimension
            )
            .horologicalChipSurface(isSelected: isSelected, cornerRadius: 10)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(arch.englishName)
        .accessibilityIdentifier("arena.marble.\(arch.rawValue)")
    }

    private func arenaRotaryKnob(_ address: PolyParameterAddress) -> some View {
        DampedRotaryKnob(
            title: address.compactKnobLabel,
            value: Binding(
                get: { coordinator.value(for: address) },
                set: { coordinator.setParameterLive(address, rawValue: $0) }
            ),
            in: address.validRange,
            defaultValue: address.defaultValue,
            valueFormatter: { address.formattedReadout(for: $0) },
            onCommitGesture: { prev, next in
                coordinator.commitParameterMutation(address, from: prev, to: next)
            }
        )
        .frame(maxWidth: .infinity)
    }

    private func activeRotorSidesAddress(for index: Int) -> PolyParameterAddress {
        switch index {
        case 0: return .rotor0Sides
        case 1: return .rotor1Sides
        case 2: return .rotor2Sides
        case 3: return .rotor3Sides
        default: return .rotor4Sides
        }
    }
}
