import SwiftUI

/// 【职责说明】：承载科学天文台全屏/弹窗自适应精密仪器外壳，提供 8 大实验翼导航轨、状态遥测顶栏与实时机芯推送回主工作台的闭环路由。
/// 【设计模式】：自适应科学天文台根路由壳层（Adaptive Scientific Observatory Shell）。
/// 【设计原则】：遵循单一职责原则（SRP）与纯英文界面规范，严禁使用系统 `TabView`/`List`/`Form`，所有导航与操作按钮均满足 `>= 44×44pt`。
public struct ScientificObservatoryRootView: View {
    @State private var viewModel: ObservatorySessionViewModel
    private let palette: PolyThemePalette
    private let onDismiss: () -> Void
    private let onLoadMechanismPreset: (HorologyMechanismPreset) -> Void

    /// 构造科学天文台根视图并注入主题调色板与机芯加载回调
    public init(
        palette: PolyThemePalette,
        onDismiss: @escaping () -> Void,
        onLoadMechanismPreset: @escaping (HorologyMechanismPreset) -> Void
    ) {
        self._viewModel = State(initialValue: ObservatorySessionViewModel())
        self.palette = palette
        self.onDismiss = onDismiss
        self.onLoadMechanismPreset = onLoadMechanismPreset
    }

    /// 渲染自适应顶栏、8 翼自定义导航轨及当前激活实验翼主画布
    public var body: some View {
        GeometryReader { proxy in
            let isCompact = proxy.size.width < 820.0

            ZStack {
                palette.chassisVoid.swiftUIColor
                    .ignoresSafeArea()

                VStack(spacing: 10) {
                    observatoryHeaderBar(isCompact: isCompact)

                    if isCompact {
                        compactWingSelectorStrip
                        ScrollView(.vertical, showsIndicators: true) {
                            activeWingView(isCompact: true)
                                .padding(.bottom, 24)
                        }
                    } else {
                        HStack(alignment: .top, spacing: 12) {
                            regularSidebarWingRail
                                .frame(width: 210)
                            ScrollView(.vertical, showsIndicators: true) {
                                activeWingView(isCompact: false)
                                    .padding(.bottom, 28)
                            }
                        }
                    }
                }
                .padding(isCompact ? 10 : 14)
            }
        }
    }

    private func observatoryHeaderBar(isCompact: Bool) -> some View {
        Group {
            if isCompact {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text("SCIENTIFIC OBSERVATORY")
                            .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)

                        Spacer(minLength: 4)

                        benchStatusBadge
                        closeObservatoryButton
                    }

                    Text(viewModel.statusBannerMessage)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("POLYBOX SCIENTIFIC OBSERVATORY")
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                            .lineLimit(1)
                        Text(viewModel.statusBannerMessage)
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundStyle(palette.inkSecondary.swiftUIColor)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 8)

                    HStack(spacing: 6) {
                        benchStatusBadge
                        closeObservatoryButton
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var benchStatusBadge: some View {
        Text("\(viewModel.passedCalibrationCount)/\(viewModel.calibrationProbes.count) BENCH")
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundStyle(palette.onCeladonInk.swiftUIColor)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(palette.accentCeladonPhosphor.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private var closeObservatoryButton: some View {
        Button {
            onDismiss()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                Text("CLOSE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
            }
            .foregroundStyle(palette.inkPrimary.swiftUIColor)
            .padding(.horizontal, 12)
            .frame(minWidth: 44, minHeight: 44)
            .background(palette.cardElevated.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Close Scientific Observatory")
        .accessibilityIdentifier("observatory.closeButton")
    }

    private var compactWingSelectorStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ObservatoryWing.allCases) { wing in
                    wingNavigationButton(wing: wing, isSidebar: false)
                }
            }
        }
    }

    private var regularSidebarWingRail: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 8) {
                ForEach(ObservatoryWing.allCases) { wing in
                    wingNavigationButton(wing: wing, isSidebar: true)
                }
            }
            .padding(10)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func wingNavigationButton(wing: ObservatoryWing, isSidebar: Bool) -> some View {
        let selected = (wing == viewModel.activeWing)
        return Button {
            viewModel.activeWing = wing
        } label: {
            HStack(spacing: 8) {
                Image(systemName: wing.symbolName)
                    .font(.system(size: 13, weight: .semibold))
                Text(wing.shortTitle)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .lineLimit(1)
                if isSidebar {
                    Spacer(minLength: 4)
                }
            }
            .foregroundStyle(selected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
            .padding(.horizontal, 12)
            .frame(maxWidth: isSidebar ? .infinity : nil, minHeight: 44, alignment: .leading)
            .background(selected ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(wing.fullTitle)
        .accessibilityIdentifier("observatory.wing.\(wing.rawValue)")
    }

    @ViewBuilder
    private func activeWingView(isCompact: Bool) -> some View {
        switch viewModel.activeWing {
        case .horologyEscapement:
            ObservatoryHorologyEscapementWingView(
                viewModel: viewModel,
                palette: palette,
                isCompact: isCompact
            )
        case .astronomyChaos:
            ObservatoryAstronomyAndChaosWingView(
                viewModel: viewModel,
                palette: palette,
                isCompact: isCompact
            )
        case .continuumLuthiery:
            ObservatoryLuthieryWingView(
                viewModel: viewModel,
                palette: palette,
                isCompact: isCompact
            )
        case .microtonalOrbifold:
            ObservatoryMicrotonalWingView(
                viewModel: viewModel,
                palette: palette,
                isCompact: isCompact
            )
        case .ethnomusicologyCampanology:
            ObservatoryEthnomusicologyWingView(
                viewModel: viewModel,
                palette: palette,
                isCompact: isCompact
            )
        case .spatialPsychoacoustics:
            ObservatorySpatialPsychoacousticsWingView(
                viewModel: viewModel,
                palette: palette,
                isCompact: isCompact
            )
        case .expansionMorphVault:
            ObservatoryExpansionVaultWingView(
                viewModel: viewModel,
                palette: palette,
                isCompact: isCompact,
                onLoadMechanismPreset: onLoadMechanismPreset
            )
        case .masterclassCalibration:
            ObservatoryMasterclassAndBenchWingView(
                viewModel: viewModel,
                palette: palette,
                isCompact: isCompact
            )
        case .pipeOrganAutomata:
            ObservatoryPipeOrganAndAutomataConsoleView(
                palette: palette,
                isCompact: isCompact
            )
        case .telemetryModulation:
            ObservatoryTelemetryAndModulationDeckView(
                palette: palette,
                isCompact: isCompact
            )
        case .organologyPhonetics:
            ObservatoryOrganologyAndPhoneticsWingView(
                palette: palette,
                isCompact: isCompact
            )
        case .transducersSpectral:
            ObservatoryTransducersAndSpectralWingView(
                palette: palette,
                isCompact: isCompact
            )
        case .worldKeyboardsMusicology:
            ObservatoryWorldMusicologyAndKeyboardsWingView(
                palette: palette,
                isCompact: isCompact
            )
        case .studioQrdEphemeris:
            ObservatoryStudioMicQrdAndEphemerisWingView(
                palette: palette,
                isCompact: isCompact
            )
        case .horologyRegulatorsAtomic:
            ObservatoryHorologyRegulatorsAndAtomicWingView(
                palette: palette,
                isCompact: isCompact
            )
        case .dspMasteringAmbisonics:
            ObservatoryDspMasteringAndHallsWingView(
                palette: palette,
                isCompact: isCompact
            )
        }
    }
}
