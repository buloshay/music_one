import SwiftUI

/// 【职责说明】：渲染 Piece 4（`SoundboxLooper` 水琴窟/8x8 FDN 空间声学舱、Schroeder `RT60` 谱仪、四象限 XY 矢量变形垫与无缝磁带台）完整自适应工作舱。
/// 【设计模式】：自适应工作舱组合视图模式（Piece 4 Adaptive Soundbox & Tape Looper Workbench View）。
/// 【设计原则】：遵循单一职责原则（SRP）、DRY 原则与首屏零遮挡铁律，将 `SeamlessTapeLooperDeckView` 锚定于首屏上方确保主导出 CTA 绝不被底部凸轮导航轨遮挡，并复用跨工作舱共用分页栏与故障诊断抽屉。
public struct SoundboxLooperWorkbenchView: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    @Bindable private var facade: SoundboxLooperFacade
    private let isCompactViewport: Bool

    /// 【业务意图】：绑定全局会话协调器与空间声学/磁带门面构造 Piece 4 主视图。
    /// 【边界条件】：挂载时自动同步最新腔体容积与壁面吸声材料快照。
    /// 【副作用说明】：纯视图构造。
    public init(
        coordinator: PolyBoxSessionCoordinator,
        facade: SoundboxLooperFacade,
        isCompactViewport: Bool
    ) {
        self.coordinator = coordinator
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染顶部状态铭牌、首屏无遮挡磁带机及 iPad 双栏 / iPhone 竖屏与横屏自适应空间声学工作台
    public var body: some View {
        let palette = themeFactory.palette

        GeometryReader { geo in
            let isShortLandscape = geo.size.height < 460.0 && geo.size.width > geo.size.height

            VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                workbenchHeaderStrip(palette: palette)

                if isShortLandscape {
                    HStack(alignment: .top, spacing: PolyLayoutTokens.moduleGridSpacing) {
                        ScrollView(.vertical, showsIndicators: false) {
                            SeamlessTapeLooperDeckView(facade: facade, isCompactViewport: true)
                        }
                        .frame(width: geo.size.width * 0.47)

                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                                HorologyCompactSubTabBar(
                                    identifierPrefix: "soundbox",
                                    selection: $facade.activeInspectorTab
                                )
                                compactActiveSubInstrumentPanel()
                                HorologyParameterKnobStrip(
                                    coordinator: coordinator,
                                    addresses: [.soundboxFDNSize, .soundboxFDNWetMix, .suikinkutsuBubbleMix, .masterOutputGain],
                                    isCompact: true
                                ) {
                                    facade.recomputeAllPrecomputedSnapshots()
                                }
                            }
                            .padding(.bottom, 22)
                        }
                    }
                } else if isCompactViewport {
                    // iPhone 紧凑视口：磁带导出台置顶固定于首屏安全视区内，主 CTA 绝不被底部导航轨遮挡
                    SeamlessTapeLooperDeckView(facade: facade, isCompactViewport: true)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                            HorologyCompactSubTabBar(
                                identifierPrefix: "soundbox",
                                selection: $facade.activeInspectorTab
                            )
                            compactActiveSubInstrumentPanel()
                            HorologyParameterKnobStrip(
                                coordinator: coordinator,
                                addresses: [.soundboxFDNSize, .soundboxFDNWetMix, .suikinkutsuBubbleMix, .masterOutputGain],
                                isCompact: true
                            ) {
                                facade.recomputeAllPrecomputedSnapshots()
                            }
                        }
                        .padding(.bottom, 22)
                    }
                } else {
                    HStack(alignment: .top, spacing: PolyLayoutTokens.moduleGridSpacing) {
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                                SuikinkutsuCavityCanvas(facade: facade, isCompactViewport: false)
                                SchroederDecayCurveCanvas(facade: facade, isCompactViewport: false)
                                HorologyParameterKnobStrip(
                                    coordinator: coordinator,
                                    addresses: [.soundboxFDNSize, .soundboxFDNWetMix, .suikinkutsuBubbleMix, .masterOutputGain],
                                    isCompact: false
                                ) {
                                    facade.recomputeAllPrecomputedSnapshots()
                                }
                            }
                            .padding(.bottom, 16)
                        }
                        .frame(maxWidth: .infinity)

                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: PolyLayoutTokens.moduleGridSpacing) {
                                SeamlessTapeLooperDeckView(facade: facade, isCompactViewport: false)
                                VectorMorphPadCanvas(facade: facade, isCompactViewport: false)
                                sharedChamberFaultDrawer()
                            }
                            .padding(.bottom, 16)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .onAppear {
            facade.recomputeAllPrecomputedSnapshots()
        }
    }

    private func workbenchHeaderStrip(palette: PolyThemePalette) -> some View {
        HStack(spacing: 6) {
            Text(isCompactViewport ? "SOUNDBOX & LOOPER" : HorologyWorkbenchID.soundboxLooper.fullTitle.uppercased())
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .semibold))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
                .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                .accessibilityIdentifier("stage.activeWorkbenchBadge")

            Spacer(minLength: 4)

            Text(
                String(
                    format: "%@ · RT60 %.2fs",
                    facade.activeWallMaterial.englishName,
                    facade.estimatedRT60Seconds
                )
            )
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .semibold))
            .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
            .lineLimit(1)
            .minimumScaleFactor(0.70)
            .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
            .accessibilityIdentifier("soundbox.headerRt60Badge")
        }
    }

    @ViewBuilder
    private func compactActiveSubInstrumentPanel() -> some View {
        switch facade.activeInspectorTab {
        case .suikinkutsuCistern:
            SuikinkutsuCavityCanvas(facade: facade, isCompactViewport: true)
        case .schroederSpectrum:
            SchroederDecayCurveCanvas(facade: facade, isCompactViewport: true)
        case .vectorMorphPad:
            VectorMorphPadCanvas(facade: facade, isCompactViewport: true)
        case .faultDrills:
            sharedChamberFaultDrawer()
        }
    }

    private func sharedChamberFaultDrawer() -> some View {
        HorologyFaultDiagnosisDrawer(
            drawerHeaderTitle: "SUIKINKUTSU & 8x8 FDN CLARITY DRILLS",
            identifierPrefix: "soundbox",
            lessons: facade.chamberFaultLessons,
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

/// 【职责说明】：为空间声学舱（Piece 4）内各 2×2 分页网格面板提供统一的紧凑标题与 `< 1/N >` 翻页控制栏，消除跨视图重复分页模板代码。
/// 【设计模式】：模块内复用分页头视图组件（Reusable Paged Section Header View）。
/// 【设计原则】：遵循 DRY 原则与 `>= 44×44pt` 触控热区铁律。
struct SoundboxPagedSectionHeader: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    /// 面板左侧全大写英文遥测标题
    let title: String
    /// 当前页索引绑定（0 起始）
    @Binding var pageIndex: Int
    /// 总页数（至少为 1）
    let pageCount: Int
    /// 无障碍标识前缀
    let identifierPrefix: String

    /// 渲染左侧遥测标题与右侧循环翻页控制按钮组
    var body: some View {
        let palette = themeFactory.palette
        let safeTotal = max(1, pageCount)
        let safeCurrent = min(max(pageIndex, 0), safeTotal - 1)

        HStack(spacing: 6) {
            Text(title)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.6, weight: .bold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.82)

            Spacer(minLength: 4)

            HStack(spacing: 4) {
                Button {
                    pageIndex = (safeCurrent - 1 + safeTotal) % safeTotal
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 11.0, weight: .bold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .frame(
                            width: PolyLayoutTokens.minimumHitTargetDimension,
                            height: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: false, cornerRadius: 8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Previous page")
                .accessibilityIdentifier("\(identifierPrefix).prev")

                Text("\(safeCurrent + 1)/\(safeTotal)")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: .bold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .frame(minWidth: 28)

                Button {
                    pageIndex = (safeCurrent + 1) % safeTotal
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11.0, weight: .bold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .frame(
                            width: PolyLayoutTokens.minimumHitTargetDimension,
                            height: PolyLayoutTokens.minimumHitTargetDimension
                        )
                        .horologicalChipSurface(isSelected: false, cornerRadius: 8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Next page")
                .accessibilityIdentifier("\(identifierPrefix).next")
            }
        }
    }
}
