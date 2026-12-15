import SwiftUI

/// 【职责说明】：渲染日本庭院信乐烧水琴窟（Suikinkutsu）埋地陶瓮动态声学剖面画布（`SuikinkutsuCavityCanvas`），展示顶部鹅卵石滤水层、单圆滴水孔、可调蓄水水位、亥姆霍兹空气柱驻波弧与单调向上频率啁啾上浮气泡。
/// 【设计模式】：预计算流体声学剖面画布（Precomputed Helmholtz & Minnaert Cistern Cross-Section Canvas）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零物理积分铁律，直接读取 `facade.helmholtzJarBlueprint` 与 `facade.cisternBubbleParticles`，触控热区全部不低于 `44×44pt`。
public struct SuikinkutsuCavityCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: SoundboxLooperFacade
    private let isCompactViewport: Bool
    @State private var materialPageIndex: Int = 0

    /// 【业务意图】：绑定空间声学舱门面构造水琴窟陶瓮剖面画布。
    /// 【边界条件】：自动适配紧凑与宽屏画布高度。
    /// 【副作用说明】：纯视图构造。
    public init(facade: SoundboxLooperFacade, isCompactViewport: Bool) {
        self.facade = facade
        self.isCompactViewport = isCompactViewport
    }

    /// 渲染亥姆霍兹共振与向上啁啾遥测栏、陶瓮剖面画布、水位/壁面高频阻尼微调器与 16 种建筑腔壁材料 2×2 分页网格
    public var body: some View {
        let palette = themeFactory.palette
        let jar = facade.helmholtzJarBlueprint
        let chirp = facade.bubbleChirpTelemetry
        let allMaterials = RoomMaterialAbsorptionCatalog.allWallMaterials
        let pageSize = 4
        let pageCount = max(1, (allMaterials.count + pageSize - 1) / pageSize)
        let safePage = min(max(materialPageIndex, 0), pageCount - 1)
        let pageItems = Array(allMaterials.dropFirst(safePage * pageSize).prefix(pageSize))

        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Text(String(format: "HELMHOLTZ %.0f Hz · AIR %.1f L", jar.helmholtzFundamentalHz, jar.cavityVolumeLiters))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .lineLimit(1)

                Spacer(minLength: 4)

                Text(String(format: "CHIRP %.0f->%.0f Hz", chirp.earlyCentroidHz, chirp.lateCentroidHz))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 4)
                    .accessibilityIdentifier("soundbox.chirpTelemetryBadge")
            }

            GeometryReader { proxy in
                ZStack {
                    Canvas { context, size in
                        drawShigarakiCisternSection(
                            context: &context,
                            size: size,
                            waterLevel: facade.cisternWaterLevelNormalized,
                            particles: facade.cisternBubbleParticles,
                            palette: palette
                        )
                    }
                    .allowsHitTesting(false)

                    Color.clear
                        .contentShape(Rectangle())
                        .accessibilityIdentifier("soundbox.suikinkutsuTapBasin")
                        .gesture(
                            DragGesture(minimumDistance: 0.0)
                                .onEnded { value in
                                    let pan = Float(min(max((value.location.x / max(1.0, proxy.size.width) - 0.5) * 1.4, -0.75), 0.75))
                                    facade.triggerSuikinkutsuDroplet(horizontalPan: pan)
                                }
                        )
                }
            }
            .frame(minHeight: isCompactViewport ? 148 : 196)
            .horologicalChipSurface(
                isSelected: true,
                activeFill: palette.chassisVoid,
                activeStroke: palette.bezelHairline,
                cornerRadius: 12
            )

            // 水位、壁面高频阻尼精密推杆槽微调组与手动投滴试听按钮（全部热区 >= 44×44pt）
            HStack(spacing: 5) {
                cisternAdjusterButtonGroup(
                    title: String(format: "WATER %.0f%%", facade.cisternWaterLevelNormalized * 100.0),
                    normalizedLevel: facade.cisternWaterLevelNormalized,
                    accentToken: palette.accentCeladonPhosphor,
                    minusID: "soundbox.waterMinus",
                    plusID: "soundbox.waterPlus",
                    palette: palette,
                    onMinus: {
                        do {
                            try facade.setCisternWaterLevel(facade.cisternWaterLevelNormalized - 0.08)
                        } catch {}
                    },
                    onPlus: {
                        do {
                            try facade.setCisternWaterLevel(facade.cisternWaterLevelNormalized + 0.08)
                        } catch {}
                    }
                )

                cisternAdjusterButtonGroup(
                    title: String(format: "HF DAMP %.0f%%", facade.wallHighFrequencyDamping * 100.0),
                    normalizedLevel: facade.wallHighFrequencyDamping,
                    accentToken: palette.accentTourbillonBrass,
                    minusID: "soundbox.dampingMinus",
                    plusID: "soundbox.dampingPlus",
                    palette: palette,
                    onMinus: {
                        do {
                            try facade.setWallHighFrequencyDamping(facade.wallHighFrequencyDamping - 0.08)
                        } catch {}
                    },
                    onPlus: {
                        do {
                            try facade.setWallHighFrequencyDamping(facade.wallHighFrequencyDamping + 0.08)
                        } catch {}
                    }
                )

                Button {
                    facade.triggerSuikinkutsuDroplet()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 12.0, weight: .semibold))
                        Text("Drop")
                            .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)
                    }
                    .foregroundStyle(palette.onBrassInk.swiftUIColor)
                    .padding(.horizontal, 10)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: true, cornerRadius: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Trigger Suikinkutsu Water Droplet")
                .accessibilityIdentifier("soundbox.dropWaterButton")
            }

            // 16 种建筑声学腔壁材料 2×2 分页网格（零右缘裁切、自动同步激活材料页）
            SoundboxPagedSectionHeader(
                title: "CHAMBER WALL MATERIALS",
                pageIndex: $materialPageIndex,
                pageCount: pageCount,
                identifierPrefix: "soundbox.wallPage"
            )

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)],
                spacing: 6
            ) {
                ForEach(pageItems) { wall in
                    let isSelected = (wall.id == facade.activeWallMaterial.id)
                    let titleInk = isSelected ? palette.accentTourbillonBrass.swiftUIColor : palette.inkPrimary.swiftUIColor
                    let metricInk = isSelected ? palette.accentTourbillonBrass.swiftUIColor : palette.inkSecondary.swiftUIColor
                    Button {
                        do {
                            try facade.applyChamberWallMaterial(wall)
                        } catch {}
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(wall.englishName)
                                .font(PolyLayoutTokens.controlLabelFont(size: 11.0, weight: .semibold))
                                .foregroundStyle(titleInk)
                                .lineLimit(2)
                                .minimumScaleFactor(0.84)
                                .multilineTextAlignment(.leading)
                            Text(String(format: "NRC %.2f · 4k a=%.2f", wall.noiseReductionCoefficientNRC, wall.alpha4000Hz))
                                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.4, weight: .semibold))
                                .foregroundStyle(metricInk)
                                .lineLimit(1)
                                .minimumScaleFactor(0.82)
                        }
                        .padding(EdgeInsets(top: 6, leading: 9, bottom: 6, trailing: 9))
                        .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension, alignment: .leading)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 10)
                        .phosphorGlow(accent: palette.accentTourbillonBrass, isIlluminated: isSelected, cornerRadius: 10)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("soundbox.wallMaterial.\(wall.id)")
                }
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
        .onAppear { syncMaterialPageToActive() }
        .onChange(of: facade.activeWallMaterial.id) { _, _ in syncMaterialPageToActive() }
    }

    private func syncMaterialPageToActive() {
        if let idx = RoomMaterialAbsorptionCatalog.allWallMaterials.firstIndex(where: { $0.id == facade.activeWallMaterial.id }) {
            materialPageIndex = idx / 4
        }
    }

    private func cisternAdjusterButtonGroup(
        title: String,
        normalizedLevel: Double,
        accentToken: PolyRGBAColor,
        minusID: String,
        plusID: String,
        palette: PolyThemePalette,
        onMinus: @escaping () -> Void,
        onPlus: @escaping () -> Void
    ) -> some View {
        let clampedFill = min(max(normalizedLevel, 0.04), 1.0)
        return VStack(spacing: 4) {
            Text(title)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.8, weight: .bold))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            GeometryReader { barGeo in
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(palette.subtleGridLine.swiftUIColor)
                    Capsule(style: .continuous)
                        .fill(accentToken.swiftUIColor)
                        .frame(width: max(4.0, barGeo.size.width * CGFloat(clampedFill)))
                }
            }
            .frame(height: 4.0)

            HStack(spacing: 4) {
                stepperMicroButton(
                    symbol: "minus",
                    tint: palette.inkPrimary.swiftUIColor,
                    label: "Decrease \(title)",
                    identifier: minusID,
                    palette: palette,
                    action: onMinus
                )
                stepperMicroButton(
                    symbol: "plus",
                    tint: accentToken.swiftUIColor,
                    label: "Increase \(title)",
                    identifier: plusID,
                    palette: palette,
                    action: onPlus
                )
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity)
        .horologicalChipSurface(isSelected: false, inactiveIsPanelSurface: true, cornerRadius: 10)
    }

    private func stepperMicroButton(
        symbol: String,
        tint: Color,
        label: String,
        identifier: String,
        palette: PolyThemePalette,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(palette.panelSurface.swiftUIColor)
                    .overlay(
                        Circle().stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1.0)
                    )
                    .frame(width: 24, height: 24)
                Image(systemName: symbol)
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundStyle(tint)
            }
            .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
            .horologicalChipSurface(isSelected: false, inactiveIsPanelSurface: false, cornerRadius: 8)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }

    private func drawShigarakiCisternSection(
        context: inout GraphicsContext,
        size: CGSize,
        waterLevel: Double,
        particles: [CisternBubbleVisualParticle],
        palette: PolyThemePalette
    ) {
        let cx = size.width * 0.5
        let topY: CGFloat = 18.0
        let bottomY = size.height - 14.0
        let jarH = max(60.0, bottomY - topY)
        let jarHalfW = min(size.width * 0.36, jarH * 0.58)
        let apertureHalfW: CGFloat = 14.0

        // 1. 构建倒置埋地信乐烧陶瓮穹顶轮廓路径
        var jarPath = Path()
        jarPath.move(to: CGPoint(x: cx - apertureHalfW, y: topY))
        jarPath.addCurve(
            to: CGPoint(x: cx - jarHalfW, y: bottomY),
            control1: CGPoint(x: cx - jarHalfW * 0.92, y: topY + jarH * 0.08),
            control2: CGPoint(x: cx - jarHalfW * 1.04, y: topY + jarH * 0.58)
        )
        jarPath.addLine(to: CGPoint(x: cx + jarHalfW, y: bottomY))
        jarPath.addCurve(
            to: CGPoint(x: cx + apertureHalfW, y: topY),
            control1: CGPoint(x: cx + jarHalfW * 1.04, y: topY + jarH * 0.58),
            control2: CGPoint(x: cx + jarHalfW * 0.92, y: topY + jarH * 0.08)
        )

        context.fill(jarPath, with: .color(palette.panelSurface.swiftUIColor))

        // 2. 在瓮腔剪裁区域内绘制蓄水水位与水面涟漪线
        let clampedWL = CGFloat(min(max(waterLevel, 0.08), 0.82))
        let waterSurfaceY = bottomY - jarH * clampedWL
        let waterRect = CGRect(
            x: cx - jarHalfW * 1.1,
            y: waterSurfaceY,
            width: jarHalfW * 2.2,
            height: bottomY - waterSurfaceY
        )

        var clipped = context
        clipped.clip(to: jarPath)
        clipped.fill(Path(waterRect), with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.22)))

        var meniscus = Path()
        meniscus.move(to: CGPoint(x: cx - jarHalfW, y: waterSurfaceY))
        meniscus.addLine(to: CGPoint(x: cx + jarHalfW, y: waterSurfaceY))
        clipped.stroke(meniscus, with: .color(palette.accentCeladonPhosphor.swiftUIColor), lineWidth: 1.8)

        // 3. 在上部空气腔内绘制 3 道亥姆霍兹声压驻波弧
        let airHeadspaceH = max(18.0, waterSurfaceY - topY)
        for ring in 1...3 {
            let frac = CGFloat(ring) / 4.0
            let ry = topY + airHeadspaceH * frac
            let rw = jarHalfW * (0.35 + 0.45 * frac)
            var waveArc = Path()
            waveArc.move(to: CGPoint(x: cx - rw, y: ry))
            waveArc.addQuadCurve(
                to: CGPoint(x: cx + rw, y: ry),
                control: CGPoint(x: cx, y: ry - 6.0)
            )
            clipped.stroke(
                waveArc,
                with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.34)),
                style: StrokeStyle(lineWidth: 1.1, dash: [4, 3])
            )
        }

        // 4. 绘制上浮 Minnaert 向上啁啾气泡粒子
        let waterDepth = max(12.0, bottomY - waterSurfaceY)
        for bubble in particles {
            let bx = cx + bubble.horizontalOffsetNormalized * jarHalfW * 1.4
            let by = bottomY - 6.0 - bubble.buoyancyRiseProgress * (waterDepth - 10.0)
            let r = bubble.visualRadiusPt
            let bRect = CGRect(x: bx - r, y: by - r, width: r * 2.0, height: r * 2.0)
            clipped.fill(Path(ellipseIn: bRect), with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.28)))
            clipped.stroke(Path(ellipseIn: bRect), with: .color(palette.accentCeladonPhosphor.swiftUIColor), lineWidth: 1.3)
        }

        // 5. 描边瓮体陶土厚壁与中心垂直滴水轨迹虚线
        context.stroke(jarPath, with: .color(palette.accentCopperHarmonic.swiftUIColor), lineWidth: 2.4)

        var dripAxis = Path()
        dripAxis.move(to: CGPoint(x: cx, y: topY - 6.0))
        dripAxis.addLine(to: CGPoint(x: cx, y: waterSurfaceY))
        context.stroke(
            dripAxis,
            with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.55)),
            style: StrokeStyle(lineWidth: 1.2, dash: [3, 4])
        )
    }
}
